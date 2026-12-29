class_name MainView
extends Control

## Корневое вью: машина окон, экраны читают ViewModel.

var _factory: UiFactory
var _windows: WindowMachine
var _hero_vm: HeroSelectViewModel
var _combat_vm: CombatViewModel
var _pick_vm: PetPickViewModel
var _door_vm: DoorChoiceViewModel
var _complete_vm: RunCompleteViewModel
var _hero_screen: Control
var _combat_screen: Control
var _pick_screen: Control
var _door_screen: Control
var _complete_screen: Control
var _battlefield: Node2D
var _fx_layer: Node2D
var _unit_views: Dictionary = {}
var _ui: UiArtConfig
var _gold_label: Label
var _room_label: Label
var _hp_label: Label
var _bonus_label: Label
var _summoner_box: VBoxContainer
var _pet_box: VBoxContainer
var _pet_title: Label
var _field_row: HBoxContainer
var _hero_cards: HBoxContainer
var _pick_list: HBoxContainer
var _door_row: HBoxContainer
var _door_field: HBoxContainer
var _door_retinue: HBoxContainer
var _door_title: Label
var _complete_label: Label
var _room_view: DungeonRoomView


func setup(
	catalog: GameCatalog,
	windows: WindowMachine,
	hero_vm: HeroSelectViewModel,
	combat_vm: CombatViewModel,
	pick_vm: PetPickViewModel,
	door_vm: DoorChoiceViewModel,
	complete_vm: RunCompleteViewModel
) -> void:
	_factory = UiFactory.new()
	_factory.setup(catalog.ui)
	_ui = catalog.ui
	_windows = windows
	_hero_vm = hero_vm
	_combat_vm = combat_vm
	_pick_vm = pick_vm
	_door_vm = door_vm
	_complete_vm = complete_vm
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_background(catalog)
	_build_hero_screen()
	_build_combat_screen()
	_build_pick_screen()
	_build_door_screen()
	_build_complete_screen()
	_windows.window_changed.connect(_on_window)
	_hero_vm.cards_changed.connect(_rebuild_hero_cards)
	_combat_vm.hud_changed.connect(_refresh_combat_hud)
	_combat_vm.units_changed.connect(_rebuild_units)
	_combat_vm.attack_played.connect(_on_attack_played)
	_pick_vm.list_changed.connect(_rebuild_pick)
	_door_vm.doors_changed.connect(_rebuild_doors)
	_rebuild_hero_cards()
	_on_window(_windows.current)


func _build_background(catalog: GameCatalog) -> void:
	if catalog.ui.dungeon_room != null and catalog.ui.dungeon_room.room_scene != null:
		_room_view = catalog.ui.dungeon_room.room_scene.instantiate() as DungeonRoomView
	if _room_view == null:
		_room_view = DungeonRoomView.new()
	add_child(_room_view)
	var viewport_size := get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		viewport_size = Vector2(1280, 720)
	_room_view.setup(catalog.ui.dungeon_room, viewport_size)
	_room_view.set_room_visible(false)


func _build_hero_screen() -> void:
	_hero_screen = Control.new()
	_hero_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_hero_screen)
	var title := _factory.label("Idle Summoner — выбор героя", 28)
	title.position = Vector2(40, 24)
	_hero_screen.add_child(title)
	_hero_cards = HBoxContainer.new()
	_hero_cards.position = Vector2(40, 90)
	_hero_cards.add_theme_constant_override("separation", 24)
	_hero_screen.add_child(_hero_cards)


