class_name RouteWords
extends Node
## rutas-claras (escape-routes "A refused route says why", "A found route's hint"): this peer's HUD
## words for the escape routes. When the host refuses this peer's player a route, or a tended
## carrier's care step, the reason shows on the notice row with the refusal sound. When the host
## finds a route on the island, the island chain's hint for it shows on the notice row, a page of two
## rows at a time. It reads the session's signals and writes nothing to the run, so a solo player,
## the host and every client read the same; a player away from the island hears no island's hint.

const REFUSE_SOUND: StringName = &"refuse"
## Seconds a refusal shows.
const REFUSAL_S: float = 3.0
## Seconds each page of a hint shows.
const PAGE_S: float = 6.0
## The session's routes node (the level names it so).
const ROUTES_PATH: NodePath = ^"Routes"
## lo-que-se-lee-entero: what ends a sentence, and how many glyphs off an even cut a page may be to
## end on one.
const SENTENCE_ENDS: String = ".!?"
const SENTENCE_PULL: float = 40.0

var session: CoopSession = null
var notice: HudNotice = null
## The peer whose HUD this is (0: the session's own).
var local_peer: int = 0
var text: HudText = HudText.load_default()
## Where the refusal sound goes: the AudioManager service unless a test hands its own.
var audio: Node = null

var _pages: PackedStringArray = []
var _page_left_s: float = 0.0


func _init() -> void:
	name = "RouteWords"


func _process(delta: float) -> void:
	step(delta)


## Follows `run_session`'s route words from now on, writing on `row` for `peer_id`'s player (0: the
## session's own).
func bind(run_session: CoopSession, row: HudNotice, peer_id: int = 0) -> void:
	session = run_session
	notice = row
	local_peer = peer_id
	if not session.route_refused.is_connected(_on_refused):
		session.route_refused.connect(_on_refused)
	if not session.route_found.is_connected(_on_found):
		session.route_found.connect(_on_found)


## One frame: the hint's next page once the one on show has had its time.
func step(delta: float) -> void:
	if _pages.is_empty():
		return
	_page_left_s -= delta
	if _page_left_s <= 0.0:
		_show_page()


## The pages of the hint still to come (tests).
func pages_left() -> int:
	return _pages.size()


## `line` cut into as few pages as fit the notice row's two rows each, broken at its spaces.
## lo-que-se-lee-entero: the pages come out about as long as each other, at the end of a sentence where
## one lies near, so no page is left with the line's last word alone.
static func pages_of(line: String) -> PackedStringArray:
	var pages := PackedStringArray()
	var words: PackedStringArray = line.split(" ", false)
	var left: int = _page_count(line)
	while left > 1:
		var share: float = " ".join(words).length() / float(left)
		var cut: int = 0
		var best: float = INF
		for i: int in range(1, words.size()):
			var head: String = " ".join(words.slice(0, i))
			if _page_count(head) > 1:
				break
			if _page_count(" ".join(words.slice(i))) > left - 1:
				continue
			var off: float = absf(head.length() - share)
			if SENTENCE_ENDS.contains(head.right(1)):
				off -= SENTENCE_PULL
			if off < best:
				best = off
				cut = i
		if cut == 0:
			break
		pages.append(" ".join(words.slice(0, cut)))
		words = words.slice(cut)
		left -= 1
	if not words.is_empty():
		pages.append(" ".join(words))
	return pages


static func _page_count(line: String) -> int:
	return ceili(HudStyle.wrap(line, HudNotice.GLYPHS).size() / float(HudNotice.ROWS_MAX))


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
	notice.show_line(line, REFUSAL_S)
	# A hint still paging waits for the refusal to be read.
	_page_left_s = maxf(_page_left_s, REFUSAL_S)
	var out: Node = audio if audio != null else AudioManager
	out.call(&"play_sfx", REFUSE_SOUND)


func _on_found(route_id: StringName) -> void:
	if notice == null or not is_instance_valid(session) or session.off_island(viewer()):
		return
	var routes := session.get_node_or_null(ROUTES_PATH) as IslandRoutes
	if routes == null:
		return
	var hint: String = routes.hint_of(route_id, CoopSession.locale_of(session))
	if hint.is_empty():
		return
	_pages = pages_of(hint)
	_show_page()


func _show_page() -> void:
	if _pages.is_empty() or notice == null:
		return
	notice.show_line(_pages[0], PAGE_S, HudNotice.Priority.ALERT)
	_pages.remove_at(0)
	_page_left_s = PAGE_S
