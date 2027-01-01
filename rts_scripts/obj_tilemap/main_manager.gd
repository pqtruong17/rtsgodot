extends RefCounted
# meta default
## enums
## const
## public vars
## private vars
## onready vars
# obj_ for node references
## built-in overide methods
## public methods
## public methods
static func get_tile_location(tilemap: TileMapLayer, object_position: Vector2) -> Vector2i:
	var local_position: Vector2 = tilemap.to_local(object_position)
	var cell: Vector2i = tilemap.local_to_map(local_position)
	return cell

static func get_tiles_in_rect(tilemap: TileMapLayer, rect: Rect2) -> Array[Vector2i]:
	var start = tilemap.local_to_map(rect.position)
	var end = tilemap.local_to_map(rect.end - Vector2.ONE)
	var tiles: Array[Vector2i] = []
	for y in range(start.y, end.y + 1):
		for x in range(start.x, end.x + 1):
			tiles.append(Vector2i(x, y))
	return tiles
	
## public methods	
static func get_neighboors(cell_position: Vector2i, radius) -> Array:
	# Check the r^2 neighboring tiles
	var neighbors: Array[Vector2i] = [cell_position]
	for dx in range(-radius,radius+1):
		for dy in range(-radius, radius+1):
			if dx == 0 and dy == 0:
				continue
			var neighbor = cell_position + Vector2i(dx, dy)
			neighbors.append(neighbor)
	return neighbors
	
static func create_tree(mouse_position: Vector2) -> Node2D:
	var layer = Scripts.DATABASE.DATABASE_RESOURCES[Scripts.PREFAB_LIST.RESOURCE_TREE][Scripts.OBJDATA.TILEMAPLAYERS]
	var mouse_cell: Vector2i = Scripts.TILE_MANAGER.get_tile_location(layer, mouse_position)
	const TREE_SCENE = preload("res://rts_systems/rts_objects/resources/tree.tscn")
	var tree = TREE_SCENE.instantiate()
	tree.global_position = mouse_position
	Scripts.DATA_MANAGER.set_data_value(tree, Scripts.OBJDATA.RTS_OBJ_TYPE, Scripts.PREFAB_LIST.RESOURCE_TREE)
	var amount = Scripts.DATABASE.DATABASE_RESOURCES[Scripts.PREFAB_LIST.RESOURCE_TREE][Scripts.OBJDATA.GATHERED_AMOUNT]
	Scripts.DATA_MANAGER.set_data_value(tree, Scripts.OBJDATA.GATHERED_AMOUNT, amount)
	Scripts.DATA_MANAGER.set_data_value(tree, Scripts.OBJDATA.TILE_POSIITONS, mouse_cell)
	Scripts.DATA_MANAGER.set_data_value(tree, Scripts.OBJDATA.OBJ_STATE, Scripts.STATE_LIST.IDLE)
	return tree
	
static func register_object(tile_pos: Vector2i, unit: Node2D, object_on_tiles: Dictionary):
	if not object_on_tiles.has(tile_pos):
		object_on_tiles[tile_pos] = []
		
	if unit == null:
		return

	object_on_tiles[tile_pos].append(unit)
	
static func unregister_object(tile_pos: Vector2i, unit: Node2D,  object_on_tiles: Dictionary):
	if not object_on_tiles.has(tile_pos):
		return

	object_on_tiles[tile_pos].clear()
	# Scripts.DATA_MANAGER.set_data_value(unit, Scripts.OBJDATA.OBJ_TARGET, unit)
	
	if object_on_tiles[tile_pos].is_empty():
		object_on_tiles.erase(tile_pos)
## private methods
