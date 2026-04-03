class_name Projectile
extends Area2D

@onready var sprite_2d: Sprite2D = $Sprite2D

var direction: Vector2
var speed: float
var lifetime: float
var pierce: int
var damage: int
var element: int
var knockback: float
var source: Character

var _lifetime_timer: float = 0.0
var _hit_count: int = 0

func _physics_process(delta: float) -> void:
	_lifetime_timer += delta
	if _lifetime_timer >= lifetime:
		queue_free()
		return
	position += direction * speed * delta

func _on_area_entered(area_2d: Area2D) -> void:
	if area_2d.get_parent() is not Character:
		return

	(area_2d.get_parent() as Character).take_hit(damage, "projectile", element, knockback, direction)
	_hit_count += 1
	if _hit_count >= pierce:
		queue_free()
