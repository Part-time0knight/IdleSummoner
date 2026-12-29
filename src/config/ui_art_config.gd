class_name UiArtConfig
extends Resource

@export var font: Font
@export var window_texture: Texture2D
@export var button_texture: Texture2D
@export var bar_bg: Texture2D
@export var bar_fill: Texture2D
@export var tileset: Texture2D
@export var dungeon_room: DungeonRoomConfig
@export var door_texture: Texture2D
@export var arrow_texture: Texture2D
@export var merge_icon: Texture2D
@export var projectile_human: Texture2D
@export var projectile_fairy: Texture2D
@export var projectile_fire: Texture2D
@export var window_margin: int = 8
@export var unit_display_scale: float = 3.0
@export var portrait_scale_hint: float = 3.0
@export var projectile_scale: float = 2.5
@export var projectile_speed: float = 420.0
@export var projectile_human_cell: Vector2i = Vector2i(16, 16)
@export var projectile_fairy_cell: Vector2i = Vector2i(16, 16)
@export var projectile_fire_cell: Vector2i = Vector2i(32, 32)
@export var melee_lunge_pixels: float = 10.0
