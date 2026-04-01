extends Control

@onready var gold_label: Label = $WorldInfo/VBoxContainer2/Gold
@onready var date: Label = $WorldInfo/VBoxContainer2/Date
@onready var weather: Label = $WorldInfo/VBoxContainer2/Weather

func _ready() -> void:
	gold_label.text = "Gold: $" + str(InventoryManager.gold)

func _physics_process(delta: float) -> void:
	date.text = TimeManager.get_season_name() + " " + str(TimeManager.get_day()) + ", Year " + str(TimeManager.current_year) + "\n" + TimeManager.get_time_as_string()
