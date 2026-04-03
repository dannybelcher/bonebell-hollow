#extends Combatant
#class_name Enemy
#
#@onready var contact_damage_box: Area2D = $ContactDamageBox
#
#var _is_contact_enemy: bool = false
#var _last_hit_by: Character = null
#var _last_hit_timer: float = 0.0
#const AGGRO_MEMORY: float = 3.0
#
#func _ready() -> void:
	#target_group = "fighters"
	#combatant_group = "enemies"
	#super._ready()
	#_is_contact_enemy = stats.weapon == "contact"
	#if _is_contact_enemy:
		#contact_damage_box.body_entered.connect(_on_body_entered)
		#_start_damage_cycle()
	#else:
		#contact_damage_box.monitoring  = false
		#contact_damage_box.monitorable = false
#
#func _physics_process(delta: float) -> void:
	#if is_dead:
		#return
	#if _last_hit_timer > 0:
		#_last_hit_timer -= delta
		#if _last_hit_timer <= 0:
			#_last_hit_by = null
	#super(delta)
#
#func _get_buff_target() -> Character:
	#return _current_target
#
#func _start_damage_cycle() -> void:
	#var timer := Timer.new()
	#add_child(timer)
	#timer.wait_time = stats.contact_damage_rate
	#timer.autostart = true
	#timer.timeout.connect(_cycle_damage_box)
	#timer.start()
#
#func _cycle_damage_box() -> void:
	#if is_dead:
		#return
	#contact_damage_box.monitoring = false
	#await get_tree().process_frame
	#contact_damage_box.monitoring = true
#
#func _on_body_entered(body: Node) -> void:
	#if body is Character and not body is Enemy:
		#_deal_contact_damage(body)
#
#func _deal_contact_damage(target: Character) -> void:
	#target.take_hit(
		#stats.base_damage + stats.damage_modifier,
		#"contact",
		#stats.element,
		#stats.knockback,
		#global_position.direction_to(target.global_position)
	#)
#
#func _fallback_movement() -> Vector2:
	#var player := GameManager.get_player()
	#if player == null or player.is_dead:
		#return Vector2.ZERO
	#return get_follow_direction(player, stop_distance)
#
#func _update_target() -> void:
	## 1. Someone hit us recently — target them if still in range
	#if _last_hit_by != null and not _last_hit_by.is_dead:
		#var hit_dist := global_position.distance_to(_last_hit_by.global_position)
		#if hit_dist <= aggro_range:
			#_current_target = _last_hit_by
			#return
		#else:
			#_last_hit_by = null
#
	## 2. Nearest fighter in range
	#var nearest_fighter := _find_nearest_in_group("fighters")
	#if nearest_fighter != null:
		#_current_target = nearest_fighter
		#return
#
	## 3. Fall back to player
	#_current_target = GameManager.get_player()
#
#func notify_attacked_by(attacker: Character) -> void:
	#if attacker != null and not attacker.is_dead:
		#_last_hit_by = attacker
		#_last_hit_timer = AGGRO_MEMORY
		#_current_target = attacker
#
#func _handle_death() -> void:
	#contact_damage_box.monitoring  = false
	#contact_damage_box.monitorable = false
	#super._handle_death()
	#_drop_items()
#
#func _drop_items() -> void:
	#for loot in stats.loot_table:
		#if randf() > loot.chance:
			#continue
		#var quantity      = randi_range(loot.min_quantity, loot.max_quantity)
		#var quality       = randi_range(loot.min_quality,  loot.max_quality)
		#var item_instance = ItemDatabase.create_instance(
			#loot.item_id,
			#quantity,
			#quality,
			#loot.modifiers
		#)
		#item_instance.drop()
#
#func _handle_interaction(interacter: Character) -> void:
	#print("Interacted with enemy: " + stats.name)
extends Combatant
class_name Enemy

@onready var contact_damage_box: Area2D = $ContactDamageBox

var _is_contact_enemy: bool = false

func _ready() -> void:
	target_group = "fighters"
	combatant_group = "enemies"
	super._ready()
	_is_contact_enemy = stats.weapon == "contact"
	if _is_contact_enemy:
		contact_damage_box.body_entered.connect(_on_body_entered)
		_start_damage_cycle()
	else:
		contact_damage_box.monitoring  = false
		contact_damage_box.monitorable = false

func _get_buff_target() -> Character:
	return _current_target

func _start_damage_cycle() -> void:
	var timer := Timer.new()
	add_child(timer)
	timer.wait_time = stats.contact_damage_rate
	timer.autostart = true
	timer.timeout.connect(_cycle_damage_box)
	timer.start()

func _cycle_damage_box() -> void:
	if is_dead:
		return
	contact_damage_box.monitoring = false
	await get_tree().process_frame
	contact_damage_box.monitoring = true

func _on_body_entered(body: Node) -> void:
	if body is Character and not body is Enemy:
		_deal_contact_damage(body)

func _deal_contact_damage(target: Character) -> void:
	target.take_hit(
		stats.base_damage + stats.damage_modifier,
		"contact",
		stats.element,
		stats.knockback,
		global_position.direction_to(target.global_position)
	)

func _fallback_movement() -> Vector2:
	var player := GameManager.get_player()
	if player == null or player.is_dead:
		return Vector2.ZERO
	return get_follow_direction(player, stop_distance)

func _update_target() -> void:
	var nearest_fighter := _find_nearest_in_group("fighters")
	var player := GameManager.get_player()

	if nearest_fighter != null and player != null:
		var fighter_dist := global_position.distance_to(nearest_fighter.global_position)
		var player_dist  := global_position.distance_to(player.global_position)
		_current_target  = nearest_fighter if fighter_dist < player_dist else player
	elif nearest_fighter != null:
		_current_target = nearest_fighter
	elif player != null:
		_current_target = player
	else:
		_current_target = null

func _handle_death() -> void:
	contact_damage_box.monitoring  = false
	contact_damage_box.monitorable = false
	super._handle_death()
	_drop_items()

func _drop_items() -> void:
	for loot in stats.loot_table:
		if randf() > loot.chance:
			continue
		var quantity      = randi_range(loot.min_quantity, loot.max_quantity)
		var quality       = randi_range(loot.min_quality,  loot.max_quality)
		var item_instance = ItemDatabase.create_instance(
			loot.item_id,
			quantity,
			quality,
			loot.modifiers
		)
		item_instance.drop()

func _handle_interaction(interacter: Character) -> void:
	print("Interacted with enemy: " + stats.name)
