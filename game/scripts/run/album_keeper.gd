class_name AlbumKeeper
extends Node
## el-album: what this peer's player has learned about the creatures, kept between runs in the
## profile (Don't Starve Together's scrapbook, and its examine lines). A child of the run's
## IslandTravel beside the libreta keeper, and local like it: nothing is sent and nothing changes
## the simulation.
## - The first time this install's player ever sees a kind within sight, they say its sight line
##   over their head (held long enough to read), and the kind is kept as seen. el-ciclon: the
##   hurricane, which has no body, is seen once it blows on the island the player stands on.
##   la-cantera: a creature that hides (the scorpion under its stone) is seen once it shows.
##   la-lancha-con-foco: a big kind that keeps its distance (the patrol boat) is seen once it is well
##   inside the view, and one whose rules change with the dark has a line of its own by night.
##   una-a-la-vez: with several in sight, those that can hurt go first, then the nearest. A line has its
##   whole time before the next, and waits while the player says something else or the shell's fade covers
##   the picture. Only a kind that can hurt cuts in, and never on another that can; the harmless line it cut
##   is said again after it. A kind whose turn has not come is not kept as seen, so nothing is lost.
##   un-texto-a-la-vez: while somebody is talking to the player, only a kind that can hurt is said.
##   lo-que-acaba-de-pasar: not even that one covers the hurricane's order; a line that was up for half its time
##   was read and is not said again; and whoever has just been taken by the guard does not go on with what they
##   were saying before it.
## - A kind the run's apuntes write down is kept as noted; next run it takes half the watching.
## - At the run's end the kinds killed this run (this peer's record: the host's, or solo) are kept.
## Works the same with exactly one player offline. Tests call `step` and read `said`.

## A kind was seen for the first time ever, and its line said (empty when it has none).
signal first_seen(creature_id: StringName, line: String)

const NODE_NAME: StringName = &"Album"
## Seen within this many tiles.
const SIGHT_TILES: float = 7.0
## la-lancha-con-foco: how far to each side of the player, in tiles, a kind `seen_from_afar` is well
## inside the 40 by 22.5 tile view.
const VIEW_TILES: Vector2 = Vector2(18.0, 9.0)
## Seconds between two looks round.
const LOOK_S: float = 0.25
## A line is held 1.5 s plus 1 s per this many characters (the capture scene's reading pace).
const CHARS_PER_S: float = 15.0
const BASE_SHOW_S: float = 1.5
## The least a harmless kind's line is up before one that can hurt cuts in on it.
const GAP_S: float = 1.0

var session: CoopSession = null
var perfil: Perfil = null
## Every line said this run, in order (tests read it).
var said: Array[String] = []

var _look_left_s: float = 0.0
# The line on show: how long it still needs, how long it has been up, its bubble and whether it warns.
var _line_left_s: float = 0.0
var _line_up_s: float = 0.0
var _line_shown: String = ""
var _line_warns: bool = false
var _bubble: SpeechBubble = null
# A harmless line that was cut, to say again.
var _again: String = ""
var _fade: ScreenFade = null


## Makes the album keeper of `keeper`'s run, beside it, reading and writing `keeper`'s profile.
static func attach(keeper: LibretaKeeper) -> AlbumKeeper:
	var made := AlbumKeeper.new()
	made.name = NODE_NAME
	made.session = keeper.session
	made.perfil = keeper.perfil
	keeper.travel.add_child(made)
	var notes := ApuntesKeeper.of(keeper.session)
	if notes == null:
		notes = keeper.travel.get_node_or_null(NodePath(ApuntesKeeper.NODE_NAME)) as ApuntesKeeper
	if notes != null and made.perfil != null:
		made._quicken(notes)
		# que-viaje-es: a client learns which trip it is after this.
		made.session.world_state_received.connect(func(_state: Dictionary) -> void: made._quicken(notes))
		notes.noted.connect(made._on_noted)
	return made


