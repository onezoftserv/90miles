class_name MapPage
extends Control
## The run menu's "Mapa" (el-mapa, ui-shell "The map page"): a paper chart of the island this peer's
## player stands on, drawn from what the session's MapKeeper remembers: the cells this player has
## seen in full ink, the cells only the charts showed in a lighter ink, nothing where the map knows
## nothing. On it, the landmarks the map knows (the raft's site, the bench, shelters, fresh water,
## tide pools, palms, signs), this player in red and their party in ink; a line names the island and
## says whether the charts drew it; a legend under it. North is up. Read-only and local: it reads
## what this peer holds, sends nothing and changes nothing; with exactly 1 player, offline, it is the
## same page. It follows the run while open (a co-op run goes on under the menu). Esc, the gamepad
## back button and "Volver" close it.

signal back_requested

const TILE: float = 16.0
## Ink on paper: the note text's dark for words and outlines.
const INK: Color = HudStyle.OUTLINE
## The legend's marks, left to right; "mate" only with a party.
const LEGEND: Array[StringName] = [&"you", &"mate", &"raft", &"water", &"palm", &"bench", &"shelter", &"pool", &"sign"]
const LEGEND_GAP_PX: float = 10.0
const LEGEND_MARK_GAP_PX: float = 3.0
const LEGEND_FONT_PX: int = 8

var session: CoopSession = null
var tuning: MapTuning = MapTuning.standard()
## The map drawn (the session's MapKeeper once bound; a test may set one).
var keeper: MapKeeper = null
var locale: String = Habla.locale
var _signature: Array = []

@onready var page: PanelContainer = %Page
@onready var title_label: Label = %Title
@onready var where_label: Label = %Where
@onready var back_button: Button = %Back
@onready var _chart: Control = %Chart
@onready var _legend: Control = %Legend


func _ready() -> void:
	back_button.pressed.connect(back_requested.emit)
	_chart.draw.connect(_draw_chart)
	_chart.resized.connect(_chart.queue_redraw)
	_legend.draw.connect(_draw_legend)
	back_button.grab_focus()
	follow()


## Shows `run_session`'s map from now on.
func bind(run_session: CoopSession) -> void:
	session = run_session
	keeper = MapKeeper.of(run_session)
	follow()


func _process(_delta: float) -> void:
	follow()


## Reads the map again and redraws when what it shows changed.
func follow() -> void:
	if not is_node_ready() or keeper == null or not is_instance_valid(keeper):
		return
	var in_locale: String = CoopSession.locale_of(session) if session != null and is_instance_valid(session) else locale
	var signature: Array = [keeper.layout, keeper.count_known(MapKeeper.Known.CHARTED), keeper.count_known(MapKeeper.Known.SEEN), keeper.charted, in_locale, at_sea(), party_marks()]
	if signature == _signature:
		return
	_signature = signature
	locale = in_locale
	title_label.text = tuning.word(&"title", locale)
	where_label.text = where_line()
	_chart.queue_redraw()
	_legend.queue_redraw()


## The line under the title: the island's name and how it was drawn, at sea, or no island.
func where_line() -> String:
	if keeper == null or keeper.layout == null:
		return tuning.word(&"no_island", locale)
	if at_sea():
		return tuning.word(&"at_sea", locale)
	var how: String = tuning.word(&"guided" if keeper.guided else (&"charted" if keeper.charted else &"seen"), locale)
	var named: String = keeper.layout_data.get_display_name(locale) if keeper.layout_data != null else ""
	return how if named.is_empty() else "%s · %s" % [named, how]


## Whether this peer's player is off the island (on a crossing).
func at_sea() -> bool:
	var body: PlayerBody = keeper.viewer() if keeper != null else null
	return body != null and body.left_island


## The pixels a cell takes on the chart: the largest whole number that fits the island, within the
## tuning's bounds.
func cell_px() -> int:
	if keeper == null or keeper.layout == null or keeper.layout.size.x <= 0 or keeper.layout.size.y <= 0:
		return tuning.cell_px_max
	var room: Vector2 = _chart.size if _chart != null else Vector2.ZERO
	var fit: int = floori(minf(room.x / keeper.layout.size.x, room.y / keeper.layout.size.y))
	return clampi(fit, maxi(tuning.cell_px_min, 1), maxi(tuning.cell_px_max, 1))


