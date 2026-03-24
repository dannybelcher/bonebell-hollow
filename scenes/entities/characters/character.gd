extends CharacterBody2D
class_name Character

@export var stats: Stats

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/StateMachine/playback")
@onready var sprites: Node2D = $Sprites
@onready var area_2d: Area2D = $Area2D

var selected_weapon: WeaponItemInstance

var last_direction: Vector2 = Vector2.DOWN
var blend_paths := [
	# MOVE
	"parameters/StateMachine/MoveState/Idle/blend_position",
	"parameters/StateMachine/MoveState/Walk/blend_position",
	"parameters/StateMachine/MoveState/Run/blend_position",

	# SWIM
	"parameters/StateMachine/SwimState/Idle/blend_position",
	"parameters/StateMachine/SwimState/Walk/blend_position",

	# FISH
	"parameters/StateMachine/FishState/IdleState/blend_position",
	"parameters/StateMachine/FishState/CatchState/blend_position",
	"parameters/StateMachine/FishState/CastState/blend_position",
	"parameters/StateMachine/FishState/ReelState/blend_position",

	# TOOLS
	"parameters/StateMachine/AttackState/blend_position",
	"parameters/StateMachine/AxeState/blend_position",
	"parameters/StateMachine/PickaxeState/blend_position",
	"parameters/StateMachine/ShovelState/blend_position",
	"parameters/StateMachine/SickleState/blend_position",
	"parameters/StateMachine/HoeState/blend_position",
	"parameters/StateMachine/WaterState/blend_position",
	"parameters/StateMachine/PlantState/blend_position",
	"parameters/StateMachine/PickupState/blend_position",

	# WEAPONS
	"parameters/StateMachine/Sword1State/blend_position",
	"parameters/StateMachine/Sword2State/blend_position",
	"parameters/StateMachine/Spear1State/blend_position",
	"parameters/StateMachine/Spear2State/blend_position",
	"parameters/StateMachine/BowState/blend_position",
	"parameters/StateMachine/CrossbowState/blend_position",
	"parameters/StateMachine/WandState/blend_position",
	"parameters/StateMachine/HammerState/blend_position",

	# OTHER
	"parameters/StateMachine/JumpState/blend_position",
	"parameters/StateMachine/DeathState/blend_position",
	"parameters/StateMachine/HitState/blend_position",
]

func _ready() -> void:
	animation_tree.active = true
	
func _physics_process(delta: float) -> void:
	if playback.get_current_node() == "DeathState":
		return
	_update_move_state()
	_update_animation()
	move_and_slide()

func select_weapon(weapon: String, _damage_modifier = 0, _speed_modifier = 0, _current_element = 0):
	if weapon != "":
		selected_weapon = WeaponItemInstance.new()
		selected_weapon = selected_weapon.init_from_id(weapon,_damage_modifier, _speed_modifier, _current_element)
		%EquippedItem.texture = load(selected_weapon.get_data().animation_sheet as String)

func _update_move_state() -> void:
	if playback.get_current_node() == "DeathState":
		return

	if velocity != Vector2.ZERO:
		last_direction = velocity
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
	if playback.get_current_node() != "MoveState":
		playback.travel("MoveState")

	if velocity != Vector2.ZERO:
		last_direction = velocity.normalized()
		
	update_blend_position(last_direction)

func update_blend_position(direction_vector: Vector2) -> void:
	if direction_vector.length() > 1:
		direction_vector = direction_vector.normalized()

	for path in blend_paths:
		animation_tree.set(path, -direction_vector)
	
func take_hit(damage: int, type: String, element: int):
	if stats.current_health > 0:
		var adjusted_damage = damage
		if stats is EnemyStats:
			if stats.weaknesses.size() and element in stats.weaknesses:
				adjusted_damage *= 1.25
			if stats.element == element:
				adjusted_damage *= .75
				
		adjusted_damage = clamp(adjusted_damage - (stats.base_defense + stats.defense_modifier), 1, adjusted_damage - (stats.base_defense + stats.defense_modifier))
		stats.current_health -= adjusted_damage
		
		if stats.current_health <= 0:
			_handle_death()
	else: 
		_handle_death()

func hit(foe: Character):
	if selected_weapon:
		var damage = stats.base_damage + \
					stats.damage_modifier + \
					selected_weapon.get_damage()
					
		foe.take_hit(
			damage, \
			selected_weapon.get_data().weapon_type,
			selected_weapon.get_element()
		)
	else: 
		foe.take_hit(
			stats.base_damage + \
			stats.damage_modifier, \
			"",
			0
		)

func _on_weapon_area_collision(area: Area2D) -> void:
	if area.get_parent() is Character:
		hit(area.get_parent())

func _handle_death():
	print(9)
	playback.travel("DeathState")
	print(playback.get_current_node())
	stats.current_speed = 0
