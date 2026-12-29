class_name WindowPort
extends RefCounted

## Порт окон: FSM просит открыть экран, вью решает как показать.

signal window_requested(window_id: StringName)

var current_window: StringName = &""


func show_window(window_id: StringName) -> void:
	current_window = window_id
	window_requested.emit(window_id)
