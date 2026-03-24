extends Character
class_name Enemy

@export var stop_distance: float = 24.0

func _ready() -> void:
	super._ready()
	_select_weapon(stats.weapon)
	
func _physics_process(delta: float) -> void:
	velocity = _chase_player() * stats.current_speed
	super(delta)

func _chase_player() -> Vector2:
	var player: Player = get_tree().get_first_node_in_group("player") as Player
	if player == null or player.stats.current_health <= 0:
		return Vector2.ZERO
	
	var to_player = player.global_position - global_position
	
	if to_player.length() < stop_distance:
		playback.travel(selected_weapon.get_data().animation)
		return Vector2.ZERO
	
	return to_player.normalized()
