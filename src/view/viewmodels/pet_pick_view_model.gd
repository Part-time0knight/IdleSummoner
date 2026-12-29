class_name PetPickViewModel
extends RefCounted

signal list_changed

var _session: GameSession
var _fsm: GameFsm
var options: Array[PetCardDto] = []


func setup(session: GameSession, fsm: GameFsm) -> void:
	_session = session
	_fsm = fsm


func rebuild() -> void:
	options.clear()
	var index := 0
	for species_id in _session.run.pending_pick_species:
		var dto := PetCardDto.new()
		dto.instance_id = index
		dto.species_id = species_id
		var species := _session.catalog.pets.by_id(species_id)
		if species != null:
			dto.display_name = species.display_name
			dto.sheet = species.art
			dto.type_name = GameIds.type_display_name(species.creature_type)
			dto.rarity_name = GameIds.rarity_display_name(species.rarity)
		options.append(dto)
		index += 1
	list_changed.emit()


func pick(species_id: StringName) -> void:
	_fsm.pick_pet(species_id)
