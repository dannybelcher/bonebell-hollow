extends Node2D

signal season_changed(new_season: int)
signal day_changed(new_day: int)

enum Season {
	SPRING,
	SUMMER,
	FALL,
	WINTER
}

var season = Season.SPRING

var save_path: String = "res://resources/saves/save_1/"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("up"):
		advance_season()

func advance_season():
	season = (season + 1) % 4
	season_changed.emit(season)
