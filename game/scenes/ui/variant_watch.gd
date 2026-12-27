class_name VariantWatch
extends Node
## el-faro-apagado (ui-shell "Telling a chain variant"): how this peer learns that its island is a chain
## variant. When the island this peer stands on turns out to be a variant with a landing line (the
## dark lighthouse), or a standard island whose chain has one (un-barco-a-la-vista: the freighter, out
## of sight of the landing) or whose shape family has one (cada-cayo-su-nombre: the reefs), this peer's own player says it once, a moment after the landing, in a
## bubble only this peer sees (or, with no standing player of its own, the notice row shows it). A peer
## that joins on such an island hears it on joining; any other island says nothing. It reads the island
## by name (ChainVariants.layout_on), never the island's classes, writes nothing to the run, and is the
## same on the host, a client and a solo player.
## el-parte-del-ciclon: it waits for the crossing's black to clear and for whatever the player is saying
## to be over (the hurricane's warning), and a line that holds `{rumbo}` names which way the island's
## signature POI lies from the landing (pa-donde-queda: every island whose line speaks of a place that is
## out of the picture there).
## lo-que-acaba-de-pasar: a place it has told in this run is not told again when the guard takes the party back there:
## the libreta says that they are back.
## un-texto-a-la-vez: it waits for a talk to close too, and after STALE_S of waiting it goes unsaid: by then the
## player has seen the place.
## a-su-hora: a line that names a way (`{rumbo}`, or in its own words) tells of what was seen from the water, so in fog or
## a squall it waits for the air to clear, that clock standing still. By then it names the way from where the player is,
## and goes unsaid if they came to the place meanwhile. With a hurricane coming it does not wait: there it says where the
## roof is.

## Seconds the island stands before the line, so the landing has settled (the fork's words wait 3 s).
const DELAY_S: float = 1.5
## Stands in a landing line for the way to the POI it points at (ChainVariants.landing_poi: the island's
## signature POI, or on a standard reef its empty raft): "norte", "noreste", "este"...
const HEADING: String = "{rumbo}"
## The least the bubble or the notice shows, in seconds; a longer line shows for its reading time.
const LINE_S: float = 4.0
## un-texto-a-la-vez: how long the line waits for its turn before it is old news.
const STALE_S: float = 90.0
## una-pagina-tras-otra: whose pages these are on the row (NoticePages).
const PAGES_BY: StringName = &"landing"

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
## Nothing is said while a screen is over the run; the line waits for it to go.
var screen_shown: bool = false
## el-parte-del-ciclon: whether this peer's screen is anything but clear now (RunHud answers).
var covered: Callable = func() -> bool: return false
## The variants told so far, in order (a standard island by its chain's id), and the line said last (""
## before the first), for tests.
var told: Array[StringName] = []
var last_line: String = ""

var _layout_id: int = 0
# lo-que-acaba-de-pasar: the islands told in this run (`_place_of`).
var _told_at: Dictionary[String, bool] = {}
var _pending: IslandLayoutData = null
var _left_s: float = 0.0
# a-su-hora: whether the pending line waited for the air to clear.
var _held: bool = false
var _text: HudText = HudText.load_default()


func _init() -> void:
	name = "VariantWatch"


func _process(delta: float) -> void:
	if not covered.call():
		step(delta)


## Follows `run_session`'s island from now on as `peer_id`'s player, writing on `row` when that player
## cannot speak. The island it finds now is told as a landing (a joiner hears it).
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	if session != run_session:
		_told_at.clear()
	session = run_session
	local_peer = peer_id
	notice = row
	_layout_id = 0
	_pending = null


## `delta` seconds of reading: a new island's line is told once, DELAY_S after it stands and once no
## screen is over the run.
func step(delta: float) -> void:
	# The run's session goes before its HUD when a run ends.
	if not is_instance_valid(session):
		return
	var layout: IslandLayoutData = ChainVariants.layout_on(session)
	var id: int = layout.get_instance_id() if layout != null else 0
	if id != _layout_id:
		_layout_id = id
		_pending = layout if not ChainVariants.landing_line(layout, "es").is_empty() and not _told_at.has(_place_of(layout)) else null
		_left_s = DELAY_S
		_held = false
	if _pending == null:
		return
	if _cannot_see(_pending):
		_held = true
		if _been_there(_pending):
			_pending = null
		return
	_left_s -= delta
	if _left_s < -STALE_S:
		_pending = null
		return
	if _left_s > 0.0:
		return
	if screen_shown or OwnVoice.must_wait(session, local_peer):
		_held = true
		return
	var landed: IslandLayoutData = _pending
	_pending = null
	# lo-que-se-dice-y-lo-que-hay: one that waited for a talk or a page is not said to whoever got there meanwhile.
	if _held and _names_a_way(landed) and _been_there(landed):
		return
	# el-polizon: whoever joined aboard the others' raft never stood on it.
	if session.off_island(local_peer):
		return
	_announce(landed)


