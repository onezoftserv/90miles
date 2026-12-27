class_name CrossingHud
extends CanvasLayer
## The crossing's own HUD (crossing "Crossing HUD and telegraphs"; design.md D11): top-centre under
## the day phase and clear of the sign note's place (200, 22)–(440, 60), a strip from the departure
## island to the next with the vessel at the elapsed share and the vessel's integrity, and under it
## the short warning lines: the squall 30 s and 10 s before its hit, a fin as it shows, a leak as it
## opens. In the HUD window kit (hud-window-kit D14): the strip is a `HudPanel` window, the line a
## `HudPanelThin` 10 px row shown only while it says something, both in RunHud's outside-panel group
## so the interact prompt keeps clear of them. lo-que-viene: the track is the crossing in small: the cay
## left behind, the cay ahead (Florida, over the Strait) and what the party rides sailing the water between
## them, the part gone by lighter; the integrity reads cream, orange at half and alert red at a quarter, the
## meter labels' steps.
## la-travesia (ui-shell "Raft chip", "Journey row"): it joins RunHud's crossing HUD group, where the
## run HUD asks it for the viewer's crossing (`shown_to_viewer`), its progress and its vessel
## (`vessel_readout`). While a raft chip shows that vessel, the strip leaves its own integrity words
## out and its track takes the whole strip, so the integrity is said once; without a run HUD (or for
## swimmers, "A nado") the strip reads as before.
## deriva-a-la-vista: on a route that drifts (a current or a trade wind) the strip grows a drift gauge
## under its track, filling east toward the overshoot line (orange, alert red past the warn share),
## and the line row moves down under it; the line says "¡Nos vamos pa'l este!" while the vessel is
## still pushed past the warn share, and tells when a navigator aboard holds the course.
## el-aviso-primero: a danger that was called has the row before anything else (`danger_line`), and the
## crossing's opening pages wait for it. la-ultima-lectura: right after the dangers comes the call that somebody out
## there needs help (`_call_line`).
## la-pantalla-responde: a danger slides into the row under a red edge, with chevrons on the side to row
## (DangerMark); news pops in; a line that ends thins out.
## It only reads its parent crossing, every frame, so every peer draws what it has; only that
## crossing's riders see it.

## la-pantalla-responde: a danger that was not called before has just taken the row. For a sound.
signal danger_told(line: String)

const LAYER: int = 3
## Each window is an empty panel with its text laid over it on the same rect, as the kit's own thin
## rows are (hud_notice.tscn), so the panel keeps its size.
const STRIP_RECT: Rect2 = Rect2(220.0, 68.0, 200.0, 18.0)
const LINE_RECT: Rect2 = Rect2(160.0, 87.0, 320.0, 10.0)
## letra-entera: a line wider than the row shows in up to this many rows, the row growing
## down one HudStyle.ROW_PX for each, broken at its spaces; nothing is cut from its ends.
const LINE_ROWS: int = 2
## tambien-en-grande: the same with large letters, which take a wider row, clear of the raft's window on the
## left, and one row more at the most.
const LARGE_LINE_PX: float = 360.0
const LARGE_LINE_ROWS: int = 3
## The integrity text's inset from the strip's left edge.
const LABEL_INSET_PX: float = 4.0
## The strip's track inside the panel starts after the integrity text, this gap and the cay left behind, and
## keeps at least TRACK_MIN_PX of length; the cay ahead has the last TRACK_END_PX of the strip.
const TRACK_GAP_PX: float = 4.0
const TRACK_MIN_PX: float = 40.0
const TRACK_END_PX: float = 19.0
## lo-que-viene: the strip is the crossing in small. MARKS is a row of cells of the theme: the cay left
## behind, the cay ahead, Florida's coast (the Strait's far shore), then what the party rides, one for each
## DataEnums.Vessel. Each stands SUNK_PX in the water.
const MARKS: StringName = &"crossing_marks"
const MARK_SIZE: Vector2 = Vector2(18.0, 12.0)
const SUNK_PX: float = 2.0
enum Mark { LEFT_BEHIND, AHEAD, COAST, RIDES }
## The water, 4 px deep along the strip's foot: its top row, then the master palette's deep sea dark (still
## to go) and deep sea light (gone by) (hud-window-kit D14), and the wake.
const TRACK_HEIGHT_PX: float = 4.0
const FOOT_PX: float = 2.0
const TRACK_AHEAD: Color = Color("#2a5578")
const TRACK_DONE: Color = Color("#3a6f92")
const CREST_AHEAD: Color = Color("#3a6f92")
const CREST_DONE: Color = Color("#45a9cf")
const CREST_PX: int = 4
const CREST_STEP_PX: int = 7
const WAKE: Color = Color("#cbdbfc")
const WAKE_PX: Array[int] = [1, 2, 4, 7]
## deriva-a-la-vista: the drift gauge, a bar box 2 px tall under the track's outline, and how much
## taller the strip is (and how much lower the line row) while it shows.
const DRIFT_HEIGHT_PX: float = 2.0
const DRIFT_GROW_PX: float = 6.0
## cada-letrero-en-su-sitio: the sea left between a note and the strip under it.
const NOTE_GAP_PX: float = 1.0
## The integrity steps to orange at this share of the vessel's maximum and to alert red at the next.
const WARN_SHARE: float = 0.5
const ALERT_SHARE: float = 0.25

## The peer whose view this is; the session's own by default (tests set it).
var local_peer: int = 0
var text: CrossingText = CrossingText.standard()

## recien-llegao: the line on show, whole, or "" (SeaSigns, for whoever at sea says it).
var shown_line: String = ""

## las-manos-libres: the job the row names to a viewer with nothing to do.
var jobs: CrossingJobs = CrossingJobs.new()

var _panel: PanelContainer
var _label: Label
var _track: Control
var _line_panel: PanelContainer
var _line: Label
# la-pantalla-responde: the red edge and the chevrons, and when the last danger told was called.
var _danger: DangerMark = DangerMark.new()
var _told_at_s: float = -1.0
# The danger `danger_now` read last, and how wide its words are, so a frame reads them once.
var _called: Call = null
var _words_px: float = 0.0
var _track_left_px: float = 60.0
var _known_leaks: int = 0
var _leak_line_until_s: float = -1.0
# coop-hands "Vigía": whether a lookout stood watch last frame, and until when its line shows.
var _had_lookout: bool = false
var _lookout_line_until_s: float = -1.0
# a-flote: the break's line while the raft can float again, and the line when it floats again.
var _could_refloat: bool = false
var _was_refloated: bool = false
var _broke_line_until_s: float = -1.0
# lo-que-dice-la-mar: the line of a vessel that broke for good, and whether the viewer's was seen broken.
var _wrecked_line_until_s: float = -1.0
var _was_broken: bool = false
var _refloated_line_until_s: float = -1.0
# a-bordo-no: whether the viewer was in the water at the last look, and until when the word of the fall stays.
var _was_in_water: bool = false
var _fell_line_until_s: float = -1.0
# a-bordo-con-nombre: each rider's state at the last look, the last of the others who fell in, and until when that stays.
var _riders_seen: Dictionary[int, Crossing.Rider] = {}
var _friend_fell: int = 0
var _friend_line_until_s: float = -1.0
# letra-entera: how many rows the line on show takes.
var _line_rows: int = 1
# lo-justo: how wide the window round that line is (0 before the first).
var _line_wide: float = 0.0
# el-aviso-primero: how long dangers have kept the crossing's opening pages off the row, and the
# crossing's time on the last frame.
var _opening_held_s: float = 0.0
# con-los-ojos-en-el-mar: the opening's page now, how long it has been read, and the last one read enough.
var _opening_page: String = ""
var _opening_up_s: float = 0.0
var _opening_read: String = ""
# al-pasar-la-ola: whether a squall was still to come as the opening's first page went up.
var _squall_ahead: bool = false
# con-los-ojos-en-el-mar: the way round each rock or debris the row called (the plan's number -> CrossingSteer.EAST
# or WEST). la-ultima-lectura: the way from each waterspout too; and the side called to a swimmer, for as long as
# they are in the lane of what comes.
var _called_side: Dictionary[int, int] = {}
var _swim_side: Dictionary[int, int] = {}
# la-ultima-lectura: the turn of each far squall's call (the plan's number -> LineTurn).
var _far_turns: Dictionary[int, LineTurn] = {}
## piedra-al-frente: how long the word of the last rock that hit stays, and the crossing's time at the
## last frame, to see the rocks that came since.
var _struck_line_until_s: float = -1.0
# con-mas-cuento: how many rocks have struck the vessel on this crossing.
var _times_struck: int = 0
var _course_seen_s: float = 0.0
var _seen_s: float = -1.0
# cada-letrero-en-su-sitio: how far the strip and its line stand down now, under a note.
var _drop_px: float = 0.0


