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
var _gold_hud: GoldHudView
var _room_label: Label
var _hp_bar: HpBarView
var _bonus_bar: TypeBonusBarView
var _bonus_tooltip: PanelContainer
var _bonus_tooltip_label: Label
var _bonus_dismiss: ColorRect
var _bonus_tooltip_open: bool = false
var _upgrade_dismiss: ColorRect
var _upgrade_panel: Control
var _upgrade_bg: SlicedWindowView
var _upgrade_title: Label
var _upgrade_stars: HBoxContainer
var _upgrade_scroll: ScrollContainer
var _upgrade_box: VBoxContainer
var _upgrade_open: bool = false
var _retinue_dismiss: ColorRect
var _retinue_panel: PanelContainer
var _retinue_hint: Label
var _retinue_list: HBoxContainer
var _retinue_open: bool = false
var _field_row: HBoxContainer
var _charisma_slot: CharismaBuySlotView
var _hero_cards: HBoxContainer
var _pick_list: HBoxContainer
var _door_row: HBoxContainer
var _door_field: HBoxContainer
var _door_retinue: HBoxContainer
var _door_title: Label
var _complete_label: Label
var _room_view: DungeonRoomView
var _cheat_panel: CheatPanelView
var _cheats_enabled: bool = false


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
	_cheats_enabled = catalog.open_rules != null and catalog.open_rules.debug_skip_enabled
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
	_build_cheat_panel()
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
	var title := _factory.label("Idle Summoner — выбор героя", 42)
	title.position = Vector2(40, 20)
	_hero_screen.add_child(title)
	_hero_cards = HBoxContainer.new()
	_hero_cards.position = Vector2(40, 86)
	_hero_cards.add_theme_constant_override("separation", 24)
	_hero_screen.add_child(_hero_cards)


