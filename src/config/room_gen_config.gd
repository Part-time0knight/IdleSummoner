class_name RoomGenConfig
extends Resource

@export var total_rooms: int = 50
@export var boss_rooms: Array[int] = [10, 20, 30, 40, 50]
@export var early_common_chance: float = 0.75
@export var early_rare_chance: float = 0.20
@export var early_legendary_chance: float = 0.05
@export var late_common_chance: float = 0.50
@export var late_rare_chance: float = 0.40
@export var late_legendary_chance: float = 0.10
@export var late_rarity_from_room: int = 11
@export var doors_per_room: int = 4
@export var choice_doors: int = 3