func _build_combat_screen() -> void:
	_combat_screen = Control.new()
	_combat_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_combat_screen)
	_room_label = _factory.label("Комната 1", 22)
	_room_label.position = Vector2(24, 12)
	_combat_screen.add_child(_room_label)
	_gold_label = _factory.label("Золото 0", 20)
	_gold_label.position = Vector2(280, 12)
	_combat_screen.add_child(_gold_label)
	_hp_label = _factory.label("", 16)
	_hp_label.position = Vector2(480, 14)
	_combat_screen.add_child(_hp_label)
	_bonus_label = _factory.label("", 14)
	_bonus_label.position = Vector2(24, 42)
	_combat_screen.add_child(_bonus_label)
	_battlefield = Node2D.new()
	_battlefield.position = Vector2(0, 0)
	_combat_screen.add_child(_battlefield)
	_fx_layer = Node2D.new()
	_combat_screen.add_child(_fx_layer)
	_field_row = HBoxContainer.new()
	if _ui != null and _ui.dungeon_room != null:
		_field_row.position = Vector2(24, _ui.dungeon_room.field_row_y)
	_field_row.add_theme_constant_override("separation", 8)
	_combat_screen.add_child(_field_row)
	var panel_size := Vector2(300, 620)
	var upgrade_panel := _factory.panel(panel_size)
	if _ui != null and _ui.dungeon_room != null:
		upgrade_panel.position = _ui.dungeon_room.upgrade_panel_pos
		upgrade_panel.size = _ui.dungeon_room.upgrade_panel_size
	else:
		upgrade_panel.size = panel_size
	_combat_screen.add_child(upgrade_panel)
	var upgrade_col := VBoxContainer.new()
	upgrade_panel.add_child(upgrade_col)
	upgrade_col.add_child(_factory.dark_label("Прокачка ГГ", 16))
	_summoner_box = VBoxContainer.new()
	upgrade_col.add_child(_summoner_box)
	_pet_title = _factory.dark_label("Прокачка пета", 16)
	upgrade_col.add_child(_pet_title)
	_pet_box = VBoxContainer.new()
	upgrade_col.add_child(_pet_box)
	var debug_row := HBoxContainer.new()
	debug_row.position = Vector2(24, 680)
	_combat_screen.add_child(debug_row)
	var skip := _factory.button("F8 скип боя")
	skip.pressed.connect(func() -> void: _combat_vm.debug_skip())
	debug_row.add_child(skip)
	var to10 := _factory.button("F9 к комнате 10")
	to10.pressed.connect(func() -> void: _combat_vm.debug_to_10())
	debug_row.add_child(to10)
	var death := _factory.button("F10 смерть")
	death.pressed.connect(func() -> void: _combat_vm.debug_death())
	debug_row.add_child(death)


func _build_pick_screen() -> void:
	_pick_screen = Control.new()
	_pick_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_pick_screen)
	var title := _factory.label("Выберите одного пета. Отказаться нельзя.", 24)
	title.position = Vector2(40, 30)
	_pick_screen.add_child(title)
	_pick_list = HBoxContainer.new()
	_pick_list.position = Vector2(40, 100)
	_pick_list.add_theme_constant_override("separation", 16)
	_pick_screen.add_child(_pick_list)


func _build_door_screen() -> void:
	_door_screen = Control.new()
	_door_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_door_screen)
	_door_title = _factory.label("Двери", 24)
	_door_title.position = Vector2(40, 24)
	_door_screen.add_child(_door_title)
	_door_row = HBoxContainer.new()
	_door_row.position = Vector2(40, 80)
	_door_row.add_theme_constant_override("separation", 20)
	_door_screen.add_child(_door_row)
	var field_lab := _factory.label("Поле", 18)
	field_lab.position = Vector2(40, 280)
	_door_screen.add_child(field_lab)
	_door_field = HBoxContainer.new()
	_door_field.position = Vector2(40, 310)
	_door_field.add_theme_constant_override("separation", 12)
	_door_screen.add_child(_door_field)
	var ret_lab := _factory.label("Свита", 18)
	ret_lab.position = Vector2(40, 480)
	_door_screen.add_child(ret_lab)
	_door_retinue = HBoxContainer.new()
	_door_retinue.position = Vector2(40, 510)
	_door_retinue.add_theme_constant_override("separation", 12)
	_door_screen.add_child(_door_retinue)
	var debug_merge := _factory.button("F7 три копии")
	debug_merge.position = Vector2(40, 670)
	debug_merge.pressed.connect(func() -> void: _door_vm.debug_grant_merge_copies())
	_door_screen.add_child(debug_merge)


