class_name HeroSelectState
extends FsmState

## Выбор ГГ перед забегом.


func _init() -> void:
	state_id = GameFsm.HERO_SELECT


func enter(_payload: Variant = null) -> void:
	var game := fsm as GameFsm
	game.session.combat_enabled = false
	game.session.management_enabled = false
	game.windows.show_window(GameIds.WINDOW_HERO_SELECT)


func pick_hero(hero_id: StringName) -> void:
	var game := fsm as GameFsm
	game.session.start_hero(hero_id)
	fsm.change_state(GameFsm.COMBAT)
