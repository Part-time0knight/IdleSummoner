class_name DungeonRoomView
extends Node2D

## Рисует тайловую арену из JSON карты, анимированные факелы и флаги. Бой и ресурсы не считает.

var _config: DungeonRoomConfig
var _void_layer: TileMapLayer
var _room_root: Node2D
var _map_layers: Array[TileMapLayer] = []
var _room_origin: Vector2 = Vector2.ZERO
var _room_pixel_size: Vector2 = Vector2.ZERO


func setup(config: DungeonRoomConfig, viewport_size: Vector2) -> void:
	_config = config
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_void_layer = _make_layer("VoidLayer")
	_room_root = Node2D.new()
	_room_root.name = "RoomRoot"
	add_child(_room_root)
	if _config == null:
		return
	var tileset := _config.tileset
	if tileset == null:
		tileset = DungeonTilesetBuilder.from_atlas(
			_config.atlas,
			_config.tile_size,
			_config.atlas_columns,
			_config.atlas_rows
		)
	_void_layer.tile_set = tileset
	_paint_void(viewport_size)
	_paint_map(tileset)
	_room_pixel_size = _compute_room_pixel_size()
	_room_origin = Vector2(
		(viewport_size.x - _room_pixel_size.x) * 0.5,
		(viewport_size.y - _room_pixel_size.y) * 0.5
	)
	_room_root.position = _room_origin
	var scale_value := _config.display_scale
	_void_layer.scale = Vector2(scale_value, scale_value)
	_room_root.scale = Vector2(scale_value, scale_value)


func room_origin() -> Vector2:
	return _room_origin


func room_pixel_size() -> Vector2:
	return _room_pixel_size


func set_room_visible(on: bool) -> void:
	if _room_root != null:
		_room_root.visible = on


func _make_layer(layer_name: String, parent: Node = null) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.name = layer_name
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if parent == null:
		add_child(layer)
	else:
		parent.add_child(layer)
	return layer


func _paint_void(viewport_size: Vector2) -> void:
	_void_layer.clear()
	if _config == null or _config.void_tiles.is_empty():
		return
	var cell := Vector2(
		float(_config.tile_size.x) * _config.display_scale,
		float(_config.tile_size.y) * _config.display_scale
	)
	if cell.x <= 0.0 or cell.y <= 0.0:
		return
	var cols := int(ceil(viewport_size.x / cell.x)) + 1
	var rows := int(ceil(viewport_size.y / cell.y)) + 1
	for y in rows:
		for x in cols:
			_void_layer.set_cell(Vector2i(x, y), 0, _cycle(_config.void_tiles, x + y))


func _paint_map(tileset: TileSet) -> void:
	_clear_map_layers()
	if _config == null or _config.tilemap_map == null or tileset == null:
		return
	var map := _config.tilemap_map
	for layer_data in map.layers:
		var node_name := layer_data.id
		if node_name.is_empty():
			node_name = layer_data.display_name
		var layer := _make_layer(node_name, _room_root)
		layer.tile_set = tileset
		layer.visible = layer_data.visible
		_map_layers.append(layer)
		for cell in layer_data.cells:
			if cell.empty:
				continue
			var torch_frames := _torch_frames_for(cell.atlas)
			if not torch_frames.is_empty():
				_spawn_torch(layer, Vector2i(cell.x, cell.y), torch_frames)
				continue
			var flag_frames := _flag_frames_for(cell.atlas)
			if not flag_frames.is_empty():
				_spawn_flag(layer, Vector2i(cell.x, cell.y), flag_frames)
				continue
			layer.set_cell(
				Vector2i(cell.x, cell.y),
				map.godot_source_id,
				cell.atlas
			)


func _clear_map_layers() -> void:
	for layer in _map_layers:
		if layer != null and is_instance_valid(layer):
			layer.queue_free()
	_map_layers.clear()


func _torch_frames_for(atlas: Vector2i) -> Array[Texture2D]:
	var empty: Array[Texture2D] = []
	if _config == null:
		return empty
	if atlas == _config.front_torch_atlas:
		return _config.front_torch_frames
	if atlas == _config.side_torch_atlas:
		return _config.side_torch_frames
	return empty


func _flag_frames_for(atlas: Vector2i) -> Array[Texture2D]:
	var empty: Array[Texture2D] = []
	if _config == null:
		return empty
	if atlas == _config.flag_atlas:
		return _config.flag_frames
	return empty


func _spawn_torch(layer: TileMapLayer, cell: Vector2i, frames: Array[Texture2D]) -> void:
	var torch := TorchView.new()
	torch.name = "Torch_%d_%d" % [cell.x, cell.y]
	layer.add_child(torch)
	torch.setup_torch(frames, _config.torch_frame_seconds, cell, _config.tile_size)


func _spawn_flag(layer: TileMapLayer, cell: Vector2i, frames: Array[Texture2D]) -> void:
	var flag := TorchView.new()
	flag.name = "Flag_%d_%d" % [cell.x, cell.y]
	layer.add_child(flag)
	flag.setup_torch(frames, _config.flag_frame_seconds, cell, _config.tile_size)


func _compute_room_pixel_size() -> Vector2:
	if _config == null:
		return Vector2.ZERO
	var cells := _config.room_size
	if _config.tilemap_map != null:
		cells = Vector2i(_config.tilemap_map.width, _config.tilemap_map.height)
	return Vector2(
		float(cells.x * _config.tile_size.x) * _config.display_scale,
		float(cells.y * _config.tile_size.y) * _config.display_scale
	)


func _cycle(options: Array[Vector2i], index: int) -> Vector2i:
	if options.is_empty():
		return Vector2i.ZERO
	return options[absi(index) % options.size()]
