class_name JourneyRow
extends HBoxContainer
## la-travesia, ui-shell "Journey row": the run's one progress figure (Brogue's depth number, in
## miles), a thin dark row under the clock at BAND. Left, "Milla 20 de 90"; right, a track of the
## journey's 90 miles, to scale: a pip at each stop's mile (cream once reached, the sun yellow and
## taller for the island the party stands on, the dark track colour ahead) and a green land mark at
## the end. During a crossing the miles advance with the crossing's progress (`Journey.mile_between`)
## and a sun-yellow marker sails the track between two pips (a crossing to or from an off-graph cay
## is given progress 0 by RunHud: the miles stay at the island left and the marker rests on its pip). When the party arrives on an island
## whose act differs from the one it left, the words give way to the act's name ("Los cayos") in
## the sun yellow for ACT_SHOW_S of the time the row is on show (the screen of the arrival and its paper
## card cover the row first; the name waits for both to leave). Every number comes from Journey and the island index every peer
## holds, so the row is the same on every peer. RunHud feeds it every frame and hides it while a
## sign note is open or a screen is over the run. Nothing moves but the marker: no blink, no fade.
## Drawing only.

## What a stop's pip says.
enum Stop { REACHED, CURRENT, AHEAD }

const BAND: Rect2 = Rect2(210.0, 17.0, 220.0, 10.0)
## que-se-vea-de-lejos: with large letters only a new act's name is said, in the clock's own row.
const LARGE_BAND: Rect2 = Rect2(236.0, 6.0, 168.0, 16.0)
## The words' column, as wide as the clock's over it, so the track starts under the day's strip.
const WORDS_WIDTH_PX: float = 94.0
## Seconds an act's name shows on arrival.
const ACT_SHOW_S: float = 4.0
const PIP_SIZE: Vector2 = Vector2(3.0, 3.0)
const CURRENT_SIZE: Vector2 = Vector2(3.0, 5.0)
const MARKER_SIZE: Vector2 = Vector2(2.0, 5.0)
const LAND_WIDTH_PX: float = 5.0

## The island the party is on (1-based), and the share of the crossing leaving it (-1 ashore).
var index: int = 1
var progress: float = -1.0

var _label: Label = Label.new()
var _track: Control = Control.new()
var _has_index: bool = false
var _act_left_s: float = 0.0
var _act_name: String = ""
var _mile_text: String = ""


func _ready() -> void:
	_label.name = &"Words"
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.custom_minimum_size = Vector2(WORDS_WIDTH_PX, 0.0)
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
	add_child(_label)
	_track.name = &"Track"
	_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_track.draw.connect(_draw_track)
	add_child(_track)


func _process(delta: float) -> void:
	step(delta)


## Lays the row out for the letters asked for now: the miles and their track, or an act's name alone.
func dress() -> void:
	var large: bool = Letra.is_large()
	var band: Rect2 = LARGE_BAND if large else BAND
	Letra.dress(_label, true)
	_track.visible = not large
	_label.custom_minimum_size.x = band.size.x if large else WORDS_WIDTH_PX
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if large else HORIZONTAL_ALIGNMENT_LEFT
	position = band.position
	size = band.size


## One frame of the act's name; tests step it by hand.
func step(delta: float) -> void:
	# The name's time runs only while the row can be read: a paper card over it holds the name back, and
	# que-la-musica-respire so does the screen of the landing.
	if _act_left_s <= 0.0 or not is_visible_in_tree() or ScreenFade.hides(self):
		return
	_act_left_s -= delta
	if _act_left_s <= 0.0:
		_show_words()


## Shows the party on island `island_index`, `sea_progress` (0 to 1) of the way through the crossing
## that leaves it, or ashore (negative). `locale` picks the words.
func show_journey(island_index: int, sea_progress: float, text: HudText, locale: String) -> void:
	var arrived: bool = _has_index and island_index != index
	var act_changed: bool = arrived and Journey.act(island_index) != Journey.act(index)
	var changed: bool = not _has_index or island_index != index or not is_equal_approx(sea_progress, progress)
	_has_index = true
	index = island_index
	progress = sea_progress
	var mile_text: String = text.line(&"journey_mile", locale) % [mile(), Journey.total_miles()]
	if act_changed:
		_act_left_s = ACT_SHOW_S
	if _act_left_s > 0.0:
		_act_name = Journey.act_name(Journey.act(index), locale.begins_with("en"))
	if mile_text != _mile_text or act_changed:
		_mile_text = mile_text
		_show_words()
	if changed:
		_track.queue_redraw()


