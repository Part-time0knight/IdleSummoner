class_name TilemapJsonLoader
extends RefCounted

## Читает JSON редактора карт и проверяет формат idle-summoner-tilemap.

const FORMAT := "idle-summoner-tilemap"
const VERSION := 1
const TILE_SIZE := 16


func load_map(path: String) -> TilemapMapData:
	if path.is_empty() or not FileAccess.file_exists(path):
		push_error("Tilemap JSON не найден: %s" % path)
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Tilemap JSON не открыт: %s" % path)
		return null
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Tilemap JSON повреждён: %s" % path)
		return null
	return _from_dict(parsed as Dictionary, path)


func _from_dict(raw: Dictionary, path: String) -> TilemapMapData:
	if str(raw.get("format", "")) != FORMAT:
		push_error("Tilemap JSON: неверный format в %s" % path)
		return null
	if int(raw.get("version", 0)) != VERSION:
		push_error("Tilemap JSON: неверный version в %s" % path)
		return null
	if int(raw.get("tileSize", 0)) != TILE_SIZE:
		push_error("Tilemap JSON: tileSize должен быть 16 в %s" % path)
		return null
	if not raw.has("width") or not raw.has("height") or not raw.has("tileset") or not raw.has("layers"):
		push_error("Tilemap JSON: нет width/height/tileset/layers в %s" % path)
		return null
	var tileset_raw: Variant = raw["tileset"]
	if typeof(tileset_raw) != TYPE_DICTIONARY:
		push_error("Tilemap JSON: tileset не объект в %s" % path)
		return null
	var layers_raw: Variant = raw["layers"]
	if typeof(layers_raw) != TYPE_ARRAY:
		push_error("Tilemap JSON: layers не массив в %s" % path)
		return null
	var map := TilemapMapData.new()
	map.width = int(raw["width"])
	map.height = int(raw["height"])
	map.tile_size = TILE_SIZE
	map.godot_source_id = int((tileset_raw as Dictionary).get("godotSourceId", 0))
	if map.width <= 0 or map.height <= 0:
		push_error("Tilemap JSON: неверный размер карты в %s" % path)
		return null
	var expected_cells := map.width * map.height
	for layer_raw in layers_raw:
		if typeof(layer_raw) != TYPE_DICTIONARY:
			push_error("Tilemap JSON: слой не объект в %s" % path)
			return null
		var layer := _read_layer(layer_raw as Dictionary, expected_cells, path)
		if layer == null:
			return null
		map.layers.append(layer)
	map.layers.sort_custom(func(a: TilemapLayerData, b: TilemapLayerData) -> bool: return a.order < b.order)
	return map


func _read_layer(raw: Dictionary, expected_cells: int, path: String) -> TilemapLayerData:
	if not raw.has("cells") or typeof(raw["cells"]) != TYPE_ARRAY:
		push_error("Tilemap JSON: у слоя нет cells в %s" % path)
		return null
	var cells_raw: Array = raw["cells"]
	if cells_raw.size() != expected_cells:
		push_error("Tilemap JSON: слой %s содержит %d клеток, ожидалось %d" % [
			str(raw.get("id", "")),
			cells_raw.size(),
			expected_cells,
		])
		return null
	var layer := TilemapLayerData.new()
	layer.id = str(raw.get("id", "layer"))
	layer.display_name = str(raw.get("name", layer.id))
	layer.order = int(raw.get("order", 0))
	layer.visible = bool(raw.get("visible", true))
	for cell_raw in cells_raw:
		if typeof(cell_raw) != TYPE_DICTIONARY:
			push_error("Tilemap JSON: клетка не объект в %s" % path)
			return null
		var cell := _read_cell(cell_raw as Dictionary, path)
		if cell == null:
			return null
		layer.cells.append(cell)
	return layer


func _read_cell(raw: Dictionary, path: String) -> TilemapCellData:
	if not raw.has("x") or not raw.has("y"):
		push_error("Tilemap JSON: клетка без координат в %s" % path)
		return null
	var cell := TilemapCellData.new()
	cell.x = int(raw["x"])
	cell.y = int(raw["y"])
	cell.empty = bool(raw.get("empty", true))
	if cell.empty:
		return cell
	if raw.get("atlasX") == null or raw.get("atlasY") == null:
		push_error("Tilemap JSON: заполненная клетка (%d, %d) без atlas в %s" % [cell.x, cell.y, path])
		return null
	cell.atlas = Vector2i(int(raw["atlasX"]), int(raw["atlasY"]))
	return cell
