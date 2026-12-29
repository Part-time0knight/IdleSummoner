class_name MergeService
extends RefCounted

## Три одинаковых вида одного ранга на поле или в свите. Мердж между боями.

signal merged(species_id: StringName, rank: int)

var _run: RunState
var _rules: OpenRules


func setup(run: RunState, rules: OpenRules) -> void:
	_run = run
	_rules = rules


func merge_groups() -> Array[Dictionary]:
	var buckets: Dictionary = {}
	for pet in _run.pets:
		var key := "%s:%d" % [String(pet.species_id), pet.rank]
		if not buckets.has(key):
			buckets[key] = []
		buckets[key].append(pet)
	var groups: Array[Dictionary] = []
	for key in buckets.keys():
		var list: Array = buckets[key]
		if list.size() >= 3:
			var first: PetInstance = list[0]
			if first.rank >= _rules.merge_max_rank:
				continue
			groups.append({
				"species_id": first.species_id,
				"rank": first.rank,
				"ids": _ids_of(list),
			})
	return groups


func can_merge_species(species_id: StringName, rank: int) -> bool:
	return _matching(species_id, rank).size() >= 3 and rank < _rules.merge_max_rank


func try_merge(species_id: StringName, rank: int) -> bool:
	var matches := _matching(species_id, rank)
	if matches.size() < 3 or rank >= _rules.merge_max_rank:
		return false
	var keeper: PetInstance = matches[0]
	var remove_ids: Array[int] = [matches[1].instance_id, matches[2].instance_id]
	keeper.rank = rank + 1
	var kept: Array[PetInstance] = []
	for pet in _run.pets:
		if pet.instance_id in remove_ids:
			continue
		kept.append(pet)
	_run.pets = kept
	if _run.pet_by_id(_run.selected_pet_id) == null:
		_run.selected_pet_id = keeper.instance_id
	_run.team_changed.emit()
	merged.emit(species_id, keeper.rank)
	return true


func _matching(species_id: StringName, rank: int) -> Array[PetInstance]:
	var result: Array[PetInstance] = []
	for pet in _run.pets:
		if pet.species_id == species_id and pet.rank == rank:
			result.append(pet)
	return result


func _ids_of(list: Array) -> Array[int]:
	var ids: Array[int] = []
	for pet in list:
		ids.append(pet.instance_id)
	return ids