func _build_combat_screen() -> void:
	_combat_screen = Control.new()
	_combat_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_combat_screen)
	_room_label = _factory.label("Комната 1", 33)
	_room_label.position = Vector2(16, 8)
	_combat_screen.add_child(_room_label)
	_gold_hud = GoldHudView.new()
	_gold_hud.position = _ui.gold_hud_pos
	_gold_hud.setup_gold(_ui.coin_frames, _ui.coin_frame_seconds, _factory.font, _ui.ui_pixel_scale)
	_combat_screen.add_child(_gold_hud)
	var viewport_size := _hud_viewport_size()
	_hp_bar = HpBarView.new()
	_hp_bar.position = _ui.hp_bar_pos
	_hp_bar.setup_bar(
		_ui.bar_bg,
		_ui.bar_fill,
		_ui.hp_bar_size,
		_factory.font,
		true,
		_ui.ui_pixel_scale,
		Vector4i(_ui.hp_bar_patch_left, _ui.hp_bar_patch_top, _ui.hp_bar_patch_right, _ui.hp_bar_patch_bottom),
		Vector4i(_ui.hp_fill_patch_left, _ui.hp_fill_patch_top, _ui.hp_fill_patch_right, _ui.hp_fill_patch_bottom)
	)
	_combat_screen.add_child(_hp_bar)
	_bonus_bar = TypeBonusBarView.new()
	_bonus_bar.position = Vector2((viewport_size.x - _ui.type_bar_size.x) * 0.5, _ui.type_bar_y)
	_bonus_bar.z_index = 2
	_bonus_bar.setup_bar(
		_ui.type_bar_bg,
		_ui.type_bar_fill_fairy,
		_ui.type_bar_fill_familiar,
		_ui.type_bar_fill_human,
		_ui.type_bar_size,
		_factory.font,
		_ui.type_bar_scale,
		Vector4i(_ui.type_bar_patch_left, _ui.type_bar_patch_top, _ui.type_bar_patch_right, _ui.type_bar_patch_bottom),
		Vector4i(_ui.type_fill_patch_left, _ui.type_fill_patch_top, _ui.type_fill_patch_right, _ui.type_fill_patch_bottom)
	)
	_bonus_bar.bar_pressed.connect(_on_bonus_bar_pressed)
	_combat_screen.add_child(_bonus_bar)
	_bonus_dismiss = ColorRect.new()
	_bonus_dismiss.color = Color(0, 0, 0, 0)
	_bonus_dismiss.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bonus_dismiss.mouse_filter = Control.MOUSE_FILTER_STOP
	_bonus_dismiss.visible = false
	_bonus_dismiss.z_index = 1
	_bonus_dismiss.gui_input.connect(_on_bonus_dismiss_input)
	_combat_screen.add_child(_bonus_dismiss)
	_bonus_tooltip = _factory.tooltip_panel(_ui.tooltip_size)
	_bonus_tooltip.position = Vector2(
		(viewport_size.x - _ui.tooltip_size.x) * 0.5,
		_ui.type_bar_y + _ui.type_bar_size.y + 4.0
	)
	_bonus_tooltip.visible = false
	_bonus_tooltip.z_index = 3
	_bonus_tooltip.mouse_filter = Control.MOUSE_FILTER_STOP
	_bonus_tooltip.clip_contents = false
	_combat_screen.add_child(_bonus_tooltip)
	_bonus_tooltip_label = _factory.label("", 18)
	_bonus_tooltip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bonus_tooltip_label.custom_minimum_size = Vector2(_ui.tooltip_wrap_width, 0)
	_bonus_tooltip_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bonus_tooltip.add_child(_bonus_tooltip_label)
	_battlefield = Node2D.new()
	_battlefield.position = Vector2(0, 0)
	_combat_screen.add_child(_battlefield)
	_fx_layer = Node2D.new()
	_combat_screen.add_child(_fx_layer)
	_field_row = HBoxContainer.new()
	_field_row.z_index = 2
	_field_row.add_theme_constant_override("separation", _ui.team_slot_separation)
	_combat_screen.add_child(_field_row)
	_ensure_charisma_hud_slot()
	_place_team_slots()
	_upgrade_dismiss = ColorRect.new()
	_upgrade_dismiss.color = Color(0, 0, 0, 0)
	_upgrade_dismiss.set_anchors_preset(Control.PRESET_FULL_RECT)
	_upgrade_dismiss.mouse_filter = Control.MOUSE_FILTER_STOP
	_upgrade_dismiss.visible = false
	_upgrade_dismiss.z_index = 4
	_upgrade_dismiss.gui_input.connect(_on_upgrade_dismiss_input)
	_combat_screen.add_child(_upgrade_dismiss)
	_upgrade_panel = Control.new()
	_upgrade_panel.visible = false
	_upgrade_panel.z_index = 5
	_upgrade_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_upgrade_panel.custom_minimum_size = Vector2(_ui.upgrade_panel_width, 0)
	_combat_screen.add_child(_upgrade_panel)
	_upgrade_bg = SlicedWindowView.new()
	_upgrade_bg.position = Vector2.ZERO
	_upgrade_panel.add_child(_upgrade_bg)
	_upgrade_bg.setup_window(
		_ui.slot_window_texture,
		_ui.window_pixel_scale,
		Vector4i(_ui.slot_window_margin, _ui.slot_window_margin, _ui.slot_window_margin, _ui.slot_window_margin),
		_ui.upgrade_fill_alpha
	)
	_upgrade_bg.fit_to(Vector2(_ui.upgrade_panel_width, 500))
	var upgrade_margin := MarginContainer.new()
	upgrade_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	upgrade_margin.add_theme_constant_override("margin_left", 28)
	upgrade_margin.add_theme_constant_override("margin_right", 20)
	upgrade_margin.add_theme_constant_override("margin_top", 24)
	upgrade_margin.add_theme_constant_override("margin_bottom", 20)
	_upgrade_panel.add_child(upgrade_margin)
	var upgrade_col := VBoxContainer.new()
	upgrade_col.add_theme_constant_override("separation", 8)
	upgrade_margin.add_child(upgrade_col)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	upgrade_col.add_child(title_row)
	_upgrade_title = _factory.label("", 22)
	title_row.add_child(_upgrade_title)
	_upgrade_stars = HBoxContainer.new()
	_upgrade_stars.alignment = BoxContainer.ALIGNMENT_CENTER
	_upgrade_stars.add_theme_constant_override("separation", 2)
	title_row.add_child(_upgrade_stars)
	_upgrade_scroll = ScrollContainer.new()
	_upgrade_scroll.custom_minimum_size = Vector2(_upgrade_scroll_width(), 520)
	_upgrade_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	upgrade_col.add_child(_upgrade_scroll)
	_upgrade_box = VBoxContainer.new()
	_upgrade_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_upgrade_box.add_theme_constant_override("separation", _ui.upgrade_row_separation)
	_upgrade_scroll.add_child(_upgrade_box)
	_retinue_dismiss = ColorRect.new()
	_retinue_dismiss.color = Color(0, 0, 0, 0.25)
	_retinue_dismiss.set_anchors_preset(Control.PRESET_FULL_RECT)
	_retinue_dismiss.mouse_filter = Control.MOUSE_FILTER_STOP
	_retinue_dismiss.visible = false
	_retinue_dismiss.z_index = 4
	_retinue_dismiss.gui_input.connect(_on_retinue_dismiss_input)
	_combat_screen.add_child(_retinue_dismiss)
	_retinue_panel = _factory.tooltip_panel(Vector2(520, 0))
	_retinue_panel.visible = false
	_retinue_panel.z_index = 5
	_retinue_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_combat_screen.add_child(_retinue_panel)
	var retinue_col := VBoxContainer.new()
	_retinue_panel.add_child(retinue_col)
	retinue_col.add_child(_factory.label("Свита", 22))
	_retinue_hint = _factory.label("", 16)
	_retinue_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_retinue_hint.custom_minimum_size = Vector2(488, 0)
	retinue_col.add_child(_retinue_hint)
	_retinue_list = HBoxContainer.new()
	_retinue_list.add_theme_constant_override("separation", 10)
	retinue_col.add_child(_retinue_list)


