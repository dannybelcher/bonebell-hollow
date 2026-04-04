extends Character
class_name Player

func _ready():
	super._ready()
	
func _physics_process(delta: float) -> void:
	var dir = Input.get_vector("left", "right", "up", "down")
	velocity = dir * _get_speed()
	super(delta)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("run"):
		is_run_pressed = true

	if event.is_action_released("run"):
		is_run_pressed = false

	if event.is_action_pressed("interact") and raycast.is_colliding():
		raycast.get_collider().get_parent()._handle_interaction(self)

func _on_entered_tilemap_area(area: Node2D) -> void:
	super(area)
	GameManager.on_player_entered_area(area)
