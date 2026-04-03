extends Character
class_name Enemy

@onready var contact_damage_box: Area2D = $ContactDamageBox
@export var stop_distance: float = 8.0
@export var ranged_distance: float = 128.0
@export var aggro_range: float = 128.0

var _current_target: Character = null
var _is_contact_enemy: bool = false

func _ready() -> void:
	super._ready()
	select_item(stats.weapon, stats.weapon_modifiers)
	_is_contact_enemy = stats.weapon == "contact"
	navigation_agent_2d.path_desired_distance = 4.0
	navigation_agent_2d.target_desired_distance = stop_distance

	if _is_contact_enemy:
		contact_damage_box.body_entered.connect(_on_body_entered)
		_start_damage_cycle()
	else:
		contact_damage_box.monitoring = false
		contact_damage_box.monitorable = false

func _start_damage_cycle() -> void:
	var timer = Timer.new()
	add_child(timer)
	timer.wait_time = stats.contact_damage_rate
	timer.autostart = true
	timer.timeout.connect(_cycle_damage_box)
	timer.start()

func _cycle_damage_box() -> void:
	if is_dead:
		return
	contact_damage_box.monitoring = false
	await get_tree().process_frame
	contact_damage_box.monitoring = true

func _on_body_entered(body: Node) -> void:
	if body is Character and not body is Enemy:
		_deal_contact_damage(body)

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_update_target()
	var direction := get_follow_direction(_current_target, stop_distance)

	if not _is_contact_enemy and _current_target != null:
		if selected_item and _current_target != null:
			var dist = global_position.distance_to(_current_target.global_position)
			var is_ranged = selected_item.get_data().weapon_type == "bow" or selected_item.get_data().weapon_type == "crossbow"

			if is_ranged:
				if dist <= ranged_distance:
					selected_item.use(self)
			else:
				if direction == Vector2.ZERO:
					selected_item.use(self)
	velocity = direction * _get_speed()
	super(delta)

func _deal_contact_damage(target: Character) -> void:
	target.take_hit(
		stats.base_damage + stats.damage_modifier,
		"contact",
		stats.element,
		stats.knockback,
		global_position.direction_to(target.global_position)
	)

func _update_target() -> void:
	if _current_target != null and not _current_target.is_dead:
		return
	var nearest_fighter := _find_nearest_fighter()
	if nearest_fighter != null:
		_current_target = nearest_fighter
		return
	_current_target = GameManager.get_player()

func _find_nearest_fighter() -> Character:
	var best: Character = null
	var best_dist := aggro_range
	for node in get_tree().get_nodes_in_group("fighters"):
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
	contact_damage_box.monitoring = false
	contact_damage_box.monitorable = false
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

func _spawn_projectile():
	if selected_item == null:
		return

	if selected_item.get_data() is WeaponItemData:
		if (selected_item.get_data() as WeaponItemData).is_ranged():
			if _current_target == null:
				return
			
			selected_item.fire_projectile(self, _current_target)
