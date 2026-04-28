extends Stats
class_name EnemyStats

@export var level: int = 1
@export var tier: int = 1
@export var weapon: String
@export var weapon_modifiers: Array[ItemModifier]

@export var loot_table: Array[LootData]
@export var xp_reward: int

@export var element: GameManager.Element
@export var contact_damage_rate: float = 1.0

func _setup_stats():
	max_health = int(20 * level * (1 + (tier * .25)))	
	base_damage = int(5 * level * (1 + (tier * 0.25)))
	base_defense = int(level * (1 + (tier * 0.25)))
	base_speed = 60
	super._setup_stats()
