class_name CombatViewModel
extends RefCounted

signal hud_changed
signal units_changed
signal attack_played(attacker_id: int, target_id: int, ability_id: StringName)

var _session: GameSession
var _fsm: GameFsm
var gold_text: String = "0"
var gold_income: bool = false
var room_text: String = "1"
var hp_text: String = ""
var hp_current_text: String = ""
var summoner_hp: float = 0.0
var summoner_max_hp: float = 1.0
var charisma_text: String = ""
var selected_pet_id: int = 0
var fairy_levels: int = 0
var familiar_levels: int = 0
var human_levels: int = 0
var type_bonus_total: int = 0
var companion_levels: int = 0
var nature_chaos_levels: int = 0
var unity_levels: int = 0
var type_bonus_tooltip: String = ""
var _gold_seen: bool = false
var _last_gold: int = 0
var summoner_rows: Array[UpgradeRowDto] = []
var pet_rows: Array[UpgradeRowDto] = []
var charisma_offer: UpgradeRowDto = null
var selected_pet_name: String = ""
var units: Array[UnitViewDto] = []
var upgrade_is_summoner: bool = true
var upgrade_title: String = ""
var upgrade_star_count: int = 0
var upgrade_rows: Array[UpgradeRowDto] = []
var retinue_cards: Array[PetCardDto] = []
var can_manage_team: bool = false
var retinue_hint: String = ""


func setup(session: GameSession, fsm: GameFsm) -> void:
	_session = session
	_fsm = fsm
	_session.state_dirty.connect(refresh)
	_session.combat.combat_started.connect(_on_combat_started)
	_session.combat.unit_spawned.connect(_on_unit_spawned)
	_session.combat.unit_attacked.connect(_on_attacked)
	refresh()


func refresh() -> void:
	_sync_gold()
	var room := _session.run.current_room
	var boss := room in _session.catalog.rooms.boss_rooms
	room_text = "Комната %d%s" % [room, " · БОСС" if boss else ""]
	var summoner := _session.upgrades.summoner_stats()
	summoner_max_hp = summoner.max_hp
	summoner_hp = summoner.max_hp
	var live := _player_summoner()
	if live != null:
		summoner_hp = live.hp
		if live.stats != null:
			summoner_max_hp = live.stats.max_hp
	hp_text = "%.0f/%.0f" % [summoner_hp, summoner_max_hp]
	hp_current_text = "%.0f" % summoner_hp
	charisma_text = "Хар %d/%d" % [_session.team.field_slots_used(), _session.team.charisma_limit()]
	selected_pet_id = _session.run.selected_pet_id
	var bonuses := _session.bonuses.player_bonuses()
	fairy_levels = int(bonuses.get("fairies", 0))
	familiar_levels = int(bonuses.get("familiars", 0))
	human_levels = int(bonuses.get("humans", 0))
	type_bonus_total = fairy_levels + familiar_levels + human_levels
	companion_levels = int(bonuses.get("companion", 0))
	nature_chaos_levels = int(bonuses.get("nature_chaos", 0))
	unity_levels = int(bonuses.get("unity", 0))
	type_bonus_tooltip = _type_bonus_tooltip_text()
	summoner_rows = _rows_for_summoner()
	charisma_offer = _charisma_offer()
	pet_rows = _rows_for_selected_pet()
	_rebuild_upgrade_overlay()
	_rebuild_retinue()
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
	upgrade_is_summoner = false
	refresh()


func open_summoner_upgrade() -> void:
	upgrade_is_summoner = true
	refresh()


func place_from_retinue(instance_id: int) -> bool:
	var moved := _fsm.move_to_field(instance_id)
	refresh()
	return moved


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


