class_name SpriteSheetRef
extends Resource

## Ссылка на спрайтшит персонажа. Конфиг хранит пути, вью читает текстуры.

@export var id: StringName = &""
@export var display_name: String = ""
@export var sheet_outline: Texture2D
@export var sheet_plain: Texture2D
@export var cell_size: Vector2i = Vector2i(32, 32)
@export var idle_row: int = 0
@export var attack_row: int = 3
@export var death_row: int = -1
@export var projectile_sheet: Texture2D
@export var projectile_cell: Vector2i = Vector2i(16, 16)
@export var display_scale: float = 0.0
@export var attack_style: StringName = &"melee"
@export var min_frame_pixels: int = 8


func default_sheet() -> Texture2D:
	if sheet_outline != null:
		return sheet_outline
	return sheet_plain


func resolved_death_row() -> int:
	if death_row >= 0:
		return death_row
	var sheet := default_sheet()
	if sheet == null or cell_size.y <= 0:
		return 0
	return maxi(0, int(sheet.get_height() / float(cell_size.y)) - 1)
