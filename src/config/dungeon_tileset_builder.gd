class_name DungeonTilesetBuilder
extends RefCounted

## Собирает TileSet из атласа по сетке tile_size. Числа приходят из конфига.


static func from_atlas(atlas: Texture2D, tile_size: Vector2i, columns: int, rows: int) -> TileSet:
	var tileset := TileSet.new()
	if atlas == null or tile_size.x <= 0 or tile_size.y <= 0:
		return tileset
	tileset.tile_size = tile_size
	var source := TileSetAtlasSource.new()
	source.texture = atlas
	source.texture_region_size = tile_size
	var cols := columns
	var row_count := rows
	if cols <= 0:
		cols = int(atlas.get_width() / float(tile_size.x))
	if row_count <= 0:
		row_count = int(atlas.get_height() / float(tile_size.y))
	for y in row_count:
		for x in cols:
			source.create_tile(Vector2i(x, y))
	tileset.add_source(source, 0)
	return tileset
