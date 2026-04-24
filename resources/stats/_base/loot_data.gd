extends Resource
class_name LootData

@export var item_id: String
@export_range(0, 1) var chance: float
@export var min_quantity: int = 1
@export var max_quantity: int = 1
@export var min_quality: int  = 1
@export var max_quality: int  = 1
@export var modifiers: Array[ItemModifier]
