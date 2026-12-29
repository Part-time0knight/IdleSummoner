extends Control

## Корень сборки сцены теста существ.
##
## Фича: сцена теста существ
## Модель: CreatureTestService собирает пару юнитов и гоняет существующий CombatService.tick; манекен не действует; при 0 HP хиты манекена восстанавливаются
## Стейт-машина игры: не затрагивается (отдельная сцена, не main.tscn)
## Вложенные FSM: юнит appear → combat → downed как на арене
## Вью: CreatureTestView — арена, два UnitView, выпадающий список, кнопки режима
## Инпут: выбор юнита и смена режима через ViewModel
## Конфиг: каталог петов и героев, pikeman как манекен, ранг пета 1, позиции как на арене
## Инфраструктура: нет
## Сборка: src/bootstrap/creature_test.tscn

var catalog: GameCatalog
var service: CreatureTestService
var view_model: CreatureTestViewModel
var view: CreatureTestView


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	catalog = CatalogLoader.new().load_catalog()
	service = CreatureTestService.new()
	service.setup(catalog)
	view_model = CreatureTestViewModel.new()
	view_model.setup(service, catalog)
	view = CreatureTestView.new()
	add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.setup(catalog, view_model)


func _process(delta: float) -> void:
	if view_model != null:
		view_model.tick(delta)


func debug_state() -> Dictionary:
	if view == null:
		return {}
	return view.debug_state()
