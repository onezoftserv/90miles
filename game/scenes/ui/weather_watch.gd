class_name WeatherWatch
extends Node
## el-caloron: this peer's own player says once the start line of a weather that has one
## (WeatherData.start_line), on the frame that weather starts on the one sky. In a bubble only this
## peer sees, or on the notice row when the player cannot speak. Drawing only: it writes nothing to
## the run.
## ahora-es-cuando (weather-daynight "What the weather is good for"): on an island the line goes by what
## is there: a squall says the patrol is in port, and with a raft on the beach that now is the time to
## leave; a breeze says so to whoever has a sail, where the island offers a way out that needs it.
## donde-se-lee: a day of heat that begins under a norte's clouds is told as one with clouds.
## lo-que-acaba-de-pasar: while the patrol's people are still on the island it says that, and the other once they are gone.
## un-texto-a-la-vez: it waits for a talk or another bubble to end, and then speaks of the weather there is.
## a-su-hora: and for a sleeper to open their eyes.
## la-tropa-entera: a captive says what falls and nothing of leaving or hiding; whoever died says nothing, for these are the
## words of somebody on the beach, and the weather's name is on its window.

const LINE_S: float = 5.0
## WeatherData's line for a weather that finds the patrol's people on the island.
const GUARDS: StringName = &"guard_ashore_line"

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
## Nothing is said while a screen is over the run.
var screen_shown: bool = false
## a-su-hora: whether this peer's screen is anything but clear now, as with a sleeper's eyes closed (RunHud answers): the
## words wait for it.
var covered: Callable = func() -> bool: return false
## The line said last ("" before the first), for tests.
var last_line: String = ""

var _was: StringName = &""
# lo-que-acaba-de-pasar: the player said that the guards are still ashore, and what their leaving means is to be said.
var _until_they_leave: bool = false


func _init() -> void:
	name = "WeatherWatch"


func _process(_delta: float) -> void:
	step()


## Follows `run_session` as `peer_id`'s player from now on, writing on `row` when that player
## cannot speak. The weather already falling says nothing.
func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row
	_was = _current_id()
	_until_they_leave = false
	step()


## One frame of reading: says the line on the frame a weather with one starts.
func step() -> void:
	if not is_instance_valid(session) or covered.call():
		return
	var now: StringName = _current_id()
	if now != _was:
		_until_they_leave = false
	elif not _until_they_leave or squad_ashore():
		return
	var weather := WeatherManager.sky.weather.current if WeatherManager.sky != null else null
	var field: StringName = field_for(weather) if weather != null else &""
	# las-letras-en-su-sitio: what they say of the guards who are here does not wait for them to go.
	if OwnVoice.busy(session, local_peer) if field == GUARDS else OwnVoice.must_wait(session, local_peer):
		return
	_was = now
	if weather == null:
		return
	_until_they_leave = field == GUARDS
	var line: PackedStringArray = weather.get(field)
	var player: PlayerBody = session.body(local_peer)
	if player != null and not line.is_empty():
		var locale: String = CoopSession.locale_of(session)
		_say(player, StringName("clima_%s_%s" % [weather.id, field]), Habla.of_pair(line, locale), field == GUARDS)


## What starting `weather` is worth saying here and now, Spanish then English (empty: nothing).
func line_for(weather: WeatherData) -> PackedStringArray:
	return weather.get(field_for(weather))


## Which of `weather`'s lines goes here and now.
func field_for(weather: WeatherData) -> StringName:
	# donde-se-lee: under a norte's grey sky the day heats up all the same, and nobody speaks of shade.
	if not weather.clouded_line.is_empty() and WeatherManager.sky != null and NorteTuning.standard().clouds(WeatherManager.sky.norte):
		return &"clouded_line"
	# At sea there is no tide keeper, and the crossing shouts its own weather.
	if TideKeeper.of(session) == null or session.off_island(local_peer):
		return &"start_line"
	var player: PlayerBody = session.body(local_peer)
	if player != null and player.captive:
		# Of a fog there is only "nobody sees me" to say.
		return &"ashore_line" if not weather.ashore_line.is_empty() or LaunchSight.blind_in(weather) else &"start_line"
	var raft := session.get_node_or_null(RaftChip.RAFT_NAME) as Raft
	# lo-dicho-dicho: a raft too loose for another trip is refused, so nobody says to leave on it.
	var can_leave: bool = raft != null and raft.integrity > 0.0 and not raft.wont_sail()
	# A sail by day under the guard's eyes is no advice: there the launch waits for the dark.
	if can_leave and weather.sails_work and CrossingSail.fitted(raft.fittings) and not weather.sail_line.is_empty() and _opens_a_way_out(weather) and not LaunchSight.waits_for_dark(session, raft.global_position):
		return &"sail_line"
	if weather.patrols_in_port and not LaunchSight.boats_of(session).is_empty():
		if squad_ashore() and not weather.guard_ashore_line.is_empty():
			return GUARDS
		if can_leave and not weather.launch_line.is_empty():
			return &"launch_line"
		if not weather.guard_away_line.is_empty():
			return &"guard_away_line"
	return &"ashore_line" if not weather.ashore_line.is_empty() else &"start_line"


## lo-que-acaba-de-pasar: whether a boat of this island has its people ashore, or rowing in or out.
func squad_ashore() -> bool:
	return LaunchSight.squad_out(session)


# lo-que-dice-la-mar: whether a route offered here leaves on the raft and needs `weather` (the tarp sail in
# the trade wind). The sail itself pulls the same in any weather, so elsewhere there is nothing to hurry for.
func _opens_a_way_out(weather: WeatherData) -> bool:
	var routes := session.get_node_or_null(^"Routes") as IslandRoutes
	if routes == null:
		return false
	# dormido-no-muerde: who can ride the Gulf Stream has a shorter crossing, and a breeze takes its place.
	if routes.variant_holds(InteractPrompt.STREAM_ROUTE, session.body(local_peer)):
		return false
	for route: RouteData in routes.offered:
		if route.starter_kind != RouteData.StarterKind.BUILD_SITE or route.starter_id != BuildSite.RAFT:
			continue
		for condition: ConditionData in route.requirements:
			if condition.kind == ConditionData.Kind.WEATHER_IS and condition.ref_id == weather.id and not condition.negate:
				return true
	return false


func _current_id() -> StringName:
	if WeatherManager.sky == null or WeatherManager.sky.weather == null or WeatherManager.sky.weather.current == null:
		return &""
	return WeatherManager.sky.weather.current.id


func _say(player: PlayerBody, key: StringName, line: String, warns: bool = false) -> void:
	if player.meters.dead:
		return
	last_line = line
	if screen_shown or line.is_empty():
		return
	if ConditionCheck.can_speak(player):
		last_line = OtrosOjos.say(session, key, line, CoopSession.locale_of(session))
		session.say_in_turn(player, last_line, LINE_S, warns)
	elif is_instance_valid(notice):
		notice.show_line(line, LINE_S, HudNotice.Priority.ALERT)
