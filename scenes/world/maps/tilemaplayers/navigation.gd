extends TileMapLayer

@export var navigation_source_id: int = 0
@export var navigation_atlas_coords: Vector2i = Vector2i(0, 0)
@export var collision_layer_to_check: int = 100

var original_nav_tiles: Dictionary = {}

func _ready():
	cache_original_navigation()

func _physics_process(delta: float) -> void:
		update_navigation_for_collisions()

func cache_original_navigation():
	original_nav_tiles.clear()
	var used_cells = get_used_cells()

	for cell in used_cells:
		var src_id = get_cell_source_id(cell)
		var atlas = get_cell_atlas_coords(cell)
		var alt = get_cell_alternative_tile(cell)

		if src_id != -1:
			original_nav_tiles[cell] = {
				"source_id": src_id,
				"atlas_coords": atlas,
				"alt_tile": alt
			}

func update_navigation_for_collisions():
	for tile_pos in original_nav_tiles.keys():
		var blocked = has_collision_in_tile(tile_pos)

		if blocked:
			clear_navigation_tile(tile_pos)
		else:
			restore_navigation_tile(tile_pos)
			
func has_collision_in_tile(tile_pos: Vector2i) -> bool:
	var space_state = get_world_2d().direct_space_state

	var center = to_global(map_to_local(tile_pos))
	var half_size = tile_set.tile_size / 2.0

	var query = PhysicsShapeQueryParameters2D.new()
	var shape = RectangleShape2D.new()
	shape.extents = half_size

	query.shape = shape
	query.transform = Transform2D(0, center)
	query.collision_mask = 1 << (collision_layer_to_check - 1)
	query.collide_with_areas = true
	query.collide_with_bodies = true

	var results = space_state.intersect_shape(query)
	return results.size() > 0


func clear_navigation_tile(tile_pos: Vector2i):
	set_cell(tile_pos, -1)

func restore_navigation_tile(tile_pos: Vector2i):
	if original_nav_tiles.has(tile_pos):
		var data = original_nav_tiles[tile_pos]
		set_cell(tile_pos, data["source_id"], data["atlas_coords"], data["alt_tile"])

func _on_update_pressed(value):
	if Engine.is_editor_hint():
		update_navigation_for_collisions()

func start_auto_update(interval: float = 1.0):
	var timer = Timer.new()
	timer.wait_time = interval
	timer.timeout.connect(update_navigation_for_collisions)
	add_child(timer)
	timer.start()
