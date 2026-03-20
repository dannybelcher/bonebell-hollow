class_name WeaponItemData
extends ItemData

var damage: int
var attack_speed: float
var weapon_type: String
var durability: float
var range: float
var knockback: float

static func from_dict(data: Dictionary) -> WeaponItemData:
	var weapon = WeaponItemData.new()
	weapon._parse_base(data)
	weapon.damage       = data.get("damage", 10)
	weapon.attack_speed = data.get("attack_speed", 1.0)
	weapon.weapon_type  = data.get("weapon_type", "sword")
	weapon.durability   = data.get("durability", 1.0)
	weapon.range        = data.get("range", 64.0)
	weapon.knockback    = data.get("knockback", 100.0)
	return weapon
