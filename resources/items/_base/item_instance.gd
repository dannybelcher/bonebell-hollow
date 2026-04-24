class_name ItemInstance
extends RefCounted

var id: String
var quantity: int
var quality: int

func init_instance(item_id: String, _quantity = 1, _quality = 0) -> ItemInstance:
	print("INIT:", item_id, "quality:", _quality)

	id = item_id
	quantity = _quantity
	quality = _quality

	print("AFTER INIT:", quality)

	return self

func get_data() -> ItemData:
	return ItemDatabase.get_item(id)

func get_name() -> String:
	return get_data().name if get_data() else "Unknown"

func get_icon() -> Texture2D:
	return ItemDatabase.get_icon(id)

func to_dict() -> Dictionary:
	var item_data = get_data()
	return {
		"id": id,
		"quantity": quantity,
		"quality": quality,
	}

func use(character: Character):
	character.selected_item = self
	
func drop():
	InventoryManager.add_item(self)
	
func pickup():
	pass
	
static func from_dict(data: Dictionary) -> ItemInstance:
	var instance = ItemInstance.new()
	instance.id       = data.get("id", "")
	instance.quantity = data.get("quantity", 1)
	instance.quality  = data.get("quality", 0)
	return instance