func _build_complete_screen() -> void:
	_complete_screen = Control.new()
	_complete_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_complete_screen)
	_complete_label = _factory.label("", 24)
	_complete_label.position = Vector2(80, 80)
	_complete_screen.add_child(_complete_label)
	var back := _factory.button("К выбору героя")
	back.position = Vector2(80, 280)
	back.pressed.connect(func() -> void: _complete_vm.return_to_heroes())
	_complete_screen.add_child(back)


func _on_window(window_id: StringName) -> void:
	_hero_screen.visible = window_id == GameIds.WINDOW_HERO_SELECT
	_combat_screen.visible = window_id == GameIds.WINDOW_COMBAT
	_pick_screen.visible = window_id == GameIds.WINDOW_PET_PICK
	_door_screen.visible = window_id == GameIds.WINDOW_DOORS
	_complete_screen.visible = window_id == GameIds.WINDOW_RUN_COMPLETE
	if _room_view != null:
		_room_view.set_room_visible(
			window_id == GameIds.WINDOW_COMBAT or window_id == GameIds.WINDOW_DOORS
		)
	if window_id == GameIds.WINDOW_HERO_SELECT:
		_hero_vm.rebuild()
	elif window_id == GameIds.WINDOW_COMBAT:
		_combat_vm.refresh()
		_rebuild_units()
	elif window_id == GameIds.WINDOW_PET_PICK:
		_pick_vm.rebuild()
	elif window_id == GameIds.WINDOW_DOORS:
		_door_vm.rebuild()
	elif window_id == GameIds.WINDOW_RUN_COMPLETE:
		_complete_vm.rebuild()
		_complete_label.text = _complete_vm.summary


func _rebuild_hero_cards() -> void:
	_clear(_hero_cards)
	for card in _hero_vm.cards:
		var panel := _factory.panel(Vector2(280, 420))
		var col := VBoxContainer.new()
		panel.add_child(col)
		var portrait := TextureRect.new()
		portrait.custom_minimum_size = Vector2(128, 128)
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.texture = SpriteSheetSlicer.first_frame(card.sheet)
		col.add_child(portrait)
		col.add_child(_factory.dark_label(card.display_name, 20))
		col.add_child(_factory.dark_label("Мастер: %s" % card.master_type_name, 16))
		col.add_child(_factory.dark_label("Старт: %s" % card.starter_pet_name, 16))
		var pick := _factory.button("Выбрать")
		var hero_id := card.hero_id
		pick.pressed.connect(func() -> void: _hero_vm.pick_hero(hero_id))
		col.add_child(pick)
		_hero_cards.add_child(panel)


func _refresh_combat_hud() -> void:
	_gold_label.text = "Золото %s" % _combat_vm.gold_text
	_room_label.text = _combat_vm.room_text
	_hp_label.text = _combat_vm.hp_text
	_bonus_label.text = _combat_vm.bonus_text
	_pet_title.text = "Пет: %s" % _combat_vm.selected_pet_name
	_fill_upgrades(_summoner_box, _combat_vm.summoner_rows, true)
	_fill_upgrades(_pet_box, _combat_vm.pet_rows, false)
	if _field_row.get_child_count() != _combat_vm.field_pet_cards().size():
		_clear(_field_row)
		for card in _combat_vm.field_pet_cards():
			var btn := _factory.button("%s r%d" % [card.display_name, card.rank])
			var pid := card.instance_id
			btn.pressed.connect(func() -> void: _combat_vm.select_pet(pid))
			_field_row.add_child(btn)
	_sync_unit_hp()


