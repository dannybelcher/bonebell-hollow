extends Character
class_name Player

var movement_locked := false

func _ready():
	super._ready()
	
func _physics_process(delta: float) -> void:
	if movement_locked:
		velocity = Vector2.ZERO
		super(delta)
		return
	
	var dir = Input.get_vector("left", "right", "up", "down")
	velocity = dir * _get_speed()
	super(delta)

func _unhandled_input(event: InputEvent) -> void:
	if movement_locked:
		if event.is_action_pressed("left") or event.is_action_pressed("right") \
		or event.is_action_pressed("up") or event.is_action_pressed("down"):
			movement_locked = false
		return
	
	if event.is_action_pressed("run"):
		is_run_pressed = true
	if event.is_action_released("run"):
		is_run_pressed = false
	if event.is_action_pressed("interact") and raycast.is_colliding():
		raycast.get_collider().get_parent()._handle_interaction(self)

func _on_entered_tilemap_area(area: Node2D) -> void:
	super(area)
	GameManager.on_player_entered_area(area)
