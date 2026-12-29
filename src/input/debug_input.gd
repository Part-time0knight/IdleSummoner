class_name DebugInput
extends Node

## Отладочный источник: не меняет правила модели, только шлёт команды FSM.

var _fsm: GameFsm
var _enabled: bool = true


func setup(fsm: GameFsm, enabled: bool) -> void:
	_fsm = fsm
	_enabled = enabled
	set_process_unhandled_input(enabled)


func _unhandled_input(event: InputEvent) -> void:
	if not _enabled or _fsm == null:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F8:
				_fsm.debug_skip_fight()
			KEY_F9:
				_fsm.debug_skip_to_room(10)
			KEY_F10:
				_fsm.debug_force_death()
			KEY_F7:
				_fsm.debug_grant_merge_copies()