func team_slots() -> Array[TeamSlotDto]:
	var slots: Array[TeamSlotDto] = []
	var summoner := TeamSlotDto.new()
	summoner.occupied = true
	summoner.is_summoner = true
	summoner.instance_id = 0
	summoner.selected = upgrade_is_summoner
	summoner.star_count = 0
	summoner.can_upgrade = _session.upgrades.summoner_has_affordable_upgrade()
	var hero := _session.run.hero_def()
	if hero != null:
		summoner.sheet = hero.art
	slots.append(summoner)
	for pet in _session.run.field_pets():
		var slot := TeamSlotDto.new()
		slot.occupied = true
		slot.instance_id = pet.instance_id
		slot.selected = (not upgrade_is_summoner) and pet.instance_id == _session.run.selected_pet_id
		slot.star_count = clampi(pet.rank, 1, 3)
		slot.can_upgrade = _session.upgrades.pet_has_affordable_upgrade(pet)
		var species := _session.catalog.pets.by_id(pet.species_id)
		if species != null:
			slot.sheet = species.art
		slots.append(slot)
	var empty_count := maxi(0, _session.team.charisma_limit() - _session.team.field_slots_used())
	for _i in empty_count:
		var empty := TeamSlotDto.new()
		empty.show_plus = true
		slots.append(empty)
	return slots


func _on_combat_started() -> void:
	refresh()
	units_changed.emit()


func _on_unit_spawned(_unit: UnitFacade) -> void:
	_rebuild_units()
	units_changed.emit()


func _on_attacked(attacker_id: int, target_id: int, ability_id: StringName, _damage: float, _crit: bool) -> void:
	_sync_gold()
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


func _type_bonus_tooltip_text() -> String:
	var rules := _session.catalog.open_rules
	var companion_pct := int(round(rules.companion_damage_per_level * 100.0))
	var nature_pct := int(round(rules.nature_chaos_magic_per_level * 100.0))
	var lines: PackedStringArray = ["Бонусы типа"]
	var has_types := false
	if fairy_levels > 0:
		has_types = true
		lines.append("")
		lines.append("%s: %d" % [GameIds.type_display_name(GameIds.TYPE_FAIRY), fairy_levels])
		lines.append("Хаос природы: %d" % nature_chaos_levels)
		lines.append("%d%% к силе магии ГГ и петов за уровень." % nature_pct)
	if familiar_levels > 0:
		has_types = true
		lines.append("")
		lines.append("%s: %d" % [GameIds.type_display_name(GameIds.TYPE_FAMILIAR), familiar_levels])
		lines.append("Спутник: %d" % companion_levels)
		lines.append("%d%% к урону ГГ за уровень." % companion_pct)
	if human_levels > 0:
		has_types = true
		lines.append("")
		lines.append("%s: %d" % [GameIds.type_display_name(GameIds.TYPE_HUMAN), human_levels])
		lines.append("Единство: %d" % unity_levels)
		lines.append("За каждые два уникальных человека дают +1 к уровню самого сильного эффекта типа, кроме «Единства».")
	if not has_types:
		lines.append("")
		lines.append("Нет бонусов типа.")
	return "\n".join(lines)


func _sync_gold() -> void:
	var gold := _session.run.gold
	gold_income = _gold_seen and gold > _last_gold
	_last_gold = gold
	_gold_seen = true
	gold_text = str(gold)


func _player_summoner() -> UnitFacade:
	for unit in _session.combat.all_units():
		if unit.side == GameIds.SIDE_PLAYER and unit.is_summoner:
			return unit
	return null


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
		dto.is_player_hero = unit.is_player_hero
		dto.pet_instance_id = unit.pet_instance_id
		dto.species_id = unit.species_id
		dto.can_upgrade = _unit_can_upgrade(unit)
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


func _unit_can_upgrade(unit: UnitFacade) -> bool:
	if unit.side != GameIds.SIDE_PLAYER or not unit.alive:
		return false
	if unit.is_summoner:
		return _session.upgrades.summoner_has_affordable_upgrade()
	var pet := _session.run.pet_by_id(unit.pet_instance_id)
	return _session.upgrades.pet_has_affordable_upgrade(pet)


