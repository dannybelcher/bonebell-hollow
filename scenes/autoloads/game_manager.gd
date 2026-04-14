extends Node

enum Element {
	NONE,
	NATURE,
	WATER,
	FIRE,
	ICE,
	LIGHTNING,
	HOLY,
	NECROTIC
}

enum Race {
	HUMAN,
	ELF,
	MER,
	FROSTKIN,
	DURN,
	GOBLIN,
	FAE,
	UNDEAD
}

enum EquipmentTier {
	WOODEN,
	STONE,
	BRONZE,
	STEEL,
	GOLD,
	PLATINUM,
	ORICHALCUM,
	MYTHRIL,
	ADAMANTITE,
	COSMIC
}

signal save_game
signal changed_area(new_area: String)

const UTILITY_DIALOGUE = preload("uid://jlbko0ea5sh")
const PADDING_X := 0
const PADDING_Y := 0

var save_path: String = "res://resources/saves/save_1/"
var current_area:  Node2D = null
var previous_area: Node2D = null
var is_paused: bool = false

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	_update_camera(delta)

func _get_camera() -> Camera2D:
	var player := get_player()
	if player == null:
		return null
	return player.get_node_or_null("Camera2D") as Camera2D

func _update_camera(delta: float) -> void:
	var player := get_player()
	var camera := _get_camera()
	if player == null or camera == null:
		return
	if camera.get_parent() != player:
		camera.global_position = camera.global_position.lerp(
			player.global_position, 5.0 * delta
		)

func update_camera_bounds(rect: Rect2) -> void:
	
	var camera := _get_camera()
	if camera == null:
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var left   := rect.position.x - PADDING_X
	var top    := rect.position.y - PADDING_Y
	var right  := rect.position.x + rect.size.x + PADDING_X
	var bottom := rect.position.y + rect.size.y + PADDING_Y
	if rect.size.x < viewport_size.x:
		left  -= (viewport_size.x - rect.size.x) / 2.0
		right  = left + viewport_size.x
	if rect.size.y < viewport_size.y:
		top    -= (viewport_size.y - rect.size.y) / 2.0
		bottom  = top + viewport_size.y
	camera.limit_left   = int(left)
	camera.limit_top    = int(top)
	camera.limit_right  = int(right)
	camera.limit_bottom = int(bottom)

func on_player_entered_area(area: Node2D) -> void:
	print(9)
	previous_area = current_area
	current_area  = area
	changed_area.emit(area.name)
	update_camera_bounds(area.get_world_rect())

func get_player() -> Player:
	return get_tree().get_first_node_in_group("player") as Player

func save() -> void:
	save_game.emit()

func pause(paused: bool):
	is_paused = paused
