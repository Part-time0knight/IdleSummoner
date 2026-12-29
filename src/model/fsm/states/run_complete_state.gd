class_name RunCompleteState
extends FsmState

## Победа над комнатой 50. Возврат к выбору героя.


func _init() -> void:
	state_id = GameFsm.RUN_COMPLETE


func enter(_payload: Variant = null) -> void:
	var game := fsm as GameFsm
	game.session.combat_enabled = false
	game.session.management_enabled = false
	game.windows.show_window(GameIds.WINDOW_RUN_COMPLETE)


func return_to_heroes() -> void:
	fsm.change_state(GameFsm.HERO_SELECT)
