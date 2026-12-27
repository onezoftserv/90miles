class_name PatrolCues
extends Node
## patrol-sounds: one per peer, under the run's HUD beside RunSounds. Each frame it reads state this
## peer already holds and asks AudioManager (and the ripple at the local player's feet) for two cues.
## It writes nothing to the session, its bodies or its creatures, adds no synced property or RPC and
## draws no random number, so it never changes the simulation and works the same solo and offline.
## - Stepped landing warning: while a patrol boat's squad rows in (DOCKED, ROWING_IN), each step of
##   PatrolCueTuning.step_fractions the dinghy's synced row (dinghy_t) passes plays that step's cue,
##   louder and higher than the last, panned to the side of the viewer the landing is on. The first
##   sight of a boat only seeds, so a joiner hears nothing old. PatrolHorizon draws the same steps.
## - Pisadas: every stride the local player walks, runs or crawls plays the step of the ground (or the
##   deck) under them, one foot and then the other, at the gait's level (los-pasos); every stroke they swim plays at
##   the level StepNoise gives the movement, and the NoiseRing at their feet ripples out to its reach.
##   A player who keeps still and still gives themselves away (floating near a patrol) ripples every
##   `still_ripple_s`. Nothing plays for a player who is dead, downed, captive, dragged or gone.
##   cuando-toca-el-agua: to the rules whoever is in the water swims, but by the shore they are drawn on their feet
##   (WaterPassage.wading): they are heard to walk in it, as far as ever, and to stand still there with a ripple and no
##   sound; and in the air over it nothing is heard.

const TILE_PX: float = 16.0

var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: PatrolCueTuning = null
## Where the cues go: the AudioManager service unless a test hands each peer its own.
var audio: Node = null
## The senses this peer's weather disables, read each stride; tests replace it.
var senses_source: Callable = func() -> Array[DataEnums.Sense]:
	var weather := GameState.content.get_entry(&"weather", WeatherManager.weather_id()) as WeatherData
	var senses: Array[DataEnums.Sense] = []
	if weather != null:
		senses.assign(weather.disabled_senses)
	return senses
## The ripple at the local player's feet, or null while they have no body.
var ring: NoiseRing = null

var _bound: bool = false
# Each known boat's landing step (instance id -> step, LandingWarning.NO_STEP when not rowing in).
var _steps: Dictionary[int, int] = {}
var _body: PlayerBody = null
var _last_px: Vector2 = Vector2.ZERO
var _stride: float = 0.0
var _still_s: float = 0.0
# los-pasos: whether the next step on land falls on the other foot.
var _other_foot: bool = false


func _init() -> void:
	name = "PatrolCues"


func _process(delta: float) -> void:
	step(EarClock.s(delta))


func _exit_tree() -> void:
	_drop_ring()


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	if tuning == null:
		tuning = load(PatrolCueTuning.STANDARD_PATH) as PatrolCueTuning
	_bound = true
	step(0.0)


## One frame of reading: the boats' landings, then the local player's own movement.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session) or tuning == null:
		return
	_follow_body()
	_step_landings()
	_step_pisadas(delta)


## How far the local player's movement carries now and how loud it is (StepNoise over this island's
## patrol boats and this peer's weather): what the next step will play and draw.
func heard_now() -> StepNoise.Heard:
	if not is_instance_valid(_body):
		return StepNoise.Heard.new()
	var senses: Array[DataEnums.Sense] = []
	senses.assign(senses_source.call())
	return StepNoise.heard(_body.movement_state, _patrols(), senses)


# --- the landing ------------------------------------------------------------------------------------

func _step_landings() -> void:
	# letra-entera: a player away from the island (at sea too) does not hear its landings.
	# la-mar-con-lo-suyo: a crab is ashore, wherever the friend its player watched is.
	var ear: Variant = EarSpot.at(session, local_peer)
	var ashore: bool = EarSpot.as_crab(session, local_peer) or not session.off_island(EarSpot.peer(session, local_peer))
	var listening: bool = ear != null and ashore
	var eye: Vector2 = ear if ear != null else Vector2.ZERO
	var seen: Dictionary[int, bool] = {}
	for boat: Creature in _boats():
		var key: int = boat.get_instance_id()
		seen[key] = true
		var now: int = LandingWarning.step_of(boat, tuning)
		var known: bool = _steps.has(key)
		var before: int = _steps.get(key, LandingWarning.NO_STEP)
		_steps[key] = now
		if known and listening and now > before:
			_out().play_sfx_at(tuning.step_cue(now), tuning.step_level_db(now),
				LandingWarning.pan(LandingWarning.landing_px(boat.landing) - eye, tuning), tuning.step_pitch_scale(now))
	for key: int in _steps.keys():
		if not seen.has(key):
			_steps.erase(key)


