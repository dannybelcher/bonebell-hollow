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

func _setup_stats():
	current_health = max_health
	current_stamina = max_stamina
	current_mana = max_mana
