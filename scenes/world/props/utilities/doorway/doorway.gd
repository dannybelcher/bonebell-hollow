extends Node2D
class_name Doorway

enum Type { HOUSE, DUNGEON }

@export var connected_door: Doorway
@export var key_id: String
@export var type: Type

@onready var marker_2d: Marker2D = $Marker2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d: CollisionShape2D = $Entry/CollisionShape2D

var locked := true

func _ready():
	animated_sprite_2d.animation_finished.connect(_on_animation_finished)
	animated_sprite_2d.play(str(type))
	if not locked:
		unlock(key_id)

func _on_animation_finished() -> void:
	if animated_sprite_2d.animation.ends_with("_open"):
		collision_shape_2d.disabled = true

func _on_area_2d_area_entered(area: Area2D) -> void:
	if not locked:
		area.get_parent().global_position = connected_door.marker_2d.global_position
		if area.get_parent() is Player:
			var player := area.get_parent() as Player
			player.velocity = Vector2.ZERO
			player.movement_locked = true
			
func unlock(key: String) -> bool:
	if key == key_id:
		animated_sprite_2d.play(str(type) + "_open")
		locked = false
		if connected_door.locked:
			connected_door.unlock(key)
		return true
	return false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("hotbar_0"):
		unlock(key_id)

func _handle_interaction(interacter: Character):
	if locked:
		unlock(key_id)
