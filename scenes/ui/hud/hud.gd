extends Control

@onready var gold_label: Label = $WorldInfo/VBoxContainer2/Gold
@onready var date: Label = $WorldInfo/VBoxContainer2/Date
@onready var weather: Label = $WorldInfo/VBoxContainer2/Weather

@onready var health: ProgressBar = $Stats/VBoxContainer/Health
@onready var mana: ProgressBar = $Stats/VBoxContainer/Mana
@onready var stamina: ProgressBar = $Stats/VBoxContainer/Stamina

func _ready() -> void:
	_on_gold_changed()
	_set_progress_bar()
	GameManager.get_player().stats.health_changed.connect(_set_progress_bar)
	GameManager.get_player().stats.mana_changed.connect(_set_progress_bar)
	GameManager.get_player().stats.stamina_changed.connect(_set_progress_bar)
	InventoryManager.gold_changed.connect(_on_gold_changed)
	
func _physics_process(delta: float) -> void:
	date.text = TimeManager.get_season_name() + " " + str(TimeManager.get_day()) + ", Year " + str(TimeManager.current_year) + "\n" + TimeManager.get_time_as_string()

func _set_progress_bar(value: float = 1.0):
	health.max_value = GameManager.get_player().stats.max_health
	health.value = GameManager.get_player().stats.current_health

	mana.max_value = GameManager.get_player().stats.max_mana
	mana.value = GameManager.get_player().stats.current_mana
	
	stamina.max_value = GameManager.get_player().stats.max_stamina
	stamina.value = GameManager.get_player().stats.current_stamina

func _on_gold_changed():
	gold_label.text = "Gold: $" + str(InventoryManager.gold)
