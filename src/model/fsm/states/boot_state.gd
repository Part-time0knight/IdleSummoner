class_name BootState
extends FsmState

## Загрузка каталогов уже сделана сборкой. Переход к выбору героя.


func _init() -> void:
	state_id = GameFsm.BOOT


func enter(_payload: Variant = null) -> void:
	fsm.change_state(GameFsm.HERO_SELECT)
