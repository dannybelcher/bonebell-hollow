extends Character
class_name Enemy

@export var stop_distance: float = 16.0

func _ready() -> void:
	super._ready()
	select_item(stats.weapon, stats.weapon_modifiers)
	navigation_agent_2d.path_desired_distance = 4.0
	navigation_agent_2d.target_desired_distance = stop_distance

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	var player := GameManager.get_player()
	var direction := get_follow_direction(player, stop_distance)

	if direction == Vector2.ZERO and player != null:
		if selected_item:
			selected_item.use(self)
			
	velocity = direction * _get_speed()

	super(delta)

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
