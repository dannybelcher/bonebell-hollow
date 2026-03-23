extends CharacterBody2D
class_name Character

@export var stats: Stats

func take_hit(damage: int, type: int, element: int):
	pass
	
func handle_death:
	pass

func update_animation_blend():
	pass
