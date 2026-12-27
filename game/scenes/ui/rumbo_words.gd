class_name RumboWords
extends Node
## los-rumbos: this peer's HUD words for the forks of the journey, on the notice row. A few seconds
## after the party lands on an island with a fork ahead (after the travel fade), the row names the
## islands the fork offers and where the arrow post stands, a page of two rows at a time, after the hint of
## a way off if there is one (NoticePages). When a
## player turns the heading, the row names the new one ("Rumbo: …" for this peer's own turn). When a
## crossing leaves and the heading holds, whoever is still ashore reads where it went, and who went when it is one
## (quien-fue). It reads the travel keeper's signals and writes nothing to the run, so a solo player, the host and
## every client read the same. The keeper is read by name (as the run HUD reads it): IslandTravel's script preloads
## the island scene, whose looks name the session, so naming the class here would load them in a cycle.
## el-faro: when a player climbs a lookout on the island (the lighthouse), every player on it reads
## what the top shows (every stop left with every island it may offer, or the next stop alone, or only
## water on the last island), then the hints of the routes that climb found. Lookouts are found by
## their group and followed by their signal's name, for the same reason.
## un-texto-a-la-vez: the whole lesson (what the arrow post is for) is for the first fork of a run, and only for
## whoever has crossed in fewer than LESSON_RUNS runs; every other fork is told by its islands alone.
## la-ultima-parada: landing on the last island in a carrier that goes no further, the row says so.
## lo-que-te-falta: after the fork's line, and after this peer's own turn of the arrow, a page says which of the cays
## offered this player knows and has not seen every face of (la-ultima-lectura: on landing, once a run for each). It reads this install's profile, never what the run rolled.

## Seconds after an island loads before the fork is told: the travel fade is over by then.
const ARRIVAL_DELAY_S: float = 3.0
## una-pagina-tras-otra: whose pages these are on the row (NoticePages).
const PAGES_BY: StringName = &"rumbo"
## Seconds a turn or a held heading shows.
const LINE_S: float = 4.0
const LESSON_RUNS: int = 2
## The session's island keeper, by name (GameShell names its IslandTravel so).
const TRAVEL_NAME: NodePath = ^"Travel"
## el-faro: the group every lookout joins (Lookout.LOOKOUT_GROUP) and the session's routes node.
const LOOKOUT_GROUP: StringName = &"lookouts"
## The keeper of this peer's profile, beside the island keeper, by name for the same reason.
const RECUERDOS_NAME: NodePath = ^"Recuerdos"

var session: CoopSession = null
var notice: HudNotice = null
## la-ultima-lectura: whoever tells of a way off tells of those a climb found, by the same rules (RunHud sets it).
var route_words: RouteWords = null
## The peer whose HUD this is (0: the session's own).
var local_peer: int = 0
var text: HudText = HudText.load_default()
## The last line written (tests).
var last_line: String = ""
## quien-fue: the one peer the held heading's line named on this island, 0 for none (RunHud says no more of them).
var named_left: int = 0

var _travel: Node = null
# Seconds left before the fork ahead is told; negative while nothing is due.
var _arrival_left_s: float = -1.0
var _fork_told: bool = false
# la-ultima-lectura: the cays a fork of this run has already said there is more to see of.
var _faces_told: Dictionary[StringName, bool] = {}


func _init() -> void:
	name = "RumboWords"


func _process(delta: float) -> void:
	step(delta)


## Follows `run_session`'s headings from now on, writing on `row` for `peer_id`'s player (0: the
## session's own). Nothing without an island keeper (a level with no travel).
## quien-fue: whoever joins finds the island loaded already: the fork is told to them too, while it can be turned.
func bind(run_session: CoopSession, row: HudNotice, peer_id: int = 0) -> void:
	var newcomer: bool = session != run_session
	if newcomer:
		_fork_told = false
		_faces_told.clear()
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
	if newcomer and fork_ahead() and not _travel.call(&"heading_locked"):
		_arrival_left_s = ARRIVAL_DELAY_S


## One frame: the fork is told once the arrival delay is over.
func step(delta: float) -> void:
	if _arrival_left_s >= 0.0:
		_arrival_left_s -= delta
		if _arrival_left_s < 0.0:
			_tell_fork()


## The peer whose view this is.
func viewer() -> int:
	if local_peer != 0 or not is_instance_valid(session):
		return local_peer
	return session.multiplayer.get_unique_id()


## que-se-lea: an island's name inside a sentence: "El cayo del faro" is "el cayo del faro" there. A name
## that does not begin with an article keeps its capital.
static func mid_sentence(island: String) -> String:
	return Habla.inside(island)


## The fork's line in `locale` for the islands `offered`: their names joined ("A, B o C"), and what the arrow
## post says unless it is `known`.
func fork_line(offered: Array[StringName], locale: String, known: bool = false) -> String:
	var names := PackedStringArray()
	for id: StringName in offered:
		names.append(mid_sentence(RumboPost.heading_name(id, locale)))
	var joined: String = names[-1] if names.size() > 0 else ""
	if names.size() > 1:
		joined = "%s%s%s" % [", ".join(names.slice(0, names.size() - 1)), text.line(&"rumbo_or", locale), names[-1]]
	return text.line(&"rumbo_fork_known" if known else &"rumbo_fork", locale) % joined


