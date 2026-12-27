class_name HurricaneKeeper
extends Node
## el-ciclon (weather-daynight "Hurricane boss"): the storm key's hurricane on every peer. The island
## furnishes it when its chain's boss is a weather boss (D1, D2): a session child at the same path on
## every peer, gone with the island's other furniture at the crossing.
## - Host: as the island is furnished (the landing) it warns the boss's weather on the session's sky
##   (`WeatherCycle.warn_weather`): the sky already sends a warned and a running weather to every
##   client and a joiner and counts it down on each, so nothing of the keeper's own is sent. It sets
##   the run flag `huracan_avisado` at the warning and `huracan_paso` when the storm passes (run flags
##   mirror to every client).
## - Every peer: `came_in` when the storm starts (a client: once the host says it is in) and `passed` when it ends, for
##   the island (the host's breakage) and the HUD; `sea_closed` while it is warned or blowing
##   (IslandRoutes refuses every start, the raft's prompt says why) and `ties_open` until it comes in
##   (the raft offers its tie).
## - A keeper that leaves the tree while its storm is still warned or blowing on the host (a restart
##   of the island, a crossing) takes it off the sky, so no other island gets it.
## The same with exactly one player offline: the peer is the host and nothing is sent.
## (It names no island, raft or HUD class: the HUD, the routes and the raft read it.)

## The storm came in: on a client, once the host's own sky has it.
signal came_in
## The storm passed on this peer (the weather that follows it came in).
signal passed

const NAME: StringName = &"Hurricane"
## The raft's tie closes this many seconds before the storm comes in, so that no tie ends as it breaks. A
## client's raft waits for the host's word that it is in (`came_in`), which comes after any tie.
const TIE_CLOSE_S: float = 2.0
const WARNED_FLAG: StringName = &"huracan_avisado"
const PASSED_FLAG: StringName = &"huracan_paso"
## Session meta (seguir-sin-perder), the host's: the island being built is one a kept run goes on with,
## and its storm has passed already. The keeper takes it.
const PASSED_META: StringName = &"hurricane_passed"

## The weather this island's boss is.
var weather: WeatherData = null
## The creature the chain names as its boss (`el_ciclon`): the kind the album and the notes keep.
var boss_id: StringName = &""
var tuning: HurricaneTuning = null
## Whether the storm has come in on this island, on this peer (it stays true once it has).
var came: bool = false
## Whether it has passed on this island, on this peer.
var gone: bool = false
## Whether `came_in` was told, or had nothing left to break.
var _broke: bool = false

var _session: CoopSession = null
var _sky: WorldSky = null


## Every peer: the keeper of `chain`'s weather boss in `session`, or null when the chain has none (a
## boss that is not a weather boss, or a weather the sky does not know).
static func furnish(session: CoopSession, chain: ChainData, sky: WorldSky = null) -> HurricaneKeeper:
	var data: WeatherData = boss_weather(chain)
	if data == null or session == null:
		return null
	var keeper := HurricaneKeeper.new()
	keeper.name = NAME
	keeper.boss_id = chain.boss_id
	session.add_child(keeper)
	keeper.setup(session, data, sky)
	return keeper


## The weather `chain`'s boss is when it is a weather boss (the storm key's hurricane), else null.
static func boss_weather(chain: ChainData) -> WeatherData:
	if chain == null or chain.boss_id.is_empty():
		return null
	var boss := GameState.content.get_entry(&"creatures", chain.boss_id) as CreatureData
	if boss == null or boss.boss_kind != CreatureData.BossKind.WEATHER or boss.boss_weather_id.is_empty():
		return null
	return GameState.content.get_entry(&"weather", boss.boss_weather_id) as WeatherData


## The hurricane of `session`'s island, or null.
static func of(session: CoopSession) -> HurricaneKeeper:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as HurricaneKeeper


