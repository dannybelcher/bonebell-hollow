extends ItemModifier
class_name WeaponModifier

@export var damage_modifier: float = 0.0
@export var speed_modifier: float = 0.0
@export var element: GameManager.Element

func apply(item: ItemInstance) -> void:
	if item is WeaponItemInstance:
		item.damage_modifier += damage_modifier
		item.speed_modifier  += speed_modifier
		item.current_element = element
