class_name CombatViewModel
extends RefCounted

signal hud_changed
signal units_changed
signal attack_played(attacker_id: int, target_id: int, ability_id: StringName)

var _session: GameSession
var _fsm: GameFsm
var gold_text: String = "0"
var room_text: String = "1"
var hp_text: String = ""
var bonus_text: String = ""
var summoner_rows: Array[UpgradeRowDto] = []
var pet_rows: Array[UpgradeRowDto] = []
var selected_pet_name: String = ""
var units: Array[UnitViewDto] = []


func setup(session: GameSession, fsm: GameFsm) -> void:
	_session = session
	_fsm = fsm
	_session.state_dirty.connect(refresh)
	_session.combat.combat_started.connect(_on_combat_started)
	_session.combat.unit_spawned.connect(_on_unit_spawned)
	_session.combat.unit_attacked.connect(_on_attacked)
	refresh()


func refresh() -> void:
	gold_text = str(_session.run.gold)
	var room := _session.run.current_room
	var boss := room in _session.catalog.rooms.boss_rooms
	room_text = "Комната %d%s" % [room, " · БОСС" if boss else ""]
	var summoner := _session.upgrades.summoner_stats()
	hp_text = "ГГ HP %.0f  Хар %d/%d" % [summoner.max_hp, _session.team.field_slots_used(), _session.team.charisma_limit()]
	var bonuses := _session.bonuses.player_bonuses()
	bonus_text = "Спутник %d  Хаос %d  Единство %d" % [bonuses.companion, bonuses.nature_chaos, bonuses.unity]
	summoner_rows = _rows_for_summoner()
	pet_rows = _rows_for_selected_pet()
	_rebuild_units()
	hud_changed.emit()


func upgrade_summoner(stat_id: StringName) -> void:
	_fsm.upgrade_summoner(stat_id)
	refresh()


func upgrade_pet(stat_id: StringName) -> void:
	_fsm.upgrade_pet(_session.run.selected_pet_id, stat_id)
	refresh()


func select_pet(instance_id: int) -> void:
	_fsm.select_pet(instance_id)
	refresh()


func debug_skip() -> void:
	_fsm.debug_skip_fight()


func debug_death() -> void:
	_fsm.debug_force_death()


func debug_to_10() -> void:
	_fsm.debug_skip_to_room(10)


func field_pet_cards() -> Array[PetCardDto]:
	var cards: Array[PetCardDto] = []
	for pet in _session.run.field_pets():
		cards.append(_pet_card(pet))
	return cards


func _on_combat_started() -> void:
	refresh()
	units_changed.emit()


func _on_unit_spawned(_unit: UnitFacade) -> void:
	_rebuild_units()
	units_changed.emit()


func _on_attacked(attacker_id: int, target_id: int, ability_id: StringName, _damage: float, _crit: bool) -> void:
	gold_text = str(_session.run.gold)
	_rebuild_units()
	attack_played.emit(attacker_id, target_id, ability_id)
	hud_changed.emit()


func attack_style_for(unit_id: int, ability_id: StringName) -> StringName:
	for unit in _session.combat.all_units():
		if unit.unit_id != unit_id:
			continue
		for ability in unit.abilities:
			if ability.id == ability_id and ability.uses_magic:
				if unit.species_id == &"mage" or unit.species_id == &"dragon":
					return &"fire"
				return &"fairy"
		var sheet := _sheet_for(unit)
		if sheet != null:
			return sheet.attack_style
	return &"melee"


func ui_art() -> UiArtConfig:
	return _session.catalog.ui


func _rebuild_units() -> void:
	units.clear()
	for unit in _session.combat.all_units():
		var dto := UnitViewDto.new()
		dto.unit_id = unit.unit_id
		dto.side = unit.side
		dto.display_name = unit.display_name
		dto.hp = unit.hp
		dto.max_hp = unit.stats.max_hp if unit.stats else 1.0
		dto.alive = unit.alive
		dto.is_summoner = unit.is_summoner
		dto.species_id = unit.species_id
		dto.sheet = _sheet_for(unit)
		dto.attack_style = dto.sheet.attack_style if dto.sheet != null else &"melee"
		var base_scale := _session.catalog.ui.unit_display_scale
		if dto.sheet != null and dto.sheet.display_scale > 0.0:
			dto.display_scale = dto.sheet.display_scale
		else:
			dto.display_scale = base_scale
		units.append(dto)


func _sheet_for(unit: UnitFacade) -> SpriteSheetRef:
	if unit.is_player_hero:
		var hero := _session.run.hero_def()
		return hero.art if hero else null
	var pet := _session.catalog.pets.by_id(unit.species_id)
	if pet != null:
		return pet.art
	return null


func _rows_for_summoner() -> Array[UpgradeRowDto]:
	var rows: Array[UpgradeRowDto] = []
	var stats := _session.upgrades.summoner_stats()
	for stat_id in GameIds.all_upgrade_stats(true):
		rows.append(_row(stat_id, stats.value_of(stat_id), _session.upgrades.price_for_summoner(stat_id)))
	return rows


func _rows_for_selected_pet() -> Array[UpgradeRowDto]:
	var rows: Array[UpgradeRowDto] = []
	var pet := _session.run.pet_by_id(_session.run.selected_pet_id)
	if pet == null:
		selected_pet_name = "Пет не выбран"
		return rows
	var species := _session.catalog.pets.by_id(pet.species_id)
	selected_pet_name = "%s r%d" % [species.display_name if species else String(pet.species_id), pet.rank]
	var stats := _session.upgrades.pet_stats(pet)
	for stat_id in GameIds.all_upgrade_stats(false):
		rows.append(_row(stat_id, stats.value_of(stat_id), _session.upgrades.price_for_pet(pet, stat_id)))
	return rows


func _row(stat_id: StringName, value: float, price: int) -> UpgradeRowDto:
	var dto := UpgradeRowDto.new()
	dto.stat_id = stat_id
	dto.display_name = GameIds.stat_display_name(stat_id)
	if stat_id == GameIds.STAT_CRIT_CHANCE:
		dto.value_text = "%d%%" % int(round(value))
	elif stat_id == GameIds.STAT_CHARISMA or stat_id == GameIds.STAT_HP:
		dto.value_text = "%d" % int(round(value))
	else:
		dto.value_text = str(snapped(value, 0.01))
	dto.price = price
	dto.can_afford = _session.gold.can_afford(price)
	return dto


func _pet_card(pet: PetInstance) -> PetCardDto:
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


func _ability_text(species: PetDef, rank: int) -> String:
	if species == null:
		return ""
	var names: PackedStringArray = []
	var count := clampi(rank, 1, species.abilities.size())
	for i in count:
		names.append(species.abilities[i].display_name)
	return ", ".join(names)
