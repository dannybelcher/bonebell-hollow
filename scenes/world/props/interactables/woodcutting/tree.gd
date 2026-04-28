extends StaticBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const TREE_DATA = {
	"spruce": {
		"tier": 1,
		"health": 10
	},
	"pine": {
		"tier": 0,
		"health": 5
	},
	"maple": {
		"tier": 3,
		"health": 20
	},
	"birch": {
		"tier": 2,
		"health": 15
	}
}

const TREE_GROW_DAYS := 28
const STUMP_REGROW_DAYS := 3
const STUMP_HEALTH := 2

var weapon_types = ["pickaxe"]

@export var tree_type: String = "pine"

var tier: int = 0
var health: int = 0
var is_stump: bool = false
var is_sapling: bool = true
var planted_day_count: int = 0
var stump_day_count: int = 0
var seasonal_variant: bool = false

func _ready() -> void:
	if not TREE_DATA.has(tree_type):
		push_error("Invalid tree_type: " + tree_type)
		return

	tier = TREE_DATA[tree_type]["tier"]

	_set_as_sapling()

	TimeManager.day_changed.connect(_on_day_changed)
	TimeManager.season_changed.connect(_on_season_changed)
	TimeManager.week_change.connect(_on_week_changed)

	_roll_seasonal_variant()
	_update_visual()

func _on_week_changed(_new_week: int) -> void:
	_update_visual()

func _process(delta: float) -> void:
	pass

func _on_day_changed(_new_day: int) -> void:
	if is_stump:
		stump_day_count += 1

		if stump_day_count >= STUMP_REGROW_DAYS:
			_set_as_sapling()

		_update_visual()
		return

	if is_sapling:
		planted_day_count += 1

		if planted_day_count >= TREE_GROW_DAYS:
			_set_as_grown()

		_update_visual()

func _on_season_changed(_new_season: int) -> void:
	_roll_seasonal_variant()
	_update_visual()

func _flash_on_hit() -> void:
	if animated_sprite_2d == null:
		return

	animated_sprite_2d.modulate = Color(1.5, 1.5, 1.5, 1.0)

	var tween := create_tween()
	tween.tween_property(
		animated_sprite_2d,
		"modulate",
		Color(1, 1, 1, 1),
		0.12
	)

func _handle_hit(character: Character) -> void:
	var i_data = character.selected_item

	if i_data == null:
		return

	if (
		i_data.get_data().category == "weapon"
		and i_data.get_data().weapon_type in weapon_types
		and i_data.get_data().weapon_tier >= tier
	):
		health -= i_data.get_damage()
		_flash_on_hit()

		if health <= 0:
			if is_stump:
				clear_stump()
			else:
				_drop_loot()
				_become_stump()

func _drop_loot() -> void:
	var wood_amount := 3

	if is_sapling:
		wood_amount = 1

	var item_instance = ItemDatabase.create_instance("wood", wood_amount, 0)

	if item_instance == null:
		push_error("Failed to create wood item instance")
		return

	InventoryManager.add_item(item_instance)

func damage_tree(damage: int, weapon_type: String) -> void:
	if weapon_type not in weapon_types:
		return

	health -= damage

	if health <= 0:
		_become_stump()

func _become_stump() -> void:
	is_stump = true
	is_sapling = false
	health = STUMP_HEALTH
	stump_day_count = 0
	_update_visual()

func clear_stump() -> void:
	if not is_stump:
		return

	queue_free()

func _set_as_sapling() -> void:
	is_stump = false
	is_sapling = true
	planted_day_count = 0
	stump_day_count = 0
	health = 1
	_update_visual()

func _set_as_grown() -> void:
	is_stump = false
	is_sapling = false
	health = TREE_DATA[tree_type]["health"]
	_update_visual()

func _roll_seasonal_variant() -> void:
	seasonal_variant = randi() % 100 < 35

func _update_visual() -> void:
	if is_stump:
		animated_sprite_2d.animation = tree_type
		animated_sprite_2d.stop()
		animated_sprite_2d.frame = 0
		return

	if is_sapling:
		animated_sprite_2d.animation = tree_type + "_sapling"
	else:
		animated_sprite_2d.animation = tree_type

	animated_sprite_2d.stop()
	animated_sprite_2d.frame = _get_season_frame()

func _get_season_frame() -> int:
	var season := TimeManager.current_season
	var week := TimeManager.current_week
	var day := TimeManager.current_day

	match season:
		TimeManager.Season.SPRING:
			if week == 4:
				var chance := day * 14
				if seasonal_variant and randi() % 100 < chance:
					return 2
			return 1

		TimeManager.Season.SUMMER:
			if week == 4:
				var chance := day * 14
				if seasonal_variant and randi() % 100 < chance:
					return 4
			return 3

		TimeManager.Season.FALL:
			if week == 1:
				var chance := 100 - (day * 14)
				if seasonal_variant and randi() % 100 < chance:
					return 5
			return 6

		TimeManager.Season.WINTER:
			return 7

	return 1
