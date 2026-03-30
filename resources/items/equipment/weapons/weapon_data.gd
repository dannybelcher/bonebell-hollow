class_name WeaponItemData
extends ItemData

var base_damage = {
	"swords": 10,
	"spears": 12,
	"bows": 14,
	"hammers": 16,
	"crossbow": 18,
	"axes": 6,
	"pickaxes": 2,
	"hoes": 2,
	"sickles": 2,
	"shovels": 2,
	"watering_cans": 0
}
enum Tiers {
	WOODEN,
	STONE,
	BRONZE,
	STEEL,
	GOLD,
	PLATINUM,
	ORICHALCUM,
	MYTHRIL,
	ADAMANTITE,
	COSMIC
}

var speed: float
var weapon_type: String
var weapon_tier: GameManager.EquipmentTier
var durability: float
var range: float
var knockback: float
var animation: String
var animation_sheet: String

static func from_dict(data: Dictionary) -> WeaponItemData:
	var weapon = WeaponItemData.new()
	weapon._parse_base(data)
	weapon.speed = data.get("speed", 1.0)
	weapon.weapon_type  = data.get("weapon_type", "")
	weapon.weapon_tier  = data.get("weapon_tier", 0)
	weapon.durability   = data.get("durability", 1.0)
	weapon.range        = data.get("range", 64.0)
	weapon.knockback    = data.get("knockback", 100.0)
	weapon.animation   = data.get("animation", "")
	weapon.animation_sheet = "res://assets/entities/characters/spritesheets/equipment/weapons/" + weapon.weapon_type + "/" + weapon.id + "_master_sheet.png"
	return weapon

func create_instance(quantity: int = 1, quality: int = 1) -> ItemInstance:
	var instance = WeaponItemInstance.new()
	instance.init_instance(id, quantity, quality)
	return instance
