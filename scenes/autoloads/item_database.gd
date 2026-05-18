extends Node

var FILE_CLASS_MAP = {
	"res://resources/items/farming/seeds/seeds.json": SeedItemData,
	"res://resources/items/farming/crops/crops.json": ConsumableItemData,
	"res://resources/items/equipment/weapons/weapons.json": WeaponItemData,
	"res://resources/items/_base/item_data.json": ItemData
}

const CATEGORY_ICONS = {
	"seed":    "res://assets/farming/seeds/seed_icon.png",
	"crop":    "res://assets/farming/crops/crop_icon.png",
	"weapon":  "res://assets/ui/icons/weapon_icon.png",
	"armor":   "res://assets/ui/icons/armor_icon.png",
	"potion":  "res://assets/ui/icons/potion_icon.png",
	"misc":    "res://assets/ui/icons/misc_icon.png",
}

var _items: Dictionary = {}
var _cache: Dictionary = {}

func _ready():
	for path in FILE_CLASS_MAP:
		_load_file(path, FILE_CLASS_MAP[path])
	print("ItemDatabase: loaded %d items" % _items.size())

func _load_file(path: String, data_class) -> void:
	if not FileAccess.file_exists(path):
		push_error("ItemDatabase: file not found: %s" % path)
		return

	var file = FileAccess.open(path, FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())

	if not parsed is Array:
		push_error("ItemDatabase: expected JSON array in %s" % path)
		return

	for entry in parsed:
		var item = data_class.from_dict(entry)
		_items[item.id] = item

func get_item(id: String) -> ItemData:
	var item = _items.get(id, null)
	match item.category:
		"seed":
			return get_seed(id)
		"weapon":
			return get_weapon(id)
		"crop":
			return get_consumable(id)
		_:
			return item
			
func get_seed(id: String) -> SeedItemData:
	return _items.get(id, null) as SeedItemData

func get_weapon(id: String) -> WeaponItemData:
	return _items.get(id, null) as WeaponItemData

func get_consumable(id: String) -> ConsumableItemData:
	return _items.get(id, null) as ConsumableItemData
	
func get_icon(id: String) -> Texture2D:
	var cache_key = "icon_" + id
	if _cache.has(cache_key):
		return _cache[cache_key]
 
	var item = get_item(id)
	if item.category == "seed":
		var crop_id = id.replace("_seed", "")
		var path    = "res://assets/farming/crops/%s.png" % crop_id
		if ResourceLoader.exists(path):
			var atlas         = AtlasTexture.new()
			atlas.atlas       = load(path)
			atlas.region      = Rect2(Vector2(0, 16), Vector2i(16, 16))
			_cache[cache_key] = atlas
			return atlas
		push_warning("ItemDatabase: seed icon not found for: %s at %s" % [id, path])
		return null
		
	if item.category == "crop":
		var crop_id = id.replace("_seed", "")
		var path    = "res://assets/farming/crops/%s.png" % crop_id
		if ResourceLoader.exists(path):
			var atlas         = AtlasTexture.new()
			atlas.atlas       = load(path)
			atlas.region      = Rect2(Vector2(16, 16), Vector2i(16, 16))
			_cache[cache_key] = atlas
			return atlas
		push_warning("ItemDatabase: crop icon not found for: %s at %s" % [id, path])
		return null
		
	if item.category == "ore":
		var path    = "res://assets/mining/Ores/%s.png" % id.replace("raw_", "")
		if ResourceLoader.exists(path):
			var atlas         = AtlasTexture.new()
			atlas.atlas       = load(path)
			var region_y = 0 if (
				item.id.contains("raw_") or 
				item.id.contains("coal") or
				item.id.contains("stone")
			) else 16
			atlas.region      = Rect2(Vector2(64, region_y), Vector2i(16, 16))
			_cache[cache_key] = atlas
			return atlas
		push_warning("ItemDatabase: crop icon not found for: %s at %s" % [id, path])
		return null
		
	if item.category == "gem":
		var path    = "res://assets/mining/Gems/%s.png" % id.replace("uncut_", "")
		if ResourceLoader.exists(path):
			var atlas         = AtlasTexture.new()
			atlas.atlas       = load(path)
			var region_y = 0 if item.id.contains("uncut_") else 16
			atlas.region      = Rect2(Vector2(64, region_y), Vector2i(16, 16))
			_cache[cache_key] = atlas

			return atlas
	if item.category == "wood":
		var path    = "res://assets/tilesets/exterior/Icons/icon.png"
		if ResourceLoader.exists(path):
			var atlas         = AtlasTexture.new()
			atlas.atlas       = load(path)
			var region_y = 48 if item.id.contains("hard") else 16
			atlas.region      = Rect2(Vector2(0, region_y), Vector2i(16, 16))
			_cache[cache_key] = atlas

			return atlas		
	var path = ""
	if item and item.icon != "":
		path = item.icon
	else:
		var category = item.category if item else "misc"
		path = CATEGORY_ICONS.get(category, CATEGORY_ICONS["misc"])
 
	if ResourceLoader.exists(path):
		_cache[cache_key] = load(path)
		return _cache[cache_key]
 
	push_warning("ItemDatabase: icon not found for item: %s" % id)
	return null

func create_instance(id: String, quantity: int = 1, quality: int = 1, modifiers: Array[ItemModifier] = []) -> ItemInstance:
	var data = get_item(id)
	if data == null:
		return null

	var instance = data.create_instance(quantity, quality)

	for mod in modifiers:
		mod.apply(instance)

	return instance
	
func query(filters: Dictionary) -> Array[ItemData]:
	var results: Array[ItemData] = []
	for id in _items:
		var item: ItemData = _items[id]
		var is_match = true
		for key in filters:
			if not key in item or item.get(key) != filters[key]:
				is_match = false
				break
		if is_match:
			results.append(item)
	return results

func clear_category_from_cache(category: String) -> void:
	for id in _items:
		if _items[id].category == category:
			_cache.erase("icon_"  + id)
			_cache.erase("scene_" + id)
			_cache.erase("sound_" + id)
