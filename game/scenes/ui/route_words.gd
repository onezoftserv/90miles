class_name RouteWords
extends Node
## rutas-claras (escape-routes "A refused route says why", "A found route's hint"): this peer's HUD
## words for the escape routes. When the host refuses this peer's player a route, or a tended
## carrier's care step, the reason shows on the notice row with the refusal sound. When the host
## finds a route on the island, the island chain's hint for it shows on the notice row, a page of two
## rows at a time, after whatever the row already has to say (NoticePages). It reads the session's signals and writes nothing to the run, so a solo player,
## the host and every client read the same; a player away from the island hears no island's hint.
## la-ultima-lectura: a hint read whole is not said again in the run (a capture brings the party back to cays whose
## ways off it knows), and to whoever read it whole in RUNS_TO_KNOW runs before, one line names the way off: the
## libreta has the rest. It is dropped when the one it is about is saying it, when that boat has gone, and with the island.

const REFUSE_SOUND: StringName = &"refuse"
## Seconds a refusal shows.
const REFUSAL_S: float = 3.0
## uno-se-apura: whoever is about to be left ashore reads it for as long as the second press may come.
const GOING_S: float = IslandRoutes.CONFIRM_S
## una-pagina-tras-otra: whose pages these are on the row (NoticePages).
const PAGES_BY: StringName = &"route"
## The session's routes node (the level names it so).
const ROUTES_PATH: NodePath = ^"Routes"
## lo-que-se-lee-entero: what ends a sentence, and how many glyphs off an even cut a page may be to
## end on one.
const SENTENCE_ENDS: String = ".!?"
const SENTENCE_PULL: float = 40.0
## donde-se-respira: and where no sentence ends that near, to end where one takes a breath: on one of these, or on one
## of the smaller ones. No page begins with a bracket if it can be helped.
const CLAUSE_ENDS: String = ";:"
const CLAUSE_PULL: float = 40.0
const BREATH_ENDS: String = ",…)"
const BREATH_PULL: float = 30.0
## la-ultima-lectura: what a hint is remembered by among the lines this install's player was told (Perfil.heard_lines):
## its route, its words (one that is reworded is new, and the same one of four cays is one) and which run read it.
const READ_ID: String = "ruta_%s_%x_%d"
const RUNS_TO_KNOW: int = 2
## In place of the run: somebody told it, so the row did not.
const SAID: int = 0
const KNOWN_LINE: StringName = &"way_out_known"

var session: CoopSession = null
var notice: HudNotice = null
## The peer whose HUD this is (0: the session's own).
var local_peer: int = 0
var text: HudText = HudText.load_default()
## Where the refusal sound goes: the AudioManager service unless a test hands its own.
var audio: Node = null

# lo-que-acaba-de-pasar: the routes found whose hint is for after the hurricane that is on its way.
var _after_storm: Array[StringName] = []
# la-ultima-lectura: the hints told in this run (`_key_of`), and what waits for the row or is on it: the line -> its row.
var _told: Dictionary[String, bool] = {}
var _lines: Dictionary[String, ChainRouteEntryData] = {}
var _island: int = 0


func _init() -> void:
	name = "RouteWords"


func _process(_delta: float) -> void:
	step()


## Follows `run_session`'s route words from now on, writing on `row` for `peer_id`'s player (0: the
## session's own).
func bind(run_session: CoopSession, row: HudNotice, peer_id: int = 0) -> void:
	if session != run_session:
		_told.clear()
	session = run_session
	notice = row
	local_peer = peer_id
	if not notice.pages.line_read.is_connected(_on_line_read):
		notice.pages.line_read.connect(_on_line_read)
	if not session.route_refused.is_connected(_on_refused):
		session.route_refused.connect(_on_refused)
	if not session.route_found.is_connected(_on_found):
		session.route_found.connect(_on_found)


