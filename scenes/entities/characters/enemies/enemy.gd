extends Character
class_name Enemy

@onready var contact_damage_box: Area2D = $ContactDamageBox

@export var stop_distance: float = 16.0
@export var contact_damage_rate: float = 1.0

var _current_target: Character = null
var _contact_timer: float = 0.0
var _bodies_in_contact: Array[Character] = []

func _ready() -> void:
	super._ready()
	select_item(stats.weapon, stats.weapon_modifiers)
	navigation_agent_2d.path_desired_distance = 4.0
	navigation_agent_2d.target_desired_distance = stop_distance
	area_2d.body_entered.connect(_on_body_entered)
	area_2d.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body is Character and not body is Enemy:
		_bodies_in_contact.append(body)

func _on_body_exited(body: Node) -> void:
	_bodies_in_contact.erase(body)

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	_update_target()

	_contact_timer += delta
	if _contact_timer >= contact_damage_rate:
		_contact_timer = 0.0

		for body in _bodies_in_contact:
			if not body.is_dead:
				_deal_contact_damage(body)

	var direction := get_follow_direction(_current_target, stop_distance)
	velocity = direction * _get_speed()
	super(delta)

func _deal_contact_damage(target: Character) -> void:
	var raw_damage = stats.base_damage + stats.damage_modifier
	target.take_hit(
		raw_damage,
		"contact",
		stats.element,
		stats.knockback,
		global_position.direction_to(target.global_position)
	)

func _update_target() -> void:
	if _current_target != null and not _current_target.is_dead:
		return

	var previous = _current_target
	var nearest_fighter := _find_nearest_fighter()
	if nearest_fighter != null:
		_current_target = nearest_fighter
		return

	_current_target = GameManager.get_player()

func _find_nearest_fighter() -> Character:
	var best: Character = null
	var best_dist := INF
	var fighters = get_tree().get_nodes_in_group("fighters")
	for node in fighters:
		if node is Character and not node.is_dead:
			var d := global_position.distance_to(node.global_position)
			if d < best_dist:
				best_dist = d
				best = node
	return best

func notify_attacked_by(attacker: Character) -> void:
	if attacker != null and not attacker.is_dead:
		_current_target = attacker

func _handle_death() -> void:
	_bodies_in_contact.clear()
	super._handle_death()
	_drop_items()

func _drop_items() -> void:
	for loot in stats.loot_table:
		if randf() > loot.chance:
			continue
		var quantity = randi_range(loot.min_quantity, loot.max_quantity)
		var quality  = randi_range(loot.min_quality, loot.max_quality)
		var item_instance = ItemDatabase.create_instance(
			loot.item_id,
			quantity,
			quality,
			loot.modifiers
		)
		item_instance.drop()

func _handle_interaction(interacter: Character) -> void:
	print("Interacted with enemy: " + stats.name)
