class_name RoomData
extends RefCounted

## Сгенерированная комната: доминирующий тип, состав врага, двери.

var room_number: int = 1
var dominant_type: StringName = &""
var is_boss: bool = false
var enemy_summoner_species: StringName = &""
var enemy_summoner_rarity: StringName = &""
var enemy_pet_species: Array[StringName] = []
var enemy_pet_rarities: Array[StringName] = []
var choice_types: Array[StringName] = []
var closed_choice_index: int = -1
var generated: bool = false
var cleared: bool = false
