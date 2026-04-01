extends Node2D

enum Element {
	NONE,
	NATURE,
	WATER,
	FIRE,
	ICE,
	LIGHTNING,
	HOLY,
	NECROTIC
}

enum Race {
	HUMAN,
	ELF,
	MER,
	FROSTKIN,
	DURN,
	GOBLIN,
	FAE,
	UNDEAD
}

enum EquipmentTier { WOODEN, STONE, BRONZE, STEEL, GOLD, PLATINUM, ORICHALCUM, MYTHRIL, ADAMANTITE, COSMIC }

signal save_game
var save_path: String = "res://resources/saves/save_1/"

const UTILITY_DIALOGUE = preload("uid://jlbko0ea5sh")

func save() -> void:
	save_game.emit()

func get_player() -> Player:
	return get_tree().get_first_node_in_group("player") as Player
