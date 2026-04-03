extends Combatant
class_name NPC

enum CombatRole { NONE, FIGHTER }

@export var combat_role: CombatRole = CombatRole.NONE

func _ready() -> void:
	if combat_role == CombatRole.FIGHTER:
		target_group = "enemies"
		combatant_group = "fighters"
		super._ready()
	else:
		super._ready()

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if combat_role == CombatRole.FIGHTER:
		super(delta)
	else:
		var player := GameManager.get_player()
		if player != null:
			velocity = get_follow_direction(player, stop_distance) * _get_speed()
		super._physics_process(delta)

func _get_buff_target() -> Character:
	return GameManager.get_player()

func _fallback_movement() -> Vector2:
	var player := GameManager.get_player()
	if player == null:
		return Vector2.ZERO
	return get_follow_direction(player, stop_distance)

func _handle_death() -> void:
	#_remove_buffs(GameManager.get_player())
	super._handle_death()

func _handle_interaction(interacter: Character) -> void:
	var dialogue_start = "give_gift" if interacter.selected_item.get_data().giftable else "start"
	DialogueManager.show_dialogue_balloon(
		load("res://resources/dialogue/entities/characters/npcs/untitled.dialogue"),
		dialogue_start
	)
