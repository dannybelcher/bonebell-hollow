extends Combatant
class_name Summon

@export var duration: float = 30.0
@export var summoner: Character = null

var _timer: float = 0.0
var _ability_tick_timer: float = 0.0

var _current_task_target: Node2D = null
var _current_task: String = ""

const ABILITY_TICK_RATE: float = 1.0

func _ready() -> void:
	target_group = "enemies"
	combatant_group = "fighters"
	super._ready()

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

	# TASK PRIORITY
	if _current_task_target != null:
		_handle_task()
		return

	super(delta)
	
func _tick_abilities() -> void:
	if _current_task_target != null:
		return

	for ability in stats.abilities:
		match ability:
			Stats.Abilities.WATERING:
				if _try_water():
					return
			Stats.Abilities.HARVESTING:
				if _try_harvest():
					return
			Stats.Abilities.MINING:
				if _try_mine():
					return
			Stats.Abilities.WOODCUTTING:
				if _try_chop():
					return
			Stats.Abilities.FISHING:
				if _try_fish():
					return
					
func _handle_task() -> void:
	if not is_instance_valid(_current_task_target):
		_clear_task()
		return

	if _current_task == "watering":
		if _current_task_target.is_watered:
			_clear_task()
			return

	var direction := get_follow_direction(_current_task_target, stop_distance)
	velocity = direction * _get_speed()

	if direction == Vector2.ZERO:
		if selected_item:
			selected_item.use(self)

		if _current_task == "watering":
			if _current_task_target.has_method("water"):
				_current_task_target.water()

		_clear_task()

	_update_move_state()
	_update_animation()
	move_and_slide()

func _claim_target(node: Node) -> bool:
	if not node.has_meta("targeted_by"):
		node.set_meta("targeted_by", null)

	if node.get_meta("targeted_by") != null:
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

	select_item(stats.weapon, stats.weapon_modifiers)

func _find_nearest_valid(group: String, filter_func) -> Node2D:
	var best: Node2D = null
	var best_dist := aggro_range

	for node in get_tree().get_nodes_in_group(group):
		if not (node is Node2D):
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
		if node.is_watered:
			return false
		if node.get_meta("targeted_by") != null:
			return false
		return true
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
	var target := _find_nearest_valid("harvestable_crop", func(node):
		return node.get_meta("targeted_by") == null
	)

	if target == null:
		return false

	if not _claim_target(target):
		return false

	select_item("sickle")
	_current_task_target = target
	_current_task = "harvesting"
	return true

func _try_mine() -> bool:
	var target := _find_nearest_valid("mineable", func(node):
		return node.get_meta("targeted_by") == null
	)

	if target == null:
		return false

	if not _claim_target(target):
		return false

	select_item("pickaxe")
	_current_task_target = target
	_current_task = "mining"
	return true

func _try_chop() -> bool:
	var target := _find_nearest_valid("choppable", func(node):
		return node.get_meta("targeted_by") == null
	)

	if target == null:
		return false

	if not _claim_target(target):
		return false

	select_item("wooden_axe")
	_current_task_target = target
	_current_task = "chopping"
	return true

func _try_fish() -> bool:
	var target := _find_nearest_valid("fishing_spot", func(node):
		return node.get_meta("targeted_by") == null
	)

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
	return get_follow_direction(summoner, stop_distance)

func _expire() -> void:
	_fade_out(1.0)

func _handle_death() -> void:
	_clear_task()
	super._handle_death()