## Every peer: follows `data` on the session's sky (or `sky`); the host warns it now.
func setup(session: CoopSession, data: WeatherData, sky: WorldSky = null) -> void:
	_session = session
	weather = data
	tuning = HurricaneTuning.standard()
	_sky = sky
	if _sky == null:
		_sky = session.sky if session != null and session.sky != null else WeatherManager.sky
	_sky.weather.weather_changed.connect(_on_weather_changed)
	_sky.changed.connect(_break_if_told)
	came = is_blowing()
	_broke = came
	if session != null and session.has_meta(PASSED_META):
		# seguir-sin-perder: going on is not a restart: no second storm.
		session.remove_meta(PASSED_META)
		came = true
		gone = true
		_broke = true
		_session.run_record.set_flag(WARNED_FLAG)
		_session.run_record.set_flag(PASSED_FLAG)
	elif is_host() and not came:
		# A warning the sky came back with keeps the time it had left.
		if not is_warned():
			# lo-que-hay-aqui: nothing else blows while it is warned, so a squall or a fog the party landed in would
			# stand still for the whole warning, under a sky that everybody calls green and quiet. It ends here.
			if _sky.weather.current.id != WeatherCycle.DEFAULT_ID:
				_sky.weather.start_weather(WeatherCycle.DEFAULT_ID)
			_sky.weather.warn_weather(weather.id)
		_session.run_record.set_flag(WARNED_FLAG)
		_session.run_record.clear_flag(PASSED_FLAG)


func _exit_tree() -> void:
	if _sky == null or weather == null:
		return
	if _sky.weather.weather_changed.is_connected(_on_weather_changed):
		_sky.weather.weather_changed.disconnect(_on_weather_changed)
	if _sky.changed.is_connected(_break_if_told):
		_sky.changed.disconnect(_break_if_told)
	# A storm still warned or blowing when its island goes is taken off the host's sky.
	if is_host() and (is_warned() or is_blowing()):
		_sky.weather.call_off(weather.id)
		_session.send_sky()


func is_host() -> bool:
	return _session != null and is_instance_valid(_session) and _session.is_inside_tree() and _session.multiplayer.is_server()


## The storm is warned and has not come in yet.
func is_warned() -> bool:
	return _sky != null and weather != null and _sky.weather.pending != null and _sky.weather.pending.id == weather.id


## The storm is blowing now.
func is_blowing() -> bool:
	return _sky != null and weather != null and _sky.weather.current != null and _sky.weather.current.id == weather.id


## No route starts while the storm is warned or blowing (escape-routes "The sea closed by the
## hurricane").
func sea_closed() -> bool:
	return is_warned() or is_blowing()


## The raft can still be tied down: the storm is warned, has not come in and is more than
## TIE_CLOSE_S away.
func ties_open() -> bool:
	return is_warned() and not gone and warned_left_s() > TIE_CLOSE_S


## Seconds until the storm comes in while it is warned, else -1.
func warned_left_s() -> float:
	return _sky.weather.pending_in_s if is_warned() else -1.0


## Seconds the storm has blown while it blows, else -1 (the surge reads it).
func elapsed_s() -> float:
	if not is_blowing():
		return -1.0
	return maxf(weather.duration_s - _sky.weather.current_left_s, 0.0)


## Seconds the storm still has to blow while it blows, else 0.
func left_s() -> float:
	return maxf(_sky.weather.current_left_s, 0.0) if is_blowing() else 0.0


## The share of the storm's time still to blow while it blows (the storm bar), else 0.
func left_share() -> float:
	if not is_blowing() or weather.duration_s <= 0.0:
		return 0.0
	return clampf(_sky.weather.current_left_s / weather.duration_s, 0.0, 1.0)


func _on_weather_changed(weather_id: StringName) -> void:
	if weather == null:
		return
	if weather_id == weather.id:
		came = true
		_break_if_told()
		return
	# no-ha-pasado: a client's sky put right by the host's, which still has the storm ahead: not its end.
	if came and not gone and not is_warned():
		gone = true
		if is_host():
			_session.run_record.set_flag(PASSED_FLAG)
		passed.emit()


## The storm is in and what it breaks is broken on this peer.
func has_broken() -> bool:
	return _broke and is_blowing()


# The host breaks things as the storm comes in; a client, whose own count may be ahead, once the host says
# that it is in.
func _break_if_told() -> void:
	if _broke or not came or not (is_host() or _sky.told_weather == weather.id):
		return
	_broke = true
	came_in.emit()
