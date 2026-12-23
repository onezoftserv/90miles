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
## el-faro: when a player climbs a lookout on the island (the lighthouse), every player on it reads
## what the top shows (every stop left with every island it may offer, or the next stop alone, or only
## water on the last island), then the hints of the routes that climb found. Lookouts are found by
## their group and followed by their signal's name, for the same reason.
## la-ultima-parada: landing on the last island in a carrier that goes no further, the row says so.
## lo-que-te-falta: after the fork's line, and after this peer's own turn of the arrow, a page says which of the cays
## offered this player knows and has not seen every face of. It reads this install's profile, never what the run rolled.

## Seconds after an island loads before the fork is told: the travel fade is over by then.
const ARRIVAL_DELAY_S: float = 3.0
## Seconds each page shows.
const PAGE_S: float = 6.0
## Seconds a turn or a held heading shows.
const LINE_S: float = 4.0
## The session's island keeper, by name (GameShell names its IslandTravel so).
const TRAVEL_NAME: NodePath = ^"Travel"
## el-faro: the group every lookout joins (Lookout.LOOKOUT_GROUP) and the session's routes node.
const LOOKOUT_GROUP: StringName = &"lookouts"
const ROUTES_PATH: NodePath = ^"Routes"
## The keeper of this peer's profile, beside the island keeper, by name for the same reason.
const RECUERDOS_NAME: NodePath = ^"Recuerdos"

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
	_follow_lookouts()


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


## que-se-lea: an island's name inside a sentence: "El cayo del faro" is "el cayo del faro" there. A name
## that does not begin with an article keeps its capital.
static func mid_sentence(island: String) -> String:
	for article: String in ["El ", "La ", "Los ", "Las ", "The ", "A "]:
		if island.begins_with(article):
			return island[0].to_lower() + island.substr(1)
	return island


## The fork's line in `locale` for the islands `offered`: their names joined ("A, B o C").
func fork_line(offered: Array[StringName], locale: String) -> String:
	var names := PackedStringArray()
	for id: StringName in offered:
		names.append(mid_sentence(RumboPost.heading_name(id, locale)))
	var joined: String = names[-1] if names.size() > 0 else ""
	if names.size() > 1:
		joined = "%s%s%s" % [", ".join(names.slice(0, names.size() - 1)), text.line(&"rumbo_or", locale), names[-1]]
	return text.line(&"rumbo_fork", locale) % joined


## lo-que-te-falta: what the player has still to see at the cays `offered`, in `locale`; "" when nothing is.
func faces_line(offered: Array[StringName], locale: String) -> String:
	var keeper: Node = _travel.get_node_or_null(RECUERDOS_NAME) if is_instance_valid(_travel) else null
	if keeper == null:
		return ""
	var names := PackedStringArray()
	for id: StringName in keeper.call(&"with_other_faces", offered):
		names.append(mid_sentence(RumboPost.heading_name(id, locale)))
	return text.line(&"rumbo_faces", locale) % text.line(&"rumbo_faces_and", locale).join(names) if not names.is_empty() else ""


## The line that the heading can't change any more: the party is on its way to the island `heading`.
func held_line(heading: StringName, locale: String) -> String:
	return (text.line(&"rumbo_held", locale) % mid_sentence(Journey.island_name(heading, locale))).replace("pa' el ", "pa'l ")


## el-faro: what the top of a lookout shows in `locale`, for the stops `ahead` (each the islands it
## may offer, nearest first): every stop ("Desde arriba se ve lo que queda: A, y después B o C."), the
## next one alone when `next_only`, and only water when nothing is left.
func lookout_line(ahead: Array[Array], next_only: bool, locale: String) -> String:
	if ahead.is_empty():
		return text.line(&"lookout_sea", locale)
	var stops := PackedStringArray()
	for offered: Array in ahead:
		var names := PackedStringArray()
		for id: Variant in offered:
			names.append(mid_sentence(Journey.island_name(StringName(id), locale)))
		stops.append(text.line(&"lookout_or", locale).join(names))
	if next_only:
		return text.line(&"lookout_next", locale) % stops[0]
	return text.line(&"lookout_ahead", locale) % text.line(&"lookout_then", locale).join(stops)


## The pages of the fork's line still to come (tests).
func pages_left() -> int:
	return _pages.size()


## Whether a fork lies ahead of the island the party is on, or the needle is offered (seguir-la-aguja),
## as the keeper has it.
func fork_ahead() -> bool:
	return is_instance_valid(_travel) and _travel.call(&"choice_ahead")


## la-ultima-parada: what the party reads of the carrier that brought them to the last island and goes no
## further, in `locale`, or "".
func spent_line(locale: String) -> String:
	if not is_instance_valid(_travel):
		return ""
	var route := _travel.call(&"spent_carrier") as RouteData
	if route == null:
		return ""
	return route.last_stop_en if locale.begins_with("en") and not route.last_stop_en.is_empty() else route.last_stop_es


