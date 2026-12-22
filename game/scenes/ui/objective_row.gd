class_name ObjectiveRow
extends PanelContainer
## hud-clarity, ui-shell "Objective row" (la-travesia moved it one row down, under the journey row):
## one thin dark row under the clock and journey rows naming the local
## player's goal (Objective), sized to its line and centred under the clock, inside BAND. An empty
## line hides it. RunHud decides the line each frame and when the row yields (a sign note, a screen);
## the row only redraws when its line changes. Drawing only.
## la-pantalla-responde: a goal that is new pops and is sun yellow for GOAL_S; one whose count moved only
## pops; the same goal back from under a paper does nothing. It waits for a dark screen to clear.

## la-pantalla-responde: the player's goal is another one now (not a count that moved). For a sound.
signal goal_changed(line: String)

## The row's whole band: x 152 to 380 under the journey row, y 32 to 42.
const BAND: Rect2 = Rect2(152.0, 32.0, 228.0, 10.0)
const GOAL_S: float = 1.5

# la-pantalla-responde: the last goal on show and its language, and what the row has still to say of it.
var _goal: String = ""
var _goal_locale: String = ""
var _moved: bool = false
var _new: bool = false

@onready var label: Label = $Line


## Shows `line`, or hides the row when it is empty.
func show_line(line: String) -> void:
	visible = not line.is_empty()
	_answer(line)
	if line == label.text:
		return
	label.text = line
	if line.is_empty():
		return
	var margins: Vector2 = get_theme_stylebox(&"panel").get_minimum_size()
	var width: float = minf(label.get_minimum_size().x + margins.x, BAND.size.x)
	size = Vector2(width, BAND.size.y)
	position = Vector2(BAND.position.x + floorf((BAND.size.x - width) / 2.0), BAND.position.y)


func _answer(line: String) -> void:
	if line.is_empty():
		return
	if line != _goal:
		_moved = _goal_locale == Habla.locale
		_new = _moved and (_new or not HudPop.only_digits_moved(_goal, line))
		_goal = line
		_goal_locale = Habla.locale
	if not _moved:
		return
	var fade: ScreenFade = ScreenFade.over(self)
	if fade != null and fade.is_busy():
		return
	HudPop.play(self, HudPop.POP, Vector2.DOWN)
	if _new:
		HudTint.hold(label, HudStyle.SUN, GOAL_S)
		goal_changed.emit(line)
	_moved = false
	_new = false
