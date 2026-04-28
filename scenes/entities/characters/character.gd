# Character.gd
extends CharacterBody2D
class_name Character

@export var stats: Stats
@export var resume_distance: float = 16.0
@export var hit_invulnerability_time: float = 0.5

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/StateMachine/playback")
@onready var sprites: Node2D = $Sprites
@onready var area_2d: Area2D = $Area2D
@onready var equipped_item: Sprite2D = %EquippedItem
@onready var navigation_agent_2d: NavigationAgent2D = $NavigationAgent2D
@onready var raycast: RayCast2D = $RayCast2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var hitbox: Area2D = $Hitbox

var _is_in_follow_range: bool = false
var _hitbox_disabled: bool = false

var selected_item: ItemInstance
var last_direction: Vector2 = Vector2.DOWN
var is_run_pressed: bool = false
var is_swimming: bool = false
var is_dead: bool = false

var knockback_velocity: Vector2 = Vector2.ZERO
var knockback_timer: float = 0.0
var knockback_duration: float = 0.25

const UNLOCKED_STATES = [
	"MoveState",
	"Sword1State",
	"Sword2State",
	"HitState"
]

var blend_paths := [
	"parameters/StateMachine/MoveState/Idle/blend_position",
	"parameters/StateMachine/MoveState/Walk/blend_position",
	"parameters/StateMachine/MoveState/Run/blend_position",
	"parameters/StateMachine/SwimState/Idle/blend_position",
	"parameters/StateMachine/SwimState/Walk/blend_position",
	"parameters/StateMachine/FishState/IdleState/blend_position",
	"parameters/StateMachine/FishState/CatchState/blend_position",
	"parameters/StateMachine/FishState/CastState/blend_position",
	"parameters/StateMachine/FishState/ReelState/blend_position",
	"parameters/StateMachine/AttackState/blend_position",
	"parameters/StateMachine/AxeState/blend_position",
	"parameters/StateMachine/PickaxeState/blend_position",
	"parameters/StateMachine/ShovelState/blend_position",
	"parameters/StateMachine/SickleState/blend_position",
	"parameters/StateMachine/HoeState/blend_position",
	"parameters/StateMachine/WaterState/blend_position",
	"parameters/StateMachine/PlantState/blend_position",
	"parameters/StateMachine/PickupState/blend_position",
	"parameters/StateMachine/Sword1State/blend_position",
	"parameters/StateMachine/Sword2State/blend_position",
	"parameters/StateMachine/Spear1State/blend_position",
	"parameters/StateMachine/Spear2State/blend_position",
	"parameters/StateMachine/BowState/blend_position",
	"parameters/StateMachine/CrossbowState/blend_position",
	"parameters/StateMachine/WandState/blend_position",
	"parameters/StateMachine/HammerState/blend_position",
	"parameters/StateMachine/JumpState/blend_position",
	"parameters/StateMachine/DeathState/blend_position",
	"parameters/StateMachine/HitState/blend_position",
]

var _current_tilemap_area: Node2D = null


func _ready() -> void:
	animation_tree.active = true
	playback.travel("MoveState")
	stats._setup_stats()


func _physics_process(delta: float) -> void:
	_check_tilemap_area()

	if knockback_timer > 0:
		knockback_timer -= delta
		velocity = knockback_velocity
		knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, 2000 * delta)
		move_and_slide()
		return

	if _is_locked() or GameManager.is_paused:
		return

	_update_move_state()
	_update_animation()
	move_and_slide()


func get_follow_direction(target: Node2D, stop_distance: float = 0.0) -> Vector2:
	if target == null:
		return Vector2.ZERO

	if target is Character and target.is_dead:
		return Vector2.ZERO

	var distance := global_position.distance_to(target.global_position)

	if distance <= stop_distance:
		_is_in_follow_range = true
	elif distance >= resume_distance:
		_is_in_follow_range = false

	if _is_in_follow_range:
		navigation_agent_2d.target_position = global_position
		return Vector2.ZERO

	navigation_agent_2d.target_position = target.global_position
	navigation_agent_2d.target_desired_distance = stop_distance

	if navigation_agent_2d.is_navigation_finished():
		return Vector2.ZERO

	var next_point = navigation_agent_2d.get_next_path_position()
	return (next_point - global_position).normalized()


func _update_move_state() -> void:
	if velocity != Vector2.ZERO:
		last_direction = velocity
		raycast.target_position = last_direction.normalized() * 24
		update_blend_position(velocity)

	if velocity.x < 0:
		sprites.scale.x = -1
		area_2d.scale.x = -1
	elif velocity.x > 0:
		sprites.scale.x = 1
		area_2d.scale.x = 1
	elif velocity.y != 0:
		sprites.scale.x = 1
		area_2d.scale.x = 1


func _update_animation() -> void:
	if velocity != Vector2.ZERO:
		last_direction = velocity.normalized()

	update_blend_position(last_direction)


