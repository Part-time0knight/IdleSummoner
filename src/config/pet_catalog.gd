class_name PetCatalog
extends Resource

@export var pets: Array[PetDef] = []


func by_id(pet_id: StringName) -> PetDef:
	for pet in pets:
		if pet != null and pet.id == pet_id:
			return pet
	return null


func of_type(creature_type: StringName) -> Array[PetDef]:
	var result: Array[PetDef] = []
	for pet in pets:
		if pet != null and pet.creature_type == creature_type:
			result.append(pet)
	return result


func of_type_and_rarity(creature_type: StringName, rarity: StringName) -> Array[PetDef]:
	var result: Array[PetDef] = []
	for pet in pets:
		if pet != null and pet.creature_type == creature_type and pet.rarity == rarity:
			result.append(pet)
	return result


func all_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for pet in pets:
		if pet != null:
			ids.append(pet.id)
	return ids
