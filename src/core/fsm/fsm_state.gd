class_name FsmState
extends RefCounted

## Базовое состояние: enter включает поведение, exit снимает подписки.

var fsm: Fsm
var state_id: StringName = &""


func setup(owner_fsm: Fsm, id: StringName) -> void:
	fsm = owner_fsm
	state_id = id


func enter(_payload: Variant = null) -> void:
	pass


func exit() -> void:
	pass


func tick(_delta: float) -> void:
	pass
