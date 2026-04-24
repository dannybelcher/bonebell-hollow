extends StaticBody2D

@export_enum(
	"stone",
	"coal",
	"tin",
	"copper",
	"iron",
	"lead",
	"silver",
	"tungsten",
	"gold",
	"platinum",
	"cobalt",
	"palladium",
	"titanium",
	"mithril",
	"orichalcum",
	"adamantite",
	"meteorite",
	"amethyst",
	"topaz",
	"peridot",
	"aquamarine",
	"sapphire",
	"ruby",
	"emerald",
	"diamond"
) var type: String = "stone"

var types = [
	"stone",
	"coal",
	"tin",
	"copper",
	"iron",
	"lead",
	"silver",
	"tungsten",
	"gold",
	"platinum",
	"cobalt",
	"palladium",
	"titanium",
	"mithril",
	"orichalcum",
	"adamantite",
	"meteorite",
	"amethyst",
	"topaz",
	"peridot",
	"aquamarine",
	"sapphire",
	"ruby",
	"emerald",
	"diamond"
]

@onready var sprite_2d: Sprite2D = $Sprite2D

var weapon_types = [
	"pickaxe",
]

var tier: int = 0
var health: int = 10

# Store loot as:
# {
#   "stone": 2,
#   "diamond": 1
# }
var loot: Dictionary = {}

const MINING_DATA_PATH := "res://scenes/world/props/interactables/mining/mining_data.json"

func _ready() -> void:
	type = types.pick_random()
	_refresh_rock()


func _refresh_rock() -> void:
	_load_mining_data()
	_set_random_rock_sprite()

func _set_random_rock_sprite() -> void:
	if sprite_2d == null:
		return

	var ore_path := "res://assets/mining/Ores/%s.png" % type
	var gem_path := "res://assets/mining/Gems/%s.png" % type

	var texture: Texture2D = null

	if ResourceLoader.exists(ore_path):
		texture = load(ore_path)
	elif ResourceLoader.exists(gem_path):
		texture = load(gem_path)

	if texture == null:
		push_warning("No sprite found for type: " + type)
		return

	var tex_size: Vector2i = texture.get_size()

	var frame_width := 16
	var frame_height := 16

	var columns := tex_size.x / frame_width
	var rows := tex_size.y / frame_height

	if columns <= 1:
		sprite_2d.texture = texture
		return

	# Last column is inventory icon, ignore it
	var usable_columns := columns - 1

	var possible_frames: Array[Vector2i] = []

	for y in range(rows):
		for x in range(usable_columns):
			possible_frames.append(Vector2i(x, y))

	if possible_frames.is_empty():
		sprite_2d.texture = texture
		return

	var chosen: Vector2i = possible_frames.pick_random()

	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(
		chosen.x * frame_width,
		chosen.y * frame_height,
		frame_width,
		frame_height
	)

	sprite_2d.texture = atlas


func _flash_on_hit() -> void:
	if sprite_2d == null:
		return

	sprite_2d.modulate = Color(1.5, 1.5, 1.5, 1.0)

	var tween := create_tween()
	tween.tween_property(
		sprite_2d,
		"modulate",
		Color(1, 1, 1, 1),
		0.12
	)


func _handle_hit(character: Character) -> void:
	var i_data = character.selected_item

	if i_data == null:
		return

	if (
		i_data.get_data().category == "weapon"
		and i_data.get_data().weapon_type in weapon_types
		and i_data.get_data().weapon_tier >= tier
	):
		health -= i_data.get_damage()
		_flash_on_hit()

		if health <= 0:
			_drop_loot()
			queue_free()


func _load_mining_data() -> void:
	print("=== LOADING MINING DATA ===")
	print("Rock type:", type)

	var file := FileAccess.open(MINING_DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("Failed to open mining data: " + MINING_DATA_PATH)
		return

	var json_text := file.get_as_text()
	file.close()

	print("Raw JSON text loaded")

	var parsed = JSON.parse_string(json_text)

	if parsed == null:
		push_error("Failed to parse mining data JSON")
		return

	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Mining JSON root is not a Dictionary")
		return

	var data: Dictionary = parsed

	print("Available mining keys:", data.keys())

	if !data.has(type):
		push_warning("No mining data found for type: " + type)
		return

	var rock_data: Dictionary = data[type]

	print("Rock data found:", rock_data)

	health = int(rock_data.get("health_points", 10))
	tier = int(rock_data.get("tier_level", 0))

	print("Health:", health)
	print("Tier:", tier)

	loot.clear()

	var drops = rock_data.get("drops", {})

	if typeof(drops) != TYPE_DICTIONARY:
		push_warning("Drops is not a dictionary for type: " + type)
		return

	loot = drops.duplicate(true)

	print("Loot loaded:", loot)
	print("=== END LOADING ===")
func _drop_loot() -> void:
	print("=== DROPPING LOOT ===")
	print("Current loot:", loot)

	if loot.is_empty():
		push_warning("Loot is empty when trying to drop!")

	for item_id in loot.keys():
		var quantity: int = int(loot[item_id])

		print("Trying to create item:")
		print("- item_id:", item_id)
		print("- quantity:", quantity)

		var item_instance = ItemDatabase.create_instance(item_id, quantity, 0)

		if item_instance == null:
			push_error("FAILED: ItemDatabase.create_instance returned null for: " + str(item_id))
			continue

		print("Item instance created successfully:", item_instance)

		InventoryManager.add_item(item_instance)
		print("Added to inventory:", item_id)

	print("=== END DROP ===")