func _ready() -> void:
	layer = LAYER
	add_to_group(RunHud.CROSSING_HUD_GROUP)
	_panel = PanelContainer.new()
	_panel.name = "Strip"
	_panel.theme_type_variation = &"HudPanel"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_to_group(RunHud.OUTSIDE_PANEL_GROUP)
	_panel.add_to_group(MetersHud.SHARP_GROUP)
	add_child(_panel)
	_place(_panel, STRIP_RECT)
	_label = Label.new()
	_label.name = "Integrity"
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
	add_child(_label)
	_place(_label, Rect2(STRIP_RECT.position + Vector2(LABEL_INSET_PX, 0.0), Vector2(_track_left_px - LABEL_INSET_PX, STRIP_RECT.size.y)))
	_track = Control.new()
	_track.name = "Track"
	_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_track.position = STRIP_RECT.position
	_track.size = STRIP_RECT.size
	_track.draw.connect(_draw_track)
	add_child(_track)
	_line_panel = PanelContainer.new()
	_line_panel.name = "LinePanel"
	_line_panel.theme_type_variation = &"HudPanelThin"
	_line_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line_panel.add_to_group(RunHud.OUTSIDE_PANEL_GROUP)
	_line_panel.add_to_group(MetersHud.SHARP_GROUP)
	add_child(_line_panel)
	_place(_line_panel, LINE_RECT)
	_line = Label.new()
	_line.name = "Line"
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_line.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
	add_child(_line)
	_place(_line, LINE_RECT)
	_danger.name = "Danger"
	add_child(_danger)
	# The row has said nothing yet, so it has no line to thin out.
	_line_panel.visible = false
	_line.visible = false
	_refresh()


func _process(_delta: float) -> void:
	_refresh()


## Whether the strip shows the drift gauge: the crossing's route drifts (it has an overshoot line).
func shows_drift() -> bool:
	var crossing := get_parent() as Crossing
	return crossing != null and CrossingDrift.cap_of(crossing.route) > 0.0


## The strip's rect now: STRIP_RECT, DRIFT_GROW_PX taller while the drift gauge shows, and under the note
## of what goes on ashore while one is up (cada-letrero-en-su-sitio).
func strip_rect() -> Rect2:
	var rect: Rect2 = STRIP_RECT.grow_side(SIDE_BOTTOM, DRIFT_GROW_PX) if shows_drift() else STRIP_RECT
	rect.position.y += _drop_px
	return rect


## The line row's rect now: LINE_RECT, moved down under a grown strip and, letra-entera, a row taller
## for each further row the line on show takes.
func line_rect() -> Rect2:
	var rect: Rect2 = Rect2(LINE_RECT.position + Vector2(0.0, DRIFT_GROW_PX), LINE_RECT.size) if shows_drift() else LINE_RECT
	rect.position.y += _drop_px
	rect.size.y = Letra.row_px() * clampi(_line_rows, 1, most_rows())
	# lo-justo: as wide as its words, about the same middle.
	if _line_wide > 0.0:
		rect.position.x += floorf((rect.size.x - _line_wide) / 2.0)
		rect.size.x = _line_wide
	return rect


## letra-entera: the room one row's words have, clear of the row's ends. la-flecha-no-tapa: `flagged`, the wider
## row of large letters leaves the danger's flag its place too, so it stands beside the words and clear of the
## raft's window.
static func line_width(flagged: bool = false) -> float:
	var room: float = LARGE_LINE_PX if Letra.is_large() else LINE_RECT.size.x
	if flagged and Letra.is_large():
		room -= 2.0 * DangerMark.flag_px()
	return room - 2.0 * LABEL_INSET_PX


## tambien-en-grande: the most rows a line takes with the letters the player asked for.
static func most_rows() -> int:
	return LARGE_LINE_ROWS if Letra.is_large() else LINE_ROWS


## letra-entera: `text` as the line row shows it: broken at its spaces into rows of `line_width`, at
## most `most_rows` of them (the data keeps every line within them; the test says so).
static func line_rows(text: String, flagged: bool = false) -> PackedStringArray:
	var rows: PackedStringArray = Letra.wrap(text, line_width(flagged))
	return rows.slice(0, most_rows()) if rows.size() > most_rows() else Letra.balance(text, line_width(flagged))


## How far the vessel has drifted toward the overshoot line, 0 to 1, as this peer holds it.
func drift_share() -> float:
	var crossing := get_parent() as Crossing
	return crossing.drift.share(crossing.route) if crossing != null else 0.0


## The drift gauge's fill colour: orange, alert red once the HUD warns of the line.
func drift_color() -> Color:
	var crossing := get_parent() as Crossing
	if crossing != null and drift_share() >= crossing.drift.tuning.warn_share:
		return HudStyle.ALERT
	return HudStyle.ORANGE


# A window keeps `rect` once in the tree (sizing it before it enters lets the theme's default take
# over).
func _place(window: Control, rect: Rect2) -> void:
	window.position = rect.position
	window.size = rect.size


## The share of the crossing gone by, 0 to 1.
func progress() -> float:
	var crossing := get_parent() as Crossing
	return crossing.progress() if crossing != null else 0.0


## Whether this crossing's HUD shows on this peer: the crossing runs and the viewer rides it.
func shown_to_viewer() -> bool:
	var crossing := get_parent() as Crossing
	return crossing != null and crossing.plan != null and not crossing.finished and crossing.peers().has(_viewer())


## What the raft chip shows for the viewer's vessel: the strip's words, the integrity, its maximum
## and, on a raft, its fittings. Null with no vessel (swimmers, a sunk one).
func vessel_readout(locale: String = Habla.locale) -> RaftReadout:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.route == null:
		return null
	var vessel := crossing.vessel_of(_viewer())
	if vessel == null or not vessel.intact():
		return null
	var raft: bool = crossing.route.vessel == DataEnums.Vessel.RAFT
	var fitted: Array[StringName] = []
	if raft and not crossing.is_board_route():
		fitted.assign(crossing.fittings)
	return RaftReadout.of_vessel(integrity_text(locale), vessel.value, vessel.maximum, fitted, raft)


## True while a raft chip shows this crossing's vessel: the strip then leaves its words out.
func chip_covers() -> bool:
	if not is_inside_tree():
		return false
	# By name: the chip's script names the beached Raft, whose scene loads back into the crossing's.
	for node: Node in get_tree().get_nodes_in_group(RaftReadout.CHIP_GROUP):
		var chip := node as Control
		if chip != null and chip.get(&"sea_source") == self and chip.is_visible_in_tree():
			return true
	return false


## The strip's words for the viewer: the vessel's name and its integrity out of its maximum, or
## "A nado" with none.
func integrity_text(locale: String = Habla.locale) -> String:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.route == null:
		return ""
	var vessel := crossing.vessel_of(_viewer())
	if not vessel.intact():
		return HudText.pick(text.swimming, locale)
	var name_pair: PackedStringArray = text.vessel_names.get(int(crossing.route.vessel), text.vessel_names.get(0, PackedStringArray()))
	return "%s %d/%d" % [HudText.pick(name_pair, locale), ceili(vessel.value), roundi(vessel.maximum)]


## The integrity's colour for the viewer's vessel: cream, orange at half its maximum or less, alert
## red at a quarter or less (and for a sunk vessel).
func integrity_color() -> Color:
	var crossing := get_parent() as Crossing
	if crossing == null:
		return HudStyle.CREAM
	var vessel := crossing.vessel_of(_viewer())
	if not vessel.has_integrity():
		return HudStyle.CREAM
	var share: float = vessel.value / vessel.maximum if vessel.maximum > 0.0 else 0.0
	if not vessel.intact() or share <= ALERT_SHARE:
		return HudStyle.ALERT
	if share <= WARN_SHARE:
		return HudStyle.ORANGE
	return HudStyle.CREAM


## en-alta-mar: whether a cutter bears down on the vessel (from its call to the end of its chase): the
## run HUD, which asks by name, keeps the libreta's page and the players' spoken needs out of the way.
func cutter_bears_down() -> bool:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.plan == null or crossing.finished:
		return false
	var phase: CrossingCutter.Phase = crossing.cutter.phase(crossing)
	return phase == CrossingCutter.Phase.CALLED or phase == CrossingCutter.Phase.SWEEP or phase == CrossingCutter.Phase.CHASE


