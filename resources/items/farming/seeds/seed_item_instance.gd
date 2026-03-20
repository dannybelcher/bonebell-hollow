class_name SeedItemInstance
extends ItemInstance

var growth_speed_modifier: float = 1.0
var yield_modifier: int = 0

func get_actual_grow_time() -> float:
	var base = (get_data() as SeedItemData).grow_time
	return base / growth_speed_modifier

func to_dict() -> Dictionary:
	var data = super.to_dict()
	data["growth_speed_modifier"] = growth_speed_modifier
	data["yield_modifier"]        = yield_modifier
	return data

static func from_dict(data: Dictionary) -> SeedItemInstance:
	var instance = SeedItemInstance.new()
	instance.id                    = data.get("id", "")
	instance.quantity              = data.get("quantity", 1)
	instance.quality               = 0
	instance.category = "seed"

	instance.growth_speed_modifier = data.get("growth_speed_modifier", 1.0)
	instance.yield_modifier        = data.get("yield_modifier", 0)
	return instance
