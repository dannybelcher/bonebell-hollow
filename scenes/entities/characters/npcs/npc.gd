extends Character
class_name NPC

@export var stop_distance: float = 16.0
@export var is_following: bool = true
@export var is_merchant: bool = false
@export var shop_id: String = 'general_store_human'

func _ready() -> void:
	super._ready()
	navigation_agent_2d.path_desired_distance = 4.0
	navigation_agent_2d.target_desired_distance = stop_distance

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if is_following:
		var player := GameManager.get_player()
		if player != null:
			velocity = get_follow_direction(player, stop_distance) * _get_speed()
	super(delta)

func start_following() -> void:
	is_following = true

func stop_following() -> void:
	is_following = false
	velocity = Vector2.ZERO

func _handle_interaction(interacter: Character) -> void:
	if is_merchant and get_tree().get_first_node_in_group("shop").initialize(shop_id):
		print("loaded shop ")
		return
	else:
		var dialogue_start = "give_gift" if interacter.selected_item and interacter.selected_item.get_data().giftable else "start"
		DialogueManager.show_dialogue_balloon(
			load("res://resources/dialogue/entities/characters/npcs/untitled.dialogue"),
			dialogue_start
		)

func _handle_death() -> void:
	stop_following()
	super._handle_death()