## el-aviso-primero: one danger the riders have been called to: when it was called, when it lands (INF
## for one that is already here, a leak) and what the row says of it.
class Call:
	var at_s: float
	var due_s: float
	var line: String
	## la-pantalla-responde: the side to row, -1, 1 or 0, and whether it asks something: a rock that hit
	## is told, and asks nothing.
	var way: int
	var asks: bool
	## la-ola-manda: a swell that sweeps off whoever does not hold on or lie tied as it lands, and the viewer is loose.
	var grips: bool = false
	## la-ola-manda: a call that is said once and was made as a swell came: its time starts as that lands.
	var late: bool = false


	func _init(called_at_s: float, lands_at_s: float, words: String, side_to_row: int = 0, asks_now: bool = true, put_off: bool = false) -> void:
		at_s = called_at_s
		due_s = lands_at_s
		line = words
		way = side_to_row
		asks = asks_now
		late = put_off


func _afloat_line(broke: bool, called: String, planks: int, locale: String) -> String:
	if called.is_empty():
		return HudText.pick(text.broke_refloat, locale) % planks if broke else HudText.pick(text.refloated, locale)
	return HudText.pick(text.broke_named, locale) % [called, planks] if broke else HudText.pick(text.refloated_named, locale) % called


## The line showing now, or "". a-bordo-no: whoever drowns, or is about to beside a deck, reads that and nothing
## else. el-aviso-primero: then a raft just broken or afloat again, then what is called (`_call_line`), and only with
## nothing called a friend who fell in (`_friend_line`), how the last danger went, the crossing's opening pages, the cutter's words, and the news.
func current_line(locale: String = Habla.locale) -> String:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.plan == null:
		return ""
	var now: float = crossing.elapsed_s
	# a-bordo-no: whoever has the wood in hand reads how it floats again, which is what saves them.
	var saves: bool = now < _broke_line_until_s and crossing.can_refloat_by(_viewer())
	var strength: String = _strength_line(crossing, locale) if not crossing.finished and not saves else ""
	if not strength.is_empty():
		return strength
	# Once the break has had its own time, whoever is about to drown with no deck reads that.
	var sinks: bool = not saves and now >= _broke_line_until_s - text.line_s and crossing.strength_left_s(_viewer()) <= text.drown_lead_s
	# a-flote: a broken raft says how it floats again, and says it when it does, by name if it has one.
	if now < maxf(_broke_line_until_s, _refloated_line_until_s) and not sinks:
		var session := crossing.session()
		var called: String = LaBalsa.name_in(session.run_record, crossing.raft_number) if session != null else ""
		# al-caido-lo-suyo: whoever is down reads the news alone. Cut before the name, which may hold a "!".
		if _is_down(crossing):
			var broke: bool = now < _broke_line_until_s
			if called.is_empty():
				return _warning_of(HudText.pick(text.broke_refloat if broke else text.refloated, locale))
			return _warning_of(HudText.pick(text.broke_named if broke else text.refloated_named, locale)) % called
		var short: int = _wood_short(crossing)
		if now < _broke_line_until_s and short > 0:
			return HudText.pick(text.broke_no_wood, locale) % short if called.is_empty() else HudText.pick(text.broke_named_no_wood, locale) % [called, short]
		return _afloat_line(now < _broke_line_until_s, called, crossing.tuning.refloat_count, locale)
	# lo-que-dice-la-mar: any other vessel that breaks says so, with what they held if it went in.
	if now < _wrecked_line_until_s:
		var dropped: String = crossing.overboard.line_for(crossing, _viewer(), locale)
		return _for_viewer(crossing, dropped if not dropped.is_empty() else HudText.pick(CrossingCalls.broke(crossing, text), locale))
	var called: String = _call_line(crossing, locale)
	if not called.is_empty():
		return called
	# a-bordo-con-nombre: a friend in the water needs a hand before anybody hears how they held on themselves.
	var friend_line: String = _friend_line(crossing, locale)
	if not friend_line.is_empty():
		return friend_line
	# golpe-de-mar: whether the viewer held or was swept.
	var swell_line: String = crossing.swell.outcome_line(crossing, _viewer(), locale)
	if not swell_line.is_empty():
		return _for_viewer(crossing, swell_line)
	# jalen-parejo: the ropes took part of a hit. la-ultima-lectura: nobody it threw into the water is told so.
	var rope_line: String = crossing.ropes.line_for(crossing, locale) if _swimmer(crossing) == null else ""
	if not rope_line.is_empty():
		return rope_line
	# a-su-hora: "stay aboard" is not for whoever the sea has: the pages wait until they are back on deck.
	var opening: String = _opening_line(crossing, locale) if not _overboard(crossing) else ""
	if not opening.is_empty() and opening != _opening_read:
		return opening
	# el-guardacostas: the cutter's loudhailer and how its pass ended.
	var cutter_line: String = crossing.cutter.line_for(crossing, locale, _viewer())
	if not cutter_line.is_empty():
		return cutter_line
	# The squall while it is still far: news, which asks nothing yet. la-ultima-lectura: so it waits for the cutter.
	var far_line: String = _far_squall_line(crossing, locale)
	if not far_line.is_empty():
		return far_line
	# las-luces-se-ven: the vessel follows lights that are not getting any closer.
	var lights_line: String = crossing.fe.line_for(crossing, _viewer(), locale)
	if not lights_line.is_empty():
		return lights_line
	# el-canal-68: the fisherman's lines from his beat, where the last stretch starts.
	var fisherman: CrossingBeat = _fisherman(crossing)
	if fisherman != null:
		var strait: EstrechoTuning = EstrechoTuning.standard()
		var his_line: String = ""
		if now >= fisherman.time_s and now < fisherman.time_s + strait.fisherman_line_s:
			his_line = strait.fisherman_line(now - fisherman.time_s, locale, crossing.words.chosen(crossing.session(), "pescador", strait.fisherman_more.size() + 1))
		if not his_line.is_empty():
			return his_line
	# crossing-encounters: how an encounter ended. la-ultima-lectura: before the mat, which can wait for it.
	# la-tropa-entera: whoever is down reads how it ended, and not to come closer (as in `_call_line`).
	var met_line: String = crossing.encounter_line(locale, _is_down(crossing))
	if not met_line.is_empty():
		return met_line
	# el-sargazo: a mat on the sea ahead, until it has let go. It asks nothing at once, so it is no call.
	var mat_line: String = crossing.sargassum_line(locale)
	if not mat_line.is_empty():
		return mat_line
	# detalles-de-la-fauna: a bloom a navigator aboard sees coming.
	var bloom := DriftField.called_on(crossing)
	if bloom != null:
		var side: int = DriftField.side_of(bloom, crossing)
		return _for_viewer(crossing, HudText.pick(text.bloom_ahead if side == 0 else (text.bloom_west if side < 0 else text.bloom_east), locale))
	# lo-que-se-lleva-el-mar, pesca-de-arrastre, botella-al-mar, el-fardo, fogon-a-bordo: the viewer's
	# dropped item, the stern line's fish, the bottle fished out, the bale in sight or taken, the stove
	# doused or a portion eaten.
	for extra: String in [_for_viewer(crossing, crossing.overboard.line_for(crossing, _viewer(), locale)), _fell_line(crossing, locale) if now < _fell_line_until_s else "", crossing.troll.line_for(crossing, locale, _viewer()), crossing.bottle.line_for(crossing, locale), crossing.fardo.line_for(crossing, locale), crossing.stove.line_for(crossing, _viewer(), locale)]:
		if not extra.is_empty():
			return extra
	if now < _lookout_line_until_s:
		return _lookout_line(crossing, locale)
	# deriva-a-la-vista: the navigator's tell, or the warning near the overshoot line.
	var drift_line: String = crossing.drift.line_for(crossing, text, locale, _viewer())
	return drift_line if not drift_line.is_empty() else jobs.line(crossing, locale)


