extends Node2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var crop_sprite: Sprite2D = $CropSprite

var current_seed: SeedItemInstance
var modifiers: Array[ItemModifier]
var is_watered: bool = false
var is_hoed: bool = false

func _ready() -> void:
	animated_sprite_2d.play("default")
	animated_sprite_2d.pause()
	animated_sprite_2d.frame = 0
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("down"):
		water()

	if event.is_action_pressed("up"):
		_on_day_changed()
		
	if event.is_action_pressed("right"):
		harvest()
		
	if event.is_action_pressed("left"):
		set_seed(["pumpkin_seed", "carrot_seed", "eggplant_seed", "radish_seed", "turnip_seed", "leek_seed", "garlic_seed", "cucumber_seed", "asparagus_seed", "shallot_seed", "potato_seed", "onion_seed" ,"watermelon_seed", "corn_seed", "honeydew_seed", "cauliflower_seed", "tomato_seed", "wheat_seed", "strawberry_seed"].pick_random())
	
	if event.is_action_pressed("hotbar_0"):
		hoe()
		
func set_seed(_seed_id: String):
	if not current_seed and is_hoed:
		current_seed = ItemDatabase.create_instance(_seed_id, 0, 0, modifiers)
		if current_seed:
			_set_seed_stage(0)

func hoe(_hoed: bool = true):
	if current_seed:
		return
		
	is_hoed = _hoed
	animated_sprite_2d.frame = 1 if is_hoed else 0

func water(_water: bool = true):
	if not is_hoed:
		return
		
	is_watered = _water
	animated_sprite_2d.frame = 2 if is_watered else 1
		
func harvest():
	if current_seed and current_seed.current_stage == current_seed.get_data().grow_time:
		_add_seed_to_inventory()

		if current_seed.get_data().regrows():
			_set_seed_stage(max(current_seed.current_stage - current_seed.get_data().regrowth_days, 0))
		else:
			_clear_seed()
		
func _set_seed_stage(stage: int):
	if current_seed:
		var max_stage = current_seed.get_data().grow_time
		current_seed.current_stage = clamp(stage, 0, max_stage)
		crop_sprite.texture = current_seed.get_current_stage_sprite()
		
func _change_seed_stage(amount: int):
	if current_seed:
		var max_stage = current_seed.get_data().grow_time
		current_seed.current_stage = clamp(
			current_seed.current_stage + amount,
			0,
			max_stage
		)
		crop_sprite.texture = current_seed.get_current_stage_sprite()
		
func _clear_seed():
	current_seed = null
	crop_sprite.texture = null

func _add_seed_to_inventory():
	if current_seed:
		InventoryManager.add_item(\
			ItemDatabase.create_instance(\
				current_seed.get_data().grows_into, \
				current_seed.get_data().yield_amount, \
				current_seed.quality, \
				modifiers))

func _on_day_changed():
	if is_watered and current_seed:
			_change_seed_stage(1)
	water(false)