## The album keeper of `of_session`'s run, or null.
static func of(of_session: CoopSession) -> AlbumKeeper:
	var keeper := LibretaKeeper.of(of_session)
	if keeper == null or keeper.travel == null:
		return null
	return keeper.travel.get_node_or_null(NodePath(NODE_NAME)) as AlbumKeeper


# que-viaje-es: a kind already noted takes half the watching only in a run that takes things in.
func _quicken(notes: ApuntesKeeper) -> void:
	notes.apuntes.known = perfil.album_noted if RunKind.brings(session) else PackedStringArray()


## How long a line of `text` is held over the speaker.
static func show_s_for(text: String) -> float:
	return BASE_SHOW_S + float(text.length()) / CHARS_PER_S


func _process(delta: float) -> void:
	step(delta)


## One frame of `delta` seconds: looks round every LOOK_S for a kind never seen before.
func step(delta: float) -> void:
	_line_left_s = maxf(_line_left_s - delta, 0.0)
	_line_up_s += delta
	_look_left_s -= delta
	if _look_left_s > 0.0:
		return
	_look_left_s = LOOK_S
	if perfil == null or not is_instance_valid(session) or not session.is_inside_tree() or _covered():
		return
	var watcher := _local_body()
	if watcher == null or watcher.meters.dead:
		return
	if watcher.captive or watcher.taken:
		_again = ""
		return
	var found: CreatureData = _next(watcher)
	if found != null and can_hurt(found):
		if _under_order(watcher):
			return
		if _line_left_s > 0.0:
			if _line_warns or _line_up_s < GAP_S:
				return
			if _line_up_s < show_s_for(_line_shown) * 0.5:
				_again = _line_shown
		_see(found, watcher)
		return
	if _line_left_s > 0.0 or _talking(watcher):
		return
	if found != null:
		_see(found, watcher)
	elif not _again.is_empty():
		_say(_again, watcher, false)
		_again = ""


## una-a-la-vez: whether a kind's line is a warning: it bites, stings or strikes, or it is the coast guard's boat, or
## one of its people (lo-que-acaba-de-pasar).
static func can_hurt(data: CreatureData) -> bool:
	return data.damage > 0.0 or data.patrol != null or data.behavior == CreatureData.Behavior.SEARCH_CAPTURE


# The kind never seen before whose turn it is, or null: one that can hurt first, then the nearest.
func _next(watcher: PlayerBody) -> CreatureData:
	# el-ciclon: the hurricane has no body: it is seen once it blows on the watcher's island. lo-que-el-ciclon-se-lleva:
	# and once they have said what to do about it, which waits for what the storm is seen to take.
	var storm := HurricaneKeeper.of(session)
	if storm != null and storm.is_blowing() and not storm.boss_id.is_empty() and not perfil.has_seen(storm.boss_id) and not HurricaneWatch.owes(session):
		var boss := GameState.content.get_entry(&"creatures", storm.boss_id) as CreatureData
		if boss != null:
			return boss
	var sight_px: float = SIGHT_TILES * CreatureNav.TILE
	var best: CreatureData = null
	var best_px: float = INF
	for node: Node in session.get_tree().get_nodes_in_group(Creature.GROUP):
		var creature := node as Creature
		if creature == null or creature.data == null or creature.is_queued_for_deletion() or not session.is_ancestor_of(creature):
			continue
		if perfil.has_seen(creature.data.id):
			continue
		var away: Vector2 = (creature.global_position - watcher.global_position).abs()
		var in_view: bool = creature.data.seen_from_afar and away.x <= VIEW_TILES.x * CreatureNav.TILE and away.y <= VIEW_TILES.y * CreatureNav.TILE
		if away.length() > sight_px and not in_view:
			continue
		# la-cantera: a creature that hides (the scorpion under its stone) is seen once it shows.
		if creature.brain != null and not creature.brain.shows(creature):
			continue
		var warns: bool = can_hurt(creature.data)
		if best != null and warns != can_hurt(best):
			if not warns:
				continue
		elif away.length() >= best_px:
			continue
		best = creature.data
		best_px = away.length()
	return best


