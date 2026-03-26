extends Node2D

enum Season {
	SPRING,
	SUMMER,
	FALL,
	WINTER
}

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

signal season_changed(new_season: int)
signal day_changed(new_day: int)
signal save_game

var season: int = Season.SPRING
var day: int = 1
var save_path: String = "res://resources/saves/save_1/"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("up"):
		save()

func advance_season() -> void:
	season = (season + 1) % 4
	season_changed.emit(season)

func advance_day() -> void:
	day += 1
	day_changed.emit(day)

func save() -> void:
	save_game.emit()

func get_player() -> Player:
	return get_tree().get_first_node_in_group("player") as Player