# a-su-hora: whether `landed`'s line tells of a far place nobody can have seen in this weather.
func _cannot_see(landed: IslandLayoutData) -> bool:
	if session.sky == null or not LaunchSight.blind_in(session.sky.weather.current):
		return false
	if not _names_a_way(landed):
		return false
	var storm: HurricaneKeeper = HurricaneKeeper.of(session)
	return storm == null or not storm.sea_closed()


# Whether `landed`'s line says which way something is, or tells of a far place.
func _names_a_way(landed: IslandLayoutData) -> bool:
	return ChainVariants.landing_far(landed) or ChainVariants.landing_line(landed, "es").contains(HEADING)


# a-su-hora: whether the player came to the place `landed`'s line tells of, or, for one that names the way in its own
# words, went far from the landing that way was seen from.
func _been_there(landed: IslandLayoutData) -> bool:
	var body: PlayerBody = session.body(local_peer)
	var built: IslandLayout = _built()
	if body == null or built == null:
		return false
	var near: float = InlandPiecesTuning.standard().seen_tiles
	var poi: StringName = ChainVariants.landing_poi(landed)
	if built.poi_cells.has(poi) and Vector2(built.poi_cells[poi] - body.cell()).length() <= near:
		return true
	if not ChainVariants.landing_far(landed) or built.landing_cells().is_empty():
		return false
	return Vector2(body.cell() - built.landing_cells()[0]).length() > near


# The island this peer stands on as it was built, read by name as ChainVariants reads it; null without one.
func _built() -> IslandLayout:
	var travel: Node = session.get_node_or_null(ChainVariants.TRAVEL_PATH)
	var island: Variant = travel.get(ChainVariants.ISLAND_PROPERTY) if travel != null else null
	return (island as Object).get(&"built") as IslandLayout if is_instance_valid(island) else null


# lo-que-acaba-de-pasar: the island `layout` is: what its line is remembered by, and its number on the journey (two reefs
# may have the same shape).
func _place_of(layout: IslandLayoutData) -> String:
	return "%s/%d" % [ChainVariants.landing_key(layout), ConditionCheck.journey_index_of(session.body(local_peer))]


## Seconds a landing line shows: its reading time, as a page of the libreta, and never under LINE_S.
static func show_s(line: String) -> float:
	return maxf(LINE_S, Libreta.reading_time(line))


func _announce(landed: IslandLayoutData) -> void:
	var variant: StringName = ChainVariants.variant_id(landed)
	told.append(variant if not variant.is_empty() else IslandSource.source_id(landed))
	_told_at[_place_of(landed)] = true
	var locale: String = CoopSession.locale_of(session)
	var line: String = OtrosOjos.say(session, ChainVariants.landing_key(landed), ChainVariants.landing_line(landed, locale), locale)
	if line.contains(HEADING):
		line = line.replace(HEADING, _text.line(_heading_key(), locale))
	var player: PlayerBody = session.body(local_peer)
	if player != null and ConditionCheck.can_speak(player):
		last_line = line
		session.say_in_turn(player, line, show_s(line))
	elif is_instance_valid(notice):
		last_line = line
		_write(line)


# cabos-de-los-textos: the row holds two rows of letters; a longer line, as with the large ones of a phone, turns its
# pages there.
func _write(line: String) -> void:
	if Letra.wrap(line, HudNotice.TEXT_PX).size() > HudNotice.ROWS_MAX:
		notice.pages.add(line, PAGES_BY)
	else:
		# la-tropa-entera: as a refusal, a hint's next page took the row from it in two seconds.
		notice.show_line(line, show_s(line), HudNotice.Priority.ALERT)


# The word for the way from the landing to the POI the line points at; a-su-hora: from the player, for a line that
# waited.
func _heading_key() -> StringName:
	var built: IslandLayout = _built()
	var poi: StringName = ChainVariants.landing_poi(ChainVariants.layout_on(session))
	if built == null or not built.poi_cells.has(poi) or built.landing_cells().is_empty():
		return heading_key(Vector2i.ZERO)
	var body: PlayerBody = session.body(local_peer) if _held else null
	return heading_key(built.poi_cells[poi] - (body.cell() if body != null else built.landing_cells()[0]))


## The words key for the way `offset` points (cells, y down the screen): the longer of its two sides, or
## between the two where the shorter is at least half the longer (pa-donde-queda: "pa'l este" sent the
## party past a house that lay as far to the south).
static func heading_key(offset: Vector2i) -> StringName:
	var across: int = absi(offset.x)
	var along: int = absi(offset.y)
	var side: String = "east" if offset.x > 0 else "west"
	var end: String = "south" if offset.y > 0 else "north"
	if along * 2 < across:
		return StringName("heading_%s" % side)
	if across * 2 < along or across == 0:
		return StringName("heading_%s" % end)
	return StringName("heading_%s%s" % [end, side])
