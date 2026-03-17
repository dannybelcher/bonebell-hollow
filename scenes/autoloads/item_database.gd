extends Node

var FILE_CLASS_MAP = {
	"res://resources/items/seeds.json":      SeedData,
	"res://resources/items/weapons.json":  WeaponData,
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
	return _items.get(id, null)

func get_seed(id: String) -> SeedData:
	return _items.get(id, null) as SeedData

func get_weapon(id: String) -> WeaponData:
	return _items.get(id, null) as WeaponData

func get_icon(id: String) -> Texture2D:
	var cache_key = "icon_" + id
	if _cache.has(cache_key):
		return _cache[cache_key]

	var item = get_item(id)
	var path = ""

	if item and item.icon != "":
		path = item.icon
	else:
		var category = item.category if item else "misc"

	if ResourceLoader.exists(path):
		_cache[cache_key] = load(path)
		return _cache[cache_key]

	push_warning("ItemDatabase: icon not found for item: %s" % id)
	return null 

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

func get_seeds_by_season(season: String) -> Array[SeedData]:
	var results: Array[SeedData] = []
	for id in _items:
		var item = _items[id]
		if item is SeedData and (item.season == season or item.season == "any"):
			results.append(item)
	return results

func get_seeds_by_region(region: String) -> Array[SeedData]:
	var results: Array[SeedData] = []
	for id in _items:
		var item = _items[id]
		if item is SeedData and (item.region == region or item.region == "any"):
			results.append(item)
	return results

func get_weapons_by_type(weapon_type: String) -> Array[WeaponData]:
	var results: Array[WeaponData] = []
	for id in _items:
		var item = _items[id]
		if item is WeaponData and item.weapon_type == weapon_type:
			results.append(item)
	return results

func clear_category_from_cache(category: String) -> void:
	for id in _items:
		if _items[id].category == category:
			_cache.erase("icon_"  + id)
			_cache.erase("scene_" + id)
			_cache.erase("sound_" + id)
