extends Control

const MAIN = "uid://dl3vnfocgskwl"

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file(MAIN)

func _on_quit_button_pressed() -> void:
	get_tree().quit()