func _build_pick_screen() -> void:
	_pick_screen = Control.new()
	_pick_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_pick_screen)
	var title := _factory.label("Выберите одного пета. Отказаться нельзя.", 36)
	title.position = Vector2(40, 24)
	_pick_screen.add_child(title)
	_pick_list = HBoxContainer.new()
	_pick_list.position = Vector2(40, 90)
	_pick_list.add_theme_constant_override("separation", 16)
	_pick_screen.add_child(_pick_list)


func _build_door_screen() -> void:
	_door_screen = Control.new()
	_door_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_door_screen)
	_door_title = _factory.label("Двери", 36)
	_door_title.position = Vector2(40, 16)
	_door_screen.add_child(_door_title)
	_door_row = HBoxContainer.new()
	_door_row.position = Vector2(40, 70)
	_door_row.add_theme_constant_override("separation", 20)
	_door_screen.add_child(_door_row)
	var field_lab := _factory.label("Поле", 27)
	field_lab.position = Vector2(40, 250)
	_door_screen.add_child(field_lab)
	_door_field = HBoxContainer.new()
	_door_field.position = Vector2(40, 286)
	_door_field.add_theme_constant_override("separation", 12)
	_door_screen.add_child(_door_field)
	var ret_lab := _factory.label("Свита", 27)
	ret_lab.position = Vector2(40, 500)
	_door_screen.add_child(ret_lab)
	_door_retinue = HBoxContainer.new()
	_door_retinue.position = Vector2(40, 536)
	_door_retinue.add_theme_constant_override("separation", 12)
	_door_screen.add_child(_door_retinue)


func _build_cheat_panel() -> void:
	if not _cheats_enabled:
		return
	_cheat_panel = CheatPanelView.new()
	add_child(_cheat_panel)
	_cheat_panel.setup_panel(_factory, _hud_viewport_size())
	_cheat_panel.skip_pressed.connect(func() -> void: _combat_vm.debug_skip())
	_cheat_panel.to_room_10_pressed.connect(func() -> void: _combat_vm.debug_to_10())
	_cheat_panel.death_pressed.connect(func() -> void: _combat_vm.debug_death())
	_cheat_panel.merge_copies_pressed.connect(func() -> void: _door_vm.debug_grant_merge_copies())
	_cheat_panel.set_mode(CheatPanelView.MODE_HIDDEN)


func _build_complete_screen() -> void:
	_complete_screen = Control.new()
	_complete_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_complete_screen)
	_complete_label = _factory.label("", 36)
	_complete_label.position = Vector2(80, 80)
	_complete_screen.add_child(_complete_label)
	var back := _factory.button("К выбору героя")
	back.position = Vector2(80, 340)
	back.pressed.connect(func() -> void: _complete_vm.return_to_heroes())
	_complete_screen.add_child(back)


func _on_bonus_bar_pressed() -> void:
	_set_bonus_tooltip_open(not _bonus_tooltip_open)


func _on_bonus_dismiss_input(event: InputEvent) -> void:
	var tap := false
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		tap = mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		tap = (event as InputEventScreenTouch).pressed
	if tap:
		_set_bonus_tooltip_open(false)
		_bonus_dismiss.accept_event()


