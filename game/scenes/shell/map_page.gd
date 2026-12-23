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
## las-paginas: a chart unfolded: a frame marked off in degrees, a rose, the coast in ink, and a picture for
## each landmark, the same in the legend; the two pins stand on their tip. Once the whole island is known the
## sea reaches the frame.

signal back_requested

const TILE: float = 16.0
## Ink on paper: the note text's dark for words and outlines.
const INK: Color = HudStyle.OUTLINE
## The legend's marks, left to right; "mate" only with a party.
const LEGEND: Array[StringName] = [&"you", &"mate", &"raft", &"water", &"palm", &"bench", &"shelter", &"pool", &"sign"]
const LEGEND_GAP_PX: float = 9.0
const LEGEND_MARK_GAP_PX: float = 3.0
const LEGEND_FONT_PX: int = 8
## con-ojos-frescos: from the pictures' middle to the foot of the words, so a capital stands as high as they do.
const LEGEND_BASE_PX: float = 5.0
## What stands beside a roof or the raft rather than under it.
const STEP_ASIDE: Array[StringName] = [MapKeeper.BENCH, MapKeeper.SIGN]
## The marks that stand on their tip, on the point they mark.
const PINS: Array[StringName] = [&"you", &"mate"]
## The chart's frame: its band's width and the length of its light and dark pieces.
const FRAME_PX: float = 4.0
const FRAME_STEP_PX: int = 16
## The coast's line, over the land's own colour.
const COAST_ALPHA: float = 0.7
const WATERS: Array[DataEnums.Terrain] = [DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.BRACKISH, DataEnums.Terrain.REEF_FLAT, DataEnums.Terrain.CORAL]
## Roofs nearer than this many cells to each other are one place.
const ONE_ROOF_CELLS: int = 2

var session: CoopSession = null
var tuning: MapTuning = MapTuning.standard()
## The map drawn (the session's MapKeeper once bound; a test may set one).
var keeper: MapKeeper = null
var locale: String = Habla.locale
var _signature: Array = []
# What is known of the island as one picture, a pixel a cell, and the sides of its land that the sea touches:
# made again only when the map knows more, so drawing it nearer or a player walking on it costs almost nothing.
var _land: ImageTexture = null
var _coast: Array[Dictionary] = []
var _land_of: Array = []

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
	var room: Vector2 = _chart.size - Vector2.ONE * 2.0 * (FRAME_PX + 1.0) if _chart != null else Vector2.ZERO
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
	var inside := Rect2(Vector2.ZERO, _chart.size).grow(-FRAME_PX)
	if keeper != null and keeper.layout != null:
		if keeper.charted or keeper.guided:
			_chart.draw_rect(inside, _ink(DataEnums.Terrain.DEEP, MapKeeper.Known.CHARTED))
		_draw_island()
	_draw_frame(inside)


func _draw_island() -> void:
	var px: int = cell_px()
	var origin: Vector2 = chart_origin(px)
	_look_at_land()
	_chart.draw_texture_rect(_land, Rect2(origin, Vector2(keeper.layout.size) * px), false)
	if px > 1:
		_draw_coast(origin, px)
	for mark: Array in chart_marks(origin, px):
		_chart.draw_texture(tuning.mark_art[mark[0]], (mark[1] as Rect2).position)
	for mark: Array in party_marks():
		_draw_mark(_chart, mark[0], Vector2(mark[1] as Vector2i))


# Paints what is known again if the map knows more, or of another island, than when it was painted.
func _look_at_land() -> void:
	var of: Array = [keeper.layout, keeper.count_known(MapKeeper.Known.CHARTED), keeper.count_known(MapKeeper.Known.SEEN)]
	if of == _land_of:
		return
	_land_of = of
	_coast.clear()
	var layout: IslandLayout = keeper.layout
	var picture := Image.create_empty(layout.size.x, layout.size.y, false, Image.FORMAT_RGBA8)
	for y: int in layout.size.y:
		for x: int in layout.size.x:
			var cell := Vector2i(x, y)
			var known: MapKeeper.Known = keeper.known_at(cell)
			if known == MapKeeper.Known.UNSEEN:
				continue
			var terrain: DataEnums.Terrain = layout.terrain.terrain_at(cell)
			if not tuning.terrain_inks.has(terrain):
				continue
			# The whole sea is there already when the charts drew it.
			if known == MapKeeper.Known.SEEN or terrain != DataEnums.Terrain.DEEP:
				picture.set_pixelv(cell, _paper().blend(_ink(terrain, known)))
			if not WATERS.has(terrain):
				_find_coast(cell, known)
	_land = ImageTexture.create_from_image(picture)


