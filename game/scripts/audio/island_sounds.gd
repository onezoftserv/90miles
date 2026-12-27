class_name IslandSounds
extends Node
## la-candela-y-el-ciclon: one per peer, under the run's HUD beside SeaSigns. Each frame it reads what every peer
## already holds of the island this peer's player stands on, and plays:
## - Fires: the nearest one crackling (a loop), and any near one catching, taking wood, burning low, stamped out or
##   drowned; what goes on its sticks and is done there, and what goes in its pot.
## - The hurricane: its warning, its howl (a loop that starts before it does) and the moment it lets go; gusts
##   while it or a squall blows, at sea too.
## - Lightning's mark on the ground, and the grass burning where it fell.
## - A palm shaking before its coconut, a well's bucket going down and up, and nightfall.
## The first sight of an island only seeds. It writes nothing to the session, adds no synced property or RPC and
## never draws from the simulation's dice, so it never changes the simulation, and it works the same solo and
## offline.

const TILE_PX: float = 16.0
## Where the screen's own storm is found (StormOverlay), and how often it is looked for while one blows, in seconds.
const ART_VIEW: StringName = &"art_view"
const STORM_SCAN_S: float = 1.0

var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: IslandSoundTuning = null
## Plays what this notices, around this peer's player.
var out := CueOut.new()
## This peer's sky, read each frame; tests replace them.
var phase_source: Callable = func() -> DataEnums.DayPhase: return WeatherManager.phase()
var weather_source: Callable = func() -> StringName: return WeatherManager.weather_id()
## The weather on its way (its id, else empty) and the seconds until it is here.
var pending_source: Callable = func() -> StringName:
	var pending: WeatherData = WeatherManager.sky.weather.pending
	return pending.id if pending != null else &""
var pending_in_source: Callable = func() -> float: return WeatherManager.sky.weather.pending_in_s

# The ground read last (its instance id, 0 for none) and how long this peer's player has stood on it.
var _ground: int = 0
var _here_s: float = 0.0
# What each fire, by instance id, last showed: "at", "low", "count" and "cooked" (its sticks), "stew" (its pot).
var _fires: Dictionary[int, Dictionary] = {}
# Whether each well's bucket was up and its rope broken.
var _wells: Dictionary[int, Vector2i] = {}
var _was_pending: StringName = &""
var _was_weather: StringName = &""
var _was_night: bool = false
var _gust_in_s: float = -1.0
var _since_gust_s: float = INF
var _scan_in_s: float = 0.0
# The places the lightning fell that have yet to be heard burning: x, y and the seconds left.
var _scorches: Array[Vector3] = []
var _lightning: LightningKeeper = null
var _palms: CocoDrops = null
# The gusts' own dice: audio only.
var _dice := RandomNumberGenerator.new()
var _bound: bool = false


func _init() -> void:
	name = "IslandSounds"


func _process(delta: float) -> void:
	step(EarClock.s(delta))


func _exit_tree() -> void:
	out.hush()


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	if tuning == null:
		tuning = IslandSoundTuning.standard()
	out.bind(run_session, peer_id)
	_dice.randomize()
	_was_pending = pending_source.call()
	_was_weather = weather_source.call()
	_was_night = _is_night()
	_bound = true
	step(0.0)


## One frame of reading, `delta` seconds after the last.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session):
		return
	_step_gusts(delta)
	var here: TerrainQuery = _terrain()
	var ashore: bool = here != null
	var ground: int = here.get_instance_id() if ashore else 0
	if ground != _ground:
		_ground = ground
		_here_s = 0.0
		_wells.clear()
		_scorches.clear()
	_here_s += delta
	_step_storm(ashore)
	_step_night(ashore)
	_step_fires(ashore)
	_step_wells()
	_step_lightning(delta)
	_step_palms()


# The ground the ears are on, or null at sea and with nobody to hear with. la-orilla-del-cangrejo: a crab is ashore,
# whomever its player watched.
func _terrain() -> TerrainQuery:
	if EarSpot.as_crab(session, local_peer):
		return session.terrain
	var body: PlayerBody = EarSpot.body(session, local_peer)
	return body.terrain if is_instance_valid(body) and Crossing.ridden_by(session, EarSpot.peer(session, local_peer)) == null else null


