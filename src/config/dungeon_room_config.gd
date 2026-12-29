class_name DungeonRoomConfig
extends Resource

## Раскладка тайловой арены: атлас, TileSet, JSON карты и экранные якоря.

@export var atlas: Texture2D
@export var tileset: TileSet
@export var room_scene: PackedScene
@export var map_json_path: String = "res://data/maps/map-19x10.json"
@export var tile_size: Vector2i = Vector2i(16, 16)
@export var display_scale: float = 3.0
@export var atlas_columns: int = 10
@export var atlas_rows: int = 10
@export var room_origin: Vector2 = Vector2(24, 118)
@export var room_size: Vector2i = Vector2i(19, 10)
@export var north_face_rows: int = 1
@export var south_wall_rows: int = 1
@export var floor_pattern_size: Vector2i = Vector2i(4, 3)
@export var void_tiles: Array[Vector2i] = []
@export var floor_tiles: Array[Vector2i] = []
@export var wall_top_tiles: Array[Vector2i] = []
@export var wall_north_face_tiles: Array[Vector2i] = []
@export var wall_left_tiles: Array[Vector2i] = []
@export var wall_right_tiles: Array[Vector2i] = []
@export var wall_south_tiles: Array[Vector2i] = []
@export var corner_tl: Vector2i = Vector2i(0, 0)
@export var corner_tr: Vector2i = Vector2i(5, 0)
@export var corner_south_left: Vector2i = Vector2i(0, 4)
@export var corner_south_right: Vector2i = Vector2i(5, 4)
@export var field_row_y: float = 598.0
@export var upgrade_panel_pos: Vector2 = Vector2(900, 8)
@export var upgrade_panel_size: Vector2 = Vector2(368, 700)
@export var front_torch_atlas: Vector2i = Vector2i(0, 9)
@export var side_torch_atlas: Vector2i = Vector2i(1, 9)
@export var front_torch_frames: Array[Texture2D] = []
@export var side_torch_frames: Array[Texture2D] = []
@export var torch_frame_seconds: float = 0.12
@export var flag_atlas: Vector2i = Vector2i(4, 7)
@export var flag_frames: Array[Texture2D] = []
@export var flag_frame_seconds: float = 0.12
var tilemap_map: TilemapMapData