# la-ultima-lectura: what the row says of what is called now: the dangers, and right after them that somebody out
# there needs help, who is gone in a few seconds: so they come before a danger already told that is still far
# (`_presses`). Nobody stops for them with the cutter's light on the raft. a-su-hora: the dolphins and another raft need
# nobody: "get close" waits until no danger has the row.
func _call_line(crossing: Crossing, locale: String) -> String:
	var danger: String = danger_line(locale)
	if crossing.finished or crossing.cutter.phase(crossing) == CrossingCutter.Phase.CHASE:
		return danger
	# al-caido-lo-suyo: whoever lies on the deck lets go of no turtle.
	var sight: String = crossing.sight_call(locale, not danger.is_empty()) if not _is_down(crossing) else ""
	return danger if sight.is_empty() or _presses(crossing, locale) else sight


# la-ultima-lectura: whether a danger needs the row now: the viewer's strength is going, or one was called less than
# `line_s` ago, or lands as soon as a rock would on being called. A waterspout is called half a minute ahead.
func _presses(crossing: Crossing, locale: String) -> bool:
	if not _strength_line(crossing, locale).is_empty():
		return true
	return _calls(crossing, locale).any(func(call: Call) -> bool:
		return crossing.elapsed_s < call.at_s + text.line_s - Crossing.EPSILON_S or call.due_s - crossing.elapsed_s <= crossing.tuning.hazard_lead_s)


# la-ultima-lectura: the far squall's call that is due, or "": from its moment until it has been read, and never once
# the near one, which asks something, may speak.
func _far_squall_line(crossing: Crossing, locale: String) -> String:
	for index: int in crossing.plan.events.size():
		if _is_far_squall_due(crossing, index):
			return _in_other_words("turbonada_lejos", text.squall_far, locale)
	return ""


func _is_far_squall_due(crossing: Crossing, index: int) -> bool:
	var beat := crossing.plan.events[index] as CrossingBeat
	if beat.kind != CrossingBeat.Kind.SQUALL:
		return false
	var far_s: float = beat.time_s - text.squall_far_s - crossing.early_lead_s()
	var near_s: float = beat.time_s - text.squall_near_s - crossing.early_lead_s()
	var turn: LineTurn = _far_turn(index)
	# A watch at the bow brings the call forward, and one that ends takes it back: the first time holds.
	if turn.from_s < 0.0 and far_s >= 0.0 and turn.is_due(crossing.elapsed_s, far_s, text.line_s):
		turn.from_s = crossing.elapsed_s
	return turn.from_s >= 0.0 and crossing.elapsed_s < near_s - Crossing.EPSILON_S and turn.is_due(crossing.elapsed_s, turn.from_s, text.line_s)


func _far_turn(index: int) -> LineTurn:
	if not _far_turns.has(index):
		_far_turns[index] = LineTurn.new()
	return _far_turns[index]


## el-aviso-primero: what the row says of the dangers called and not landed yet, or "" with none. The
## newest call has the row for `line_s`; past that it goes to the one that lands soonest. So each is
## read when it is called, and the last seconds belong to what is about to hit. la-ola-manda: a swell about to land
## on a loose viewer keeps them (`_first_of`).
func danger_line(locale: String = Habla.locale) -> String:
	var danger: Call = danger_now(locale)
	return danger.line if danger != null else ""


## The danger that has the row, or null.
func danger_now(locale: String = Habla.locale) -> Call:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.plan == null or crossing.finished:
		return null
	var now: float = crossing.elapsed_s
	# a-bordo-no: whoever drowns, or is about to. It says no side to go to, so it wears no mark.
	var strength: String = _strength_line(crossing, locale)
	if not strength.is_empty():
		return Call.new(now, now + crossing.strength_left_s(_viewer()), strength, 0, false)
	var newest: Call = null
	var soonest: Call = null
	var wave: Call = null
	for call: Call in _calls(crossing, locale):
		if now < call.at_s + text.line_s - Crossing.EPSILON_S and (newest == null or call.at_s > newest.at_s \
				or (is_equal_approx(call.at_s, newest.at_s) and (call.late or not newest.late) and (call.late != newest.late or call.due_s < newest.due_s))):
			newest = call
		if soonest == null or call.due_s < soonest.due_s or (is_equal_approx(call.due_s, soonest.due_s) and call.at_s < soonest.at_s):
			soonest = call
		if call.grips and (wave == null or call.due_s < wave.due_s):
			wave = call
	_called = _first_of(newest, soonest, wave, now)
	return _called


# The call that has the row `now`. la-ola-manda: `wave`, a swell that sweeps off whoever lets go as it lands (or null),
# has its last `grip_s`, and nothing called within `line_s` of it takes the row before: a rock is called 5 s ahead, and
# is read as the wave has passed (`_read_from_s`). A line put off by the wave leaves as much to whatever lands next.
func _first_of(newest: Call, soonest: Call, wave: Call, now: float) -> Call:
	if wave != null and now >= wave.due_s - text.grip_s - Crossing.EPSILON_S:
		return wave
	if newest == null or (wave != null and newest.at_s > wave.due_s - text.line_s):
		return soonest
	if newest.late:
		return soonest if now >= soonest.due_s - text.grip_s - Crossing.EPSILON_S else newest
	# al-pasar-la-ola: what a wave put off has not been read yet. The one that waited longest ago or lands too soon after
	# the newest one's own time goes before it, and is not covered by one called a moment after the wave.
	if _waited(newest) and soonest.due_s < newest.at_s + text.line_s + text.grip_s:
		return soonest
	return soonest if _waited(soonest) and now < soonest.at_s + text.line_s - Crossing.EPSILON_S else newest


# Whether a swell put `call` off: it counts as made as that landed (`_read_from_s`).
func _waited(call: Call) -> bool:
	return (get_parent() as Crossing).plan.events.any(func(item: RefCounted) -> bool:
		var beat := item as CrossingBeat
		return beat.kind == CrossingBeat.Kind.SWELL and is_equal_approx(beat.time_s, call.at_s))


# la-ola-manda: from when a call made at `at_s` is read: at once, or as the swell that keeps the row from it lands.
# al-pasar-la-ola: every call, what asks for something too: they count as called at that moment, all of them, so the one
# that lands first is read first. Those said once (a hole, a rock that hit, a fin at a friend's board, a squall that asks
# nothing) are `late` besides, and come before it.
func _read_from_s(crossing: Crossing, at_s: float) -> float:
	if not _is_loose(crossing):
		return at_s
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		if beat.kind == CrossingBeat.Kind.SWELL and beat.time_s > at_s and at_s > beat.time_s - text.line_s:
			return beat.time_s
	return at_s


# Whether holding on is up to the viewer as a swell lands: aboard a deck that holds, not tied, and not lying there.
func _is_loose(crossing: Crossing) -> bool:
	return crossing.rider_state(_viewer()) == Crossing.Rider.ABOARD and _has_deck(crossing) and not _is_down(crossing)


## lo-que-falta-por-decir: whether the viewer swims, which leaves no eyes for a page (the run HUD asks by name).
func viewer_swims() -> bool:
	var crossing := get_parent() as Crossing
	return crossing != null and crossing.rider_state(_viewer()) == Crossing.Rider.IN_WATER


## el-aviso-primero: whether a danger is called now, or a cutter bears down: the run HUD, which asks by
## name, keeps the libreta's page and the players' spoken needs out of the way meanwhile.
func danger_called() -> bool:
	return cutter_bears_down() or not danger_line().is_empty()


## con-los-ojos-en-el-mar: whether the row is telling the viewer something now, other than a job for free hands,
## which can be read beside a companion's words.
func telling() -> bool:
	return not shown_line.is_empty() and jobs.showing == CrossingJobs.Job.NONE


## las-manos-libres: whether the row names the watch at the bow now (the deck's mark opens a ring then).
func names_the_bow() -> bool:
	return jobs.showing == CrossingJobs.Job.BOW and shown_to_viewer()


