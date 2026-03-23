extends Control

@onready var gold_label: Label = $WorldInfo/VBoxContainer2/Gold

func _ready() -> void:
	gold_label.text = "Gold: $" + str(InventoryManager.gold)
