class_name RumboWords
extends Node
## los-rumbos: this peer's HUD words for the forks of the journey, on the notice row. A few seconds
## after the party lands on an island with a fork ahead (after the travel fade), the row names the
## islands the fork offers and where the arrow post stands, a page of two rows at a time. When a
## player turns the heading, the row names the new one ("Rumbo: …" for this peer's own turn). When a
## crossing leaves and the heading holds, whoever is still ashore reads where it went. It reads the
## travel keeper's signals and writes nothing to the run, so a solo player, the host and every client
## read the same. The keeper is read by name (as the run HUD reads it): IslandTravel's script preloads
## the island scene, whose looks name the session, so naming the class here would load them in a cycle.

## Seconds after an island loads before the fork is told: the travel fade is over by then.
const ARRIVAL_DELAY_S: float = 3.0
## Seconds each page shows.
const PAGE_S: float = 6.0
## Seconds a turn or a held heading shows.
const LINE_S: float = 4.0
## The session's island keeper, by name (GameShell names its IslandTravel so).
const TRAVEL_NAME: NodePath = ^"Travel"

var session: CoopSession = null
var notice: HudNotice = null
## The peer whose HUD this is (0: the session's own).
var local_peer: int = 0
var text: HudText = HudText.load_default()
## The last line written (tests).
var last_line: String = ""

var _travel: Node = null
var _pages: PackedStringArray = []
var _page_left_s: float = 0.0
# Seconds left before the fork ahead is told; negative while nothing is due.
var _arrival_left_s: float = -1.0


func _init() -> void:
	name = "RumboWords"


func _process(delta: float) -> void:
	step(delta)


## Follows `run_session`'s headings from now on, writing on `row` for `peer_id`'s player (0: the
## session's own). Nothing without an island keeper (a level with no travel).
func bind(run_session: CoopSession, row: HudNotice, peer_id: int = 0) -> void:
	session = run_session
	notice = row
	local_peer = peer_id
	_travel = session.get_node_or_null(TRAVEL_NAME)
	if _travel == null or not _travel.has_signal(&"heading_changed"):
		_travel = null
		return
	for pair: Array in [[&"island_loaded", _on_island_loaded], [&"heading_changed", _on_heading_changed], [&"heading_held", _on_heading_held]]:
		if not _travel.is_connected(pair[0], pair[1]):
			_travel.connect(pair[0], pair[1])


## One frame: the fork is told once the arrival delay is over, then its next page once the one on
## show has had its time.
func step(delta: float) -> void:
	if _arrival_left_s >= 0.0:
		_arrival_left_s -= delta
		if _arrival_left_s < 0.0:
			_tell_fork()
	if _pages.is_empty():
		return
	_page_left_s -= delta
	if _page_left_s <= 0.0:
		_show_page()


## The peer whose view this is.
func viewer() -> int:
	if local_peer != 0 or not is_instance_valid(session):
		return local_peer
	return session.multiplayer.get_unique_id()


## The fork's line in `locale` for the islands `offered`: their names joined ("A, B o C").
func fork_line(offered: Array[StringName], locale: String) -> String:
	var names := PackedStringArray()
	for id: StringName in offered:
		names.append(Journey.island_name(id, locale))
	var joined: String = names[-1] if names.size() > 0 else ""
	if names.size() > 1:
		joined = "%s%s%s" % [", ".join(names.slice(0, names.size() - 1)), text.line(&"rumbo_or", locale), names[-1]]
	return text.line(&"rumbo_fork", locale) % joined


## The pages of the fork's line still to come (tests).
func pages_left() -> int:
	return _pages.size()


## Whether a fork lies ahead of the island the party is on, as the keeper has it.
func fork_ahead() -> bool:
	return is_instance_valid(_travel) and _travel.call(&"fork_ahead")


func _on_island_loaded(_loaded: Node) -> void:
	_pages.clear()
	_arrival_left_s = ARRIVAL_DELAY_S if fork_ahead() else -1.0


func _tell_fork() -> void:
	if notice == null or not is_instance_valid(session) or not fork_ahead():
		return
	if session.off_island(viewer()):
		return
	var offered: Array[StringName] = []
	offered.assign(_travel.call(&"next_offers"))
	last_line = fork_line(offered, CoopSession.locale_of(session))
	_pages = RouteWords.pages_of(last_line)
	_show_page()


func _on_heading_changed(_index: int, island_id: StringName, by_peer: int) -> void:
	# A joiner hearing the host's headings (by nobody) is told nothing.
	if notice == null or by_peer == 0 or not is_instance_valid(session) or island_id.is_empty():
		return
	var locale: String = CoopSession.locale_of(session)
	var name_of: String = Journey.island_name(island_id, locale)
	if by_peer == viewer():
		last_line = text.line(&"rumbo_turned_self", locale) % name_of
	else:
		last_line = text.line(&"rumbo_turned", locale) % [session.player_name(by_peer), name_of]
	_pages.clear()
	notice.show_line(last_line, LINE_S, HudNotice.Priority.ALERT)


func _on_heading_held() -> void:
	if notice == null or not is_instance_valid(session) or not fork_ahead():
		return
	if session.off_island(viewer()):
		return
	var locale: String = CoopSession.locale_of(session)
	last_line = text.line(&"rumbo_held", locale) % Journey.island_name(_travel.call(&"next_heading"), locale)
	_pages.clear()
	notice.show_line(last_line, LINE_S, HudNotice.Priority.ALERT)


func _show_page() -> void:
	if _pages.is_empty() or notice == null:
		return
	notice.show_line(_pages[0], PAGE_S, HudNotice.Priority.ALERT)
	_pages.remove_at(0)
	_page_left_s = PAGE_S
