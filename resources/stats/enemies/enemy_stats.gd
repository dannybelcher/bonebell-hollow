extends Stats
class_name EnemyStats

@export var level: int = 1
@export var tier: int = 1
@export var weapon: String
@export var weapon_modifiers: Array[ItemModifier]

@export var loot_table: Array[LootData]
@export var xp_reward: int

@export var element: GameManager.Element
@export var weaknesses: Array[GameManager.Element]
