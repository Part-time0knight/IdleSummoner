class_name TeamService
extends RefCounted

## Поле и свита. Харизма — лимит поля. Смена между боями.

signal team_changed

var _run: RunState
var _upgrades: StatUpgradeService
var _catalog: GameCatalog
var _rules: OpenRules


func setup(run: RunState, upgrades: StatUpgradeService, catalog: GameCatalog) -> void:
	_run = run
	_upgrades = upgrades
	_catalog = catalog
	_rules = catalog.open_rules
	_run.team_changed.connect(func() -> void: team_changed.emit())


func charisma_limit() -> int:
	return _upgrades.summoner_stats().charisma


func field_slots_used() -> int:
	var used := 0
	for pet in _run.pets:
		if pet.on_field and not pet.ignores_charisma:
			used += 1
	return used


func has_free_slot() -> bool:
	return field_slots_used() < charisma_limit()


func grant_starter_team() -> void:
	var hero := _run.hero_def()
	if hero == null:
		return
	_add_pet(hero.starter_pet_id, _rules.starter_pets_start_on_field, false)
	if hero.grants_free_nonhuman_pet:
		var free_id := _random_nonhuman_species()
		_add_pet(free_id, true, true)
	_run.team_changed.emit()


func add_picked_pet(species_id: StringName) -> PetInstance:
	var pet := _add_pet(species_id, has_free_slot(), false)
	_run.team_changed.emit()
	return pet


func try_move_to_field(instance_id: int) -> bool:
	var pet := _run.pet_by_id(instance_id)
	if pet == null or pet.on_field:
		return false
	if not pet.ignores_charisma and not has_free_slot():
		return false
	pet.on_field = true
	_run.team_changed.emit()
	return true


func try_move_to_retinue(instance_id: int) -> bool:
	var pet := _run.pet_by_id(instance_id)
	if pet == null or not pet.on_field:
		return false
	pet.on_field = false
	_run.team_changed.emit()
	return true


func try_swap(field_id: int, retinue_id: int) -> bool:
	var field_pet := _run.pet_by_id(field_id)
	var retinue_pet := _run.pet_by_id(retinue_id)
	if field_pet == null or retinue_pet == null:
		return false
	if not field_pet.on_field or retinue_pet.on_field:
		return false
	field_pet.on_field = false
	retinue_pet.on_field = true
	if not retinue_pet.ignores_charisma and field_slots_used() > charisma_limit():
		field_pet.on_field = true
		retinue_pet.on_field = false
		return false
	_run.team_changed.emit()
	return true


func debug_ensure_copies(species_id: StringName, copies: int) -> void:
	var have := 0
	for pet in _run.pets:
		if pet.species_id == species_id and pet.rank == 1:
			have += 1
	while have < copies:
		_add_pet(species_id, has_free_slot(), false)
		have += 1
	_run.team_changed.emit()


func _add_pet(species_id: StringName, on_field: bool, ignores_charisma: bool) -> PetInstance:
	var pet := PetInstance.new()
	pet.instance_id = _run.next_pet_id
	_run.next_pet_id += 1
	pet.species_id = species_id
	pet.rank = 1
	pet.on_field = on_field
	pet.ignores_charisma = ignores_charisma
	_run.pets.append(pet)
	if _run.selected_pet_id == 0:
		_run.selected_pet_id = pet.instance_id
	return pet


func _random_nonhuman_species() -> StringName:
	var pool: Array[PetDef] = []
	for pet in _catalog.pets.pets:
		if pet != null and pet.creature_type != GameIds.TYPE_HUMAN:
			pool.append(pet)
	if pool.is_empty():
		return &"fox"
	return pool[randi() % pool.size()].id
