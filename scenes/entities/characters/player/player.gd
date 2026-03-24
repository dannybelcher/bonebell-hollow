extends Character
class_name Player

func _physics_process(delta: float) -> void:
	var dir = Input.get_vector("left", "right", "up", "down")
	velocity = dir * (stats.current_speed if not is_run_pressed else stats.current_speed * 1.5)
	super(delta)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("run"):
		#is_run_pressed = true
		is_swimming = true
	if event.is_action_released("run"):
		is_run_pressed = false