# Whether what is seen for the first time now is news, and not what the island held already.
func _settled() -> bool:
	return _ground != 0 and _here_s > tuning.settle_s


# --- the sky --------------------------------------------------------------------------------------

func _step_storm(ashore: bool) -> void:
	var pending: StringName = pending_source.call()
	var weather: StringName = weather_source.call()
	if ashore:
		if pending != _was_pending and tuning.storm_ids.has(pending):
			out.play(tuning.storm_warn_id)
		if weather != _was_weather and tuning.storm_ids.has(_was_weather):
			out.play(tuning.storm_gone_id)
	_was_pending = pending
	_was_weather = weather
	var level: float = 0.0
	if ashore and tuning.storm_ids.has(weather):
		level = 1.0
	elif ashore and tuning.storm_ids.has(pending):
		var left_s: float = pending_in_source.call()
		level = tuning.storm_near_level * clampf(1.0 - left_s / maxf(tuning.storm_near_s, 0.1), 0.0, 1.0)
	out.ask(tuning.storm_howl_id, level)


# a-su-tiempo: a gust that is drawn crossing the screen (StormOverlay.gust_rose) is the one heard. The dice are for a
# storm with none on the screen: one not drawn yet, or with the flashes turned down.
func _step_gusts(delta: float) -> void:
	_since_gust_s += delta
	if not tuning.gust_weathers.has(weather_source.call()):
		_gust_in_s = -1.0
		_scan_in_s = 0.0
		return
	_scan_in_s -= delta
	if _scan_in_s <= 0.0:
		_scan_in_s = STORM_SCAN_S
		_follow_storm()
	if _gust_in_s < 0.0:
		_gust_in_s = _dice.randf_range(0.0, tuning.gust_gap_s.x)
	_gust_in_s -= delta
	if _gust_in_s <= 0.0:
		_gust_in_s = _dice.randf_range(tuning.gust_gap_s.x, tuning.gust_gap_s.y)
		_blow()


func _blow() -> void:
	_since_gust_s = 0.0
	out.play(tuning.gust_id, _dice.randf_range(tuning.gust_db.x, tuning.gust_db.y), _dice.randf_range(-0.6, 0.6))


func _follow_storm() -> void:
	for node: Node in get_tree().get_nodes_in_group(ART_VIEW) if is_inside_tree() else []:
		var storm := node as StormOverlay
		if storm != null and storm.multiplayer == multiplayer and not storm.gust_rose.is_connected(_on_gust_rose):
			storm.gust_rose.connect(_on_gust_rose)


# The sky runs faster while everybody rests, and its gusts with it: not one after another.
func _on_gust_rose(_strength: float) -> void:
	if not _bound or not is_instance_valid(session) or _since_gust_s < tuning.gust_drawn_s.x or not tuning.gust_weathers.has(weather_source.call()):
		return
	_gust_in_s = tuning.gust_drawn_s.y
	_blow()


func _is_night() -> bool:
	return phase_source.call() == DataEnums.DayPhase.NIGHT


func _step_night(ashore: bool) -> void:
	var night: bool = _is_night()
	if night and not _was_night and ashore and _settled():
		out.play(tuning.night_id)
	_was_night = night


# --- fires ----------------------------------------------------------------------------------------

func _step_fires(ashore: bool) -> void:
	var lit: Dictionary[int, bool] = {}
	var nearest: float = INF
	var at: Vector2 = Vector2.ZERO
	var ear: Variant = EarSpot.at(session, local_peer)
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP) if is_inside_tree() else []:
		var place := node as Node2D
		if place == null or place.is_queued_for_deletion() or not session.is_ancestor_of(place):
			continue
		if ashore and ear != null:
			var tiles: float = place.global_position.distance_to(ear as Vector2) / TILE_PX
			if tiles < nearest:
				nearest = tiles
				at = place.global_position
		if place is Fire:
			lit[place.get_instance_id()] = true
			_read_fire(place as Fire)
	out.ask(tuning.fire_id, tuning.fire_level(nearest), out.side_of(at) if nearest < INF else 0.0)
	for key: int in _fires.keys():
		if not lit.has(key):
			_fire_out(_fires[key])
			_fires.erase(key)