# --- pisadas ----------------------------------------------------------------------------------------

func _follow_body() -> void:
	var body: PlayerBody = session.body(local_peer)
	if body == _body:
		return
	_drop_ring()
	_body = body
	_stride = 0.0
	_still_s = 0.0
	if body == null:
		return
	_last_px = body.global_position
	ring = NoiseRing.new()
	ring.tuning = tuning
	body.add_child(ring)


func _step_pisadas(delta: float) -> void:
	if not is_instance_valid(_body):
		return
	var moved_tiles: float = _body.global_position.distance_to(_last_px) / TILE_PX
	_last_px = _body.global_position
	var movement: MovementStep.Move = _body.movement_state
	if _silent(movement):
		_stride = 0.0
		_still_s = 0.0
		return
	var water: bool = StepNoise.in_water(movement)
	var drawn: BodyWater = BodyWater.of(_body) if water else null
	if drawn != null and drawn.passage.aloft():
		_stride = 0.0
		return
	var wades: bool = drawn != null and drawn.passage.wading()
	if moved_tiles > 0.0001:
		_still_s = 0.0
		_stride += moved_tiles / (tuning.stroke_tiles if water and not wades else tuning.stride_tiles)
		if _stride >= 1.0:
			_stride = fmod(_stride, 1.0)
			_sound(heard_now(), water, wades)
		return
	_still_s += delta
	if _still_s >= tuning.stopped_s:
		_stride = 0.0
	var heard: StepNoise.Heard = heard_now()
	if heard.reach_tiles <= 0.0:
		# The ripples are counted from when there is somebody to hear them.
		_still_s = minf(_still_s, tuning.stopped_s)
		return
	if _still_s >= tuning.still_ripple_s:
		_still_s = 0.0
		if wades:
			# Their feet are on the bottom and do not move: they are seen, and nobody hears a step.
			_ripple(heard)
		else:
			_sound(heard, water, false)


# One step or stroke: its cue at the movement's level, and the ripple out to its reach.
func _sound(heard: StepNoise.Heard, water: bool, wades: bool) -> void:
	if water and not wades:
		_out().play_sfx_at(tuning.water_cue_id, StepNoise.level_db(heard.loudness, tuning))
	else:
		var level: float = tuning.ground_level_db(_body.movement_state, _other_foot)
		if wades and heard.reach_tiles > 0.0:
			level = maxf(level, tuning.wading_level_db(StepNoise.level_db(heard.loudness, tuning)))
		_out().play_sfx_at(tuning.step_wading_sound_id if wades else _ground_cue(), level,
			0.0, tuning.other_foot_pitch if _other_foot else 1.0)
		_other_foot = not _other_foot
	_ripple(heard)


func _ripple(heard: StepNoise.Heard) -> void:
	if is_instance_valid(ring):
		ring.pulse(heard.reach_tiles * TILE_PX)


# The step of the ground under the local player; la-balsa-suena: of the deck, while they ride a vessel.
func _ground_cue() -> StringName:
	var ride: Crossing = Crossing.ridden_by(session, local_peer)
	if ride != null:
		return ride.route.deck_step_id
	return tuning.ground_cue(_body.terrain.terrain_at(_body.cell()) if _body.terrain != null else DataEnums.Terrain.BEACH)


# A player who makes no step of their own: dead, downed, captive, taken, dragged or off the island.
func _silent(movement: MovementStep.Move) -> bool:
	if movement == MovementStep.Move.DRAGGED or _body.left_island or _body.downed or _body.captive or _body.taken:
		return true
	return _body.meters != null and _body.meters.dead


func _drop_ring() -> void:
	if is_instance_valid(ring):
		ring.queue_free()
	ring = null


# --- inside -----------------------------------------------------------------------------------------

func _boats() -> Array[Creature]:
	var boats: Array[Creature] = []
	if not is_instance_valid(session.entities):
		return boats
	for node: Node in session.entities.get_children():
		var boat := node as Creature
		if boat == null or boat.is_queued_for_deletion() or not boat.is_patrol():
			continue
		boats.append(boat)
	return boats


func _patrols() -> Array[PatrolData]:
	var patrols: Array[PatrolData] = []
	for boat: Creature in _boats():
		# la-moto: a patrol off duty in this phase (the jet-ski at night) picks up nothing.
		if session.climate != null and not PatrolRoute.on_duty(boat.data, session.climate.phase):
			continue
		patrols.append(boat.data.patrol)
	return patrols


func _out() -> Node:
	return audio if audio != null else AudioManager
