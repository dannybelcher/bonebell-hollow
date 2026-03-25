class_name WeaponItemData
extends ItemData

enum WeaponType {
	SWORD,
	SPEAR,
	BOW,
	CROSSWBOW,
	WAND,
	STAFF
}

var damage: int
var speed: float
var weapon_type: String
var durability: float
var range: float
var knockback: float
var element: GameManager.Element
var animation: String
var animation_sheet: String

static func from_dict(data: Dictionary) -> WeaponItemData:
	var weapon = WeaponItemData.new()
	weapon._parse_base(data)
	weapon.damage       = data.get("damage", 10)
	weapon.speed = data.get("speed", 1.0)
	weapon.weapon_type  = data.get("weapon_type", 0)
	weapon.durability   = data.get("durability", 1.0)
	weapon.range        = data.get("range", 64.0)
	weapon.knockback    = data.get("knockback", 100.0)
	weapon.element    = data.get("element", 0)
	weapon.animation   = data.get("animation", "")
	weapon.animation_sheet = "res://assets/entities/characters/spritesheets/equipment/weapons/" + weapon.weapon_type + "/" + weapon.id + "_master_sheet.png"
	return weapon

func create_instance(quantity: int = 1, quality: int = 1) -> ItemInstance:
	var instance = WeaponItemInstance.new()
	instance.init_instance(id, quantity, quality)
	return instance
