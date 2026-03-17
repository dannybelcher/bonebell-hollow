class_name ItemInstance
extends RefCounted

var id: String
var quantity: int
var quality: int

func get_data() -> ItemData:
	return ItemDatabase.get_item(id)

func get_name() -> String:
	return get_data().name if get_data() else "Unknown"

func get_icon() -> Texture2D:
	return ItemDatabase.get_icon(id)

func to_dict() -> Dictionary:
	return {
		"id": id,
		"quantity": quantity,
		"quality": quality,
	}

static func from_dict(data: Dictionary) -> ItemInstance:
	var instance = ItemInstance.new()
	instance.id       = data.get("id", "")
	instance.quantity = data.get("quantity", 1)
	instance.quality  = data.get("quality", 1)
	return instance