func _fill_upgrades(box: VBoxContainer, rows: Array[UpgradeRowDto], summoner: bool) -> void:
	if box.get_child_count() != rows.size():
		_clear(box)
		for row in rows:
			var line := HBoxContainer.new()
			var lab := _factory.dark_label("%s %s" % [row.display_name, row.value_text], 13)
			lab.custom_minimum_size = Vector2(150, 20)
			line.add_child(lab)
			var btn := _factory.button("+%d" % row.price)
			btn.disabled = not row.can_afford
			btn.custom_minimum_size = Vector2(70, 28)
			var stat_id := row.stat_id
			if summoner:
				btn.pressed.connect(func() -> void: _combat_vm.upgrade_summoner(stat_id))
			else:
				btn.pressed.connect(func() -> void: _combat_vm.upgrade_pet(stat_id))
			line.add_child(btn)
			box.add_child(line)
		return
	for i in rows.size():
		var row := rows[i]
		var line := box.get_child(i) as HBoxContainer
		if line == null or line.get_child_count() < 2:
			continue
		var lab := line.get_child(0) as Label
		var btn := line.get_child(1) as Button
		if lab != null:
			lab.text = "%s %s" % [row.display_name, row.value_text]
		if btn != null:
			btn.text = "+%d" % row.price
			btn.disabled = not row.can_afford


func _rebuild_units() -> void:
	for child in _battlefield.get_children():
		child.queue_free()
	if _fx_layer != null:
		for child in _fx_layer.get_children():
			child.queue_free()
	_unit_views.clear()
	var player_pets: Array[UnitViewDto] = []
	var enemy_pets: Array[UnitViewDto] = []
	var player_summoner: UnitViewDto = null
	var enemy_summoner: UnitViewDto = null
	for dto in _combat_vm.units:
		if dto.side == GameIds.SIDE_PLAYER and dto.is_summoner:
			player_summoner = dto
		elif dto.side == GameIds.SIDE_ENEMY and dto.is_summoner:
			enemy_summoner = dto
		elif dto.side == GameIds.SIDE_PLAYER:
			player_pets.append(dto)
		else:
			enemy_pets.append(dto)
	_place_unit(player_summoner, Vector2(160, 250))
	_place_row(player_pets, 270, 250, 78)
	_place_row(enemy_pets, 600, 250, 78)
	_place_unit(enemy_summoner, Vector2(860, 250))


func _place_row(list: Array[UnitViewDto], x: float, y: float, step: float) -> void:
	for i in list.size():
		_place_unit(list[i], Vector2(x, y - 80 + i * step))


func _place_unit(dto: UnitViewDto, pos: Vector2) -> void:
	if dto == null:
		return
	var view := UnitView.new()
	view.position = pos
	_battlefield.add_child(view)
	view.setup_view(dto, _factory.font, _ui.melee_lunge_pixels)
	_unit_views[dto.unit_id] = view


func _sync_unit_hp() -> void:
	for dto in _combat_vm.units:
		if _unit_views.has(dto.unit_id):
			(_unit_views[dto.unit_id] as UnitView).apply_dto(dto)


func _on_attack_played(attacker_id: int, target_id: int, ability_id: StringName) -> void:
	if _unit_views.has(attacker_id):
		(_unit_views[attacker_id] as UnitView).play_attack()
	_spawn_projectile(attacker_id, target_id, ability_id)
	_sync_unit_hp()


func _spawn_projectile(attacker_id: int, target_id: int, ability_id: StringName) -> void:
	if target_id <= 0:
		return
	if not _unit_views.has(attacker_id) or not _unit_views.has(target_id):
		return
	var style := _combat_vm.attack_style_for(attacker_id, ability_id)
	if style == &"melee":
		return
	var frames := _projectile_frames(style)
	if frames.is_empty():
		return
	var shot := ProjectileView.new()
	_fx_layer.add_child(shot)
	var from_view := _unit_views[attacker_id] as UnitView
	var to_view := _unit_views[target_id] as UnitView
	shot.setup_projectile(frames, from_view.muzzle_global(), to_view.muzzle_global(), _ui.projectile_scale, _ui.projectile_speed)


