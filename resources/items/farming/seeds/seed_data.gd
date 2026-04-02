class_name SeedItemData
extends ItemData

var grows_into: String 
var grow_time: int         
var regrowth_days: int
var yield_amount: int       
var seasons: Array[int]    
var region: String
var seed_icon: int

func can_grow_in_season(season: int) -> bool:
	return season in seasons

func regrows() -> bool:
	return regrowth_days > 0

func get_seed_icon() -> Texture2D:
	var texture = load("res://assets/farming/misc.png")

	var frame_width = 16
	var frame_height = 32

	var sprite_index: int = seed_icon

	var atlas = AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(
		Vector2((sprite_index + 2) * frame_width, 0),
		Vector2i(frame_width, frame_height)
	)
	print(9)
	return atlas
	
static func from_dict(data: Dictionary) -> SeedItemData:
	var seed = SeedItemData.new()
	seed._parse_base(data)
	seed.grows_into    = data.get("grows_into", "")
	seed.grow_time     = data.get("grow_time", 1)
	seed.regrowth_days = data.get("regrowth_days", 0)
	seed.yield_amount  = data.get("yield", 1)
	seed.seasons       = Array(data.get("seasons", [0]), TYPE_INT, "", null)
	seed.region        = data.get("region", "common")
	return seed

func create_instance(quantity: int = 1, quality: int = 1) -> ItemInstance:
	var instance = SeedItemInstance.new()
	instance.init_instance(id, quantity, quality)
	return instance
