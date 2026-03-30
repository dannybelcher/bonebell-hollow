class_name ItemData

var id: String
var name: String
var description: String
var category: String
var value: int
var stack_size: int
var icon: String
var giftable: bool

static func from_dict(data: Dictionary) -> ItemData:
	var item = ItemData.new()
	item._parse_base(data)
	return item

func _parse_base(data: Dictionary):
	id         = data.get("id", "")
	name       = data.get("name", "")
	description = data.get("description", "")
	category   = data.get("category", "misc")
	value      = data.get("value", 0)
	stack_size = data.get("stack_size", 99)
	icon       = data.get("icon", "")
	giftable   = data.get("giftable", true)

func create_instance(quantity: int = 1, quality: int = 1) -> ItemInstance:
	var instance = ItemInstance.new()
	instance.init_instance(id, quantity, quality)
	return instance
