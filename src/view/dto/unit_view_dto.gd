class_name UnitViewDto
extends RefCounted

var unit_id: int = 0
var side: StringName = &""
var display_name: String = ""
var hp: float = 0.0
var max_hp: float = 1.0
var alive: bool = true
var is_summoner: bool = false
var species_id: StringName = &""
var sheet: SpriteSheetRef
var attack_style: StringName = &"melee"
var display_scale: float = 3.0
var pet_instance_id: int = 0
var is_player_hero: bool = false
var can_upgrade: bool = false
