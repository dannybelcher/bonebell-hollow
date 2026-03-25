extends Node2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var crop_sprite: Sprite2D = $CropSprite

@export var seed_id: String
var current_seed: SeedItemInstance
var modifiers: Array[ItemModifier]

func _ready():
	current_seed = ItemDatabase.create_instance(seed_id, 0, 0, modifiers)
	if current_seed:
		_set_seed_stage()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("down"):
		var max_stage = current_seed.get_data().grow_time
		current_seed.current_stage = min(current_seed.current_stage + 1, max_stage)
		_set_seed_stage()

	if event.is_action_pressed("up"):
		current_seed.current_stage = max(current_seed.current_stage - 1, 0)
		_set_seed_stage()

func _set_seed_stage():
	crop_sprite.texture = current_seed.get_current_stage_sprite()