## In how many runs before this one this peer's player crossed at all (0 with no profile).
func runs_crossed() -> int:
	var keeper: RecuerdosKeeper = RecuerdosKeeper.of(session) if is_instance_valid(session) else null
	if keeper == null or keeper.perfil == null:
		return 0
	return keeper.perfil.run_log.filter(func(entry: Dictionary) -> bool: return int(entry.get("islands", 0)) > 1).size()


## lo-que-te-falta: what the player has still to see at the cays `offered`, in `locale`; "" when nothing is.
func faces_line(offered: Array[StringName], locale: String) -> String:
	var keeper: Node = _travel.get_node_or_null(RECUERDOS_NAME) if is_instance_valid(_travel) else null
	if keeper == null:
		return ""
	var names := PackedStringArray()
	for id: StringName in keeper.call(&"with_other_faces", offered):
		names.append(mid_sentence(RumboPost.heading_name(id, locale)))
	return text.line(&"rumbo_faces", locale) % text.line(&"rumbo_faces_and", locale).join(names) if not names.is_empty() else ""


## The line that the heading can't change any more: somebody left for the island `heading`. Only who is still ashore
## (or watches from there) reads it. quien-fue: `who`, when it is one friend.
func held_line(heading: StringName, locale: String, who: String = "") -> String:
	var where: String = mid_sentence(Journey.island_name(heading, locale))
	var line: String = text.line(&"rumbo_held", locale) % where if who.is_empty() else text.line(&"rumbo_held_one", locale) % [who, where]
	return line.replace("pa' el ", "pa'l ")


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
	return notice.pages.left(PAGES_BY) if notice != null else 0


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
	return Habla.both(route.last_stop_es, route.last_stop_en, locale)


func _on_island_loaded(_loaded: Node) -> void:
	named_left = 0
	_forget_pages()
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
	_forget_pages()
	notice.pages.answer(PackedStringArray([last_line]), PAGES_BY)
	if route_words != null:
		for route_id: String in found:
			route_words.tell(StringName(route_id))


# la-neblina: a player went up a lookout in the fog: nothing to see.
func _on_fogged_in(_by_peer: int) -> void:
	if notice == null or not is_instance_valid(session) or session.off_island(viewer()):
		return
	last_line = text.line(&"lookout_fog", CoopSession.locale_of(session))
	_arrival_left_s = -1.0
	_forget_pages()
	notice.pages.answer(PackedStringArray([last_line]), PAGES_BY)


func _tell_fork() -> void:
	if notice == null or not is_instance_valid(session) or session.off_island(viewer()):
		return
	var locale: String = CoopSession.locale_of(session)
	var offered: Array[StringName] = []
	if fork_ahead():
		offered.assign(_travel.call(&"departure_choices"))
		last_line = fork_line(offered, locale, _fork_told or runs_crossed() >= LESSON_RUNS)
		_fork_told = true
	else:
		last_line = spent_line(locale)
		if last_line.is_empty():
			return
	_forget_pages()
	notice.pages.add(last_line, PAGES_BY)
	_add_faces(offered.filter(func(id: StringName) -> bool: return not _faces_told.has(id)), locale)
	for id: StringName in offered:
		_faces_told[id] = true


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
	_forget_pages()
	notice.show_line(last_line, LINE_S, HudNotice.Priority.ALERT)
	if by_peer == viewer():
		_add_faces([island_id] as Array[StringName], locale)


func _on_heading_held() -> void:
	if notice == null or not is_instance_valid(session) or not fork_ahead():
		return
	if session.off_island(viewer()):
		return
	var locale: String = CoopSession.locale_of(session)
	var heading: StringName = _travel.call(&"departure_choice")
	named_left = _only_one_gone()
	var who: String = session.player_name(named_left) if named_left != 0 else ""
	if heading == SecretTuning.standard().cay_layout_id:
		last_line = text.line(&"rumbo_held_needle", locale) if who.is_empty() else text.line(&"rumbo_held_needle_one", locale) % who
	else:
		last_line = held_line(heading, locale, who)
	_forget_pages()
	notice.show_line(last_line, LINE_S, HudNotice.Priority.ALERT)


# quien-fue: the one player who has left this island by a route, or 0 (the routes write it before they say so).
func _only_one_gone() -> int:
	var gone: Array[int] = session.peer_ids().filter(func(peer: int) -> bool: return session.has_left(peer))
	return gone[0] if gone.size() == 1 else 0


# What was still to be said here no longer holds.
func _forget_pages() -> void:
	if notice != null:
		notice.pages.drop(PAGES_BY)


# lo-que-te-falta: what is still to be seen at the cays `offered`, after what the row already has to say.
func _add_faces(offered: Array[StringName], locale: String) -> void:
	var line: String = faces_line(offered, locale)
	if not line.is_empty():
		notice.pages.add(line, PAGES_BY)
