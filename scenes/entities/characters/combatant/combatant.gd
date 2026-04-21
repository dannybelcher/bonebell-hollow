extends Character
class_name Combatant

enum BuffType { ATTACK, DEFENSE, SPEED, CRIT_CHANCE, HEAL, MANA }

@export var stop_distance: float = 16.0
@export var aggro_range: float = 256.0
@export var ranged_distance: float = 128.0
@export var target_group: String = "enemies"
@export var combatant_group: String = ""
@export var buffs: Array[int] = []

var _current_target: Character = null
var _buff_tick_timer: float = 0.0
var _attack_tick_timer: float = 0.0

var ATTACK_TICK_RATE: float = 1.0
const BUFF_TICK_RATE: float = 1.0

func _ready() -> void:
	super._ready()
	select_item(stats.weapon, stats.weapon_modifiers)
	navigation_agent_2d.path_desired_distance = 4.0
	navigation_agent_2d.target_desired_distance = stop_distance
	if combatant_group != "":
		add_to_group(combatant_group)

func _physics_process(delta: float) -> void:
	if is_dead or GameManager.is_paused:
		return

	# Tick buffs/debuffs toward buff target
	#var buff_target := _get_buff_target()
	#if buff_target != null:
		#_buff_tick_timer += delta
		#if _buff_tick_timer >= BUFF_TICK_RATE:
			#_buff_tick_timer = 0.0
			#_apply_buffs(buff_target)

	_update_target()
	var direction := _move_toward_target()
	
	_attack_tick_timer += delta
	if _attack_tick_timer >= ATTACK_TICK_RATE:
		_attack_tick_timer = 0.0
		_try_attack(direction)
		
	velocity = direction * _get_speed()
	super(delta)

func _get_buff_target() -> Character:
	return null

func _move_toward_target() -> Vector2:
	if _current_target == null or _current_target._current_tilemap_area != _current_tilemap_area or global_position.distance_to(_current_target.global_position) > aggro_range:
		return _fallback_movement()
	return get_follow_direction(_current_target, stop_distance)

func _fallback_movement() -> Vector2:
	return Vector2.ZERO

func _try_attack(direction: Vector2) -> void:
	var dist := global_position.distance_to(_current_target.global_position)
	if _current_target == null or selected_item == null or dist > aggro_range:
		return
	var data = selected_item.get_data()
	if not data is WeaponItemData:
		return
	var is_ranged := (data as WeaponItemData).is_ranged()
	if is_ranged:
		if dist <= ranged_distance:
			selected_item.use(self)
	else:
		if direction == Vector2.ZERO:
			selected_item.use(self)

#func _apply_buffs(target: Character) -> void:
	#for buff in buffs:
		#match buff.type:
			#BuffType.ATTACK:
				#target.stats.damage_modifier += buff.value
			#BuffType.DEFENSE:
				#target.stats.defense_modifier += buff.value
			#BuffType.SPEED:
				#target.stats.speed_modifier += buff.value
			#BuffType.CRIT_CHANCE:
				#target.stats.crit_chance_modifier += buff.value
			#BuffType.HEAL:
				#target.stats.current_health = clamp(
					#target.stats.current_health + buff.value,
					#0,
					#target.stats.max_health
				#)
			#BuffType.MANA:
				#target.stats.current_mana = clamp(
					#target.stats.current_mana + buff.value,
					#0,
					#target.stats.max_mana
				#)
#
##func _remove_buffs(target: Character) -> void:
	##if target == null:
		##return
	##for buff in buffs:
		##match buff.type:
			##BuffType.ATTACK:      target.stats.damage_modifier      -= buff.value
			##BuffType.DEFENSE:     target.stats.defense_modifier     -= buff.value
			##BuffType.SPEED:       target.stats.speed_modifier       -= buff.value
			##BuffType.CRIT_CHANCE: target.stats.crit_chance_modifier -= buff.value

func _update_target() -> void:
	if _current_target != null and not _current_target.is_dead:
		return
	_current_target = _find_nearest_in_group(target_group)

func _find_nearest_in_group(group: String) -> Character:
	var best: Character = null
	var best_dist := aggro_range
	for node in get_tree().get_nodes_in_group(group):
		if node is Character and not node.is_dead:
			var d := global_position.distance_to(node.global_position)
			if d < best_dist:
				best_dist = d
				best = node
	return best

func notify_attacked_by(attacker: Character) -> void:
	if attacker != null and not attacker.is_dead:
		_current_target = attacker

func _spawn_projectile() -> void:
	if selected_item == null or _current_target == null:
		return
	var data = selected_item.get_data()
	if data is WeaponItemData and (data as WeaponItemData).is_ranged():
		selected_item.fire_projectile(self, _current_target)

func _handle_death() -> void:
	if combatant_group != "":
		remove_from_group(combatant_group)
	super._handle_death()
