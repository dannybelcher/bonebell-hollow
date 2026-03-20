class_name ItemInstance
extends RefCounted

var id: String
var quantity: int
var quality: int
var category: String

func init_from_id(item_id: String, _quantity = 1, _quality = 0) -> ItemInstance:
	id = item_id
	quantity = _quantity
	var data = ItemDatabase.get_item(id)
	return self

func get_data() -> ItemData:
	return ItemDatabase.get_item(id)

func get_name() -> String:
	return get_data().name if get_data() else "Unknown"

func get_icon() -> Texture2D:
	return ItemDatabase.get_icon(id)

func to_dict() -> Dictionary:
	var item_data = ItemDatabase.get_item(id)
	var category = item_data.category if item_data else "misc"
	return {
		"category": category,
		"id": id,
		"quantity": quantity,
		"quality": quality,
	}

static func from_dict(data: Dictionary) -> ItemInstance:
	var instance = ItemInstance.new()
	instance.id       = data.get("id", "")
	instance.quantity = data.get("quantity", 1)
	instance.quality  = data.get("quality", 0)
	instance.category = data.get("category", "misc")
	return instance
