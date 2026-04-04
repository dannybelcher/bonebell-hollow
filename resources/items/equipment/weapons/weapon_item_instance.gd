class_name WeaponItemInstance
extends ItemInstance

var damage_modifier: float
var speed_modifier: float
var current_durability: float
var current_element: GameManager.Element

func get_damage() -> int:
	var base = (get_data() as WeaponItemData).base_damage[get_data().weapon_type]
	if base:
		return (base * (get_data().weapon_tier - 1)) + int(damage_modifier)
	else:
		return 0

func get_element() -> GameManager.Element:
	if current_element != null and current_element != GameManager.Element.NONE:
		return current_element
	else:
		return GameManager.Element.NONE

func use(character: Character) -> void:
	var durability_cost = 0.05 if (get_data() as WeaponItemData).is_ranged() else 0.01
	current_durability = max(0.0, current_durability - durability_cost)

	super.use(character)
	character.equipped_item.texture = load(get_data().animation_sheet as String)
	character.playback.travel(get_data().animation)

func fire_projectile(character: Character, target: Node2D = null) -> void:
	var data := get_data() as WeaponItemData

	var scene_path = "res://scenes/world/props/projectiles/projectile.tscn"

	var projectile_resource := load(scene_path) as PackedScene
	if projectile_resource == null:
		push_error("Projectile scene not found: " + scene_path)
		return

	var projectile = projectile_resource.instantiate() as Projectile
	projectile.global_position = character.global_position

	if target != null:
		projectile.direction = (target.global_position - character.global_position).normalized()
	else:
		projectile.direction = character.last_direction.normalized()

	projectile.speed     = data.projectile_speed * .5
	projectile.lifetime  = data.projectile_lifetime
	projectile.pierce    = data.projectile_pierce
	projectile.damage    = get_damage()
	projectile.element   = get_element()
	projectile.knockback = data.knockback
	projectile.source    = character
	projectile.rotation = projectile.direction.angle()
	
	#projectile.sprite_2d = data.sprite
	
	if character is Enemy:
		projectile.collision_mask = (1 << 1) | (1 << 3)
	else:
		projectile.collision_mask = (1 << 2)
		
	character.get_tree().current_scene.add_child(projectile)

func is_broken() -> bool:
	return current_durability <= 0.0

func to_dict() -> Dictionary:
	var data = super.to_dict()
	data["damage_modifier"]     = damage_modifier
	data["speed_modifier"]      = speed_modifier
	data["current_durability"]  = current_durability
	return data

static func from_dict(data: Dictionary) -> WeaponItemInstance:
	var instance = WeaponItemInstance.new()
	instance.id                 = data.get("id", "")
	instance.quantity           = data.get("quantity", 1)
	instance.quality            = 0
	instance.damage_modifier    = data.get("damage_modifier", 0.0)
	instance.speed_modifier     = data.get("speed_modifier", 0.0)
	instance.current_durability = data.get("current_durability", 1.0)
	instance.current_element    = data.get("current_element", 0)
	return instance
