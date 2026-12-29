class_name DoorChoiceState
extends FsmState

## Между боями: двери, свита, мердж.


func _init() -> void:
	state_id = GameFsm.DOOR_CHOICE


func enter(_payload: Variant = null) -> void:
	var game := fsm as GameFsm
	game.session.combat_enabled = false
	game.session.management_enabled = true
	game.session.rooms.ensure_room(game.session.run, game.session.run.current_room)
	game.windows.show_window(GameIds.WINDOW_DOORS)


func choose_door(choice_index: int) -> void:
	var game := fsm as GameFsm
	if game.session.choose_door(choice_index):
		fsm.change_state(GameFsm.COMBAT)


func go_back() -> void:
	var game := fsm as GameFsm
	if game.session.go_back_entrance():
		game.windows.show_window(GameIds.WINDOW_DOORS)
		game.session.state_dirty.emit()
