class_name ReadOn
extends Node
## los-menus-en-grande: up and down in a text longer than its box. A stick reports a press with every move past its
## dead zone, and one push of it is one step; and a direction of a gamepad that is held goes on by itself, as a
## keyboard's keys do. Whoever owns the box takes the steps (`takes`, `way_of`); `hold` does the rest.

const WAYS: Dictionary[StringName, int] = {&"ui_down": 1, &"ui_up": -1}
## How long a direction is held before it goes on, and how fast then: a row of large letters every 60 ms.
const AFTER_S: float = 0.4
const PX_S: float = 260.0

var box: ScrollContainer = null
## Whether up and down are the box's now.
var may: Callable = func() -> bool: return true
var _held_s: float = 0.0
var _part_px: float = 0.0


## A held direction goes on in `box` while `may` says so.
static func hold(in_box: ScrollContainer, while_so: Callable) -> void:
	for child: Node in in_box.get_children():
		if child is ReadOn:
			return
	var made := ReadOn.new()
	made.box = in_box
	made.may = while_so
	in_box.add_child(made)


## How far down is held now, up being less than nothing.
static func held() -> float:
	return Input.get_axis(&"ui_up", &"ui_down")


## Whether `event` is up or down, the moves of a stick already pushed among them.
static func takes(event: InputEvent) -> bool:
	return WAYS.keys().any(func(way: StringName) -> bool: return event.is_action_pressed(way, true))


## 1 down, -1 up, and 0 for what is not a new step.
static func way_of(event: InputEvent) -> int:
	for way: StringName in WAYS:
		if event.is_action_pressed(way, true):
			return 0 if is_same_push(event, way) else WAYS[way]
	return 0


## se-ve-el-cambio: whether `event` only moves a stick that `action` had already counted.
static func is_same_push(event: InputEvent, action: StringName) -> bool:
	return event is InputEventJoypadMotion and event.is_action_pressed(action) and not Input.is_action_just_pressed_by_event(action, event)


func _process(delta: float) -> void:
	# Above nothing just from where a push counts as a step: the stick's dead zone is taken off already.
	var way: float = held()
	if InputLabels.current != InputLabels.Device.GAMEPAD or way == 0.0 or not may.call():
		_held_s = 0.0
		_part_px = 0.0
		return
	_held_s += delta
	if _held_s < AFTER_S:
		return
	_part_px += signf(way) * PX_S * delta
	box.scroll_vertical += int(_part_px)
	_part_px -= int(_part_px)