# The ink of `terrain`, lighter where only the charts showed it.
func _ink(terrain: DataEnums.Terrain, known: MapKeeper.Known) -> Color:
	var ink: Color = tuning.terrain_inks[terrain]
	if known == MapKeeper.Known.CHARTED:
		ink.a *= tuning.charted_alpha
	return ink


func _paper() -> Color:
	return HudStyle.CREAM


# The sides of a land `cell` that a known water cell touches.
func _find_coast(cell: Vector2i, known: MapKeeper.Known) -> void:
	for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var next: Vector2i = cell + side
		if keeper.known_at(next) != MapKeeper.Known.UNSEEN and WATERS.has(keeper.layout.terrain.terrain_at(next)):
			_coast.append({"cell": cell, "side": side, "known": known})


# A line on each of them, inside the land.
func _draw_coast(origin: Vector2, px: int) -> void:
	for piece: Dictionary in _coast:
		var side: Vector2i = piece["side"]
		var box := Rect2(origin + Vector2(piece["cell"] as Vector2i) * px, Vector2(px, px))
		var line := Rect2(box.position, Vector2(box.size.x, 1.0) if side.x == 0 else Vector2(1.0, box.size.y))
		if side == Vector2i.DOWN:
			line.position.y = box.end.y - 1.0
		elif side == Vector2i.RIGHT:
			line.position.x = box.end.x - 1.0
		_chart.draw_rect(line, Color(INK, COAST_ALPHA * (tuning.charted_alpha if piece["known"] == MapKeeper.Known.CHARTED else 1.0)))


## The middles of the places `cells` make: cells within ONE_ROOF_CELLS of each other are one house, not one a cell.
static func places_of(cells: Array[Vector2i]) -> Array[Vector2]:
	var middles: Array[Vector2] = []
	var left: Array[Vector2i] = cells.duplicate()
	while not left.is_empty():
		var place: Array[Vector2i] = [left.pop_back()]
		var at: int = 0
		while at < place.size():
			for i: int in range(left.size() - 1, -1, -1):
				var apart: Vector2i = (left[i] - place[at]).abs()
				if maxi(apart.x, apart.y) <= ONE_ROOF_CELLS:
					place.append(left[i])
					left.remove_at(i)
			at += 1
		var total := Vector2.ZERO
		for cell: Vector2i in place:
			total += Vector2(cell)
		middles.append(total / float(place.size()))
	return middles


# The frame: a band of light and dark pieces between two lines, as on a chart's edge.
func _draw_frame(inside: Rect2) -> void:
	var whole := Rect2(Vector2.ZERO, _chart.size)
	for bar: Rect2 in [Rect2(0.0, 0.0, whole.size.x, FRAME_PX), Rect2(0.0, inside.end.y, whole.size.x, FRAME_PX), Rect2(0.0, 0.0, FRAME_PX, whole.size.y), Rect2(inside.end.x, 0.0, FRAME_PX, whole.size.y)]:
		_chart.draw_rect(bar, INK)
	var pieces: int = int(whole.size.x) / FRAME_STEP_PX
	for i: int in range(0, pieces, 2):
		for y: float in [1.0, inside.end.y + 1.0]:
			_chart.draw_rect(Rect2(FRAME_PX + float(i * FRAME_STEP_PX), y, minf(FRAME_STEP_PX, inside.end.x - FRAME_PX - float(i * FRAME_STEP_PX)), FRAME_PX - 2.0), _paper())
	pieces = int(whole.size.y) / FRAME_STEP_PX
	for i: int in range(0, pieces, 2):
		for x: float in [1.0, inside.end.x + 1.0]:
			_chart.draw_rect(Rect2(x, FRAME_PX + float(i * FRAME_STEP_PX), FRAME_PX - 2.0, minf(FRAME_STEP_PX, inside.end.y - FRAME_PX - float(i * FRAME_STEP_PX))), _paper())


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
		total += _mark_size(kind).x + LEGEND_MARK_GAP_PX + font.get_string_size(tuning.word(kind, locale), HORIZONTAL_ALIGNMENT_LEFT, -1, LEGEND_FONT_PX).x + LEGEND_GAP_PX
	x = maxf((_legend.size.x - total + LEGEND_GAP_PX) * 0.5, 0.0)
	for kind: StringName in shown:
		var mark_size: float = _mark_size(kind).x
		_draw_mark(_legend, kind, Vector2(x + mark_size * 0.5, mid + (_mark_size(kind).y * 0.5 if PINS.has(kind) else 0.0)))
		x += mark_size + LEGEND_MARK_GAP_PX
		var words: String = tuning.word(kind, locale)
		_legend.draw_string(font, Vector2(x, roundf(mid) + LEGEND_BASE_PX), words, HORIZONTAL_ALIGNMENT_LEFT, -1, LEGEND_FONT_PX, INK)
		x += font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, LEGEND_FONT_PX).x + LEGEND_GAP_PX


