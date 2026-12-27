class_name Vitrola
extends Node
## la-vitrola: one per peer, under the run's HUD beside DangerMusic: the calm music of a run, a tune at a time
## with quiet in between, as an old jukebox somebody feeds now and then.
## - It reads where this peer's player is (the kind of island, or a crossing), the hour and the weather, and has
##   the tunes of that place (VitrolaTuning). A tune plays once through and fades as it comes round; then it
##   rests, and the next is another one when the place has another.
## - When the place changes (a landing, a push-off, nightfall, a squall) the tune fades and the new place's
##   first one follows shortly.
## - Its turn (SoundData.turn) comes after every other music of the run but the work radio's, which plays in its
##   rests: it stops for them, and comes back a while after they have gone, never in the middle of a tune.
##   con-otra-melodia: but at sea the tune waits where it was cut, and goes on from there as soon as they have gone.
## - que-la-musica-respire: on an island it does not begin a tune that the patrol's march is about to stop, and a tune
##   that was stopped before anybody could hear it does not count as heard.
## - otra-conga: a place with more than one tune of its own begins with another one each run, by turns.
##   con-otra-melodia: the lists that are a whole run's (the sea's, the nights') go on round from one crossing to the
##   next and from one night to the next.
## - Whoever watches a teammate hears that teammate's (EarSpot); a player who is dead with nobody to watch, or gone,
##   hears none. con-otra-melodia: a crab has the beach's.
## It reads state this peer already holds, writes nothing to the session, adds no synced property or RPC, and its
## dice are its own, so it never changes the simulation. Solo and offline it works the same.

enum Place { NOWHERE, ISLAND, ISLAND_SQUALL, ISLAND_NIGHT, SEA, SEA_SQUALL, SEA_NIGHT }

const AT_SEA: Array[Place] = [Place.SEA, Place.SEA_SQUALL, Place.SEA_NIGHT]

var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: VitrolaTuning = null
## Where the tunes are asked for: the AudioManager service unless a test hands another.
var audio: Node = null
## The kind of island the run is on (IslandTravel.chain_family), or -1.
var family_source: Callable = func() -> int: return -1
## This peer's sky, read each frame; tests replace them.
var phase_source: Callable = func() -> DataEnums.DayPhase: return WeatherManager.phase()
var weather_source: Callable = func() -> StringName: return WeatherManager.weather_id()
## otra-conga: which of this install's runs this is, from 1 (Perfil.run_number).
var run_source: Callable = func() -> int: return 1
## The patrol boats of the island (PatrolForecast).
var boats_source: Callable = func() -> Array[Node]: return PatrolForecast.boats_of(session)

## The tune playing now, &"" while it rests.
var tune: StringName = &""
## Seconds left of the tune, or of the rest.
var left_s: float = 0.0
var place: Place = Place.NOWHERE

var _bound: bool = false
var _dice := RandomNumberGenerator.new()
var _pool: Array[StringName] = []
var _family: int = -1
var _last: StringName = &""
var _fresh: bool = true
# con-otra-melodia: how many tunes of each list that goes round were heard in this run.
var _told: Dictionary[Place, int] = {}
# que-la-musica-respire: how long the tune playing is, and what `_last` and `_fresh` were before it.
var _length_s: float = 0.0
var _last_before: StringName = &""
var _fresh_before: bool = true
# And the numbers of the patrol's march, whose turn comes before the tune's (DangerMusic).
var _march: DangerMusicTuning = null


func _init() -> void:
	name = "Vitrola"
	_dice.randomize()


func _process(delta: float) -> void:
	step(EarClock.s(delta))


func _exit_tree() -> void:
	_stop()


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	if tuning == null:
		tuning = load(VitrolaTuning.STANDARD_PATH) as VitrolaTuning
	_march = load(DangerMusicTuning.STANDARD_PATH) as DangerMusicTuning
	_bound = true
	step(0.0)


## The dice's seed, for a check that wants the same evening twice.
func seed_dice(value: int) -> void:
	_dice.seed = value


## One frame.
func step(delta: float) -> void:
	if not _bound or tuning == null or not is_instance_valid(session) or _bank() == null:
		return
	var here: Place = place_now()
	var kind: int = int(family_source.call()) if here == Place.ISLAND else -1
	if here != place or kind != _family:
		_stop()
		place = here
		_family = kind
		_pool = _pool_of(here, kind)
		_fresh = true
		left_s = tuning.first_rest_s
	if _pool.is_empty():
		return
	if _silenced():
		if AT_SEA.has(place):
			_wait(delta)
			return
		_stop()
		left_s = tuning.after_other_s
		return
	left_s = maxf(left_s - delta, 0.0)
	if left_s > 0.0:
		return
	if tune.is_empty():
		if not _boat_due():
			_play(next_tune())
	else:
		_stop()
		left_s = _rest()


## Where this peer's player is, as the tunes tell places apart.
func place_now() -> Place:
	var body: PlayerBody = EarSpot.body(session, local_peer)
	if not is_instance_valid(body) or body.meters == null or body.meters.dead:
		return Place.NOWHERE
	var night: bool = phase_source.call() == DataEnums.DayPhase.NIGHT
	var squall: bool = RunAmbience.is_squall(weather_source.call(), _bank())
	if _riding():
		return Place.SEA_SQUALL if squall else Place.SEA_NIGHT if night else Place.SEA
	if body.left_island:
		return Place.NOWHERE
	return Place.ISLAND_SQUALL if squall else Place.ISLAND_NIGHT if night else Place.ISLAND


