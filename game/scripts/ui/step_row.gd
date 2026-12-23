class_name StepRow
extends Button
## cada-oficio-su-lugar (ui-shell "The mirror of Tu pinta"): a button that goes through a list, with an
## arrow at each end: a press goes on, a press on its left arrow (or the left key) goes back, and the
## right key goes on. A finger and a mouse can so go both ways.

## The row was stepped: 1 on, -1 back.
signal stepped(direction: int)

## The arrow of the right end; the left one is it turned round. A row with none only goes on: on a phone
## the arrows are buttons of their own beside it.
@export var arrow: Texture2D = null

## The arrows' room at each end, and how much of the left end goes back when pressed.
const ARROW_GAP: float = 6.0
const BACK_PX: float = 24.0
## What steps the row besides a press, and which way.
const KEYS: Dictionary[StringName, int] = {&"ui_left": -1, &"ui_right": 1}

# The press under way began on the left arrow.
var _going_back: bool = false


func _ready() -> void:
	draw.connect(_draw_arrows)


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.button_index == MOUSE_BUTTON_LEFT:
		if click.pressed:
			_going_back = arrow != null and click.position.x < BACK_PX
		else:
			# Let go outside, no press comes: the next one, from a key, goes on.
			set_deferred(&"_going_back", false)
		return
	for action: StringName in KEYS:
		if not event.is_action_pressed(action):
			continue
		# se-ve-el-cambio: a stick reports a press with every move past its dead zone: only the first is one.
		if not event is InputEventJoypadMotion or Input.is_action_just_pressed_by_event(action, event):
			stepped.emit(KEYS[action])
		accept_event()
		return


func _pressed() -> void:
	var back: bool = _going_back
	_going_back = false
	stepped.emit(-1 if back else 1)


func _draw_arrows() -> void:
	if arrow == null:
		return
	var ink: Color = get_theme_color(&"font_focus_color" if has_focus() else &"font_color")
	var top: float = floorf((size.y - arrow.get_height()) * 0.5)
	var wide: float = arrow.get_width()
	draw_texture(arrow, Vector2(size.x - ARROW_GAP - wide, top), ink)
	draw_texture_rect(arrow, Rect2(ARROW_GAP, top, -wide, arrow.get_height()), false, ink)
