extends Node

signal pause_requested

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		pause_requested.emit()
		get_viewport().set_input_as_handled()