func _set_bonus_tooltip_open(open: bool) -> void:
	_bonus_tooltip_open = open
	if _bonus_tooltip != null:
		_bonus_tooltip.visible = open
		if open:
			_apply_bonus_tooltip_text()
	if _bonus_dismiss != null:
		_bonus_dismiss.visible = open


func _apply_bonus_tooltip_text() -> void:
	if _bonus_tooltip_label == null or _bonus_tooltip == null:
		return
	_bonus_tooltip_label.text = _combat_vm.type_bonus_tooltip
	_bonus_tooltip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bonus_tooltip_label.custom_minimum_size = Vector2(_ui.tooltip_wrap_width, 0)
	_fit_bonus_tooltip()
	call_deferred("_fit_bonus_tooltip")


func _fit_bonus_tooltip() -> void:
	if _bonus_tooltip_label == null or _bonus_tooltip == null or _ui == null:
		return
	var wrap_w := _ui.tooltip_wrap_width
	_bonus_tooltip_label.custom_minimum_size = Vector2(wrap_w, 0)
	_bonus_tooltip_label.size = Vector2(wrap_w, 0)
	var text_h := _bonus_tooltip_label.get_minimum_size().y
	if _factory != null and _factory.font != null:
		var measured := _factory.font.get_multiline_string_size(
			_bonus_tooltip_label.text,
			HORIZONTAL_ALIGNMENT_LEFT,
			wrap_w,
			18
		)
		text_h = maxf(text_h, measured.y)
	_bonus_tooltip_label.custom_minimum_size = Vector2(wrap_w, text_h)
	var pad := 48.0
	var tooltip_h := text_h + pad
	_bonus_tooltip.custom_minimum_size = Vector2(_ui.tooltip_size.x, tooltip_h)
	_bonus_tooltip.size = Vector2(_ui.tooltip_size.x, tooltip_h)
	_bonus_tooltip.reset_size()
	if _bonus_tooltip.get_child_count() > 0:
		var bg := _bonus_tooltip.get_child(0) as SlicedWindowView
		if bg != null:
			bg.position = Vector2.ZERO
			bg.size = _bonus_tooltip.size
			bg.fit_to(_bonus_tooltip.size)
	var viewport_size := _hud_viewport_size()
	_bonus_tooltip.position = Vector2(
		(viewport_size.x - _bonus_tooltip.size.x) * 0.5,
		_ui.type_bar_y + _ui.type_bar_size.y + 4.0
	)


func _on_window(window_id: StringName) -> void:
	_set_bonus_tooltip_open(false)
	_set_upgrade_open(false)
	_set_retinue_open(false)
	_hero_screen.visible = window_id == GameIds.WINDOW_HERO_SELECT
	_combat_screen.visible = window_id == GameIds.WINDOW_COMBAT
	_pick_screen.visible = window_id == GameIds.WINDOW_PET_PICK
	_door_screen.visible = window_id == GameIds.WINDOW_DOORS
	_complete_screen.visible = window_id == GameIds.WINDOW_RUN_COMPLETE
	if _room_view != null:
		_room_view.set_room_visible(
			window_id == GameIds.WINDOW_COMBAT or window_id == GameIds.WINDOW_DOORS
		)
	_sync_cheat_panel(window_id)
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
		var panel := _factory.panel(Vector2(360, 560))
		var col := VBoxContainer.new()
		panel.add_child(col)
		var portrait := TextureRect.new()
		portrait.custom_minimum_size = Vector2(160, 160)
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.texture = SpriteSheetSlicer.first_frame(card.sheet)
		col.add_child(portrait)
		col.add_child(_factory.dark_label(card.display_name, 30))
		col.add_child(_factory.dark_label("Мастер: %s" % card.master_type_name, 24))
		col.add_child(_factory.dark_label("Старт: %s" % card.starter_pet_name, 24))
		var pick := _factory.button("Выбрать")
		var hero_id := card.hero_id
		pick.pressed.connect(func() -> void: _hero_vm.pick_hero(hero_id))
		col.add_child(pick)
		_hero_cards.add_child(panel)


