class_name HeroSelectViewModel
extends RefCounted

signal cards_changed

var _session: GameSession
var _fsm: GameFsm
var cards: Array[HeroCardDto] = []


func setup(session: GameSession, fsm: GameFsm) -> void:
	_session = session
	_fsm = fsm
	rebuild()


func rebuild() -> void:
	cards.clear()
	for hero in _session.catalog.heroes.heroes:
		var dto := HeroCardDto.new()
		dto.hero_id = hero.id
		dto.display_name = hero.display_name
		dto.master_type_name = GameIds.type_display_name(hero.master_type)
		var starter := _session.catalog.pets.by_id(hero.starter_pet_id)
		dto.starter_pet_name = starter.display_name if starter else String(hero.starter_pet_id)
		dto.sheet = hero.art
		cards.append(dto)
	cards_changed.emit()


func pick_hero(hero_id: StringName) -> void:
	_fsm.pick_hero(hero_id)