func _on_island_loaded(_loaded: Node) -> void:
	_pages.clear()
	_arrival_left_s = ARRIVAL_DELAY_S if fork_ahead() or not spent_line(CoopSession.locale_of(session)).is_empty() else -1.0
	_follow_lookouts()


# el-faro: follows every lookout the session holds (the island stands them before it is loaded).
func _follow_lookouts() -> void:
	if not is_instance_valid(session):
		return
	for child: Node in session.get_children():
		if child.is_in_group(LOOKOUT_GROUP) and child.has_signal(&"looked_out") and not child.is_connected(&"looked_out", _on_looked_out):
			child.connect(&"looked_out", _on_looked_out.bind(child))
			child.connect(&"fogged_in", _on_fogged_in)


# el-faro: a player reached the top of `lookout`: what it shows, then the found routes' hints.
func _on_looked_out(_by_peer: int, found: PackedStringArray, lookout: Node) -> void:
	if notice == null or not is_instance_valid(session) or not is_instance_valid(lookout) or session.off_island(viewer()):
		return
	var locale: String = CoopSession.locale_of(session)
	var ahead: Array[Array] = []
	if is_instance_valid(_travel):
		ahead.assign(_travel.call(&"offers_ahead"))
	var next_only: bool = int(lookout.get(&"vantage")) == PoiData.Vantage.NEXT_ISLAND
	last_line = lookout_line(ahead, next_only, locale)
	_arrival_left_s = -1.0
	_pages = RouteWords.pages_of(last_line)
	var routes := session.get_node_or_null(ROUTES_PATH)
	for route_id: String in found:
		var hint: String = String(routes.call(&"hint_of", StringName(route_id), locale)) if routes != null else ""
		if not hint.is_empty():
			_pages.append_array(RouteWords.pages_of(hint))
	_show_page()


# la-neblina: a player went up a lookout in the fog: nothing to see.
func _on_fogged_in(_by_peer: int) -> void:
	if notice == null or not is_instance_valid(session) or session.off_island(viewer()):
		return
	last_line = text.line(&"lookout_fog", CoopSession.locale_of(session))
	_arrival_left_s = -1.0
	_pages = RouteWords.pages_of(last_line)
	_show_page()


func _tell_fork() -> void:
	if notice == null or not is_instance_valid(session) or session.off_island(viewer()):
		return
	var locale: String = CoopSession.locale_of(session)
	var offered: Array[StringName] = []
	if fork_ahead():
		offered.assign(_travel.call(&"departure_choices"))
		last_line = fork_line(offered, locale)
	else:
		last_line = spent_line(locale)
		if last_line.is_empty():
			return
	_pages = RouteWords.pages_of(last_line)
	_pages.append_array(_faces_pages(offered, locale))
	_show_page()


func _on_heading_changed(_index: int, island_id: StringName, by_peer: int) -> void:
	# A joiner hearing the host's headings (by nobody) is told nothing.
	if notice == null or by_peer == 0 or not is_instance_valid(session) or island_id.is_empty():
		return
	var locale: String = CoopSession.locale_of(session)
	var name_of: String = RumboPost.heading_name(island_id, locale)
	if by_peer == viewer():
		last_line = text.line(&"rumbo_turned_self", locale) % name_of
	else:
		last_line = text.line(&"rumbo_turned", locale) % [session.player_name(by_peer), name_of]
	_pages.clear()
	if by_peer == viewer():
		_pages = _faces_pages([island_id] as Array[StringName], locale)
		_page_left_s = LINE_S
	notice.show_line(last_line, LINE_S, HudNotice.Priority.ALERT)


func _on_heading_held() -> void:
	if notice == null or not is_instance_valid(session) or not fork_ahead():
		return
	if session.off_island(viewer()):
		return
	var locale: String = CoopSession.locale_of(session)
	var heading: StringName = _travel.call(&"departure_choice")
	if heading == SecretTuning.standard().cay_layout_id:
		last_line = text.line(&"rumbo_held_needle", locale)
	else:
		last_line = held_line(heading, locale)
	_pages.clear()
	notice.show_line(last_line, LINE_S, HudNotice.Priority.ALERT)


func _faces_pages(offered: Array[StringName], locale: String) -> PackedStringArray:
	var line: String = faces_line(offered, locale)
	return RouteWords.pages_of(line) if not line.is_empty() else PackedStringArray()


func _show_page() -> void:
	if _pages.is_empty() or notice == null:
		return
	# They speak of the island: whoever has left it, or was taken off it, reads no more of them.
	if is_instance_valid(session) and session.off_island(viewer()):
		_pages.clear()
		return
	notice.show_line(_pages[0], PAGE_S, HudNotice.Priority.ALERT)
	_pages.remove_at(0)
	_page_left_s = PAGE_S
