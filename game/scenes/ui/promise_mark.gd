class_name PromiseMark
extends Control
## la-promesa (ui-shell "Promise mark"): the small mark on the HUD's Salud row. It sits inside the
## Salud bar's box and draws two things from the bound meters' synced state: the part of the bar a
## promise gave up, dark, from the lowered maximum to the bar's end; and in it a candle stub, lit
## while the promise is still owed and out (a thread of smoke) once it was kept. No number, no
## word, no new row. It reads one SurvivalMeters node and writes nothing. Drawing only.

const NODE_NAME: StringName = &"PromiseMark"
const ANNOUNCE_META: StringName = &"promise_lines"
const WAX: Color = Color("#cbdbfc")
const FLAME: Color = Color("#fbf236")
const SMOKE: Color = Color("#847e87")
const EDGE: Color = Color("#eec39a")
## The candle: 2 px of wax under 2 px of flame, this wide.
const CANDLE_WIDTH_PX: float = 2.0

## The row whose box carries the mark (MetersHud sets it).
var row: MeterBar = null

var _meters: SurvivalMeters = null
var _shown_max: float = SurvivalMeters.MAX_VALUE
var _shown_promise: int = SurvivalMeters.Promise.NONE


func _init() -> void:
	name = NODE_NAME
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Shows `meters` from now on (null: nothing).
func bind(meters: SurvivalMeters) -> void:
	_meters = meters
	step()


## The local player's promise lines on the notice row: when it is made and when it is kept. The
## lines are this peer's own, from the synced state; nothing is sent.
static func announce(meters: SurvivalMeters, notice: HudNotice, session: CoopSession) -> void:
	if meters == null or notice == null:
		return
	var tuning: PromesaTuning = PromesaTuning.standard()
	var say: Callable = func(kept: bool) -> void:
		if not is_instance_valid(notice):
			return
		var locale: String = CoopSession.locale_of(session) if is_instance_valid(session) else CoopSession.DEFAULT_LOCALE
		notice.show_line(tuning.kept_line(locale) if kept else tuning.made_line(locale), tuning.line_s, HudNotice.Priority.NEWS)
		play_cue(tuning.kept_cue if kept else tuning.made_cue)
	# A HUD made again for the same body takes the lines over from the one before.
	for old: Variant in meters.get_meta(ANNOUNCE_META, []):
		if old is Array and (old as Array).size() == 2:
			var heard: Callable = old[1]
			var from: Signal = meters.promise_made if old[0] else meters.promise_kept
			if from.is_connected(heard):
				from.disconnect(heard)
	var on_made: Callable = say.bind(false)
	var on_kept: Callable = say.bind(true)
	meters.promise_made.connect(on_made)
	meters.promise_kept.connect(on_kept)
	meters.set_meta(ANNOUNCE_META, [[true, on_made], [false, on_kept]])


## Plays `id` when the sound bank has it as a one-shot; any other id is silent.
static func play_cue(id: StringName) -> void:
	if id.is_empty() or AudioManager.bank == null:
		return
	var sound: SoundData = AudioManager.bank.entry(id)
	if sound != null and sound.stream != null and not sound.loop:
		AudioManager.play_sfx(id)


## Whether the mark shows a candle now, and whether it burns.
func shows_candle() -> bool:
	return _shown_promise != SurvivalMeters.Promise.NONE


func burning() -> bool:
	return _shown_promise == SurvivalMeters.Promise.OWED


## The part of the bar given up, in the box's pixels (x from, x to); empty (equal) with a full maximum.
func cut_range() -> Vector2:
	var left: float = 1.0 + _fill().x * clampf(_shown_max / SurvivalMeters.MAX_VALUE, 0.0, 1.0)
	return Vector2(roundf(left), 1.0 + _fill().x)


# The bar's fill area, in the letters its row has now.
func _fill() -> Vector2:
	return row.fill_size() if is_instance_valid(row) else MeterBar.FILL_SIZE


## One frame: follows the bound meters (MetersHud steps it; a freed body shows nothing new).
func step() -> void:
	var meters: SurvivalMeters = _meters if _meters != null and is_instance_valid(_meters) else null
	var max_now: float = meters.health_max if meters != null else SurvivalMeters.MAX_VALUE
	var promise_now: int = meters.promise if meters != null else SurvivalMeters.Promise.NONE
	if row != null and is_instance_valid(row) and get_parent() != row.box and row.box != null:
		if get_parent() != null:
			get_parent().remove_child(self)
		row.box.add_child(self)
		position = Vector2.ZERO
	var taller: bool = row != null and is_instance_valid(row) and row.box != null and size != row.box.size
	if taller:
		size = row.box.size
	if max_now == _shown_max and promise_now == _shown_promise and not taller:
		return
	_shown_max = max_now
	_shown_promise = promise_now
	queue_redraw()


func _draw() -> void:
	var cut: Vector2 = cut_range()
	if cut.y - cut.x >= 1.0:
		draw_rect(Rect2(cut.x, 1.0, cut.y - cut.x, _fill().y), HudStyle.OUTLINE)
		draw_rect(Rect2(cut.x, 1.0, 1.0, _fill().y), EDGE)
	if not shows_candle():
		return
	# In the middle of the part given up, or at the bar's end when that part is too thin.
	var x: float = maxf(cut.x + 2.0, floorf((cut.x + cut.y - CANDLE_WIDTH_PX) / 2.0) + 1.0)
	x = minf(x, cut.y - CANDLE_WIDTH_PX)
	# que-se-vea-de-lejos: a taller bar is a taller candle, its foot on the bar's.
	var foot: float = _fill().y - MeterBar.FILL_SIZE.y
	draw_rect(Rect2(x, 4.0, CANDLE_WIDTH_PX, 2.0 + foot), WAX)
	if burning():
		draw_rect(Rect2(x, 2.0, CANDLE_WIDTH_PX, 2.0), FLAME)
	else:
		draw_rect(Rect2(x + 1.0, 1.0, 1.0, 1.0), SMOKE)
		draw_rect(Rect2(x, 2.0, 1.0, 2.0), SMOKE)
