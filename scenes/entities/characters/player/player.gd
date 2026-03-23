extends Character
class_name Player

func _physics_process(delta: float) -> void:
	var dir = Input.get_vector("left", "right", "up", "down")
	velocity = dir * stats.current_speed
	super(delta)