# Every danger called now. A line that asks something of the viewer stays until it lands or they have
# done it: tied down for a squall or a swell, the fin shooed. Holding on for a swell is done only when it
# lands, so its line stays and says to keep holding (aguanta-ahi).
func _calls(crossing: Crossing, locale: String) -> Array[Call]:
	var calls: Array[Call] = []
	var now: float = crossing.elapsed_s
	var swimmer: PlayerBody = _swimmer(crossing)
	var leak_s: float = _read_from_s(crossing, _leak_line_until_s - text.line_s)
	var leak_late: bool = leak_s > _leak_line_until_s - text.line_s
	# al-pasar-la-ola: nobody plugs a hole from the water: whoever swims is told to climb, and of the hole once aboard.
	if swimmer == null and ((_known_leaks > 0 and _is_up(now, leak_s)) if leak_late else now < _leak_line_until_s):
		calls.append(Call.new(leak_s, INF, HudText.pick(text.leak, locale), 0, true, leak_late))
	var struck_s: float = _read_from_s(crossing, _struck_line_until_s - text.line_s)
	var struck_late: bool = struck_s > _struck_line_until_s - text.line_s
	if _is_up(now, struck_s) if struck_late else now < _struck_line_until_s:
		calls.append(Call.new(struck_s, INF, _in_other_words("piedra", text.rock_struck, locale, _times_struck - 1), 0, false, struck_late))
	# el-guardacostas: the light on its side, and the riders' shout when it sees them.
	var cutter_at_s: float = crossing.cutter.called_at_s(crossing)
	var cutter_told_s: float = _read_from_s(crossing, cutter_at_s)
	if cutter_at_s >= 0.0 and now < cutter_told_s + text.line_s:
		# la-orilla-del-cangrejo: in fog it sees nobody and the call asks nothing, unless it chases them already.
		var blind: bool = CrossingCutter.fogged() and crossing.cutter.phase(crossing) != CrossingCutter.Phase.CHASE
		calls.append(Call.new(cutter_told_s, INF, crossing.cutter.line_for(crossing, locale, _viewer()), 0, not blind, cutter_told_s > cutter_at_s))
	# la-tromba: from its call until it passes, with the side it bears down on; la-ultima-lectura: the one called
	# first, while that way holds.
	var spout: CrossingBeat = crossing.waterspout_coming()
	if spout != null and swimmer == null:
		var spout_at: int = crossing.plan.index_of(spout)
		_called_side[spout_at] = CrossingCourse.spout_way(crossing, spout, _called_side.get(spout_at, 0))
		calls.append(Call.new(_read_from_s(crossing, maxf(spout.time_s - crossing.tuning.waterspout_warn_s, 0.0)), spout.time_s, crossing.waterspout_line(locale, _called_side[spout_at]), _called_side[spout_at]))
	# coop-hands "Vigía": with a rider on watch the squall's lines come the vigía's lead earlier, and a
	# fin's line shows from when it was seen.
	var lead: float = crossing.early_lead_s()
	# Tied already, or with nothing left to tie to (a broken vessel, a crossing swum), a call is said once.
	var tied: bool = crossing.rider_state(_viewer()) == Crossing.Rider.TIED
	var settled: bool = tied or not _has_deck(crossing)
	for index: int in crossing.plan.events.size():
		var beat := crossing.plan.events[index] as CrossingBeat
		if now >= beat.time_s - Crossing.EPSILON_S:
			continue
		match beat.kind:
			CrossingBeat.Kind.SQUALL:
				var near_s: float = maxf(beat.time_s - text.squall_near_s - lead, 0.0)
				# lo-que-dice-la-mar: in words for what the viewer rides, and once where it asks nothing.
				var squall_asks: bool = CrossingCalls.squall_asks(crossing, _viewer())
				var told_s: float = _read_from_s(crossing, near_s)
				if now >= near_s - Crossing.EPSILON_S and (squall_asks or _showing(now, told_s)):
					calls.append(Call.new(told_s, beat.time_s, HudText.pick(CrossingCalls.squall(crossing, _viewer(), text), locale), 0, true, not squall_asks and told_s > near_s))
			CrossingBeat.Kind.SHARK_PASS:
				var seen_early: float = crossing.tuning.vigia_lead_s if crossing.warned_early(index) else 0.0
				var fin_s: float = maxf(beat.time_s - crossing.tuning.shark_lead_s - seen_early, 0.0)
				# cada-tabla-su-aleta: a client on a board waits for the host to say whose it circles.
				if now >= fin_s - Crossing.EPSILON_S and not crossing.is_shooed(beat) and (not crossing.is_board_route() or crossing.fins.has(index)):
					var mine: bool = CrossingCalls.footing(crossing, _viewer()) != CrossingCalls.Footing.BOARD or crossing.fin_is_at(index, _viewer())
					# One that somebody else has to shoo asks nothing, so it is said once.
					var told_s: float = _read_from_s(crossing, fin_s)
					if not mine and not _showing(now, told_s):
						continue
					# la-jefa-avisa: the tiger's pass is named as hers.
					var words: PackedStringArray = CrossingCalls.fin(crossing, _viewer(), beat.side() == CrossingBeat.Side.EAST, crossing.is_boss_pass(index), text, mine)
					calls.append(Call.new(told_s, beat.time_s, HudText.pick(words, locale), 0, true, not mine and told_s > fin_s))
			CrossingBeat.Kind.SWELL:
				var swell_s: float = maxf(beat.time_s - crossing.swell.lead_s(crossing), 0.0)
				# a-nado: it sweeps nobody who is in the water already.
				if swimmer == null and now >= swell_s - Crossing.EPSILON_S and (not settled or _showing(now, swell_s)):
					var wave := Call.new(swell_s, beat.time_s, crossing.swell.call_line(crossing, beat, _viewer(), locale))
					wave.grips = _is_loose(crossing)
					calls.append(wave)
		# piedra-al-frente: a rock or debris the vessel runs into as it goes, and the way round it. The call
		# goes once letting go of the paddle is safe.
		if CrossingCourse.is_obstacle(beat):
			var lane_s: float = maxf(beat.time_s - crossing.tuning.hazard_lead_s - crossing.called_lead_s(index), 0.0)
			# lo-que-dice-la-mar: once called it stays called, though the lookout who saw it goes to paddle.
			var called: bool = crossing.warned_early(index) or now >= lane_s - Crossing.EPSILON_S
			if swimmer == null and called and _has_deck(crossing) and CrossingCourse.hits(crossing, beat):
				calls.append(Call.new(_read_from_s(crossing, lane_s), beat.time_s, _course_line(crossing, beat, index, locale), _called_side[index]))
	if swimmer != null:
		calls.append_array(_swim_calls(crossing, swimmer, locale))
	else:
		_swim_side.clear()
	# al-caido-lo-suyo: whoever lies there with no strength can only warn the rest: each call keeps what comes and drops
	# the order. These ask nothing, and are said whole.
	if _is_down(crossing):
		var whole: Array[String] = [HudText.pick(text.squall_boat, locale), HudText.pick(text.fin_board_other, locale), HudText.pick(text.boss_board_other, locale), HudText.pick(crossing.swell.tuning.tied, locale)]
		for words: PackedStringArray in [text.fin_adrift_west, text.fin_adrift_east, text.boss_adrift_west, text.boss_adrift_east, text.fin_wants_west, text.fin_wants_east, text.boss_wants_west, text.boss_wants_east]:
			whole.append(HudText.pick(words, locale))
		for call: Call in calls:
			if call.asks and not whole.has(call.line):
				call.line = _warning_of(call.line)
				call.way = 0
	return calls


# a-bordo-no: that the viewer is in the water; the order to climb only to whoever has the strength.
func _fell_line(crossing: Crossing, locale: String) -> String:
	return _for_viewer(crossing, HudText.pick(text.fell_in, locale))


# al-caido-lo-suyo: `line` whole, or for whoever is down what it tells and not what it asks for.
func _for_viewer(crossing: Crossing, line: String) -> String:
	return _warning_of(line) if _is_down(crossing) else line


# What a call warns of, without what it asks for: every danger starts with it ("¡Aleta por la derecha!").
static func _warning_of(line: String) -> String:
	var ends: int = line.find("!")
	return line if ends < 0 else line.left(ends + 1)


func _is_down(crossing: Crossing) -> bool:
	return CrossingCalls.is_down(crossing, _viewer())


# a-bordo-no: what the row says before anything else to the viewer in the water: that they have no strength
# left and drown, losing Salud every second; and, with a deck to climb, that they are about to
# (`drown_lead_s`), since climbing answers whatever else comes at them.
func _strength_line(crossing: Crossing, locale: String) -> String:
	var left_s: float = crossing.strength_left_s(_viewer())
	var deck: bool = _has_deck(crossing)
	if left_s <= Crossing.EPSILON_S:
		return HudText.pick(text.drowning_climb if deck else text.drowning_adrift, locale)
	return HudText.pick(text.weak_climb, locale) if deck and left_s <= text.drown_lead_s else ""