func _refresh_combat_hud() -> void:
	_gold_hud.set_amount(_combat_vm.gold_text, _combat_vm.gold_income)
	_room_label.text = _combat_vm.room_text
	_hp_bar.show_hp(_combat_vm.summoner_hp, _combat_vm.summoner_max_hp, _combat_vm.hp_current_text)
	_bonus_bar.show_levels(_combat_vm.fairy_levels, _combat_vm.familiar_levels, _combat_vm.human_levels)
	_apply_bonus_tooltip_text()
	if _upgrade_open:
		var keep_scroll := 0
		if _upgrade_scroll != null:
			keep_scroll = _upgrade_scroll.scroll_vertical
		_fill_upgrade_overlay()
		if _upgrade_scroll != null:
			_upgrade_scroll.scroll_vertical = keep_scroll
	if _retinue_open:
		_fill_retinue_overlay()
	_refresh_team_slots()
	_sync_unit_hp()


func _on_upgrade_dismiss_input(event: InputEvent) -> void:
	if _tap_event(event):
		_set_upgrade_open(false)
		_upgrade_dismiss.accept_event()


func _on_retinue_dismiss_input(event: InputEvent) -> void:
	if _tap_event(event):
		_set_retinue_open(false)
		_retinue_dismiss.accept_event()


