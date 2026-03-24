extends Character
class_name Player

func _physics_process(delta: float) -> void:
	var dir = Input.get_vector("left", "right", "up", "down")
	velocity = dir * stats.current_speed
	super(delta)


func _on_area_2d_body_entered(body: Node2D) -> void:
	print(4)
	pass # Replace with function body.
