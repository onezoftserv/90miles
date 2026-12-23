class_name JourneyStrip
extends VBoxContainer
## hasta-donde-llegaste: how far a run got of the journey's 90 miles, on the run summary. One line of words
## ("Milla 52 de 90. ¡Más lejos que nunca! Antes: 35.") over a strip of dark sea, to scale: land at both
## ends, a pip at each stop's mile (lit once reached), a flag where this install's best run before this one
## got to, and a little raft that sails from Cuba to this run's mile when the summary opens. A run that beat
## the best takes the flag along to its own mile. Under "Reducir destellos" the raft is there at once. Every
## number comes from the RunSummary and Journey, so it reads the same with one player or four. Built in code,
## like the summary's rows; drawing only.

## What the words say after the mile, the first that fits.
const HERE: String = "Milla %d de %d. %s"
## la-balsa-con-nombre: before them, the raft's name when it has one.
const ABOARD: String = "%s: milla %d de %d. %s"
const LANDED: String = "Se acabó el mar."
## The party landed and this player had died on the way.
const LANDED_WITHOUT: String = "Tu gente llegó. Que te guarden café."
const STAYED: String = "Y aquí se está de lo más bien."
const NEAR_LAND: String = "¡A %d millas de la Yuma!"
const NEAR_LAND_ONE: String = "¡A una milla de la Yuma!"
const FIRST: String = "Primera marca: ya hay a quién ganarle."
const RECORD: String = "¡Más lejos que nunca! Antes: %d."
const SAME: String = "Igualito que tu mejor viaje."
const SHORT_OF_IT: String = "Te faltaron %d pa' tu marca."
const SHORT_OF_IT_ONE: String = "Te faltó una pa' tu marca."
const BEHIND: String = "Tu marca: %d."
const BEHIND_LANDED: String = "Tu marca: la otra orilla."
## From how many miles of land, and of the best run, the words count what was missing.
const NEAR_LAND_MILES: int = 20
const NEAR_BEST_MILES: int = 10

const STRIP_HEIGHT_PX: float = 20.0
## The track keeps this far from the strip's ends, where the land is.
const SHORE_PX: float = 14.0
## Seconds the raft takes to sail the whole 90 miles; a shorter run takes its share.
const SAIL_S: float = 2.4
## The raft passed the best run's flag and took it along.
const RECORD_SOUND: StringName = &"morale_up"
const PIP_SIZE: Vector2 = Vector2(3.0, 3.0)

## The run's mile (-1: none told, the strip hides) and the best before it.
var mile: int = -1
var best_before: int = 0
## Where the raft is on its way to `mile`.
var shown_mile: float = 0.0

var words: Label = Label.new()
var strip: Control = Control.new()


func _init() -> void:
	name = "JourneyStrip"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override(&"separation", 3)
	words.name = "Words"
	words.theme_type_variation = &"PanelLabel"
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(words)
	strip.name = "Strip"
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.custom_minimum_size = Vector2(0.0, STRIP_HEIGHT_PX)
	strip.draw.connect(_draw_strip)
	add_child(strip)


func _process(delta: float) -> void:
	step(delta)


## One frame of the raft's way out; tests step it by hand. It waits while the summary is hidden (under a
## landing card).
func step(delta: float) -> void:
	if arrived() or not is_visible_in_tree():
		return
	shown_mile = minf(shown_mile + float(Journey.total_miles()) / SAIL_S * delta, float(mile))
	if HurtCues.reduce_flashes:
		shown_mile = float(mile)
	if arrived() and is_record() and best_before > 0:
		AudioManager.play_sfx(RECORD_SOUND)
	strip.queue_redraw()


## Shows `shown`'s run; hidden when it does not tell its mile.
func show_run(shown: RunSummary) -> void:
	mile = shown.mile
	best_before = shown.best_mile_before
	shown_mile = 0.0
	visible = mile >= 0
	words.text = words_for(shown)
	strip.queue_redraw()


## Whether the raft is at the run's mile.
func arrived() -> bool:
	return shown_mile >= float(mile)


## Whether this run got further than every run before it.
func is_record() -> bool:
	return mile > best_before


## The words over the strip for `shown`'s run ("" when it does not tell its mile).
static func words_for(shown: RunSummary) -> String:
	if shown.mile < 0:
		return ""
	if not shown.raft_name.is_empty():
		return Habla.t(ABOARD) % [shown.raft_name, shown.mile, Journey.total_miles(), _remark(shown)]
	return Habla.t(HERE) % [shown.mile, Journey.total_miles(), _remark(shown)]


static func _remark(shown: RunSummary) -> String:
	var total: int = Journey.total_miles()
	var left: int = total - shown.mile
	var short_by: int = shown.best_mile_before - shown.mile
	if left <= 0:
		return Habla.t(LANDED_WITHOUT if shown.landed and not shown.ending else LANDED)
	if shown.stayed:
		return Habla.t(STAYED)
	if left <= NEAR_LAND_MILES:
		return Habla.t(NEAR_LAND_ONE) if left == 1 else Habla.t(NEAR_LAND) % left
	if shown.best_mile_before <= 0:
		return Habla.t(FIRST)
	if short_by < 0:
		return Habla.t(RECORD) % shown.best_mile_before
	if short_by == 0:
		return Habla.t(SAME)
	if shown.best_mile_before >= total:
		return Habla.t(BEHIND_LANDED)
	if short_by == 1:
		return Habla.t(SHORT_OF_IT_ONE)
	if short_by <= NEAR_BEST_MILES:
		return Habla.t(SHORT_OF_IT) % short_by
	return Habla.t(BEHIND) % shown.best_mile_before


