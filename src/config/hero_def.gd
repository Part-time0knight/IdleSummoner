class_name HeroDef
extends Resource

@export var id: StringName = &""
@export var display_name: String = ""
@export var master_type: StringName = &""
@export var starter_pet_id: StringName = &""
@export var art: SpriteSheetRef
@export var grants_free_nonhuman_pet: bool = false
@export var entangle_on_attack: bool = false
@export var extra_attack_per_familiar: bool = false