## con-ojos-frescos: each landmark known, [kind, where its picture goes], in the order they are drawn. All stand on
## their own place but a bench or a sign that would cover another mark, or lie under one: that one stands
## beside it, a pixel clear, on the nearer side.
func chart_marks(origin: Vector2, px: int) -> Array[Array]:
	var marks: Array[Array] = []
	var taken: Array[Rect2] = []
	var movable: Array[Array] = []
	var roofs: Array[Vector2i] = []
	for mark: Dictionary in keeper.landmarks():
		var kind: StringName = mark["kind"]
		if kind == MapKeeper.SHELTER:
			roofs.append(mark["cell"])
			continue
		if not tuning.mark_art.has(kind):
			continue
		var place: Array = [kind, _mark_rect(kind, origin + (Vector2(mark["cell"] as Vector2i) + Vector2(0.5, 0.5)) * px)]
		(movable if STEP_ASIDE.has(kind) else marks).append(place)
		if not STEP_ASIDE.has(kind):
			taken.append(place[1])
	for middle: Vector2 in places_of(roofs):
		var roof: Rect2 = _mark_rect(MapKeeper.SHELTER, origin + (middle + Vector2(0.5, 0.5)) * px)
		marks.append([MapKeeper.SHELTER, roof])
		taken.append(roof)
	for mark: Array in movable:
		mark[1] = beside(mark[1], taken)
		marks.append(mark)
		taken.append(mark[1])
	return marks


## `box`, or where it goes, sideways and as little as it can, to be a pixel clear of all of `taken`.
static func beside(box: Rect2, taken: Array[Rect2]) -> Rect2:
	var best: Rect2 = box
	var least: float = INF
	var tries: Array[float] = [box.position.x]
	for other: Rect2 in taken:
		tries.append(other.position.x - box.size.x - 1.0)
		tries.append(other.end.x + 1.0)
	for x: float in tries:
		var tried := Rect2(Vector2(x, box.position.y), box.size)
		var far: float = absf(x - box.position.x)
		if far < least and not taken.any(func(other: Rect2) -> bool: return other.intersects(tried)):
			best = tried
			least = far
	return best


func _mark_rect(kind: StringName, middle: Vector2) -> Rect2:
	var extent: Vector2 = _mark_size(kind)
	return Rect2((middle - extent * 0.5).round(), extent)


# The picture of `kind`: a pin with its tip on `at`, anything else with its middle there.
func _draw_mark(on: Control, kind: StringName, at: Vector2) -> void:
	var art: Texture2D = tuning.mark_art.get(kind)
	if art != null:
		var extent: Vector2 = art.get_size()
		on.draw_texture(art, (at - Vector2(extent.x * 0.5, extent.y if PINS.has(kind) else extent.y * 0.5)).round())


func _mark_size(kind: StringName) -> Vector2:
	var art: Texture2D = tuning.mark_art.get(kind)
	return art.get_size() if art != null else Vector2.ZERO