func _tap_event(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		return mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT
	if event is InputEventScreenTouch:
		return (event as InputEventScreenTouch).pressed
	return false


func _set_upgrade_open(open: bool) -> void:
	_upgrade_open = open
	if _upgrade_panel != null:
		_upgrade_panel.visible = open
	if _upgrade_dismiss != null:
		_upgrade_dismiss.visible = open
	if open:
		_set_bonus_tooltip_open(false)
		_fill_upgrade_overlay()
		_place_upgrade_panel()
		if _upgrade_scroll != null:
			_upgrade_scroll.scroll_vertical = 0


func _set_retinue_open(open: bool) -> void:
	_retinue_open = open
	if _retinue_panel != null:
		_retinue_panel.visible = open
	if _retinue_dismiss != null:
		_retinue_dismiss.visible = open
	if open:
		_set_bonus_tooltip_open(false)
		_fill_retinue_overlay()
		_place_retinue_panel()


func _fill_upgrade_overlay() -> void:
	if _upgrade_title != null:
		_upgrade_title.text = _combat_vm.upgrade_title
	_rebuild_upgrade_stars(_combat_vm.upgrade_star_count)
	_fill_upgrades(_upgrade_box, _combat_vm.upgrade_rows, _combat_vm.upgrade_is_summoner)
	_place_upgrade_panel()


func _rebuild_upgrade_stars(count: int) -> void:
	if _upgrade_stars == null:
		return
	for child in _upgrade_stars.get_children():
		_upgrade_stars.remove_child(child)
		child.queue_free()
	var shown := clampi(count, 0, 3)
	for _i in shown:
		var star := TextureRect.new()
		star.texture = _ui.star_texture
		star.custom_minimum_size = _ui.upgrade_title_star_size
		star.size = _ui.upgrade_title_star_size
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		star.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_upgrade_stars.add_child(star)


func _fill_retinue_overlay() -> void:
	if _retinue_hint != null:
		_retinue_hint.text = _combat_vm.retinue_hint
	if _retinue_list == null:
		return
	_clear(_retinue_list)
	for card in _combat_vm.retinue_cards:
		var panel := _factory.panel(Vector2(150, 210))
		var col := VBoxContainer.new()
		panel.add_child(col)
		var portrait := TextureRect.new()
		portrait.custom_minimum_size = Vector2(72, 72)
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.texture = SpriteSheetSlicer.first_frame(card.sheet)
		col.add_child(portrait)
		col.add_child(_factory.label("%s r%d" % [card.display_name, card.rank], 16))
		var to_field := _factory.button("На поле")
		to_field.custom_minimum_size = Vector2(120, 40)
		to_field.disabled = not _combat_vm.can_manage_team
		var pid := card.instance_id
		to_field.pressed.connect(func() -> void: _on_retinue_place(pid))
		col.add_child(to_field)
		_retinue_list.add_child(panel)
	if _retinue_panel != null:
		_retinue_panel.reset_size()


func _on_retinue_place(instance_id: int) -> void:
	if _combat_vm.place_from_retinue(instance_id):
		_set_retinue_open(false)


func _place_upgrade_panel() -> void:
	if _upgrade_panel == null:
		return
	var viewport_size := _hud_viewport_size()
	var row_h := _upgrade_row_height()
	var title_h := 36.0
	var pad := 48.0
	var gap_h := row_h
	var rows := float(_combat_vm.upgrade_rows.size())
	var sep := float(_ui.upgrade_row_separation)
	var content_h := title_h + pad + gap_h + rows * row_h + maxf(0.0, rows) * sep
	var panel_h := clampf(content_h, 280.0, viewport_size.y - 120.0)
	_upgrade_panel.custom_minimum_size = Vector2(_ui.upgrade_panel_width, panel_h)
	_upgrade_panel.size = Vector2(_ui.upgrade_panel_width, panel_h)
	if _upgrade_bg != null:
		_upgrade_bg.fit_to(_upgrade_panel.size)
	if _upgrade_scroll != null:
		_upgrade_scroll.custom_minimum_size = Vector2(_upgrade_scroll_width(), 520)
	_upgrade_panel.position = Vector2(0.0, 88.0)


func _place_retinue_panel() -> void:
	if _retinue_panel == null:
		return
	var viewport_size := _hud_viewport_size()
	_retinue_panel.reset_size()
	var panel_size := _retinue_panel.size
	if panel_size.x < 360.0:
		panel_size.x = 360.0
	_retinue_panel.position = Vector2(
		(viewport_size.x - panel_size.x) * 0.5,
		maxf(120.0, _ui.team_slot_y - panel_size.y - 16.0)
	)


func _upgrade_scroll_width() -> float:
	return maxf(0.0, _ui.upgrade_panel_width - 56.0)


func _upgrade_row_height() -> float:
	return maxf(_ui.upgrade_buy_size.y, _ui.upgrade_cost_icon_size.y)


func _fill_upgrades(box: VBoxContainer, rows: Array[UpgradeRowDto], summoner: bool) -> void:
	_clear(box)
	var gap := Control.new()
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gap.custom_minimum_size = Vector2(0, _upgrade_row_height())
	box.add_child(gap)
	var row_h := _upgrade_row_height()
	for row in rows:
		var line := HBoxContainer.new()
		line.custom_minimum_size = Vector2(0, row_h)
		line.add_theme_constant_override("separation", 4)
		line.alignment = BoxContainer.ALIGNMENT_CENTER
		var name_lab := _factory.label(row.display_name, 20)
		name_lab.custom_minimum_size = Vector2(168, row_h)
		name_lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		line.add_child(name_lab)
		var value_lab := _factory.label(row.value_text, 20)
		value_lab.custom_minimum_size = Vector2(56, row_h)
		value_lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		value_lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		value_lab.add_theme_color_override("font_color", Color.WHITE)
		value_lab.add_theme_color_override("font_outline_color", Color.BLACK)
		value_lab.add_theme_constant_override("outline_size", 4)
		line.add_child(value_lab)
		var bonus_lab := _factory.label(row.bonus_text, 20)
		bonus_lab.custom_minimum_size = Vector2(72, row_h)
		bonus_lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bonus_lab.add_theme_color_override("font_color", row.bonus_color)
		bonus_lab.add_theme_color_override("font_outline_color", row.bonus_outline_color)
		bonus_lab.add_theme_constant_override("outline_size", 4)
		bonus_lab.visible = row.bonus_text != ""
		line.add_child(bonus_lab)
		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(spacer)
		var cost := _upgrade_cost_row(row.price, row_h)
		line.add_child(cost)
		var btn := _factory.sliced_plus_button()
		btn.disabled = not row.can_afford
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var plus := btn.get_node_or_null("PlusMark") as PlusMarkView
		if plus != null:
			plus.set_mark_color(
				Color(0.95, 0.92, 0.82) if row.can_afford else Color(0.55, 0.52, 0.48)
			)
		var stat_id := row.stat_id
		if summoner:
			btn.pressed.connect(func() -> void: _combat_vm.upgrade_summoner(stat_id))
		else:
			btn.pressed.connect(func() -> void: _combat_vm.upgrade_pet(stat_id))
		line.add_child(btn)
		box.add_child(line)


func _ensure_charisma_hud_slot() -> void:
	if _field_row == null or _ui == null:
		return
	if _charisma_slot == null:
		_charisma_slot = CharismaBuySlotView.new()
		var coin_tex: Texture2D = null
		if not _ui.coin_frames.is_empty():
			coin_tex = _ui.coin_frames[0]
		_charisma_slot.setup_slot(
			_ui.charisma_slot_size,
			_ui.slot_window_texture,
			_ui.slot_window_margin,
			_ui.window_pixel_scale,
			coin_tex,
			_ui.upgrade_cost_icon_size,
			_factory.font,
			_ui.upgrade_cost_font_size
		)
		_charisma_slot.slot_pressed.connect(_on_charisma_slot_pressed)
	if _charisma_slot.get_parent() != _field_row:
		if _charisma_slot.get_parent() != null:
			_charisma_slot.get_parent().remove_child(_charisma_slot)
		_field_row.add_child(_charisma_slot)
	_field_row.move_child(_charisma_slot, _field_row.get_child_count() - 1)
	_apply_charisma_offer()


func _apply_charisma_offer() -> void:
	if _charisma_slot == null or _combat_vm == null:
		return
	var offer := _combat_vm.charisma_offer
	if offer != null:
		_charisma_slot.apply_offer(offer.price, offer.can_afford)


func _on_charisma_slot_pressed() -> void:
	_combat_vm.upgrade_summoner(GameIds.STAT_CHARISMA)


func _detach_charisma_hud_slot() -> void:
	if _charisma_slot != null and _charisma_slot.get_parent() == _field_row:
		_field_row.remove_child(_charisma_slot)


func _team_slot_child_count() -> int:
	if _field_row == null:
		return 0
	var count := 0
	for child in _field_row.get_children():
		if child is TeamSlotView:
			count += 1
	return count


func _upgrade_cost_row(price: int, row_h: float) -> Control:
	var cost := HBoxContainer.new()
	cost.alignment = BoxContainer.ALIGNMENT_CENTER
	cost.add_theme_constant_override("separation", 4)
	cost.custom_minimum_size = Vector2(0, row_h)
	cost.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := TextureRect.new()
	icon.custom_minimum_size = _ui.upgrade_cost_icon_size
	icon.size = _ui.upgrade_cost_icon_size
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if not _ui.coin_frames.is_empty():
		icon.texture = _ui.coin_frames[0]
	cost.add_child(icon)
	var price_lab := _factory.label(str(price), _ui.upgrade_cost_font_size)
	price_lab.custom_minimum_size = Vector2(0, _ui.upgrade_cost_icon_size.y)
	price_lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	price_lab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	price_lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost.add_child(price_lab)
	return cost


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
	var origin := Vector2(24, 118)
	if _room_view != null:
		origin = _room_view.room_origin()
	_place_unit(player_summoner, origin + Vector2(136, 186))
	_place_row(player_pets, origin.x + 246.0, origin.y + 186.0, 78)
	_place_row(enemy_pets, origin.x + 576.0, origin.y + 186.0, 78)
	_place_unit(enemy_summoner, origin + Vector2(836, 186))


func _place_row(list: Array[UnitViewDto], x: float, y: float, step: float) -> void:
	for i in list.size():
		_place_unit(list[i], Vector2(x, y - 80 + i * step))


func _place_unit(dto: UnitViewDto, pos: Vector2) -> void:
	if dto == null:
		return
	var view := UnitView.new()
	view.position = pos
	_battlefield.add_child(view)
	view.setup_view(
		dto,
		_factory.font,
		_ui.melee_lunge_pixels,
		_ui.unit_bar_bg,
		_ui.unit_bar_fill,
		_ui.upgrade_arrow_texture,
		_ui.upgrade_arrow_size,
		_ui.upgrade_arrow_bob,
		_ui.upgrade_arrow_period,
		_ui.ui_pixel_scale,
		_ui.unit_hp_bar_size,
		_ui.unit_hp_bar_gap,
		Vector4i(_ui.unit_hp_bar_patch_left, _ui.unit_hp_bar_patch_top, _ui.unit_hp_bar_patch_right, _ui.unit_hp_bar_patch_bottom),
		Vector4i(_ui.unit_hp_fill_patch_left, _ui.unit_hp_fill_patch_top, _ui.unit_hp_fill_patch_right, _ui.unit_hp_fill_patch_bottom),
		_ui.unit_name_width,
		_ui.unit_name_height,
		_ui.unit_name_font_size,
		_ui.unit_name_gap,
		_ui.unit_arrow_gap
	)
	view.unit_pressed.connect(_on_unit_pressed)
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
		var panel := _factory.panel(Vector2(240, 340))
		var col := VBoxContainer.new()
		panel.add_child(col)
		var portrait := TextureRect.new()
		portrait.custom_minimum_size = Vector2(120, 120)
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		portrait.texture = SpriteSheetSlicer.first_frame(card.sheet)
		col.add_child(portrait)
		col.add_child(_factory.dark_label(card.display_name, 24))
		col.add_child(_factory.dark_label("%s · %s" % [card.type_name, card.rarity_name], 20))
		var btn := _factory.button("Взять")
		var species := card.species_id
		btn.pressed.connect(func() -> void: _pick_vm.pick(species))
		col.add_child(btn)
		_pick_list.add_child(panel)


func _rebuild_doors() -> void:
	_door_title.text = _door_vm.room_text
	_clear(_door_row)
	for door in _door_vm.doors:
		var panel := _factory.panel(Vector2(220, 200))
		var col := VBoxContainer.new()
		panel.add_child(col)
		if door.is_entrance:
			col.add_child(_factory.dark_label("Вход", 27))
			var back := _factory.button("Назад")
			back.disabled = not _door_vm.can_go_back
			back.pressed.connect(func() -> void: _door_vm.go_back())
			col.add_child(back)
		else:
			col.add_child(_factory.dark_label(door.type_name, 27))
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
		var panel := _factory.panel(Vector2(230, 250))
		var col := VBoxContainer.new()
		panel.add_child(col)
		col.add_child(_factory.dark_label("%s r%d" % [card.display_name, card.rank], 21))
		if card.ability_text != "":
			col.add_child(_factory.dark_label(card.ability_text, 17))
		if card.ignores_charisma:
			col.add_child(_factory.dark_label("вне лимита", 18))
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
			icon.custom_minimum_size = Vector2(36, 36)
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


func _refresh_team_slots() -> void:
	if _field_row == null:
		return
	var slots := _combat_vm.team_slots()
	if _team_slot_child_count() != slots.size():
		_detach_charisma_hud_slot()
		_clear(_field_row)
		for _slot in slots:
			var view := TeamSlotView.new()
			view.setup_slot(
				_ui.team_slot_size,
				_ui.slot_window_texture,
				_ui.slot_window_margin,
				_ui.window_pixel_scale,
				_ui.star_texture,
				_ui.team_star_size,
				_ui.slot_plus_texture,
				_ui.upgrade_arrow_texture,
				_ui.upgrade_arrow_size,
				_ui.upgrade_arrow_bob,
				_ui.upgrade_arrow_period,
				_ui.team_icon_size,
				_ui.team_icon_y
			)
			view.slot_pressed.connect(_on_team_slot_pressed)
			_field_row.add_child(view)
	for i in slots.size():
		var view := _field_row.get_child(i) as TeamSlotView
		if view != null:
			view.apply_dto(slots[i])
	_ensure_charisma_hud_slot()
	_place_team_slots()


func _on_team_slot_pressed(instance_id: int, is_summoner: bool, is_empty: bool) -> void:
	if is_empty:
		_set_upgrade_open(false)
		_set_retinue_open(true)
		return
	_set_retinue_open(false)
	if is_summoner:
		_combat_vm.open_summoner_upgrade()
	else:
		_combat_vm.select_pet(instance_id)
	_set_upgrade_open(true)


func _on_unit_pressed(_unit_id: int, pet_instance_id: int, is_summoner: bool) -> void:
	_set_retinue_open(false)
	if is_summoner:
		_combat_vm.open_summoner_upgrade()
	elif pet_instance_id > 0:
		_combat_vm.select_pet(pet_instance_id)
	_set_upgrade_open(true)


func _place_team_slots() -> void:
	if _field_row == null or _ui == null:
		return
	var viewport_size := _hud_viewport_size()
	var count := _field_row.get_child_count()
	var sep := float(_ui.team_slot_separation)
	var total_w := 0.0
	for i in count:
		var child := _field_row.get_child(i) as Control
		if child == null:
			continue
		var child_w := child.size.x
		if child_w <= 0.0:
			child_w = child.custom_minimum_size.x
		total_w += child_w
		if i < count - 1:
			total_w += sep
	_field_row.position = Vector2(
		(viewport_size.x - total_w) * 0.5,
		_ui.team_slot_y
	)


func _sync_cheat_panel(window_id: StringName) -> void:
	if _cheat_panel == null:
		return
	_cheat_panel.set_viewport_size(_hud_viewport_size())
	if window_id == GameIds.WINDOW_COMBAT:
		_cheat_panel.set_mode(CheatPanelView.MODE_COMBAT)
	elif window_id == GameIds.WINDOW_DOORS:
		_cheat_panel.set_mode(CheatPanelView.MODE_DOORS)
	else:
		_cheat_panel.set_mode(CheatPanelView.MODE_HIDDEN)


func _hud_viewport_size() -> Vector2:
	var viewport_size := get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return Vector2(1280, 720)
	return viewport_size


func _clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()
