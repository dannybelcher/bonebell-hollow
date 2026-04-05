extends Resource
class_name Stats
@export var name: String
@export var race: GameManager.Race
@export var current_health: int
@export var max_health: int
@export var current_mana: int
@export var max_mana: int
@export var current_stamina: int
@export var max_stamina: int
@export var base_speed: int
@export var base_damage: int
@export var base_defense: int
@export var speed_modifier: float
@export var damage_modifier: float
@export var defense_modifier: float
@export var weaknesses: Array[GameManager.Element]
enum Abilities {
	WATERING,
	PLANTING,
	HARVESTING,
	MINING,
	WOODCUTTING,
	FISHING,
	FIGHTING 
}
@export var abilities: Array[Abilities]
signal health_changed(new_health: float)
signal mana_changed(new_mana: float)
signal stamina_changed(new_stamina: float)

func _setup_stats():
	current_health = max_health
	current_stamina = max_stamina
	current_mana = max_mana
	
	health_changed.emit(current_health)
	mana_changed.emit(current_mana)
	stamina_changed.emit(current_stamina)

func change_health(value: float):
	current_health = clampi(current_health + value, 0, max_health)
	health_changed.emit(current_health)

func change_mana(value: float):
	current_mana = clampi(current_mana + value, 0, max_mana)
	mana_changed.emit(current_mana)

func change_stamina(value: float):
	current_stamina = clampi(current_stamina + value, 0, max_stamina)
	stamina_changed.emit(current_stamina)
