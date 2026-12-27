class_name WindowKeys
extends Node
## la-otra-mitad (ui-shell "The window follows the settings"): the keys that belong to the window and not to the run, so
## they work in the paused menu of a run alone as they do everywhere else.

signal fullscreen_pressed


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_fullscreen"):
		get_viewport().set_input_as_handled()
		fullscreen_pressed.emit()