# Whether the player has something else over their head, or somebody talking to them.
func _talking(watcher: PlayerBody) -> bool:
	if OwnVoice.in_talk(session):
		return true
	var over: Node = watcher.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
	return over != null and not over.is_queued_for_deletion() and over != _bubble


# lo-que-acaba-de-pasar: whether the storm has just told the player what to do (HurricaneWatch marks its bubble).
func _under_order(watcher: PlayerBody) -> bool:
	var over: Node = watcher.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
	return over != null and not over.is_queued_for_deletion() and over.has_meta(SpeechBubble.ORDER)


# Whether the shell's fade is over this peer's picture.
func _covered() -> bool:
	if not is_instance_valid(_fade):
		_fade = ScreenFade.over(self)
	return _fade != null and _fade.is_busy()


# A kind seen for the first time ever: kept, its line said over `watcher`, and told.
func _see(data: CreatureData, watcher: PlayerBody) -> void:
	perfil.keep_seen(data.id)
	var line: String = _line(data, watcher)
	if not line.is_empty():
		said.append(line)
		_say(line, watcher, can_hurt(data))
	first_seen.emit(data.id, line)


func _say(line: String, watcher: PlayerBody, warns: bool) -> void:
	_bubble = session.show_bubble(watcher, line, null, show_s_for(line))
	_bubble.warns = warns
	_line_shown = line
	_line_warns = warns
	_line_left_s = show_s_for(line)
	_line_up_s = 0.0


## The run is over: the kinds killed this run are kept, and the summary gets the album's count.
func close_run(summary: RunSummary) -> void:
	if perfil == null:
		return
	if is_instance_valid(session) and (summary == null or summary.counted):
		var killed: Array[StringName] = []
		for id: StringName in session.run_record.kills:
			killed.append(id)
		perfil.keep_killed(killed)
	if summary != null:
		summary.album_seen = perfil.album_seen.size()
		summary.album_new = said.size()
		summary.album_total = total_kinds()


## How many kinds the album can hold: every creature with a sight line.
static func total_kinds(catalog: ContentCatalog = null) -> int:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	if source == null:
		return 0
	var count: int = 0
	for id: StringName in source.list_ids(&"creatures"):
		var data := source.get_entry(&"creatures", id) as CreatureData
		if data != null and not data.sight_line_es.is_empty():
			count += 1
	return count


func _line(data: CreatureData, watcher: PlayerBody) -> String:
	var locale: String = CoopSession.locale_of(session)
	# un-tiburon-y-sangrando: "I'm not bleeding... yet" is not for whoever is.
	if not data.bleeding_sight_line_es.is_empty() and watcher.meters.has_status(DataEnums.Status.BLEEDING):
		return Habla.both(data.bleeding_sight_line_es, data.bleeding_sight_line_en, locale)
	# en-primera-persona: nor "easy" for whoever has no strength left, the other one it goes for.
	if not data.worn_sight_line_es.is_empty() and watcher.meters.energy < data.low_energy_threshold:
		return Habla.both(data.worn_sight_line_es, data.worn_sight_line_en, locale)
	# a-su-hora: nor "by a fire" under a rain that no fire stands.
	if session.climate.rain and not data.rain_sight_line_es.is_empty():
		return Habla.both(data.rain_sight_line_es, data.rain_sight_line_en, locale)
	if session.climate.phase == DataEnums.DayPhase.NIGHT and not data.night_sight_line_es.is_empty():
		return Habla.both(data.night_sight_line_es, data.night_sight_line_en, locale)
	return Habla.both(data.sight_line_es, data.sight_line_en, locale)


func _on_noted(creature_id: StringName, _entry: Dictionary) -> void:
	if perfil != null:
		perfil.keep_noted(creature_id)


func _local_body() -> PlayerBody:
	var peer: MultiplayerPeer = session.multiplayer.multiplayer_peer
	if peer == null or peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return null
	return session.body(session.multiplayer.get_unique_id())