func update_blend_position(direction_vector: Vector2) -> void:
	if direction_vector.length() > 1:
		direction_vector = direction_vector.normalized()

	for path in blend_paths:
		animation_tree.set(path, -direction_vector)


func _is_locked() -> bool:
	return playback.get_current_node() not in UNLOCKED_STATES


func select_item(item: String, modifiers: Array[ItemModifier] = []) -> void:
	if item == "":
		return

	selected_item = ItemDatabase.create_instance(item, 1, 0, modifiers)


func take_hit(
	damage: int,
	type: String,
	element: int,
	knockback: float,
	dir: Vector2
) -> void:
	if _hitbox_disabled or is_dead:
		return

	_disable_hitbox_temporarily()

	var adjusted_damage = _calculate_damage(damage, element)

	stats.change_health(-adjusted_damage)

	if stats.current_health <= 0:
		_handle_knockback(knockback, dir)
		_handle_death()
	else:
		playback.travel("HitState")
		_handle_knockback(knockback * 2, dir)
		_flash_hit()


func _disable_hitbox_temporarily() -> void:
	if _hitbox_disabled:
		return

	_hitbox_disabled = true

	hitbox.monitoring = false
	hitbox.monitorable = false

	var timer := get_tree().create_timer(hit_invulnerability_time)
	await timer.timeout

	if is_dead:
		return

	hitbox.monitoring = true
	hitbox.monitorable = true
	_hitbox_disabled = false


func _flash_hit() -> void:
	var tween = create_tween().set_loops(3)
	tween.tween_property(sprites, "modulate", Color.RED, 0.05)
	tween.tween_property(sprites, "modulate", Color.WHITE, 0.05)
	tween.tween_callback(func(): sprites.modulate = Color.WHITE)


func _handle_knockback(knockback: float, dir: Vector2) -> void:
	var direction = dir.normalized()

	knockback_velocity = direction * knockback
	knockback_timer = knockback_duration


func _calculate_damage(damage: int, element: int) -> int:
	var adjusted = damage

	if stats is EnemyStats:
		if stats.weaknesses.size() > 0 and element in stats.weaknesses:
			adjusted *= 1.25

		if stats.element == element:
			adjusted *= 0.75

	return clamp(
		adjusted - (stats.base_defense + stats.defense_modifier),
		1,
		adjusted - (stats.base_defense + stats.defense_modifier)
	)


func _handle_hit(hitter: Character) -> void:
	if hitter.is_dead \
	or is_dead \
	or hitter._current_tilemap_area != _current_tilemap_area:
		return

	var item = hitter.selected_item

	if item:
		var type = item.get_data().category

		match type:
			"weapon":
				take_hit(
					hitter.stats.base_damage
					+ hitter.stats.damage_modifier
					+ (
						item.get_damage()
						if item.get_data().weapon_type != "contact"
						else 0
					),
					type,
					item.get_element(),
					item.get_data().knockback,
					hitter.last_direction
				)

				if self is Enemy:
					notify_attacked_by(hitter)

				return


func notify_attacked_by(hitter: Character):
	pass


func _handle_interaction(interacter: Character):
	pass


func _handle_death() -> void:
	collision_shape_2d.set_deferred("disabled", true)

	hitbox.monitoring = false
	hitbox.monitorable = false

	is_dead = true
	playback.travel("DeathState")
	_fade_out()


func _on_item_area_collision(hit_area: Area2D) -> void:
	var thing_that_was_hit = hit_area.get_parent()
	thing_that_was_hit._handle_hit(self)


func _fade_out(time: float = 3.0) -> void:
	var tween = create_tween()
	tween.tween_property(sprites, "modulate:a", 0.0, time)
	tween.tween_callback(queue_free)


func _get_speed() -> float:
	return (
		stats.base_speed + stats.speed_modifier
		if not is_run_pressed
		else (stats.base_speed * 1.25) + stats.speed_modifier
	)


func _spawn_projectile():
	if selected_item == null:
		return

	if selected_item.get_data() is WeaponItemData:
		if (selected_item.get_data() as WeaponItemData).is_ranged():
			selected_item.fire_projectile(self)


func _on_entered_tilemap_area(area: Node2D) -> void:
	var ysort := area.get_node_or_null("Layers/YSort")

	if ysort == null:
		return

	if get_parent() == ysort:
		return

	reparent(ysort, true)
	_check_tilemap_area()


func _check_tilemap_area() -> void:
	if _current_tilemap_area != null:
		if _current_tilemap_area.get_world_rect().has_point(global_position):
			return

	for area in get_tree().get_nodes_in_group("tilemap_area"):
		if area.get_world_rect().has_point(global_position):
			if area == _current_tilemap_area:
				return

			_current_tilemap_area = area
			_on_entered_tilemap_area(area)
			return
