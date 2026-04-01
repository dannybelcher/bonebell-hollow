extends TileMapLayer
class_name HouseLayer

@export var seasonal_change: bool = true;

const HOUSE_TEXTURES = [
	preload("uid://bw47sv03i7xao"),
	preload("uid://bw47sv03i7xao"),
	preload("uid://bw47sv03i7xao"),
	preload("uid://bubqi4ekjnopg")
]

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

	var season_textures

	if seasonal_change:
		season_textures = HOUSE_TEXTURES[current_season]
	
	for i in range(tile_set.get_source_count()):
		var source_id = tile_set.get_source_id(i)
		var source = tile_set.get_source(source_id)
		if source is TileSetAtlasSource:
			source.texture = season_textures

func _make_unique_tileset():
	tile_set = tile_set.duplicate(true)
