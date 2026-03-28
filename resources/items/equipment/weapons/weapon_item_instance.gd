class_name WeaponItemInstance
extends ItemInstance

var damage_modifier: float
var speed_modifier: float
var current_durability: float
var current_element: GameManager.Element
	
func get_damage() -> int:
	var base = (get_data() as WeaponItemData).base_damage[get_data().weapon_type]
	if base:
		return (base * (get_data().weapon_tier + 1)) + int(damage_modifier)
	else:
		return 0
		
func get_element() -> GameManager.Element:	
	if current_element != null and current_element != GameManager.Element.NONE:
		return current_element
	else:
		return GameManager.Element.NONE
	
func use(character: Character):
	print(0)
	current_durability -= 0.01
	if current_durability <= 0.0:
		current_durability = 0.0
		
	character.selected_item = self
	
	character.equipped_item.texture = load(get_data().animation_sheet as String)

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
