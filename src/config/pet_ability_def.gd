class_name PetAbilityDef
extends Resource

## Способность вида. Пустое описание в GDD здесь = basic.

@export var id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""
@export var kind: StringName = &"basic"
@export var uses_magic: bool = false
@export var can_crit: bool = true
@export var effect_id: StringName = &""
