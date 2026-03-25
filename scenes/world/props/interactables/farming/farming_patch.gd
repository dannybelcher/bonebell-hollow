extends Node2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var crop_sprite: Sprite2D = $CropSprite

@export var seed_id: String
var current_seed: SeedItemInstance
var modifiers: Array[ItemModifier]

func _ready():
	current_seed = ItemDatabase.create_instance(seed_id, 0, 0, modifiers)
	if current_seed:
		_set_seed_stage(0)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("down"):
		var max_stage = current_seed.get_data().grow_time
		_set_seed_stage(min(current_seed.current_stage + 1, max_stage))

	if event.is_action_pressed("up"):
		_set_seed_stage(max(current_seed.current_stage - 1, 0))

	if event.is_action_pressed("right"):
		harvest()
		
func _set_seed_stage(stage: int = 0):
	current_seed.current_stage = stage
	crop_sprite.texture = current_seed.get_current_stage_sprite()

func harvest():
	if current_seed.current_stage == current_seed.get_data().grow_time:
		if current_seed.get_data().regrows():
			_set_seed_stage(max(current_seed.current_stage - current_seed.get_data().regrowth_days, 0))
		else:
			seed_id = ""
			current_seed = null
