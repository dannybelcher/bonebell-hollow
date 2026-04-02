extends Node2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var crop_sprite: Sprite2D = $CropSprite

var current_seed: SeedItemInstance
var modifiers: Array[ItemModifier]
var is_watered: bool = false
var is_hoed: bool = false
var is_dead: bool = false

func _ready() -> void:
	animated_sprite_2d.play("default")
	animated_sprite_2d.pause()
	animated_sprite_2d.frame = 0
	TimeManager.day_changed.connect(_on_day_changed)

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
	if is_dead:
		_clear_seed()
		return
		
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
	if current_seed and !is_dead:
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

func _on_day_changed(new_day: int):
	if current_seed:
		is_dead = !current_seed.get_data().can_grow_in_season(TimeManager.current_season)
		
		if is_dead:
			crop_sprite.texture = preload("uid://dosoirhw7gc8n")
		elif is_watered: 
			_change_seed_stage(1)
	water(false)

func _handle_hit(hitter: Character):
	var item = hitter.selected_item
	var type = item.get_data().category
	match type:
		"weapon":
			var w_type = item.get_data().weapon_type
			match w_type:
				"hoe":
					hoe(true)
				"watering_can":
					water(true)
				"sickle":
					harvest()
				_:
					return
		"seed":
			set_seed(item.get_data().id)
		_: return