## One frame: a player who is away from the island is told no more about it. lo-que-acaba-de-pasar: a way off that is
## for after the hurricane is told once it has passed.
func step() -> void:
	if notice == null or not is_instance_valid(session):
		return
	if session.off_island(viewer()):
		notice.pages.clear()
	_follow_island()
	_drop_what_is_said()
	if not _after_storm.is_empty() and not _storm_ahead():
		_on_found(_after_storm.pop_front())


## The pages of the hint still to come (tests).
func pages_left() -> int:
	return notice.pages.left(PAGES_BY) if notice != null else 0


## `line` cut into as few pages as fit the notice row's two rows each, broken at its spaces.
## lo-que-se-lee-entero: the pages come out about as long as each other, at the end of a sentence where
## one lies near, so no page is left with the line's last word alone.
static func pages_of(line: String) -> PackedStringArray:
	var pages := PackedStringArray()
	var words: PackedStringArray = line.split(" ", false)
	var left: int = _page_count(line)
	while left > 1:
		var cut: int = _cut_of(words, left, false)
		if cut > 0 and not SENTENCE_ENDS.contains(words[cut - 1].right(1)):
			cut = _cut_of(words, left, true)
		if cut == 0:
			break
		pages.append(" ".join(words.slice(0, cut)))
		words = words.slice(cut)
		left -= 1
	if not words.is_empty():
		pages.append(" ".join(words))
	return pages


# How many of `words` go on the next page of the `left` there are (0: they cannot be parted): an even share, or what
# ends a sentence, or with `breaths` a part of one, near it.
static func _cut_of(words: PackedStringArray, left: int, breaths: bool) -> int:
	var share: float = " ".join(words).length() / float(left)
	var cut: int = 0
	var best: float = INF
	for i: int in range(1, words.size()):
		var head: String = " ".join(words.slice(0, i))
		if _page_count(head) > 1:
			break
		if _page_count(" ".join(words.slice(i))) > left - 1:
			continue
		var off: float = absf(head.length() - share) - _pull(head.right(1), words[i], breaths)
		if off < best:
			best = off
			cut = i
	return cut


# How many glyphs off an even cut a page may be to end on `last`, with `next` first on the one after.
static func _pull(last: String, next: String, breaths: bool) -> float:
	if SENTENCE_ENDS.contains(last):
		return SENTENCE_PULL
	if breaths and CLAUSE_ENDS.contains(last):
		return CLAUSE_PULL
	if breaths and next.begins_with("("):
		return -BREATH_PULL
	return BREATH_PULL if breaths and BREATH_ENDS.contains(last) else 0.0


static func _page_count(line: String) -> int:
	return ceili(Letra.wrap(line, HudNotice.TEXT_PX).size() / float(HudNotice.ROWS_MAX))


## The peer whose view this is.
func viewer() -> int:
	if local_peer != 0 or not is_instance_valid(session):
		return local_peer
	return session.multiplayer.get_unique_id()


func _on_refused(_route_id: StringName, key: StringName, ref: StringName, amount: int) -> void:
	if notice == null or not is_instance_valid(session):
		return
	var line: String = RouteRefusal.line(key, ref, amount, text, CoopSession.locale_of(session))
	if line.is_empty():
		return
	notice.show_line(line, GOING_S if key == RouteRefusal.GOING else REFUSAL_S)
	var out: Node = audio if audio != null else AudioManager
	out.call(&"play_sfx", REFUSE_SOUND)


func _on_found(route_id: StringName) -> void:
	if notice == null or not is_instance_valid(session) or session.off_island(viewer()):
		return
	var routes: IslandRoutes = _follow_island()
	if routes == null or routes.has_gone(route_id):
		return
	var row := routes.hint_row(route_id)
	if row != null and row.hint_after_storm and _storm_ahead():
		if not _after_storm.has(route_id):
			_after_storm.append(route_id)
		return
	var locale: String = CoopSession.locale_of(session)
	var hint: String = routes.hint_of(route_id, locale)
	if hint.is_empty() or _is_told(row):
		return
	if _says_it(row):
		_note_dropped(row)
		return
	if _is_known(row):
		hint = text.line(KNOWN_LINE, locale) % (GameState.content.get_entry(&"routes", route_id) as RouteData).get_display_name(locale)
	_lines[hint] = row
	notice.pages.add(hint, PAGES_BY)


