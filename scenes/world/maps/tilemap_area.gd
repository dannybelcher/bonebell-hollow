extends Node2D

func _ready() -> void:
	pass

func _get_local_bounds() -> Rect2:
	var rect: Rect2
	var first := true
	for child in get_children():
		if not child is TileMapLayer:
			continue
		var r = child.get_used_rect()
		if r.size == Vector2i.ZERO:
			continue
		var cell_size := Vector2(child.tile_set.tile_size)
		var local_rect := Rect2(Vector2(r.position) * cell_size, Vector2(r.size) * cell_size)
		if first:
			rect = local_rect
			first = false
		else:
			rect = rect.merge(local_rect)
	return rect

func get_world_rect() -> Rect2:
	var local := _get_local_bounds()
	return Rect2(local.position + global_position, local.size)
