class_name SpriteSheetSlicer
extends RefCounted

## Нарезка спрайтшита по сетке. Кадры idle/attack/death — ряды конфига.


static func frames(sheet: SpriteSheetRef, row: int) -> Array[AtlasTexture]:
	var result: Array[AtlasTexture] = []
	if sheet == null:
		return result
	var texture := sheet.default_sheet()
	if texture == null:
		return result
	var cell := sheet.cell_size
	if cell.x <= 0 or cell.y <= 0:
		return result
	var cols := int(texture.get_width() / float(cell.x))
	var rows := int(texture.get_height() / float(cell.y))
	var use_row := clampi(row, 0, maxi(0, rows - 1))
	for col in cols:
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(col * cell.x, use_row * cell.y, cell.x, cell.y)
		if _region_is_readable(texture, atlas.region, sheet.min_frame_pixels):
			result.append(atlas)
		elif result.is_empty():
			continue
		else:
			break
	if result.is_empty():
		for col in cols:
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(col * cell.x, use_row * cell.y, cell.x, cell.y)
			if _region_has_pixels(texture, atlas.region):
				result.append(atlas)
	if result.is_empty():
		var fallback := AtlasTexture.new()
		fallback.atlas = texture
		fallback.region = Rect2(0, 0, mini(cell.x, texture.get_width()), mini(cell.y, texture.get_height()))
		result.append(fallback)
	return result


static func idle_frames(sheet: SpriteSheetRef) -> Array[AtlasTexture]:
	return frames(sheet, sheet.idle_row if sheet else 0)


static func attack_frames(sheet: SpriteSheetRef) -> Array[AtlasTexture]:
	if sheet == null:
		return []
	return frames(sheet, sheet.attack_row)


static func death_frames(sheet: SpriteSheetRef) -> Array[AtlasTexture]:
	if sheet == null:
		return []
	return frames(sheet, sheet.resolved_death_row())


static func first_frame(sheet: SpriteSheetRef) -> Texture2D:
	var idle := idle_frames(sheet)
	if idle.is_empty():
		return sheet.default_sheet() if sheet else null
	return idle[0]


static func opaque_bounds(texture: Texture2D) -> Rect2i:
	if texture == null:
		return Rect2i()
	var image: Image = null
	var origin := Vector2i.ZERO
	var size := Vector2i(texture.get_width(), texture.get_height())
	if texture is AtlasTexture:
		var atlas_tex := texture as AtlasTexture
		if atlas_tex.atlas != null:
			image = atlas_tex.atlas.get_image()
			origin = Vector2i(int(atlas_tex.region.position.x), int(atlas_tex.region.position.y))
			size = Vector2i(int(atlas_tex.region.size.x), int(atlas_tex.region.size.y))
	if image == null:
		image = texture.get_image()
		origin = Vector2i.ZERO
		if image != null:
			size = Vector2i(image.get_width(), image.get_height())
	if image == null or size.x <= 0 or size.y <= 0:
		return Rect2i()
	var min_x := size.x
	var min_y := size.y
	var max_x := -1
	var max_y := -1
	var x1 := mini(image.get_width(), origin.x + size.x)
	var y1 := mini(image.get_height(), origin.y + size.y)
	for y in range(origin.y, y1):
		for x in range(origin.x, x1):
			if image.get_pixel(x, y).a > 0.1:
				min_x = mini(min_x, x - origin.x)
				min_y = mini(min_y, y - origin.y)
				max_x = maxi(max_x, x - origin.x)
				max_y = maxi(max_y, y - origin.y)
	if max_x < min_x or max_y < min_y:
		return Rect2i()
	return Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1)


static func sheet_frames(texture: Texture2D, cell: Vector2i, row: int = 0) -> Array[AtlasTexture]:
	var result: Array[AtlasTexture] = []
	if texture == null or cell.x <= 0 or cell.y <= 0:
		return result
	var cols := int(texture.get_width() / float(cell.x))
	var rows := int(texture.get_height() / float(cell.y))
	var use_row := clampi(row, 0, maxi(0, rows - 1))
	for col in cols:
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(col * cell.x, use_row * cell.y, cell.x, cell.y)
		if _region_is_readable(texture, atlas.region, 2):
			result.append(atlas)
		elif not result.is_empty():
			break
	return result


static func _region_has_pixels(texture: Texture2D, region: Rect2) -> bool:
	return _region_is_readable(texture, region, 1)


static func _region_is_readable(texture: Texture2D, region: Rect2, min_span: int) -> bool:
	var image := texture.get_image()
	if image == null:
		return true
	var x0 := int(region.position.x)
	var y0 := int(region.position.y)
	var x1 := mini(image.get_width(), x0 + int(region.size.x))
	var y1 := mini(image.get_height(), y0 + int(region.size.y))
	var min_x := x1
	var min_y := y1
	var max_x := x0
	var max_y := y0
	var found := false
	for y in range(y0, y1):
		for x in range(x0, x1):
			if image.get_pixel(x, y).a > 0.1:
				found = true
				min_x = mini(min_x, x)
				min_y = mini(min_y, y)
				max_x = maxi(max_x, x)
				max_y = maxi(max_y, y)
	if not found:
		return false
	var span := maxi(max_x - min_x + 1, max_y - min_y + 1)
	return span >= min_span
