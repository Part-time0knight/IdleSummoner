class_name CreatureTestViewModel
extends RefCounted

## DTO теста существ и команды выбора юнита / режима.

signal units_changed
signal controls_changed
signal attack_played(attacker_id: int, target_id: int, ability_id: StringName)

var _service: CreatureTestService
var _catalog: GameCatalog
var units: Array[UnitViewDto] = []
var option_names: PackedStringArray = []
var selected_index: int = 0
var idle_selected: bool = true
var combat_selected: bool = false


func setup(service: CreatureTestService, catalog: GameCatalog) -> void:
	_service = service
	_catalog = catalog
	_service.pair_changed.connect(_on_pair_changed)
	_service.units_changed.connect(_on_units_changed)
	_service.unit_attacked.connect(_on_attacked)
	refresh()


func tick(delta: float) -> void:
	if _service != null:
		_service.tick(delta)


func refresh() -> void:
	option_names = _service.option_names()
	selected_index = _service.selected_index()
	idle_selected = _service.mode == CreatureTestService.MODE_IDLE
	combat_selected = _service.mode == CreatureTestService.MODE_COMBAT
	_rebuild_units()
	controls_changed.emit()
	units_changed.emit()


func select_option(index: int) -> void:
	var ids := _service.option_ids()
	if index < 0 or index >= ids.size():
		return
	_service.select_unit(ids[index])


func choose_idle() -> void:
	_service.set_mode(CreatureTestService.MODE_IDLE)


func choose_combat() -> void:
	_service.set_mode(CreatureTestService.MODE_COMBAT)


func attack_style_for(unit_id: int, ability_id: StringName) -> StringName:
	for unit in _service.combat.all_units():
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
	return _catalog.ui


func _on_pair_changed() -> void:
	refresh()


func _on_units_changed() -> void:
	_rebuild_units()
	units_changed.emit()


func _on_attacked(attacker_id: int, target_id: int, ability_id: StringName, _damage: float, _crit: bool) -> void:
	_rebuild_units()
	attack_played.emit(attacker_id, target_id, ability_id)
	units_changed.emit()


func _rebuild_units() -> void:
	units.clear()
	if _service == null or _service.combat == null:
		return
	for unit in _service.combat.all_units():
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
		dto.can_upgrade = false
		dto.sheet = _sheet_for(unit)
		dto.attack_style = dto.sheet.attack_style if dto.sheet != null else &"melee"
		var base_scale := _catalog.ui.unit_display_scale
		if dto.sheet != null and dto.sheet.display_scale > 0.0:
			dto.display_scale = dto.sheet.display_scale
		else:
			dto.display_scale = base_scale
		units.append(dto)


func _sheet_for(unit: UnitFacade) -> SpriteSheetRef:
	if unit.is_player_hero and unit.hero_def != null:
		return unit.hero_def.art
	var pet := _catalog.pets.by_id(unit.species_id)
	if pet != null:
		return pet.art
	return null
