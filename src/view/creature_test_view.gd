class_name CreatureTestView
extends Control

## Арена теста: два UnitView, выпадающий список и кнопки режима. Бой не считает.

var _vm: CreatureTestViewModel
var _factory: UiFactory
var _ui: UiArtConfig
var _room_view: DungeonRoomView
var _battlefield: Node2D
var _fx_layer: Node2D
var _unit_views: Dictionary = {}
var _dropdown: OptionButton
var _idle_btn: Button
var _combat_btn: Button
var _pair_ids: Array[int] = []


func setup(catalog: GameCatalog, vm: CreatureTestViewModel) -> void:
	_vm = vm
	_ui = catalog.ui
	_factory = UiFactory.new()
	_factory.setup(catalog.ui)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_background(catalog)
	_build_field()
	_build_controls()
	_vm.units_changed.connect(_on_units_changed)
	_vm.controls_changed.connect(_refresh_controls)
	_vm.attack_played.connect(_on_attack_played)
	_refresh_controls()
	_rebuild_units()


func debug_state() -> Dictionary:
	var tested_name := ""
	var tested_hp := 0.0
	var dummy_hp := 0.0
	var dummy_max := 0.0
	var tested_alive := false
	var dummy_alive := false
	for dto in _vm.units:
		if dto.side == GameIds.SIDE_PLAYER:
			tested_name = dto.display_name
			tested_hp = dto.hp
			tested_alive = dto.alive
		elif dto.side == GameIds.SIDE_ENEMY:
			dummy_hp = dto.hp
			dummy_max = dto.max_hp
			dummy_alive = dto.alive
	return {
		"tested_name": tested_name,
		"tested_hp": tested_hp,
		"tested_alive": tested_alive,
		"dummy_hp": dummy_hp,
		"dummy_max_hp": dummy_max,
		"dummy_alive": dummy_alive,
		"idle": _vm.idle_selected,
		"combat": _vm.combat_selected,
		"selected_index": _vm.selected_index,
		"unit_count": _vm.units.size(),
	}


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
	_room_view.set_room_visible(true)


func _build_field() -> void:
	_battlefield = Node2D.new()
	_battlefield.position = Vector2.ZERO
	add_child(_battlefield)
	_fx_layer = Node2D.new()
	add_child(_fx_layer)


func _build_controls() -> void:
	var row := HBoxContainer.new()
	row.position = Vector2(16, 12)
	row.add_theme_constant_override("separation", 12)
	row.z_index = 8
	add_child(row)
	_dropdown = OptionButton.new()
	_dropdown.custom_minimum_size = Vector2(280, 48)
	_dropdown.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dropdown.focus_mode = Control.FOCUS_NONE
	if _factory.font != null:
		_dropdown.add_theme_font_override("font", _factory.font)
		_dropdown.add_theme_font_size_override("font_size", 20)
	_dropdown.item_selected.connect(_on_unit_selected)
	row.add_child(_dropdown)
	_idle_btn = _factory.button("Бездействие")
	_idle_btn.pressed.connect(_on_idle_pressed)
	row.add_child(_idle_btn)
	_combat_btn = _factory.button("Бой")
	_combat_btn.pressed.connect(_on_combat_pressed)
	row.add_child(_combat_btn)


func _refresh_controls() -> void:
	if _dropdown == null:
		return
	_dropdown.clear()
	for title in _vm.option_names:
		_dropdown.add_item(title)
	if _vm.selected_index >= 0 and _vm.selected_index < _dropdown.item_count:
		_dropdown.select(_vm.selected_index)
	_idle_btn.disabled = _vm.idle_selected
	_combat_btn.disabled = _vm.combat_selected


func _on_unit_selected(index: int) -> void:
	_vm.select_option(index)


func _on_idle_pressed() -> void:
	_vm.choose_idle()


func _on_combat_pressed() -> void:
	_vm.choose_combat()


func _on_units_changed() -> void:
	if _needs_rebuild():
		_rebuild_units()
	else:
		_sync_unit_hp()


func _needs_rebuild() -> bool:
	if _vm.units.size() != _pair_ids.size():
		return true
	for i in _vm.units.size():
		if _vm.units[i].unit_id != _pair_ids[i]:
			return true
	return false


func _rebuild_units() -> void:
	for child in _battlefield.get_children():
		child.queue_free()
	if _fx_layer != null:
		for child in _fx_layer.get_children():
			child.queue_free()
	_unit_views.clear()
	_pair_ids.clear()
	var origin := Vector2(24, 118)
	if _room_view != null:
		origin = _room_view.room_origin()
	for dto in _vm.units:
		_pair_ids.append(dto.unit_id)
		var pos := origin + Vector2(246, 106)
		if dto.side == GameIds.SIDE_ENEMY:
			pos = origin + Vector2(576, 106)
		_place_unit(dto, pos)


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
		_ui.unit_arrow_gap,
		false
	)
	_unit_views[dto.unit_id] = view


func _sync_unit_hp() -> void:
	for dto in _vm.units:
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
	var style := _vm.attack_style_for(attacker_id, ability_id)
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