## Where cell (0, 0) is drawn on the chart: the island centred.
func chart_origin(px: int) -> Vector2:
	if keeper == null or keeper.layout == null:
		return Vector2.ZERO
	var drawn: Vector2 = Vector2(keeper.layout.size) * px
	return ((_chart.size - drawn) * 0.5).floor()


## Where a point of the session (pixels) is drawn on the chart.
func chart_point(at: Vector2) -> Vector2:
	var px: int = cell_px()
	return chart_origin(px) + at / TILE * px


## The party's marks on the chart now: [kind, chart point] for this peer's player ("you") and every
## other living player on the island ("mate").
func party_marks() -> Array:
	var marks: Array = []
	if keeper == null or keeper.layout == null or session == null or not is_instance_valid(session):
		return marks
	var me: PlayerBody = keeper.viewer()
	for peer_id: int in session.peer_ids():
		var body: PlayerBody = session.body(peer_id)
		if not is_instance_valid(body) or body.left_island or body.meters == null or body.meters.dead:
			continue
		marks.append([&"you" if body == me else &"mate", Vector2i(chart_point(body.position).round())])
	return marks


func _draw_chart() -> void:
	if keeper == null or keeper.layout == null:
		return
	var layout: IslandLayout = keeper.layout
	var px: int = cell_px()
	var origin: Vector2 = chart_origin(px)
	var cell_size := Vector2(px, px)
	for y: int in layout.size.y:
		for x: int in layout.size.x:
			var cell := Vector2i(x, y)
			var known: MapKeeper.Known = keeper.known_at(cell)
			if known == MapKeeper.Known.UNSEEN:
				continue
			var terrain: int = layout.terrain.terrain_at(cell)
			if not tuning.terrain_inks.has(terrain):
				continue
			var ink: Color = tuning.terrain_inks[terrain]
			if known == MapKeeper.Known.CHARTED:
				ink.a *= tuning.charted_alpha
			_chart.draw_rect(Rect2(origin + Vector2(cell) * px, cell_size), ink)
	for mark: Dictionary in keeper.landmarks():
		var center: Vector2 = origin + (Vector2(mark["cell"] as Vector2i) + Vector2(0.5, 0.5)) * px
		_draw_mark(_chart, mark["kind"], center)
	for mark: Array in party_marks():
		_draw_mark(_chart, mark[0], Vector2(mark[1] as Vector2i))


func _draw_legend() -> void:
	var font: Font = _legend.get_theme_default_font()
	var x: float = 0.0
	var mid: float = _legend.size.y * 0.5
	var with_party: bool = session != null and is_instance_valid(session) and session.peer_ids().size() > 1
	var shown: Array[StringName] = []
	for kind: StringName in LEGEND:
		if kind == &"mate" and not with_party:
			continue
		shown.append(kind)
	var total: float = 0.0
	for kind: StringName in shown:
		total += _mark_px(kind) + LEGEND_MARK_GAP_PX + font.get_string_size(tuning.word(kind, locale), HORIZONTAL_ALIGNMENT_LEFT, -1, LEGEND_FONT_PX).x + LEGEND_GAP_PX
	x = maxf((_legend.size.x - total + LEGEND_GAP_PX) * 0.5, 0.0)
	for kind: StringName in shown:
		var mark_size: float = _mark_px(kind)
		_draw_mark(_legend, kind, Vector2(x + mark_size * 0.5, mid))
		x += mark_size + LEGEND_MARK_GAP_PX
		var words: String = tuning.word(kind, locale)
		_legend.draw_string(font, Vector2(x, mid + LEGEND_FONT_PX * 0.35), words, HORIZONTAL_ALIGNMENT_LEFT, -1, LEGEND_FONT_PX, INK)
		x += font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, LEGEND_FONT_PX).x + LEGEND_GAP_PX


# A square mark of `kind` centred on `center`, outlined in ink when it is bigger than 2 pixels.
func _draw_mark(on: Control, kind: StringName, center: Vector2) -> void:
	var side: float = _mark_px(kind)
	var box := Rect2((center - Vector2(side, side) * 0.5).floor(), Vector2(side, side))
	if side > 2.0:
		on.draw_rect(box.grow(1.0), INK)
	on.draw_rect(box, tuning.mark_inks.get(kind, INK))


func _mark_px(kind: StringName) -> float:
	return float(maxi(tuning.mark_px.get(kind, 3), 1))