func _projectile_frames(style: StringName) -> Array[AtlasTexture]:
	match style:
		&"arrow":
			return SpriteSheetSlicer.sheet_frames(_ui.projectile_human, _ui.projectile_human_cell, 0)
		&"fire":
			return SpriteSheetSlicer.sheet_frames(_ui.projectile_fire, _ui.projectile_fire_cell, 0)
		_:
			return SpriteSheetSlicer.sheet_frames(_ui.projectile_fairy, _ui.projectile_fairy_cell, 1)


func _rebuild_pick() -> void:
	_clear(_pick_list)
	for card in _pick_vm.options:
		var panel := _factory.panel(Vector2(180, 260))
		var col := VBoxContainer.new()
		panel.add_child(col)
		var portrait := TextureRect.new()
		portrait.custom_minimum_size = Vector2(96, 96)
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		portrait.texture = SpriteSheetSlicer.first_frame(card.sheet)
		col.add_child(portrait)
		col.add_child(_factory.dark_label(card.display_name, 16))
		col.add_child(_factory.dark_label("%s · %s" % [card.type_name, card.rarity_name], 13))
		var btn := _factory.button("Взять")
		var species := card.species_id
		btn.pressed.connect(func() -> void: _pick_vm.pick(species))
		col.add_child(btn)
		_pick_list.add_child(panel)


func _rebuild_doors() -> void:
	_door_title.text = _door_vm.room_text
	_clear(_door_row)
	for door in _door_vm.doors:
		var panel := _factory.panel(Vector2(180, 160))
		var col := VBoxContainer.new()
		panel.add_child(col)
		if door.is_entrance:
			col.add_child(_factory.dark_label("Вход", 18))
			var back := _factory.button("Назад")
			back.disabled = not _door_vm.can_go_back
			back.pressed.connect(func() -> void: _door_vm.go_back())
			col.add_child(back)
		else:
			col.add_child(_factory.dark_label(door.type_name, 18))
			var go := _factory.button("Закрыта" if door.closed else "Войти")
			go.disabled = door.closed
			var idx := door.index
			go.pressed.connect(func() -> void: _door_vm.choose_door(idx))
			col.add_child(go)
		_door_row.add_child(panel)
	_fill_manage_row(_door_field, _door_vm.field_cards, true)
	_fill_manage_row(_door_retinue, _door_vm.retinue_cards, false)


func _fill_manage_row(row: HBoxContainer, cards: Array[PetCardDto], on_field: bool) -> void:
	_clear(row)
	for card in cards:
		var panel := _factory.panel(Vector2(180, 190))
		var col := VBoxContainer.new()
		panel.add_child(col)
		col.add_child(_factory.dark_label("%s r%d" % [card.display_name, card.rank], 14))
		if card.ability_text != "":
			col.add_child(_factory.dark_label(card.ability_text, 11))
		if card.ignores_charisma:
			col.add_child(_factory.dark_label("вне лимита", 12))
		if on_field:
			var to_ret := _factory.button("В свиту")
			var pid := card.instance_id
			to_ret.pressed.connect(func() -> void: _door_vm.to_retinue(pid))
			col.add_child(to_ret)
		else:
			var to_field := _factory.button("На поле")
			var pid2 := card.instance_id
			to_field.pressed.connect(func() -> void: _door_vm.to_field(pid2))
			col.add_child(to_field)
		if card.can_merge:
			var merge_row := HBoxContainer.new()
			var icon := TextureRect.new()
			icon.texture = _door_vm.merge_icon()
			icon.custom_minimum_size = Vector2(24, 24)
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			merge_row.add_child(icon)
			var merge := _factory.button("Мердж")
			var species := card.species_id
			var rank := card.rank
			merge.pressed.connect(func() -> void: _door_vm.merge_pet(species, rank))
			merge_row.add_child(merge)
			col.add_child(merge_row)
		row.add_child(panel)


func _clear(node: Node) -> void:
	for child in node.get_children():
		child.queue_free()