## The x of `miles` on the strip, in its own pixels.
func mile_x(miles: float) -> float:
	var total: float = float(Journey.total_miles())
	var length: float = strip.size.x - SHORE_PX * 2.0
	return SHORE_PX + roundf(length * clampf(miles / total, 0.0, 1.0)) if total > 0.0 else SHORE_PX


## The mile the flag stands at now: the best before this run, or the raft's own once it has passed it.
## 0 or less: no flag (a first run's raft has not left yet).
func flag_mile() -> float:
	return maxf(float(best_before), shown_mile)


func _draw_strip() -> void:
	var sea: float = strip.size.y - 5.0
	strip.draw_rect(Rect2(Vector2.ZERO, strip.size), HudStyle.OUTLINE)
	var from: float = mile_x(0.0)
	var to: float = mile_x(float(Journey.total_miles()))
	var here: float = mile_x(shown_mile)
	strip.draw_rect(Rect2(from, sea, to - from, 1.0), HudStyle.TRACK)
	strip.draw_rect(Rect2(from, sea, here - from, 1.0), HudStyle.CREAM)
	for index: int in range(1, Journey.island_count() + 1):
		var at: float = float(Journey.mile_at(index))
		strip.draw_rect(Rect2(mile_x(at) - 1.0, sea - 1.0, PIP_SIZE.x, PIP_SIZE.y), HudStyle.CREAM if at <= shown_mile else HudStyle.TRACK)
	_draw_cuba(from - 2.0)
	_draw_florida(to + 2.0)
	var flag: float = flag_mile()
	if flag > 0.0:
		_draw_flag(mile_x(flag), sea)
	_draw_raft(here, sea)


# Cuba at the left end, up to its beach at `shore`: a low hill and a palm.
func _draw_cuba(shore: float) -> void:
	var foot: float = strip.size.y
	strip.draw_rect(Rect2(0.0, foot - 4.0, shore, 4.0), HudStyle.CREAM)
	strip.draw_rect(Rect2(0.0, foot - 6.0, shore - 3.0, 4.0), HudStyle.GREEN)
	strip.draw_rect(Rect2(0.0, foot - 7.0, shore - 7.0, 1.0), HudStyle.GREEN)
	strip.draw_rect(Rect2(7.0, foot - 13.0, 1.0, 7.0), HudStyle.ORANGE)
	strip.draw_rect(Rect2(5.0, foot - 14.0, 5.0, 1.0), HudStyle.GREEN)
	strip.draw_rect(Rect2(4.0, foot - 13.0, 1.0, 2.0), HudStyle.GREEN)
	strip.draw_rect(Rect2(10.0, foot - 13.0, 1.0, 2.0), HudStyle.GREEN)


# Florida at the right end, from its beach at `shore`: flat, with its buildings lit.
func _draw_florida(shore: float) -> void:
	var foot: float = strip.size.y
	var width: float = strip.size.x - shore
	strip.draw_rect(Rect2(shore, foot - 4.0, width, 4.0), HudStyle.CREAM)
	strip.draw_rect(Rect2(shore + 3.0, foot - 5.0, width - 3.0, 3.0), HudStyle.GREEN)
	strip.draw_rect(Rect2(shore + 4.0, foot - 11.0, 3.0, 6.0), HudStyle.TRACK)
	strip.draw_rect(Rect2(shore + 8.0, foot - 15.0, 3.0, 10.0), HudStyle.TRACK)
	for light: Vector2 in [Vector2(5.0, 9.0), Vector2(9.0, 13.0), Vector2(9.0, 10.0), Vector2(5.0, 7.0)]:
		strip.draw_rect(Rect2(shore + light.x, foot - light.y, 1.0, 1.0), HudStyle.SUN)


# The best run's flag: a pole on the track and a red pennant.
func _draw_flag(x: float, sea: float) -> void:
	strip.draw_rect(Rect2(x, 2.0, 1.0, sea - 2.0), HudStyle.CREAM)
	strip.draw_rect(Rect2(x + 1.0, 2.0, 6.0, 2.0), HudStyle.ALERT)
	strip.draw_rect(Rect2(x + 1.0, 4.0, 4.0, 1.0), HudStyle.ALERT)


# The raft: planks, a mast and a patched sail.
func _draw_raft(x: float, sea: float) -> void:
	strip.draw_rect(Rect2(x - 6.0, sea - 2.0, 13.0, 4.0), HudStyle.OUTLINE)
	strip.draw_rect(Rect2(x - 5.0, sea - 1.0, 11.0, 2.0), HudStyle.ORANGE)
	strip.draw_rect(Rect2(x, sea - 9.0, 1.0, 8.0), HudStyle.ORANGE)
	strip.draw_rect(Rect2(x - 2.0, sea - 8.0, 2.0, 2.0), HudStyle.SUN)
	strip.draw_rect(Rect2(x - 4.0, sea - 6.0, 4.0, 3.0), HudStyle.SUN)
