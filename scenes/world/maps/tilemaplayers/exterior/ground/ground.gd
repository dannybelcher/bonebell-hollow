extends TileMapLayer
class_name GroundLayer

enum Type {
	GROUND, DIRT, SAND
}
@export var type: Type = 0;
@export var is_path: bool = false
@export var is_dark: bool = false
@export var seasonal_change: bool = true;

const GROUND_TEXTURES = {
	0: { # SPRING
		"regular": preload("res://assets/tilesets/exterior/Tileset/Spring/spring.png"),
		"dark": preload("res://assets/tilesets/exterior/Tileset/Spring/spring - dark.png"),
		"path": preload("res://assets/tilesets/exterior/Tileset/Spring/spring path.png"),
		"path_dark": preload("res://assets/tilesets/exterior/Tileset/Spring/spring path - dark.png"),
		"path2": preload("res://assets/tilesets/exterior/Tileset/Spring/spring path 2.png"),
		"path2_dark": preload("res://assets/tilesets/exterior/Tileset/Spring/spring path 2 - dark.png")
	},
	1: { # SUMMER
		"regular": preload("res://assets/tilesets/exterior/Tileset/Summer/summer.png"),
		"dark": preload("res://assets/tilesets/exterior/Tileset/Summer/summer - dark.png"),
		"path": preload("res://assets/tilesets/exterior/Tileset/Summer/summer path.png"),
		"path_dark": preload("res://assets/tilesets/exterior/Tileset/Summer/summer path - dark.png"),
		"path2": preload("res://assets/tilesets/exterior/Tileset/Summer/summer path 2.png"),
		"path2_dark": preload("res://assets/tilesets/exterior/Tileset/Summer/summer path 2 - dark.png")
	},
	2: { # FALL
		"regular": preload("res://assets/tilesets/exterior/Tileset/Fall/fall.png"),
		"dark": preload("res://assets/tilesets/exterior/Tileset/Fall/fall - dark.png"),
		"path": preload("res://assets/tilesets/exterior/Tileset/Fall/fall path.png"),
		"path_dark": preload("res://assets/tilesets/exterior/Tileset/Fall/fall path - dark.png"),
		"path2": preload("res://assets/tilesets/exterior/Tileset/Fall/fall path 2.png"),
		"path2_dark": preload("res://assets/tilesets/exterior/Tileset/Fall/fall path 2 - dark.png")
	},
	3: { # WINTER
		"regular": preload("res://assets/tilesets/exterior/Tileset/Winter/winter.png"),
		"dark": preload("res://assets/tilesets/exterior/Tileset/Winter/winter - dark.png"),
		"path": preload("res://assets/tilesets/exterior/Tileset/Winter/winter path.png"),
		"path_dark": preload("res://assets/tilesets/exterior/Tileset/Winter/winter path - dark.png"),
		"path2": preload("res://assets/tilesets/exterior/Tileset/Winter/winter path 2.png"),
		"path2_dark": preload("res://assets/tilesets/exterior/Tileset/Winter/winter path 2 - dark.png")
	},
	4: { # DIRT
		"regular": preload("res://assets/tilesets/exterior/Tileset/Dirt/dirt.png"),
		"dark": preload("res://assets/tilesets/exterior/Tileset/Dirt/dirt - dark.png"),
		"path": preload("res://assets/tilesets/exterior/Tileset/Dirt/dirt path.png"),
		"path_dark": preload("res://assets/tilesets/exterior/Tileset/Dirt/dirt path - dark.png"),
	},
	5: {
		"dark": preload("res://assets/tilesets/exterior/Tileset/Sand/sand - dark.png"),
		"path_dark": preload("res://assets/tilesets/exterior/Tileset/Sand/sand path - dark.png"),
		"path": preload("res://assets/tilesets/exterior/Tileset/Sand/sand path.png"),
		"regular": preload("res://assets/tilesets/exterior/Tileset/Sand/sand.png"),
		
	}
}

var current_season := 0

func _ready():
	_make_unique_tileset()
	TimeManager.season_changed.connect(_on_season_changed)
	current_season = TimeManager.current_season
	_update_tileset()

func _on_season_changed(new_season: int):
	current_season = new_season
	_update_tileset()

func _update_tileset():
	if tile_set == null:
		return

	var season_textures: Dictionary

	if type != Type.GROUND:
		season_textures = GROUND_TEXTURES[type + 3]
	elif seasonal_change:
		season_textures = GROUND_TEXTURES[current_season]
	
	var key = ""

	if is_path and is_dark:
		key = "path_dark"
	elif is_path and not is_dark:
		key = "path"
	elif not is_path and is_dark:
		key = "dark"
	else:
		key = "regular"

	var tex = season_textures[key]

	for i in range(tile_set.get_source_count()):
		var source_id = tile_set.get_source_id(i)
		var source = tile_set.get_source(source_id)
		if source is TileSetAtlasSource:
			source.texture = tex

func _make_unique_tileset():
	tile_set = tile_set.duplicate(true)