## Forgets the island seen: the next one shown announces nothing (a new run, a rebind).
func forget() -> void:
	_has_index = false
	_act_left_s = 0.0
	_show_words()


## Miles from Cuba now.
func mile() -> int:
	return Journey.mile_between(index, progress) if at_sea() else Journey.mile_at(index)


func at_sea() -> bool:
	return progress >= 0.0


## Whether an act's name shows in place of the miles.
func announcing() -> bool:
	return _act_left_s > 0.0


## que-la-musica-respire: seconds the act's name has been up where it could be read, 0 with none up.
func announced_s() -> float:
	return ACT_SHOW_S - _act_left_s if announcing() else 0.0


## The words on show: the miles, or an act's name.
func words() -> String:
	return _label.text


## The words' colour now: cream for the miles, the sun yellow for an act's name.
func words_color() -> Color:
	return _label.get_theme_color(&"font_color")


## One entry per stop of the journey: reached, the one the party stands on, or ahead. At sea the
## island left is reached and none is current.
func stops() -> Array[Stop]:
	return stop_states(index, at_sea())


## The same for a party on island `island_index`, or on the crossing that leaves it (`sea`); the
## run menu's libreta page draws its route from it (libreta-page).
static func stop_states(island_index: int, sea: bool) -> Array[Stop]:
	var states: Array[Stop] = []
	for i: int in range(1, Journey.island_count() + 1):
		if i < island_index or (i == island_index and sea):
			states.append(Stop.REACHED)
		elif i == island_index:
			states.append(Stop.CURRENT)
		else:
			states.append(Stop.AHEAD)
	return states


## The x of `miles` on the track, in the track's own pixels (the land mark keeps the far end).
func mile_x(miles: float) -> float:
	var total: float = float(Journey.total_miles())
	var length: float = _track.size.x - LAND_WIDTH_PX - 3.0
	return 1.0 + roundf(length * clampf(miles / total, 0.0, 1.0)) if total > 0.0 else 1.0


## The track's rect on screen.
func track_rect() -> Rect2:
	return _track.get_global_rect()


func _show_words() -> void:
	var shown_act: bool = _act_left_s > 0.0 and not _act_name.is_empty()
	_label.text = _act_name if shown_act else _mile_text
	_label.add_theme_color_override(&"font_color", HudStyle.SUN if shown_act else HudStyle.CREAM)


func _draw_track() -> void:
	var mid: float = floorf(_track.size.y / 2.0)
	var from: float = mile_x(0.0)
	var to: float = mile_x(float(Journey.total_miles()))
	var here: float = mile_x(float(mile()))
	_track.draw_rect(Rect2(from, mid, to - from, 1.0), HudStyle.TRACK)
	_track.draw_rect(Rect2(from, mid, here - from, 1.0), HudStyle.CREAM)
	var states: Array[Stop] = stops()
	for i: int in states.size():
		var x: float = mile_x(float(Journey.mile_at(i + 1)))
		match states[i]:
			Stop.REACHED:
				_track.draw_rect(_centred(x, mid, PIP_SIZE), HudStyle.CREAM)
			Stop.CURRENT:
				_track.draw_rect(_centred(x, mid, CURRENT_SIZE).grow(1.0), HudStyle.OUTLINE)
				_track.draw_rect(_centred(x, mid, CURRENT_SIZE), HudStyle.SUN)
			Stop.AHEAD:
				_track.draw_rect(_centred(x, mid, PIP_SIZE), HudStyle.TRACK)
	# Land: a low green mound past the last mile.
	_track.draw_rect(Rect2(to + 1.0, mid - 1.0, LAND_WIDTH_PX, 3.0), HudStyle.GREEN)
	_track.draw_rect(Rect2(to + 2.0, mid - 2.0, LAND_WIDTH_PX - 2.0, 1.0), HudStyle.GREEN)
	if at_sea():
		var marker := Rect2(Vector2(here - MARKER_SIZE.x / 2.0, mid + 0.5 - MARKER_SIZE.y / 2.0).round(), MARKER_SIZE)
		_track.draw_rect(marker.grow(1.0), HudStyle.OUTLINE)
		_track.draw_rect(marker, HudStyle.SUN)


func _centred(x: float, mid: float, extent: Vector2) -> Rect2:
	return Rect2(x - floorf(extent.x / 2.0), mid - floorf(extent.y / 2.0), extent.x, extent.y)
