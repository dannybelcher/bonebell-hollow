extends Character
class_name Enemy

@export var stop_distance: float = 16.0

var _current_target: Character = null

func _ready() -> void:
	super._ready()
	select_item(stats.weapon, stats.weapon_modifiers)
	navigation_agent_2d.path_desired_distance = 4.0
	navigation_agent_2d.target_desired_distance = stop_distance

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	_update_target()

	var direction := get_follow_direction(_current_target, stop_distance)
	if direction == Vector2.ZERO and _current_target != null:
		if selected_item:
			selected_item.use(self)

	velocity = direction * _get_speed()
	super(delta)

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
	var best_dist := INF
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
	super._handle_death()
	_drop_items()

func _drop_items():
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

func _handle_interaction(interacter: Character):
	print("Interacted with enemy: " + stats.name)
