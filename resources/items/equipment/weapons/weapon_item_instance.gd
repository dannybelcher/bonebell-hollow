class_name WeaponItemInstance
extends ItemInstance

var damage_modifier: float
var speed_modifier: float
var current_durability: float
var current_element: GameManager.Element

func init_from_id(item_id: String, _damage_modifier = 0, _speed_modifier = 0, _current_element = 0, _current_durability = 0) -> ItemInstance:
	id = item_id
	quantity = 1
	quality = 0
	damage_modifier = _damage_modifier
	speed_modifier = _speed_modifier
	current_element = _current_element
	current_durability = _current_durability
	return self
	
func get_damage() -> int:
	var base = (get_data() as WeaponItemData).damage
	return base + int(damage_modifier)
	
func get_element() -> GameManager.Element:
	var base = (get_data() as WeaponItemData).element
	
	if current_element != null and current_element != GameManager.Element.NONE:
		return current_element
	else:
		return base
	
func use(character: Character):
	current_durability -= 0.01
	if current_durability <= 0.0:
		current_durability = 0.0
	character.select_weapon(id, damage_modifier, speed_modifier, current_element)
	character.playback.travel(get_data().animation)
	
func is_broken() -> bool:
	return current_durability <= 0.0

func to_dict() -> Dictionary:
	var data = super.to_dict()
	data["damage_modifier"]    = damage_modifier
	data["speed_modifier"]    = speed_modifier
	data["current_durability"] = current_durability
	return data

static func from_dict(data: Dictionary) -> WeaponItemInstance:
	var instance = WeaponItemInstance.new()
	instance.id                = data.get("id", "")
	instance.quantity          = data.get("quantity", 1)
	instance.quality           = 0

	instance.damage_modifier   = data.get("damage_modifier", 0.0)
	instance.speed_modifier   = data.get("speed_modifier", 0.0)
	instance.current_durability = data.get("current_durability", 1.0)
	instance.current_element = data.get("current_element", 0)
	return instance