# a-nado: what comes down on the viewer in the water, until they are out of its lane or it is past them.
# la-ultima-lectura: the side they are told stays the side until then, or until the other one is much shorter.
# a-bordo-no: and with no deck to climb, their own strength, `drown_lead_s` before it runs out: a call among
# the others, which say which way to swim.
func _swim_calls(crossing: Crossing, swimmer: PlayerBody, locale: String) -> Array[Call]:
	var calls: Array[Call] = []
	var strength_s: float = crossing.strength_left_s(_viewer())
	if strength_s <= text.drown_lead_s and not _has_deck(crossing):
		calls.append(Call.new(crossing.elapsed_s + strength_s - text.drown_lead_s, crossing.elapsed_s + strength_s, HudText.pick(text.weak_adrift, locale)))
	for index: int in crossing.plan.events.size():
		var beat := crossing.plan.events[index] as CrossingBeat
		# si-tienes-balsa: and as early as the lookout or the raft's lamp has it called aboard, once called for good.
		var from_s: float = maxf(beat.time_s - (crossing.tuning.waterspout_warn_s if beat.is_waterspout() else crossing.tuning.hazard_lead_s + crossing.called_lead_s(index)), 0.0)
		if crossing.elapsed_s < from_s - Crossing.EPSILON_S and not crossing.warned_early(index):
			continue
		var side: int = CrossingCourse.swim_side(crossing, beat, swimmer.global_position, _swim_side.get(index, 0))
		if side == 0:
			_swim_side.erase(index)
			continue
		_swim_side[index] = side
		var east: bool = side == CrossingSteer.EAST
		var words: PackedStringArray = text.debris_swim_east if east else text.debris_swim_west
		if beat.is_waterspout():
			words = text.spout_swim_east if east else text.spout_swim_west
		elif beat.kind == CrossingBeat.Kind.ROCK:
			words = text.rock_swim_east if east else text.rock_swim_west
		calls.append(Call.new(from_s, beat.time_s, HudText.pick(words, locale), side))
	return calls


# The viewer's body while they are in the water, alive; null otherwise.
func _swimmer(crossing: Crossing) -> PlayerBody:
	var body: PlayerBody = crossing.body_of(_viewer())
	if body == null or body.meters.dead or crossing.rider_state(_viewer()) != Crossing.Rider.IN_WATER:
		return null
	return body


# piedra-al-frente: a rock that reached the vessel since the last frame has its word.
func _see_strikes(crossing: Crossing) -> void:
	var now: float = crossing.elapsed_s
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		if beat.kind == CrossingBeat.Kind.ROCK and beat.time_s > _course_seen_s and beat.time_s <= now + Crossing.EPSILON_S \
				and _has_deck(crossing) and CrossingCourse.hits(crossing, beat):
			_struck_line_until_s = now + text.line_s
			_times_struck += 1
	_course_seen_s = now + Crossing.EPSILON_S


## a-bordo-con-nombre: this peer has just been given a crossing under way (Crossing.restore), and it is built at second
## 0: the rocks gone by, a raft floated again and who fell in before are no news to whoever comes back.
func take_up() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null:
		return
	_course_seen_s = crossing.elapsed_s + Crossing.EPSILON_S
	_was_refloated = crossing.integrity.refloated and crossing.integrity.intact()
	_riders_seen.clear()


# a-bordo-con-nombre: another rider who was on the deck at the last look and is in the water now has fallen in. The
# first look at each one, and at one who comes back under a new peer, tells nothing.
func _see_falls(crossing: Crossing) -> void:
	for peer: int in crossing.peers():
		var state: Crossing.Rider = crossing.rider_state(peer)
		var was: Crossing.Rider = _riders_seen.get(peer, state)
		if peer != _viewer() and state == Crossing.Rider.IN_WATER and (was == Crossing.Rider.ABOARD or was == Crossing.Rider.TIED):
			_friend_fell = peer
			_friend_line_until_s = crossing.elapsed_s + text.line_s
		_riders_seen[peer] = state


# a-bordo-con-nombre: that `_friend_fell` is in the water, to whoever is aboard the deck they fell from and can pull
# them in; "" on boards, which cannot get close to one another, with no deck left, and once they are out.
func _friend_line(crossing: Crossing, locale: String) -> String:
	var session := crossing.session()
	if crossing.elapsed_s >= _friend_line_until_s or crossing.is_board_route() or not _has_deck(crossing) or session == null:
		return ""
	var mine: Crossing.Rider = crossing.rider_state(_viewer())
	if crossing.rider_state(_friend_fell) != Crossing.Rider.IN_WATER or (mine != Crossing.Rider.ABOARD and mine != Crossing.Rider.TIED):
		return ""
	# al-caido-lo-suyo: whoever lies there can only say so. Cut before the name, which may hold a "!".
	var line: String = HudText.pick(text.friend_fell_in, locale)
	return (_warning_of(line) if _is_down(crossing) else line) % session.player_name(_friend_fell)


# a-bordo-con-nombre: the lookout reads what the bow gives them, and the others who it is that looks out for them.
func _lookout_line(crossing: Crossing, locale: String) -> String:
	var session := crossing.session()
	if crossing.lookout == _viewer() or session == null:
		return HudText.pick(text.lookout_on, locale)
	return HudText.pick(text.lookout_friend, locale) % session.player_name(crossing.lookout)


# piedra-al-frente: what the row says of `beat`, the plan's number `index`, on the course: the way round it, and
# the one it said first while that one holds (con-los-ojos-en-el-mar).
func _course_line(crossing: Crossing, beat: CrossingBeat, index: int, locale: String) -> String:
	_called_side[index] = CrossingCourse.way_round(crossing, beat, _called_side.get(index, 0))
	var east: bool = _called_side[index] == CrossingSteer.EAST
	if beat.kind == CrossingBeat.Kind.ROCK:
		return HudText.pick(text.rock_go_east if east else text.rock_go_west, locale)
	return HudText.pick(text.debris_go_east if east else text.debris_go_west, locale)


# What the crossing opens with, on the opening's own clock, which stands still while a danger has the
# row (`_hold_opening`): the Strait's pages (el-estrecho; la-farera's beam and el-canal-68's fisherman
# among them), or the Gulf Stream's line (la-corriente) and after it the cutter's warning (el-guardacostas).
func _opening_line(crossing: Crossing, locale: String) -> String:
	if not crossing.entered:
		return ""
	var clock_s: float = crossing.elapsed_s - _opening_held_s
	if crossing.in_strait:
		var strait := EstrechoTuning.standard()
		var way: int = crossing.words.chosen(crossing.session(), "estrecho", strait.opening_ways())
		var course: CrossingDrift.Mode = _course_mode(crossing)
		if course == CrossingDrift.Mode.NONE and CrossingDrift.cap_of(crossing.route) > 0.0:
			return ""
		# la-ultima-lectura: with the course held nothing drags them, so her light has nothing to ease either.
		var held: bool = course == CrossingDrift.Mode.HELD
		# lo-que-dice-la-mar: her light eases the current, so its page is for a crossing that has one.
		var eased: bool = crossing.lamp_lit and crossing.route.current_tiles_per_s > 0.0 and not held
		# al-pasar-la-ola: a squall is named only when one is still to come. The page says the same for as long as it is up.
		if _opening_up_s <= 0.0 and _opening_read.is_empty():
			var squall_s: float = crossing.plan.squall_hit_s()
			_squall_ahead = squall_s > crossing.elapsed_s and squall_s < crossing.plan.length_s
		var met: bool = _fisherman(crossing) != null
		# And with the patrol kept in port by that squall, the word that it is has the time of the page that promises it.
		var page_s: float = strait.line_s / float(maxi(strait.opening_pages(false, met), 1))
		if not met and clock_s >= page_s and clock_s < strait.line_s and crossing.cutter.phase(crossing) == CrossingCutter.Phase.IN_PORT:
			return crossing.cutter.in_port_line(crossing, locale)
		var page: String = strait.opening_line(clock_s, locale, eased, met, way, held, _squall_ahead)
		if not page.is_empty():
			return page
	if crossing.in_stream and clock_s < text.stream_line_s:
		return _stream_line(crossing, locale)
	return crossing.cutter.opening_line(crossing, clock_s - (text.stream_line_s if crossing.in_stream else 0.0), locale, _viewer())


# un-texto-a-la-vez: how the drift takes the vessel, for the pages a crossing opens with. The host works it out before
# its first step; on a client a route that drifts says NONE until the host's word has come.
func _course_mode(crossing: Crossing) -> CrossingDrift.Mode:
	var mode: CrossingDrift.Mode = crossing.drift.mode
	if mode == CrossingDrift.Mode.NONE and CrossingDrift.cap_of(crossing.route) > 0.0 and multiplayer.is_server():
		return crossing.drift.mode_of(crossing)
	return mode


