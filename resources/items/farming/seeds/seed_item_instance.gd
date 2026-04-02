class_name SeedItemInstance
extends ItemInstance

var growth_speed_modifier: float = 1.0
var yield_modifier: int = 0
var current_stage: int = 0

var is_watered: int = 0
var fertilizer_level: int = 0

func get_current_stage_sprite() -> Texture2D:
	if current_stage == 0:
		return get_data().get_seed_icon()
		
	var texture = load("res://assets/farming/crops/" + id.replace("_seed", "") + ".png")

	var frame_width = 16
	var frame_height = 32
	var start_frame = 2  

	var num_sprites = (texture.get_width() / frame_width) - start_frame
	var total_stages = get_data().grow_time 

	var stage = clamp(current_stage, 0, total_stages)

	var sprite_index: int

	if stage >= total_stages:
		sprite_index = num_sprites - 1
	else:
		sprite_index = int(floor(stage * (num_sprites - 1) / total_stages))

	sprite_index = clamp(sprite_index, 0, num_sprites - 1)

	var atlas = AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(
		Vector2((sprite_index + start_frame) * frame_width, 0),
		Vector2i(frame_width, frame_height)
	)

	return atlas

func get_actual_grow_time() -> float:
	var base = (get_data() as SeedItemData).grow_time
	return base / growth_speed_modifier

func use(character: Character):
	super.use(character)
	
	if get_data().can_grow_in_season(TimeManager.current_season):
		character.playback.travel("PlantState")
	else:
		DialogueManager.show_dialogue_balloon(GameManager.UTILITY_DIALOGUE, "not_in_season")
func to_dict() -> Dictionary:
	var data = super.to_dict()
	data["growth_speed_modifier"] = growth_speed_modifier
	data["yield_modifier"]        = yield_modifier
	return data

static func from_dict(data: Dictionary) -> SeedItemInstance:
	var instance = SeedItemInstance.new()
	instance.id                    = data.get("id", "")
	instance.quantity              = data.get("quantity", 1)
	instance.quality               = 0

	instance.growth_speed_modifier = data.get("growth_speed_modifier", 1.0)
	instance.yield_modifier        = data.get("yield_modifier", 0)
	return instance