func _read_fire(fire: Fire) -> void:
	var key: int = fire.get_instance_id()
	var sticks: Asador = fire.roast
	var pot: Caldero = fire.pot
	var now: Dictionary = {
		"at": fire.global_position,
		"low": fire.low,
		"count": sticks.count if sticks != null else 0,
		"cooked": sticks != null and sticks.cooked,
		"stew": pot.ids().size() if pot != null else 0,
	}
	var was: Dictionary = _fires.get(key, {})
	_fires[key] = now
	if was.is_empty():
		if _settled():
			out.place(tuning.fire_catch_id, fire.global_position)
		return
	var here: Vector2 = fire.global_position
	if bool(was["low"]) != fire.low:
		out.place(tuning.fire_low_id if fire.low else tuning.fire_feed_id, here)
	if int(now["count"]) > int(was["count"]):
		out.place(tuning.roast_on_id, here)
	elif bool(now["cooked"]) and not bool(was["cooked"]) and int(now["count"]) > 0:
		out.place(tuning.roast_done_id, here)
	if int(now["stew"]) > int(was["stew"]):
		out.place(tuning.pot_add_id, here)


# A fire that is out, or gone. An island that goes takes its fires in silence.
func _fire_out(last: Dictionary) -> void:
	if not _settled():
		return
	var drowned: bool = bool(last["low"]) or tuning.gust_weathers.has(weather_source.call())
	out.place(tuning.fire_drown_id if drowned else tuning.fire_out_id, last["at"])


# --- wells, lightning and palms -------------------------------------------------------------------

func _step_wells() -> void:
	for node: Node in session.get_children():
		var well := node as Well
		if well == null or well.is_queued_for_deletion():
			continue
		var key: int = well.get_instance_id()
		var now := Vector2i(1 if well.bucket_up else 0, 1 if well.broken else 0)
		var was: Vector2i = _wells.get(key, now)
		_wells[key] = now
		if now.y < was.y:
			out.place(tuning.well_fixed_id, well.global_position)
		elif now.x != was.x:
			out.place(tuning.bucket_up_id if well.bucket_up else tuning.bucket_down_id, well.global_position)


func _step_lightning(delta: float) -> void:
	# At sea it is the crossing's own (SeaLightning): the mast hums before a bolt.
	var keeper: LightningKeeper = null if EarSpot.as_crab(session, local_peer) else SeaLightning.ridden(session, EarSpot.peer(session, local_peer))
	if keeper == null:
		keeper = LightningKeeper.of(session)
	if keeper != _lightning and is_instance_valid(keeper):
		if not keeper.marked.is_connected(_on_marked):
			keeper.marked.connect(_on_marked)
			keeper.fell.connect(_on_fell)
	_lightning = keeper
	for i: int in range(_scorches.size() - 1, -1, -1):
		_scorches[i].z -= delta
		if _scorches[i].z <= 0.0:
			out.place(tuning.scorch_id, Vector2(_scorches[i].x, _scorches[i].y))
			_scorches.remove_at(i)


func _on_marked(point: Vector2, _strike: int) -> void:
	out.place(tuning.mark_id, session.to_global(point))


func _on_fell(point: Vector2, _strike: int) -> void:
	# Only grass burns: at sea there is none.
	if _ground == 0:
		return
	var at: Vector2 = session.to_global(point)
	_scorches.append(Vector3(at.x, at.y, tuning.scorch_after_s))


func _step_palms() -> void:
	var keeper := session.get_node_or_null(NodePath(CocoDrops.NAME)) as CocoDrops
	if keeper != _palms and is_instance_valid(keeper):
		if not keeper.drop_warned.is_connected(_on_drop_warned):
			keeper.drop_warned.connect(_on_drop_warned)
	_palms = keeper


func _on_drop_warned(palm_index: int, at: Vector2, _lands_in_s: float) -> void:
	var from: Vector2 = at
	if is_instance_valid(_palms) and palm_index >= 0 and palm_index < _palms.palms.size() and is_instance_valid(_palms.palms[palm_index]):
		from = _palms.palms[palm_index].global_position
	out.place(tuning.palm_shake_id, from)
