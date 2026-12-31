class_name JourneyStrip
extends VBoxContainer
## hasta-donde-llegaste: how far a run got of the journey's 90 miles, on the run summary. One line of words
## ("Milla 52 de 90. ¡Más lejos que nunca! Antes: 35.") over a strip of sea, to scale: land at both
## ends, an island at each stop's mile, a flag where this install's best run before this one
## got to, and a little raft that sails from Cuba to this run's mile when the summary opens. A run that beat
## the best takes the flag along to its own mile. Under "Reducir destellos" the raft is there at once. Every
## number comes from the RunSummary and Journey, so it reads the same with one player or four. Built in code,
## like the summary's rows; drawing only.
## en-que-paro: the strip is painted (SummaryArt): night over a Havana without light, the sun coming up behind
## Miami, a stop dark against the sky until the raft gets there, and the raft's wake from the shore.
## cada-cosa-a-su-hora: it sets out once the picture is clear, and while a death's bells ring it takes its time: it gets
## there as they end, so a record is cheered when it is seen and never over them.

## The raft passed the best run's flag and was cheered for it.
signal cheered

## What the words say after the mile, the first that fits.
const HERE: String = "Milla %d de %d. %s"
## la-balsa-con-nombre: before them, the raft's name when it has one.
const ABOARD: String = "%s: milla %d de %d. %s"
const LANDED: String = "Se acabó el mar."
## tu-mejor-viaje: a landing after the first: with people for the first time, the shortest trip so far, or the one
## to beat.
const LANDED_WITH_PEOPLE: String = "¡Primera vez con gente de los cayos!"
const LANDED_SHORTEST: String = "¡Tu viaje más rápido! Antes: %s."
const LANDED_LONGER: String = "Tu viaje más rápido sigue siendo el de %s."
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

const ART: SummaryArt = preload(SummaryArt.STANDARD_PATH)
## The painted strait's size.
const STRIP_PX: Vector2 = Vector2(560.0, 36.0)
## The two beaches stand this far from the strip's ends.
const SHORE_PX: float = 46.0
## Rows of the strip: the foot of the islands, and the raft's and the flag's.
const ISLES_FOOT: float = 26.0
const RAFT_FOOT: float = 33.0
## The pole's column on the flag's picture.
const POLE_X: float = 1.0
## The wake: its row, a dash and what is left between two, and the colour of foam.
const WAKE_Y: float = 31.0
const WAKE_DASH_PX: float = 2.0
const WAKE_STEP_PX: float = 5.0
const WAKE: Color = Color(0.79607843, 0.85882353, 0.9882353)
## Seconds the raft takes to sail the whole 90 miles; a shorter run takes its share.
const SAIL_S: float = 2.4
## The raft passed the best run's flag and took it along, or landed sooner than ever.
const RECORD_SOUND: StringName = &"morale_up"

## The run's mile (-1: none told, the strip hides) and the best before it.
var mile: int = -1
var best_before: int = 0
## tu-mejor-viaje: this landing beat every one before it.
var shortest: bool = false
## que-viaje-es: false for a run that does not count: no flag.
var compares: bool = true
## Where the raft is on its way to `mile`.
var shown_mile: float = 0.0
## Seconds the raft may not be there yet, and its record not cheered: bells ring.
var ringing_s: float = 0.0
# This run beat the best one, or landed sooner than any, and that was not cheered yet.
var _cheer_due: bool = false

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
	strip.custom_minimum_size = STRIP_PX
	strip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	strip.draw.connect(_draw_strip)
	add_child(strip)


func _process(delta: float) -> void:
	step(EarClock.s(delta))


## One frame of the raft's way out; tests step it by hand. It waits while the summary is hidden (under a
## landing card, or by the fade over the run's end).
func step(delta: float) -> void:
	var left_s: float = ringing_s
	ringing_s = maxf(ringing_s - delta, 0.0)
	if (arrived() and not _cheer_due) or not is_visible_in_tree() or ScreenFade.hides(self):
		return
	if not arrived():
		var pace: float = float(Journey.total_miles()) / SAIL_S
		if left_s > 0.0:
			pace = minf(pace, (float(mile) - shown_mile) / left_s)
		shown_mile = float(mile) if HurtCues.reduce_flashes else minf(shown_mile + pace * delta, float(mile))
		strip.queue_redraw()
	if _cheer_due and arrived() and ringing_s <= 0.0:
		_cheer_due = false
		AudioManager.play_sfx(RECORD_SOUND)
		cheered.emit()


