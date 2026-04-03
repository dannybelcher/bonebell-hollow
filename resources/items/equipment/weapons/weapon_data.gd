class_name WeaponItemData
extends ItemData

var base_damage = {
	"contact": 0,
	"sword": 10,
	"spear": 12,
	"bow": 14,
	"hammer": 16,
	"crossbow": 18,
	"axe": 6,
	"pickaxe": 2,
	"hoe": 2,
	"sickle": 2,
	"shovel": 2,
	"watering_can": 0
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

# Projectile data — only relevant for bow/crossbow/wand
var projectile_scene: String
var projectile_speed: float
var projectile_lifetime: float
var projectile_pierce: int

static func from_dict(data: Dictionary) -> WeaponItemData:
	var weapon = WeaponItemData.new()
	weapon._parse_base(data)
	weapon.speed           = data.get("speed", 1.0)
	weapon.weapon_type     = data.get("weapon_type", "")
	weapon.weapon_tier     = data.get("weapon_tier", 0)
	weapon.durability      = data.get("durability", 1.0)
	weapon.range           = data.get("range", 64.0)
	weapon.knockback       = data.get("knockback", 100.0)
	weapon.animation       = data.get("animation", "")
	weapon.animation_sheet = "res://assets/entities/characters/spritesheets/equipment/weapons/" + weapon.weapon_type + "s/" + weapon.id + "_master_sheet.png"
	weapon.projectile_scene    = data.get("projectile_scene", "")
	weapon.projectile_speed    = data.get("projectile_speed", 300.0)
	weapon.projectile_lifetime = data.get("projectile_lifetime", 2.0)
	weapon.projectile_pierce   = data.get("projectile_pierce", 1)
	return weapon

func is_ranged() -> bool:
	return projectile_scene != ""

func create_instance(quantity: int = 1, quality: int = 1) -> ItemInstance:
	var instance = WeaponItemInstance.new()
	instance.init_instance(id, quantity, quality)
	return instance