## Tells of `route_id`, found on this island: also what a lookout showed (RumboWords).
func tell(route_id: StringName) -> void:
	_on_found(route_id)


# la-ultima-lectura: the session's routes; those of another island take with them what was still to be said here.
func _follow_island() -> IslandRoutes:
	var routes := session.get_node_or_null(ROUTES_PATH) as IslandRoutes
	var id: int = routes.get_instance_id() if routes != null else 0
	if id != _island:
		_island = id
		_after_storm.clear()
		for line: String in _lines:
			notice.pages.drop_line(line, PAGES_BY)
		_lines.clear()
	return routes


# la-ultima-lectura: a hint is late when whoever it is about is telling it, and old when that boat has gone.
func _drop_what_is_said() -> void:
	if _lines.is_empty():
		return
	var routes := session.get_node_or_null(ROUTES_PATH) as IslandRoutes
	for line: String in _lines.keys():
		if not notice.pages.has_line(line, PAGES_BY):
			_lines.erase(line)
			continue
		var row: ChainRouteEntryData = _lines[line]
		var said: bool = _says_it(row)
		if said:
			_note_dropped(row)
		if said or (routes != null and routes.has_gone(row.route_id)):
			_lines.erase(line)
			notice.pages.drop_line(line, PAGES_BY)


# Whether the one `row`'s way off is about is talking to this screen's player now.
func _says_it(row: ChainRouteEntryData) -> bool:
	var teller: StringName = row.told_by_npc_id if not row.told_by_npc_id.is_empty() else row.starter_npc_id
	return not teller.is_empty() and OwnVoice.talker(session) == teller


func _on_line_read(line: String, by: StringName) -> void:
	if by != PAGES_BY or not _lines.has(line) or not is_instance_valid(session):
		return
	var row: ChainRouteEntryData = _lines[line]
	_told[_key_of(row, 1)] = true
	var keeper := RecuerdosKeeper.of(session)
	if keeper == null or keeper.perfil == null:
		return
	# Each run that reads it adds its own mark, and the marks of the runs before stay among the last lines told.
	var ids: Array[StringName] = []
	for run: int in RUNS_TO_KNOW:
		ids.append(StringName(_key_of(row, run + 1)))
		if not keeper.perfil.heard_lines.has(String(ids[-1])):
			break
	keeper.note_said(ids)


# Whether this hint was told in this run already: here, or before the run was kept for another day.
func _is_told(row: ChainRouteEntryData) -> bool:
	if _told.has(_key_of(row, 1)):
		return true
	var keeper := RecuerdosKeeper.of(session)
	return keeper != null and (keeper.heard().has(_key_of(row, 1)) or keeper.heard().has(_key_of(row, SAID)))


# Somebody told it: not said again in this run, one kept for another day included, and not a reading of it.
func _note_dropped(row: ChainRouteEntryData) -> void:
	_told[_key_of(row, 1)] = true
	var keeper := RecuerdosKeeper.of(session)
	if keeper != null:
		keeper.note_said([StringName(_key_of(row, SAID))])


func _is_known(row: ChainRouteEntryData) -> bool:
	var keeper := RecuerdosKeeper.of(session)
	return keeper != null and keeper.perfil != null and keeper.perfil.heard_lines.has(_key_of(row, RUNS_TO_KNOW))


static func _key_of(row: ChainRouteEntryData, run: int) -> String:
	return READ_ID % [row.route_id, row.hint_es.hash(), run]


# Whether this island's hurricane is still to come or blowing.
func _storm_ahead() -> bool:
	var hurricane := HurricaneKeeper.of(session)
	return hurricane != null and hurricane.sea_closed()
