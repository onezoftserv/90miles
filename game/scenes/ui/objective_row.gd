class_name ObjectiveRow
extends PanelContainer
## hud-clarity, ui-shell "Objective row" (la-travesia moved it one row down, under the journey row):
## one thin dark row under the clock and journey rows naming the local
## player's goal (Objective), sized to its line and centred under the clock, inside BAND unless its words are wider. An empty
## line hides it. RunHud decides the line each frame and when the row yields (a sign note, a screen);
## the row only redraws when its line changes. Drawing only.
## la-pantalla-responde: a goal that is new pops and is sun yellow for GOAL_S; one whose count moved only
## pops; the same goal back from under a paper does nothing. It waits for a dark screen to clear.

## la-pantalla-responde: the player's goal is another one now (not a count that moved). For a sound.
signal goal_changed(line: String)

## The row's whole band: x 206 to 434 under the top window, y 32 to 42.
const BAND: Rect2 = Rect2(206.0, 32.0, 228.0, 10.0)
## que-se-vea-de-lejos: with large letters it stands against the window over it, and may be wider than it.
const LARGE_BAND: Rect2 = Rect2(170.0, 30.0, 300.0, 15.0)
## The most its words take in large letters, between the meters and the friends. A longer line, one that names three
## friends, is read in the small ones.
const LARGE_WORDS_PX: float = 350.0
## Where a row that gives way to the weather may begin: past the meters' window.
const LARGE_LEFT_PX: float = 138.0
const GOAL_S: float = 1.5

# la-pantalla-responde: the last goal on show and its language, and what the row has still to say of it.
var _goal: String = ""
var _goal_locale: String = ""
var _moved: bool = false
var _new: bool = false

var _urgent: bool = false
# Where it has to end with large letters, in the HUD's pixels.
var _end_px: float = INF

@onready var label: Label = $Row/Line


## Shows `line`, or hides the row when it is empty. `urgent` (en-el-suelo) writes it in the sun yellow of
## what is picked, for a player whose seconds are counted.
func show_line(line: String, urgent: bool = false) -> void:
	visible = not line.is_empty()
	if urgent != _urgent:
		_urgent = urgent
		HudTint.rest(label)
		if urgent:
			label.add_theme_color_override(&"font_color", HudStyle.SUN)
		else:
			label.remove_theme_color_override(&"font_color")
	_answer(line)
	if line == label.text:
		return
	label.text = line
	if line.is_empty():
		return
	_place()


## The row's whole band, by the size of the letters.
static func band() -> Rect2:
	return LARGE_BAND if Letra.is_large() else BAND


## How much lower whatever stands under the row stands with the letters of now.
static func drop_px() -> float:
	return band().end.y - BAND.end.y


## Lays the row out for the letters asked for now.
func dress() -> void:
	_place()


## With large letters it ends at `x` at most (INF: wherever its words do): it stands more to the left for that, and with
## no room there it is read in the small ones.
func stop_at(x: float) -> void:
	if x != _end_px:
		_end_px = x
		_place()


func _place() -> void:
	var room: Rect2 = band()
	var edges: float = get_theme_stylebox(&"panel").get_minimum_size().x
	var most: float = minf(LARGE_WORDS_PX, _end_px - LARGE_LEFT_PX - edges)
	Letra.dress(label, true, Letra.Size.NORMAL if Letra.width_px(label.text) > most else Letra.size)
	# As wide as its words: a row that names three friends goes past the band, to both sides alike.
	var width: float = get_combined_minimum_size().x
	size = Vector2(width, room.size.y)
	var left: float = room.position.x + floorf((room.size.x - width) / 2.0)
	position = Vector2(minf(left, _end_px - width) if Letra.is_large() else left, room.position.y)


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
