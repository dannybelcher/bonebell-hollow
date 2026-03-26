extends Character
class_name Enemy

@export var stop_distance: float = 24.0

func _ready() -> void:
	super._ready()

	print(stats.current_health)
	select_weapon(stats.weapon, stats.weapon_modifiers)
	
func _physics_process(delta: float) -> void:
	if is_dead:
		return
		
	velocity = _chase_player() * (stats.current_speed if is_run_pressed else stats.current_speed * 1.25)
	super(delta)

func _chase_player() -> Vector2:
	var player: Player = get_tree().get_first_node_in_group("player") as Player
	
	if player == null or player.stats.current_health <= 0:
		return Vector2.ZERO
		
	var to_player = player.global_position - global_position
	
	if to_player.length() < stop_distance:
		selected_weapon.use(self)
		return Vector2.ZERO
	
	return to_player.normalized()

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
