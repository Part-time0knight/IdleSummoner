class_name DoorChoiceViewModel
extends RefCounted

signal doors_changed

var _session: GameSession
var _fsm: GameFsm
var doors: Array[DoorDto] = []
var field_cards: Array[PetCardDto] = []
var retinue_cards: Array[PetCardDto] = []
var room_text: String = ""
var can_go_back: bool = false


func setup(session: GameSession, fsm: GameFsm) -> void:
	_session = session
	_fsm = fsm
	_session.state_dirty.connect(rebuild)


func rebuild() -> void:
	doors.clear()
	var room := _session.current_room()
	room_text = "Комната %d · двери" % room.room_number
	can_go_back = room.room_number > 1
	var entrance := DoorDto.new()
	entrance.is_entrance = true
	entrance.index = -1
	entrance.type_name = "Вход"
	doors.append(entrance)
	for i in room.choice_types.size():
		var door := DoorDto.new()
		door.index = i
		door.creature_type = room.choice_types[i]
		door.type_name = GameIds.type_display_name(door.creature_type)
		door.closed = room.closed_choice_index == i
		doors.append(door)
	field_cards.clear()
	retinue_cards.clear()
	for pet in _session.run.field_pets():
		field_cards.append(_card(pet))
	for pet in _session.run.retinue_pets():
		retinue_cards.append(_card(pet))
	doors_changed.emit()


func choose_door(index: int) -> void:
	_fsm.choose_door(index)


func go_back() -> void:
	_fsm.go_back()
	rebuild()


func to_field(instance_id: int) -> void:
	_fsm.move_to_field(instance_id)
	rebuild()


func to_retinue(instance_id: int) -> void:
	_fsm.move_to_retinue(instance_id)
	rebuild()


func merge_pet(species_id: StringName, rank: int) -> void:
	_fsm.try_merge(species_id, rank)
	rebuild()


func _card(pet: PetInstance) -> PetCardDto:
	var dto := PetCardDto.new()
	dto.instance_id = pet.instance_id
	dto.species_id = pet.species_id
	dto.rank = pet.rank
	dto.on_field = pet.on_field
	dto.ignores_charisma = pet.ignores_charisma
	var species := _session.catalog.pets.by_id(pet.species_id)
	if species != null:
		dto.display_name = species.display_name
		dto.sheet = species.art
		dto.type_name = GameIds.type_display_name(species.creature_type)
		dto.rarity_name = GameIds.rarity_display_name(species.rarity)
	dto.can_merge = _session.merge.can_merge_species(pet.species_id, pet.rank)
	dto.ability_text = _ability_text(species, pet.rank)
	return dto


func debug_grant_merge_copies() -> void:
	_fsm.debug_grant_merge_copies()
	rebuild()


func merge_icon() -> Texture2D:
	return _session.catalog.ui.merge_icon


func _ability_text(species: PetDef, rank: int) -> String:
	if species == null:
		return ""
	var names: PackedStringArray = []
	var count := clampi(rank, 1, species.abilities.size())
	for i in count:
		names.append(species.abilities[i].display_name)
	return ", ".join(names)
