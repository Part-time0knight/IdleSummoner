class_name PetDef
extends Resource

## Вид пета: тип, редкость, три способности, спрайт.

@export var id: StringName = &""
@export var display_name: String = ""
@export var creature_type: StringName = &""
@export var rarity: StringName = &""
@export var abilities: Array[PetAbilityDef] = []
@export var art: SpriteSheetRef
@export var ignores_charisma: bool = false