# un-texto-a-la-vez: what the Stream's crossing opens with: with the course already held (a navigator aboard, or
# the GPS's reading) nobody has to hold it, and to the navigator it says so. A client waits for the host's word.
func _stream_line(crossing: Crossing, locale: String) -> String:
	var mode: CrossingDrift.Mode = _course_mode(crossing)
	if mode == CrossingDrift.Mode.NONE and CrossingDrift.cap_of(crossing.route) > 0.0:
		return ""
	# al-caido-lo-suyo: whoever is down is told to hold nothing: that the course is held, or no word.
	var down: bool = _is_down(crossing)
	if mode != CrossingDrift.Mode.HELD:
		return _in_other_words("corriente", text.stream_opening, locale) if not down else ""
	if not down and crossing.drift.is_navigator(crossing.body_of(_viewer())):
		return _in_other_words("corriente_tuya", text.stream_opening_yours, locale)
	return _in_other_words("corriente_sola", text.stream_opening_crew, locale)


# con-mas-cuento: the way of `pairs`, remembered as `stem`, that this crossing shows on this peer; `time` is how
# many times what it tells has happened before on this crossing, so the second one has a way of its own.
func _in_other_words(stem: String, pairs: PackedStringArray, locale: String, time: int = 0) -> String:
	var crossing := get_parent() as Crossing
	return crossing.words.line(crossing.session(), stem, pairs, locale, time)


# The opening's clock waits for what is called over it, so its pages are read after that. A page cut short comes back
# whole, and one that was up long enough to read does not come back (con-los-ojos-en-el-mar).
func _hold_opening(crossing: Crossing, locale: String, passed_s: float) -> void:
	if passed_s > 0.0 and _overboard(crossing):
		if _opening_up_s >= text.read_s:
			_opening_read = _opening_page
		else:
			_opening_held_s += _opening_up_s
		_opening_up_s = 0.0
		_opening_held_s += passed_s
		return
	var page: String = _opening_line(crossing, locale)
	if page != _opening_page:
		_opening_page = page
		_opening_up_s = 0.0
	if passed_s <= 0.0 or page.is_empty() or page == _opening_read:
		return
	if _call_line(crossing, locale).is_empty():
		_opening_up_s += passed_s if shown_line == page else 0.0
	elif _opening_up_s >= text.read_s:
		_opening_read = page
	else:
		_opening_held_s += passed_s + _opening_up_s
		_opening_up_s = 0.0


# a-su-hora: whether the viewer is in the water on a crossing that is not swum, or dead.
func _overboard(crossing: Crossing) -> bool:
	var state: Crossing.Rider = crossing.rider_state(_viewer())
	return state == Crossing.Rider.DEAD or (state == Crossing.Rider.IN_WATER and not crossing.route.riders_swim)


# Whether the viewer has a vessel afloat to hold on to: the shared one, or their own board.
func _has_deck(crossing: Crossing) -> bool:
	return crossing.vessel_of(_viewer()).intact()


func _fisherman(crossing: Crossing) -> CrossingBeat:
	return EstrechoPass.fisherman_of(crossing.plan) if crossing.in_strait else null


## body-tells "Leak drip": the open leaks of the vessel the viewer rides (the shared raft, or the
## viewer's own board), 0 while this HUD is not theirs. The run HUD asks it by name.
func open_leaks() -> int:
	var crossing := get_parent() as Crossing
	if crossing == null or not shown_to_viewer():
		return 0
	return crossing.leaks.count_on(0) if not crossing.is_board_route() else crossing.leaks.count_on(_viewer())


func _showing(now: float, from_s: float) -> bool:
	return from_s >= 0.0 and _is_up(now, from_s)


# Whether a line up from `from_s` for its own time is up `now`.
func _is_up(now: float, from_s: float) -> bool:
	return now >= from_s - 0.0001 and now < from_s + text.line_s


## ultima-vuelta: the language was changed, perhaps in a pause: the strip and its line are written again.
func say_again() -> void:
	_refresh()


func _refresh() -> void:
	var crossing := get_parent() as Crossing
	var shown: bool = shown_to_viewer()
	var covered: bool = shown and chip_covers()
	_panel.visible = shown
	_label.visible = shown and not covered
	_track.visible = shown
	if not shown:
		_danger.hush()
		_line_panel.visible = false
		_line.visible = false
		shown_line = ""
		return
	var open: int = crossing.leaks.count_on(0) if not crossing.is_board_route() else crossing.leaks.count_on(_viewer())
	# al-pasar-la-ola: one that opens while the viewer swims is called as they are back aboard.
	if _swimmer(crossing) != null:
		# One that still waited for the wave, or whose line the fall cut short, was not told either.
		if crossing.elapsed_s < _leak_line_until_s:
			_known_leaks = maxi(_known_leaks - 1, 0)
			_leak_line_until_s = -1.0
		open = mini(open, _known_leaks)
	elif open > _known_leaks:
		_leak_line_until_s = crossing.elapsed_s + text.line_s
	_known_leaks = open
	var has_lookout: bool = crossing.lookout != 0
	if has_lookout and not _had_lookout:
		_lookout_line_until_s = crossing.elapsed_s + text.line_s
	elif not has_lookout:
		_lookout_line_until_s = -1.0
	_had_lookout = has_lookout
	_see_strikes(crossing)
	_see_falls(crossing)
	var floatable: bool = crossing.can_refloat()
	if floatable and not _could_refloat:
		_broke_line_until_s = crossing.elapsed_s + text.line_s * 2.0
	_could_refloat = floatable
	# a-bordo-no: a fall is said, after the line of what the sea took from the hands, if it took something.
	var in_water: bool = _swimmer(crossing) != null
	if in_water and not _was_in_water and _has_deck(crossing) and _seen_s >= 0.0:
		_fell_line_until_s = crossing.elapsed_s + text.line_s
	elif not in_water:
		_fell_line_until_s = -1.0
	elif crossing.elapsed_s < _fell_line_until_s and not crossing.overboard.line_for(crossing, _viewer(), _locale()).is_empty():
		_fell_line_until_s = crossing.elapsed_s + text.line_s
	_was_in_water = in_water
	var broken: bool = crossing.vessel_of(_viewer()).broken
	if broken and not _was_broken and not floatable:
		_wrecked_line_until_s = crossing.elapsed_s + text.line_s
	_was_broken = broken
	var afloat_again: bool = crossing.integrity.refloated and crossing.integrity.intact()
	if afloat_again and not _was_refloated:
		_broke_line_until_s = -1.0
		_refloated_line_until_s = crossing.elapsed_s + text.line_s
	_was_refloated = afloat_again
	_lay_out()
	var locale: String = _locale()
	_label.text = integrity_text(locale)
	Letra.dress(_label)
	var words_px: float = LABEL_INSET_PX + Letra.width_px(_label.text) + TRACK_GAP_PX
	_track_left_px = minf(words_px + TRACK_END_PX - FOOT_PX, STRIP_RECT.size.x - TRACK_END_PX - TRACK_MIN_PX)
	if covered:
		_track_left_px = TRACK_END_PX
	_label.size.x = _track_left_px - LABEL_INSET_PX
	_label.add_theme_color_override(&"font_color", integrity_color())
	# letra-entera: a long line shows whole, in two rows.
	var passed_s: float = crossing.elapsed_s - _seen_s if _seen_s >= 0.0 else 0.0
	_seen_s = crossing.elapsed_s
	_hold_opening(crossing, locale, passed_s)
	_called = null
	var said: String = current_line(locale)
	var danger: Call = _called
	# a-bordo-con-nombre: a danger has the row, and the friend still in the water is told after it, for a line's time.
	var friend_line: String = _friend_line(crossing, locale)
	if not friend_line.is_empty() and said != friend_line:
		_friend_line_until_s = crossing.elapsed_s + text.line_s
	# por-que-se-puso-triste: how an encounter ended waits while the row is another's.
	for encounter: CrossingEncounter in crossing.encounters:
		encounter.wait_turn(crossing, said, locale, passed_s, shown_line)
	for index: int in crossing.plan.events.size():
		if _is_far_squall_due(crossing, index):
			_far_turn(index).step(text.squall_far.has(said), text.squall_far.has(shown_line), passed_s)
	var job_line: String = jobs.line(crossing, locale)
	jobs.step(crossing, _viewer(), said.is_empty() or said == job_line, passed_s)
	var rows: PackedStringArray = line_rows(said, danger != null and danger.line == said and danger.asks and danger.way != 0)
	var before: String = _line.text if _line_panel.visible else ""
	if said.is_empty():
		HudGhost.leave(_line_panel)
		HudGhost.leave(_line)
	_line_rows = maxi(rows.size(), 1)
	_line_wide = Letra.widest_px(rows) + 2.0 * HudStyle.WORDS_PAD if not rows.is_empty() else 0.0
	Letra.dress(_line)
	_line.text = "\n".join(rows)
	_line_panel.visible = not said.is_empty()
	shown_line = said
	_line.visible = _line_panel.visible
	_place_line()
	_answer(crossing, danger, said, before)
	_track.queue_redraw()