func _rebuild_upgrade_overlay() -> void:
	if upgrade_is_summoner:
		var hero := _session.run.hero_def()
		upgrade_title = hero.display_name if hero != null else "Саммонер"
		upgrade_star_count = 0
		upgrade_rows = summoner_rows
		return
	upgrade_title = selected_pet_name
	var pet := _session.run.pet_by_id(_session.run.selected_pet_id)
	upgrade_star_count = clampi(pet.rank, 1, 3) if pet != null else 0
	upgrade_rows = pet_rows


func _rebuild_retinue() -> void:
	retinue_cards.clear()
	can_manage_team = _session.management_enabled
	if can_manage_team:
		retinue_hint = "Выберите пета из свиты."
	else:
		retinue_hint = "Смена поля и свиты — между боями."
	for pet in _session.run.retinue_pets():
		retinue_cards.append(_pet_card(pet))
	if retinue_cards.is_empty():
		retinue_hint = "Свита пуста." if can_manage_team else "Свита пуста. Смена поля и свиты — между боями."


func _rows_for_summoner() -> Array[UpgradeRowDto]:
	var rows: Array[UpgradeRowDto] = []
	var stats := _session.upgrades.summoner_stats()
	for stat_id in GameIds.all_upgrade_stats(true):
		if stat_id == GameIds.STAT_CHARISMA:
			continue
		rows.append(_row(stat_id, stats.value_of(stat_id), _session.upgrades.price_for_summoner(stat_id)))
	return rows


func _charisma_offer() -> UpgradeRowDto:
	var stats := _session.upgrades.summoner_stats()
	return _row(
		GameIds.STAT_CHARISMA,
		stats.value_of(GameIds.STAT_CHARISMA),
		_session.upgrades.price_for_summoner(GameIds.STAT_CHARISMA)
	)


func _rows_for_selected_pet() -> Array[UpgradeRowDto]:
	var rows: Array[UpgradeRowDto] = []
	var pet := _session.run.pet_by_id(_session.run.selected_pet_id)
	if pet == null:
		selected_pet_name = "Пет не выбран"
		return rows
	var species := _session.catalog.pets.by_id(pet.species_id)
	selected_pet_name = species.display_name if species else String(pet.species_id)
	var own := _session.upgrades.pet_own_stats(pet)
	var bonus := _session.upgrades.pet_summoner_bonus(pet)
	var hero := _session.run.hero_def()
	var master_type := hero.master_type if hero != null else &""
	for stat_id in GameIds.all_upgrade_stats(false):
		rows.append(_row(
			stat_id,
			own.value_of(stat_id),
			_session.upgrades.price_for_pet(pet, stat_id),
			bonus.value_of(stat_id),
			master_type,
			true
		))
	return rows


func _row(
	stat_id: StringName,
	value: float,
	price: int,
	bonus: float = 0.0,
	master_type: StringName = &"",
	show_bonus: bool = false
) -> UpgradeRowDto:
	var dto := UpgradeRowDto.new()
	dto.stat_id = stat_id
	dto.display_name = GameIds.stat_display_name(stat_id)
	dto.value_text = _stat_text(stat_id, value)
	if show_bonus:
		dto.bonus_text = "+%s" % _stat_text(stat_id, bonus)
		dto.bonus_color = GameIds.type_fill_color(master_type)
		dto.bonus_outline_color = GameIds.type_outline_color(master_type)
	dto.price = price
	dto.can_afford = _session.gold.can_afford(price)
	return dto


func _stat_text(stat_id: StringName, value: float) -> String:
	if stat_id == GameIds.STAT_CRIT_CHANCE:
		return "%d%%" % int(round(value))
	if stat_id == GameIds.STAT_CHARISMA or stat_id == GameIds.STAT_HP:
		return "%d" % int(round(value))
	return str(snapped(value, 0.01))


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