## The tune that comes next: on an island by day its own first one, then any but the one just heard; elsewhere the one
## after the last that was heard there.
func next_tune() -> StringName:
	if _pool.is_empty():
		return &""
	if place != Place.ISLAND:
		return _pool[_told.get(place, 0) % _pool.size()]
	if _fresh and _pool[0] != _last:
		return _pool[0]
	var others: Array[StringName] = _pool.filter(func(id: StringName) -> bool: return id != _last)
	if others.is_empty():
		return _pool[0]
	return others[_dice.randi_range(0, others.size() - 1)]


func _pool_of(here: Place, kind: int) -> Array[StringName]:
	var turn: int = int(run_source.call()) - 1
	match here:
		Place.ISLAND:
			return tuning.island_pool(kind, turn)
		Place.ISLAND_SQUALL:
			return VitrolaTuning.by_turn(tuning.squall, turn)
		Place.ISLAND_NIGHT:
			return VitrolaTuning.by_turn(tuning.night, turn)
		Place.SEA:
			return VitrolaTuning.by_turn(tuning.sea_day, turn)
		Place.SEA_SQUALL:
			return VitrolaTuning.by_turn(tuning.sea_squall, turn)
		Place.SEA_NIGHT:
			return VitrolaTuning.by_turn(tuning.sea_night, turn)
	return []


func _rest() -> float:
	var span: Vector2 = tuning.day_rest_s
	match place:
		Place.SEA, Place.SEA_SQUALL, Place.SEA_NIGHT:
			span = tuning.sea_rest_s
		Place.ISLAND_NIGHT:
			span = tuning.night_rest_s
	return _dice.randf_range(span.x, span.y)


func _play(id: StringName) -> void:
	var sound: SoundData = _bank().entry(id)
	if sound == null or sound.stream == null:
		_told[place] = _told.get(place, 0) + 1
		left_s = _rest()
		return
	tune = id
	_last_before = _last
	_fresh_before = _fresh
	_last = id
	_fresh = false
	_length_s = sound.stream.get_length()
	left_s = _length_s
	_out().call(&"set_loop_level", id, 1.0)


func _stop() -> void:
	if tune.is_empty():
		return
	# que-la-musica-respire: whoever heard only the first bars of the tune has not had it yet.
	if left_s > 0.0 and _length_s - left_s < tuning.heard_after_s:
		_last = _last_before
		_fresh = _fresh_before
	else:
		_told[place] = _told.get(place, 0) + 1
	var out: Node = _out()
	if is_instance_valid(out):
		out.call(&"set_loop_level", tune, 0.0)
	tune = &""


# con-otra-melodia: another music has the turn at sea. The tune is still asked for, so the service lays it down where it
# was and takes it up there, and its time is counted only while it is heard, going out. With nothing playing the rest waits.
func _wait(delta: float) -> void:
	if tune.is_empty():
		return
	if _sounds():
		left_s = maxf(left_s - delta, 0.0)
	if left_s < tuning.sea_least_s:
		_stop()
		left_s = _rest()


# Whether the tune is still heard, by the service that plays it. One that has no players (a check's) says no.
func _sounds() -> bool:
	var out: Node = _out()
	var player := out.call(&"loop_player", tune) as AudioStreamPlayer if out.has_method(&"loop_player") else null
	return player != null and not player.stream_paused


# que-la-musica-respire: whether a patrol boat's march would stop a tune begun now before it had been heard. That a boat
# is here is no reason by itself: far off it is not heard, and near by its march has the turn. One that a squall kept in
# port may come at any moment.
func _boat_due() -> bool:
	if place != Place.ISLAND and place != Place.ISLAND_NIGHT:
		return false
	var boats: Array[Node] = boats_source.call()
	if boats.any(PatrolForecast.is_kept_in):
		return true
	var ear: Variant = EarSpot.at(session, local_peer)
	# The boats keep the world's time, which runs faster over a party that sleeps.
	return ear != null and DangerMusic.march_due(boats, ear as Vector2, EarClock.world_s(tuning.heard_after_s), _march)


# Whether another music has the turn now.
func _silenced() -> bool:
	return bool(_out().call(&"turn_taken", tune if not tune.is_empty() else _pool[0]))


# Whether this peer's player is at sea. A crab is ashore, whomever its player watched.
func _riding() -> bool:
	if EarSpot.as_crab(session, local_peer):
		return false
	var ear_peer: int = EarSpot.peer(session, local_peer)
	for node: Node in session.get_children():
		var crossing := node as Crossing
		if crossing != null and not crossing.finished and not crossing.is_queued_for_deletion() \
				and crossing.peers().has(ear_peer) and crossing.rider_state(ear_peer) != Crossing.Rider.DEAD:
			return true
	return false


func _out() -> Node:
	return audio if audio != null else AudioManager


func _bank() -> SoundBank:
	return _out().get(&"bank") as SoundBank
