extends Character
class_name NPC

enum CombatRole { NONE, FIGHTER }
enum BuffType { ATTACK, DEFENSE, SPEED, CRIT_CHANCE, HEAL, MANA }

@export var combat_role: CombatRole = CombatRole.NONE
@export var stop_distance: float = 16.0
@export var aggro_range: float = 120.0

var _buff_tick_timer: float = 0.0
const BUFF_TICK_RATE: float = 1.0

func _ready() -> void:
	super._ready()
	if combat_role == CombatRole.FIGHTER:
		add_to_group("fighters")
		select_item(stats.weapon, stats.weapon_modifiers)
		navigation_agent_2d.path_desired_distance = 4.0
		navigation_agent_2d.target_desired_distance = stop_distance

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	var player := GameManager.get_player()

	if player != null:
		_buff_tick_timer += delta
		if _buff_tick_timer >= BUFF_TICK_RATE:
			_buff_tick_timer = 0.0
			_apply_buffs(player)

	if combat_role == CombatRole.FIGHTER:
		var target := _find_nearest_enemy()
		if target != null:
			var direction := get_follow_direction(target, stop_distance)
			if direction == Vector2.ZERO:
				if selected_item:
					selected_item.use(self)
			velocity = direction * _get_speed()
		else:
			velocity = get_follow_direction(player, stop_distance) * _get_speed()
	else:
		velocity = get_follow_direction(player, stop_distance) * _get_speed()

	super(delta)

func _find_nearest_enemy() -> Character:
	var best: Character = null
	var best_dist := aggro_range
	for node in get_tree().get_nodes_in_group("enemy"):
		if node is Character and not node.is_dead:
			var d := global_position.distance_to(node.global_position)
			if d < best_dist:
				best_dist = d
				best = node
	return best

func _apply_buffs(player: Character) -> void:
	pass

func _handle_death() -> void:
	_remove_buffs()
	remove_from_group("fighters")

	super._handle_death()

func _remove_buffs() -> void:
	pass

func _handle_interaction(interacter: Character):
	var dialogue_start = "give_gift" if interacter.selected_item.get_data().giftable else "start"
	DialogueManager.show_dialogue_balloon(
		load("res://resources/dialogue/entities/characters/npcs/untitled.dialogue"),
		dialogue_start
	)
