class_name ConsumableItemInstance
extends ItemInstance

var health_modifier: int
var stamina_modifier: int
var mana_modifier: int

func use(character: Character):
	super.use(character)
	character.stats.current_health += get_data().health_restore + health_modifier
	character.stats.current_stamina += get_data().stamina_restore + stamina_modifier
	character.stats.current_mana += get_data().mana_restore + mana_modifier
	
func to_dict() -> Dictionary:
	var data = super.to_dict()
	data["health_modifier"] = health_modifier
	data["stamina_modifier"]        = stamina_modifier
	data["mana_modifier"]        = mana_modifier
	return data

static func from_dict(data: Dictionary) -> ConsumableItemInstance:
	var instance = ConsumableItemInstance.new()
	
	instance.id                    = data.get("id", "")
	instance.quantity              = data.get("quantity", 1)
	instance.quality               = data.get("quality", 1)

	instance.health_modifier = data.get("health_modifier", 0)
	instance.stamina_modifier = data.get("stamina_modifier", 0)
	instance.mana_modifier = data.get("mana_modifier", 0)
	return instance