# a-bordo-no: how many pieces of the wood that floats the broken raft again the viewer lacks. 0 with friends in the
# water: one of them may carry it, and a client knows only its own bag.
func _wood_short(crossing: Crossing) -> int:
	var body: PlayerBody = crossing.body_of(_viewer())
	if body == null or crossing.peers().size() > 1:
		return 0
	return maxi(crossing.tuning.refloat_count - body.inventory.count_id(crossing.tuning.refloat_item), 0)


## segunda-lectura: the box of the flag that a called danger hangs at its line's end, in the HUD's pixels; empty with none
## up (the run HUD asks by name: nothing is written there).
func flag_rect() -> Rect2:
	var flag: Rect2 = _danger.flag() if _danger.visible else Rect2()
	return Rect2(_danger.position + flag.position, flag.size) if flag.has_area() else Rect2()


# la-pantalla-responde: the row says that its line changed from `before`. A danger called since the last
# one told slides in; any other new line pops. The words, their plate and the mark move as one.
func _answer(crossing: Crossing, danger: Call, said: String, before: String) -> void:
	if danger != null and danger.line != said:
		danger = null
	if danger != null and danger.asks:
		if _line.text != before or not _danger.visible:
			# la-flecha-no-tapa: in the letters the row is written in, large ones too.
			_words_px = Letra.widest_px(_line.text.split("\n"))
		_danger.tell(line_rect(), danger.way, danger.due_s - crossing.elapsed_s, _words_px)
	else:
		_danger.hush()
	var told: bool = danger != null and danger.asks and danger.at_s > _told_at_s + Crossing.EPSILON_S
	if told:
		_told_at_s = danger.at_s
		danger_told.emit(said)
	if told or (_line.text != before and _line.visible):
		for piece: Control in [_line_panel, _line, _danger] as Array[Control]:
			HudPop.play(piece, HudPop.SLIDE if told else HudPop.POP, Vector2.DOWN)


# deriva-a-la-vista: the strip, its track and the line row follow `strip_rect` and `line_rect`.
func _lay_out() -> void:
	_drop_px = _note_drop_px()
	var strip: Rect2 = strip_rect()
	if _panel.size != strip.size or _panel.position != strip.position:
		_place(_panel, strip)
		_track.position = strip.position
		_track.size = strip.size
		_label.position.y = strip.position.y


# cada-letrero-en-su-sitio: how far the note on this viewer's HUD (a line about the island they have just
# left) reaches into the strip's place. A note of two rows lay over the strip, and one of three over the
# line that calls the next danger.
func _note_drop_px() -> float:
	var crossing := get_parent() as Crossing
	var run: CoopSession = crossing.session() if crossing != null else null
	var drop: float = 0.0
	for node: Node in get_tree().get_nodes_in_group(NoteLabel.GROUP):
		var note := node as NoteLabel
		if note != null and run != null and note.session == run and note.is_visible_in_tree():
			drop = maxf(drop, ceilf(note.position.y + note.size.y) + NOTE_GAP_PX - STRIP_RECT.position.y)
	return drop


# letra-entera: the line's window and its words follow `line_rect` (under a grown strip, two rows tall
# for a long line).
func _place_line() -> void:
	var rect: Rect2 = line_rect()
	if _line_panel.position != rect.position or _line_panel.size != rect.size:
		_place(_line_panel, rect)
	if _line.position != rect.position or _line.size != rect.size:
		_place(_line, rect)
		_place(_line, line_rect())
	_label.size.y = STRIP_RECT.size.y


## The water between the two shores, inside the strip, in the strip's own coordinates.
func track_rect() -> Rect2:
	var top: float = STRIP_RECT.size.y - FOOT_PX - TRACK_HEIGHT_PX
	return Rect2(_track_left_px, top, STRIP_RECT.size.x - TRACK_END_PX - _track_left_px, TRACK_HEIGHT_PX)


## deriva-a-la-vista: the drift gauge's rect, under the water.
func drift_rect() -> Rect2:
	var track := track_rect()
	return Rect2(track.position.x, track.end.y + 2.0, track.size.x, DRIFT_HEIGHT_PX)


## lo-que-viene: the cell the viewer is drawn with: their vessel's, or a swimmer's with none left under them. The
## dolphins carry whoever swims, so they have no wood to lose.
func ride_cell() -> int:
	var crossing := get_parent() as Crossing
	var vessel: DataEnums.Vessel = DataEnums.Vessel.SWIMMERS
	if crossing != null and crossing.route != null and (crossing.route.riders_swim or crossing.vessel_of(_viewer()).intact()):
		vessel = crossing.route.vessel
	return Mark.RIDES + int(vessel)


## The far shore's cell: a cay, or Florida's coast over the Strait.
func shore_cell() -> int:
	var crossing := get_parent() as Crossing
	return Mark.COAST if crossing != null and crossing.in_strait else Mark.AHEAD


## Where the vessel's picture stands on the strip, its middle at the share of the way gone.
func ride_rect() -> Rect2:
	var track := track_rect()
	var middle: float = track.position.x + roundf(track.size.x * progress())
	return Rect2(Vector2(roundf(middle - MARK_SIZE.x * 0.5), track.position.y + SUNK_PX - MARK_SIZE.y), MARK_SIZE)


func _draw_track() -> void:
	var track := track_rect()
	var foot: float = track.position.y + SUNK_PX - MARK_SIZE.y
	var shores: Vector2 = Vector2(track.position.x - TRACK_END_PX + FOOT_PX, track.end.x + TRACK_END_PX - FOOT_PX)
	_draw_mark(Mark.LEFT_BEHIND, Vector2(shores.x, foot))
	_draw_mark(shore_cell(), Vector2(shores.y - MARK_SIZE.x, foot))
	var ride: Rect2 = ride_rect()
	_draw_mark(ride_cell(), ride.position)
	# The water over their feet: lighter where they have been.
	var here: float = ride.get_center().x
	_track.draw_rect(Rect2(shores.x, track.position.y, shores.y - shores.x, track.size.y), TRACK_AHEAD)
	_track.draw_rect(Rect2(shores.x, track.position.y, here - shores.x, track.size.y), TRACK_DONE)
	for x: int in range(int(shores.x), int(shores.y) - CREST_PX, CREST_STEP_PX):
		_track.draw_rect(Rect2(x, track.position.y, CREST_PX, 1.0), CREST_DONE if x < here else CREST_AHEAD)
	for back: int in WAKE_PX:
		var x: float = ride.position.x + 2.0 - back
		if x >= track.position.x and progress() < 1.0:
			_track.draw_rect(Rect2(x, track.position.y, 1.0, 1.0), WAKE)
	if not shows_drift():
		return
	var gauge := drift_rect()
	_track.draw_rect(gauge.grow(1.0), HudStyle.OUTLINE)
	_track.draw_rect(gauge, TRACK_AHEAD)
	_track.draw_rect(Rect2(gauge.position, Vector2(roundf(gauge.size.x * drift_share()), gauge.size.y)), drift_color())


func _draw_mark(cell: int, at: Vector2) -> void:
	var sheet: Texture2D = _track.get_theme_icon(MARKS, PatrolHorizon.ICON_TYPE)
	_track.draw_texture_rect_region(sheet, Rect2(at, MARK_SIZE), Rect2(Vector2(MARK_SIZE.x * cell, 0.0), MARK_SIZE))


func _viewer() -> int:
	if local_peer != 0:
		return local_peer
	var crossing := get_parent() as Crossing
	var session := crossing.session() if crossing != null else null
	return session.multiplayer.get_unique_id() if session != null else 1


func _locale() -> String:
	var crossing := get_parent() as Crossing
	var session := crossing.session() if crossing != null else null
	return session.locale if session != null else "es"
