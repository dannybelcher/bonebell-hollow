class_name ConsumableItemData
extends ItemData

var health_restore: int  
var mana_restore: int  
var stamina_restore: int  

static func from_dict(data: Dictionary) -> ConsumableItemData:
	var consumable = ConsumableItemData.new()
	consumable._parse_base(data)
	consumable.health_restore    = data.get("health_restore", "")
	consumable.mana_restore     = data.get("mana_restore", 0)
	consumable.stamina_restore = data.get("stamina_restore", 0)
	return consumable