## Shows `shown`'s run; hidden when it does not tell its mile.
func show_run(shown: RunSummary) -> void:
	mile = shown.mile
	best_before = shown.best_mile_before
	shortest = is_shortest(shown)
	compares = shown.counted
	shown_mile = 0.0
	ringing_s = 0.0
	visible = mile >= 0
	_cheer_due = visible and compares and ((is_record() and best_before > 0) or shortest)
	words.text = words_for(shown)
	strip.queue_redraw()


## Whether the raft is at the run's mile.
func arrived() -> bool:
	return shown_mile >= float(mile)


## Whether a record is still to be cheered: what the run won waits for it.
func is_cheer_due() -> bool:
	return _cheer_due


## Whether this run got further than every run before it.
func is_record() -> bool:
	return mile > best_before


## The words over the strip for `shown`'s run ("" when it does not tell its mile).
static func words_for(shown: RunSummary) -> String:
	if shown.mile < 0:
		return ""
	if not shown.raft_name.is_empty():
		return (Habla.t(ABOARD) % [shown.raft_name, shown.mile, Journey.total_miles(), _remark(shown)]).strip_edges()
	# que-viaje-es: with no remark the line ends at the miles.
	return (Habla.t(HERE) % [shown.mile, Journey.total_miles(), _remark(shown)]).strip_edges()


static func _remark(shown: RunSummary) -> String:
	var total: int = Journey.total_miles()
	var left: int = total - shown.mile
	var short_by: int = shown.best_mile_before - shown.mile
	if left <= 0:
		if shown.landed and not shown.ending:
			return Habla.t(LANDED_WITHOUT)
		if shown.first_with_people:
			return Habla.t(LANDED_WITH_PEOPLE)
		if shown.best_trip_before_s > 0:
			return Habla.t(LANDED_SHORTEST if is_shortest(shown) else LANDED_LONGER) % SummaryScreen.format_length(shown.best_trip_before_s)
		return Habla.t(LANDED)
	if shown.stayed:
		return Habla.t(STAYED)
	if left <= NEAR_LAND_MILES:
		return Habla.t(NEAR_LAND_ONE) if left == 1 else Habla.t(NEAR_LAND) % left
	# que-viaje-es: a run that does not count is compared with no earlier one.
	if not shown.counted:
		return ""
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


## tu-mejor-viaje: whether `shown` is a landing its player lived, in less time than any before it.
static func is_shortest(shown: RunSummary) -> bool:
	return shown.ending and shown.landed and shown.best_trip_before_s > 0 and floori(shown.length_s) < shown.best_trip_before_s


## The x of `miles` on the strip, in its own pixels.
func mile_x(miles: float) -> float:
	var total: float = float(Journey.total_miles())
	var length: float = strip.size.x - SHORE_PX * 2.0
	return SHORE_PX + roundf(length * clampf(miles / total, 0.0, 1.0)) if total > 0.0 else SHORE_PX


## The mile the flag stands at now: the best before this run, or the raft's own once it has passed it.
## 0 or less: no flag (a first run's raft has not left yet).
func flag_mile() -> float:
	return maxf(float(best_before), shown_mile) if compares else 0.0


func _draw_strip() -> void:
	strip.draw_texture(ART.strait, Vector2.ZERO)
	var here: float = mile_x(shown_mile)
	for index: int in range(1, Journey.island_count() + 1):
		var at: float = float(Journey.mile_at(index))
		var stop := Rect2(Vector2(mile_x(at) - SummaryArt.ISLE.x * 0.5, ISLES_FOOT - SummaryArt.ISLE.y), SummaryArt.ISLE)
		strip.draw_texture_rect_region(ART.isles, stop, Rect2(isle_cell(index, at <= shown_mile), SummaryArt.ISLE))
	var x: float = mile_x(0.0)
	while x + WAKE_DASH_PX < here - ART.raft.get_width() * 0.5:
		strip.draw_rect(Rect2(x, WAKE_Y, WAKE_DASH_PX, 1.0), WAKE)
		x += WAKE_STEP_PX
	if flag_mile() > 0.0:
		strip.draw_texture(ART.flag, Vector2(mile_x(flag_mile()) - POLE_X, RAFT_FOOT - ART.flag.get_height()))
	strip.draw_texture(ART.raft, Vector2(here - floorf(ART.raft.get_width() * 0.5), RAFT_FOOT - ART.raft.get_height()))


## Where stop `index` (from 1) is on the isles' sheet, `reached` or still far.
static func isle_cell(index: int, reached: bool) -> Vector2:
	return Vector2(float(index - 1), 0.0 if reached else 1.0) * SummaryArt.ISLE
