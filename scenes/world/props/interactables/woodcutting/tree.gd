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

var weapon_types = [
	"axe",
]

@export var tree_type: String = "pine"

var tier: int = 0
var health: int = 0

var is_stump: bool = false
var is_sapling: bool = true

var planted_day_count: int = 0
var stump_day_count: int = 0

# true = this tree gets the seasonal special frame
# false = normal seasonal frame
var seasonal_variant: bool = false


func _ready() -> void:
	if not TREE_DATA.has(tree_type):
		push_error("Invalid tree_type: " + tree_type)
		return

	tier = TREE_DATA[tree_type]["tier"]

	# start as sapling
	_set_as_sapling()

	# connect time signals
	TimeManager.day_changed.connect(_on_day_changed)
	TimeManager.season_changed.connect(_on_season_changed)
	TimeManager.week_change.connect(_on_week_changed)

	# choose this tree's seasonal appearance
	_roll_seasonal_variant()

	_update_visual()


func _on_week_changed(_new_week: int) -> void:
	_update_visual()


func _process(delta: float) -> void:
	pass


func _on_day_changed(_new_day: int) -> void:
	# --------------------------
	# STUMP -> SAPLING after 3 days
	# --------------------------
	if is_stump:
		stump_day_count += 1

		if stump_day_count >= STUMP_REGROW_DAYS:
			_set_as_sapling()

		_update_visual()
		return

	# --------------------------
	# SAPLING -> GROWN TREE after 28 days
	# --------------------------
	if is_sapling:
		planted_day_count += 1

		if planted_day_count >= TREE_GROW_DAYS:
			_set_as_grown()

		_update_visual()


func _on_season_changed(_new_season: int) -> void:
	# reroll seasonal appearance once per season
	_roll_seasonal_variant()
	_update_visual()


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
	# call this if player removes stump permanently
	if not is_stump:
		return

	queue_free()


func _set_as_sapling() -> void:
	is_stump = false
	is_sapling = true

	planted_day_count = 0
	stump_day_count = 0

	# sapling can be low HP if you want
	health = 1

	_update_visual()


func _set_as_grown() -> void:
	is_stump = false
	is_sapling = false

	health = TREE_DATA[tree_type]["health"]

	_update_visual()


func _roll_seasonal_variant() -> void:
	seasonal_variant = randi() % 100 < 66


func _update_visual() -> void:
	# --------------------------
	# STUMP = always frame 0
	# --------------------------
	if is_stump:
		animated_sprite_2d.animation = tree_type
		animated_sprite_2d.stop()
		animated_sprite_2d.frame = 0
		return

	# --------------------------
	# sapling = "{tree_type}_sapling"
	# grown   = "{tree_type}"
	# --------------------------
	if is_sapling:
		animated_sprite_2d.animation = tree_type + "_sapling"
	else:
		animated_sprite_2d.animation = tree_type

	animated_sprite_2d.stop()
	animated_sprite_2d.frame = _get_season_frame()


func _get_season_frame() -> int:
	var season := TimeManager.current_season
	var week := TimeManager.current_week

	match season:
		TimeManager.Season.SPRING:
			# Spring default = frame 1
			# Last week random trees -> frame 2
			if week == 4 and seasonal_variant:
				return 2
			return 1

		TimeManager.Season.SUMMER:
			# Summer default = frame 3
			# Last week random trees -> frame 4
			if week == 4 and seasonal_variant:
				return 4
			return 3

		TimeManager.Season.FALL:
			# Fall default = frame 6
			# First week random trees -> frame 5
			if week == 1 and seasonal_variant:
				return 5
			return 6

		TimeManager.Season.WINTER:
			# Winter = frame 7
			return 7

	return 1
