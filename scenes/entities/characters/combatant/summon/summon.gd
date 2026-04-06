extends Combatant
class_name Summon

@export var duration: float = 30.0
@export var summoner: Character = null

var _timer: float = 0.0
var _ability_tick_timer: float = 0.0
var _current_task_target: Node2D = null
var _current_task: String = ""
var _performing_task: bool = false
var _follow_offset: Vector2 = Vector2.ZERO

const TASK_STOP_DISTANCE: float = 16.0
const ABILITY_TICK_RATE: float = 1.0
const FOLLOW_RADIUS: float = 24.0

func _ready() -> void:
	target_group = "enemies"
	combatant_group = "fighters"
	super._ready()
	_assign_follow_slot()

func _assign_follow_slot() -> void:
	var existing := get_tree().get_nodes_in_group("fighters").filter(
		func(n): return n is Summon and n != self
	)
	var index := existing.size()
	var angle = (TAU / max(index + 1, 8)) * index
	_follow_offset = Vector2(cos(angle), sin(angle)) * FOLLOW_RADIUS

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	_timer += delta
	if _timer >= duration:
		_expire()
		return

	if duration - _timer <= 5.0:
		sprites.modulate.a = (duration - _timer) / 5.0

	_ability_tick_timer += delta
	if _ability_tick_timer >= ABILITY_TICK_RATE:
		_ability_tick_timer = 0.0
		_tick_abilities()

	if _current_task_target != null or _performing_task:
		_handle_task()
		return

	super(delta)

func _tick_abilities() -> void:
	if _current_task_target != null or _performing_task:
		return
	for ability in stats.abilities:
		match ability:
			Stats.Abilities.WATERING:
				if _try_water(): return
			Stats.Abilities.HARVESTING:
				if _try_harvest(): return
			Stats.Abilities.MINING:
				if _try_mine(): return
			Stats.Abilities.WOODCUTTING:
				if _try_chop(): return
			Stats.Abilities.FISHING:
				if _try_fish(): return

func _handle_task() -> void:
	if _performing_task:
		if not _is_locked():
			_performing_task = false
			_clear_task()
		velocity = Vector2.ZERO
		_update_move_state()
		_update_animation()
		move_and_slide()
		return

	if not is_instance_valid(_current_task_target):
		_clear_task()
		return

	if _is_task_complete():
		_clear_task()
		return

	var dist := global_position.distance_to(_current_task_target.global_position)

	if dist > TASK_STOP_DISTANCE:
		var direction := get_follow_direction(_current_task_target, TASK_STOP_DISTANCE)
		velocity = direction * _get_speed()
		_update_move_state()
		_update_animation()
		move_and_slide()
		return

	velocity = Vector2.ZERO
	_performing_task = true
	_perform_task_action()
	_update_move_state()
	_update_animation()
	move_and_slide()

func _perform_task_action() -> void:
	if not is_instance_valid(_current_task_target):
		return
	if selected_item:
		selected_item.use(self)
	match _current_task:
		"watering":
			if _current_task_target.has_method("water"):
				_current_task_target.water(true)
		"harvesting":
			if _current_task_target.has_method("harvest"):
				_current_task_target.harvest()
		"mining":
			if _current_task_target.has_method("mine"):
				_current_task_target.mine(self)
		"chopping":
			if _current_task_target.has_method("chop"):
				_current_task_target.chop(self)
		"fishing":
			if _current_task_target.has_method("fish"):
				_current_task_target.fish(self)

func _is_task_complete() -> bool:
	if not is_instance_valid(_current_task_target):
		return true
	match _current_task:
		"watering":
			return _current_task_target.is_watered
		"harvesting":
			return not _current_task_target.is_in_group("harvestable_crop")
		"mining":
			return not _current_task_target.is_in_group("mineable")
		"chopping":
			return not _current_task_target.is_in_group("choppable")
		"fishing":
			return not _current_task_target.is_in_group("fishing_spot")
	return false

func _claim_target(node: Node) -> bool:
	if not node.has_meta("targeted_by") or node.get_meta("targeted_by") == null:
		node.set_meta("targeted_by", self)
		return true
	var claimer = node.get_meta("targeted_by")
	if is_instance_valid(claimer) and claimer != self:
		return false
	node.set_meta("targeted_by", self)
	return true

func _release_target(node: Node) -> void:
	if not is_instance_valid(node):
		return
	if node.has_meta("targeted_by") and node.get_meta("targeted_by") == self:
		node.set_meta("targeted_by", null)

func _clear_task() -> void:
	_release_target(_current_task_target)
	_current_task_target = null
	_current_task = ""
	_performing_task = false
	select_item(stats.weapon, stats.weapon_modifiers)
	_tick_abilities()

func _find_nearest_valid(group: String, filter_func: Callable) -> Node2D:
	var best: Node2D = null
	var best_dist := aggro_range

	for node in get_tree().get_nodes_in_group(group):
		if not (node is Node2D):
			continue
		var targeted_by = node.get_meta("targeted_by") if node.has_meta("targeted_by") else null
		if targeted_by != null and is_instance_valid(targeted_by) and targeted_by != self:
			continue
		if not filter_func.call(node):
			continue
		var d := global_position.distance_to(node.global_position)
		if d < best_dist:
			best_dist = d
			best = node

	return best

func _try_water() -> bool:
	var target := _find_nearest_valid("waterable_crop", func(node):
		return not node.is_watered
	)
	if target == null:
		return false
	if not _claim_target(target):
		return false
	select_item("watering_can")
	_current_task_target = target
	_current_task = "watering"
	return true

func _try_harvest() -> bool:
	var target := _find_nearest_valid("harvestable_crop", func(_node): return true)
	if target == null:
		return false
	if not _claim_target(target):
		return false
	select_item("sickle")
	_current_task_target = target
	_current_task = "harvesting"
	return true

func _try_mine() -> bool:
	var target := _find_nearest_valid("mineable", func(_node): return true)
	if target == null:
		return false
	if not _claim_target(target):
		return false
	select_item("pickaxe")
	_current_task_target = target
	_current_task = "mining"
	return true

func _try_chop() -> bool:
	var target := _find_nearest_valid("choppable", func(_node): return true)
	if target == null:
		return false
	if not _claim_target(target):
		return false
	select_item("wooden_axe")
	_current_task_target = target
	_current_task = "chopping"
	return true

func _try_fish() -> bool:
	var target := _find_nearest_valid("fishing_spot", func(_node): return true)
	if target == null:
		return false
	if not _claim_target(target):
		return false
	select_item("fishing_rod")
	_current_task_target = target
	_current_task = "fishing"
	return true

func _fallback_movement() -> Vector2:
	if summoner == null:
		return Vector2.ZERO
	var target_pos := summoner.global_position + _follow_offset
	var dist := global_position.distance_to(target_pos)
	if dist <= stop_distance:
		return Vector2.ZERO
	navigation_agent_2d.target_position = target_pos
	if navigation_agent_2d.is_navigation_finished():
		return Vector2.ZERO
	var next_point := navigation_agent_2d.get_next_path_position()
	return (next_point - global_position).normalized()

func _expire() -> void:
	for node in get_tree().get_nodes_in_group("fighters"):
		if node is Summon and node != self:
			node._assign_follow_slot()
	_fade_out(1.0)

func _handle_death() -> void:
	_clear_task()
	for node in get_tree().get_nodes_in_group("fighters"):
		if node is Summon and node != self:
			node._assign_follow_slot()
	super._handle_death()
