extends Control

## Корень сборки: каталоги, модель, FSM, ViewModel, вью, отладочный инпут.
##
## Фича: полный забег без меты
## Модель: RunState, GoldService, StatUpgradeService, TeamService, MergeService, RoomGenerator, CombatService, TypeBonusService, UnitFacade + attack/ability/damage handlers
## Стейт-машина игры: Boot, HeroSelect, Combat, PetPick, DoorChoice, RunComplete; death rollback
## Вложенные FSM: unit; window machine in view
## Вью: hero select, room/doors, battlefield, gold/upgrade HUD, pet pick, retinue, victory
## Инпут: hero pick, door, pet pick, upgrade, field/retinue, merge
## Конфиг: stats, prices, pet catalog, heroes, room gen, prototype numbers, sprites, JSON арены map-19x10, кадры факелов и флагов
## Инфраструктура: нет
## Сборка: main.tscn

var catalog: GameCatalog
var session: GameSession
var windows: WindowPort
var window_machine: WindowMachine
var fsm: GameFsm
var view: MainView
var debug_input: DebugInput


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	catalog = CatalogLoader.new().load_catalog()
	session = GameSession.new()
	session.setup(catalog)
	windows = WindowPort.new()
	window_machine = WindowMachine.new()
	windows.window_requested.connect(window_machine.show_window)
	fsm = GameFsm.new()
	fsm.setup(session, windows)
	var hero_vm := HeroSelectViewModel.new()
	hero_vm.setup(session, fsm)
	var combat_vm := CombatViewModel.new()
	combat_vm.setup(session, fsm)
	var pick_vm := PetPickViewModel.new()
	pick_vm.setup(session, fsm)
	var door_vm := DoorChoiceViewModel.new()
	door_vm.setup(session, fsm)
	var complete_vm := RunCompleteViewModel.new()
	complete_vm.setup(session, fsm)
	view = MainView.new()
	add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.setup(catalog, window_machine, hero_vm, combat_vm, pick_vm, door_vm, complete_vm)
	debug_input = DebugInput.new()
	add_child(debug_input)
	debug_input.setup(fsm, catalog.open_rules.debug_skip_enabled)
	fsm.start(GameFsm.BOOT)


func _process(delta: float) -> void:
	if fsm != null:
		fsm.tick(delta)
