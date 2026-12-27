class_name SeaSounds
extends Node
## la-balsa-suena: one per peer, under the run's HUD beside WorldSounds. Each frame it reads the crossing this
## peer's player rides, from state every peer already holds, and plays what the vessel and its riders do:
## - The vessel leaving the beach (RouteData.launch_sound_id) and what it sounds like under way
##   (RouteData.ride_voice): a motor's loop, or an oar, a breath or a dolphin again and again.
## - A hit, by what struck (sticks, a rock, a squall or a waterspout) and by what the vessel is (a car's tin),
##   apart from what its open leaks drain, which is no hit; the raft coming apart, floating again, and mended.
## - con-el-oido-puesto: the vessel nearly gone, as its bar turns red, for everybody aboard.
## - A leak opening, running and plugged; each from where it is.
## - A rider going into the water, climbing back, tied down and let loose; louder for this peer's own.
##   cuando-toca-el-agua: the splash of one who falls in is heard as they are seen to reach the water (PlungeWatch), and
##   not while they are still in the air.
## - a-su-tiempo: the weed that lets go of a hull and the water that closes over a wreck, as each is drawn.
## - Each stroke of a paddle, as the hands that hold it pull (PlayerLook.gesture_beat), from its side.
## - The raft's ropes (entre-socios): each pull of the hands on one, higher as it tightens (la-mar-con-lo-suyo), the
##   knot that makes it fast, and the blow that the tight ones take; and the rope of a raft in tow, now and then.
## The swell, the sail, the stern line and the bolts are WorldSounds'; the cutter and the arrival RunSounds'.
## The first sight of a crossing only seeds, so a joiner hears nothing old. It writes nothing to the session,
## adds no synced property or RPC and never draws from the simulation's dice, so it never changes the
## simulation, and it works the same solo and offline.

const TILE_PX: float = 16.0
const LOOK: NodePath = ^"Look"
const WEED: NodePath = ^"Weed"
const WRECK: NodePath = ^"Wreck"
const ROW: StringName = &"row"
## A rope is heard made fast again only once it has been seen this slack: the host's word may put a guest's a hair back.
const SLACK_AGAIN: float = 0.5

var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: SeaSoundTuning = null
## Plays what this notices, around this peer's player.
var out := CueOut.new()

# The crossing last read (its instance id, 0 for none) and what it showed, and the most its leaks can
# have drained since its hull last changed.
var _key: int = 0
# Whose ride it was: on a board route each has a vessel of their own, and whoever watches may turn to another.
var _ear: int = 0
var _at_s: float = 0.0
var _drained: float = 0.0
var _value: float = 0.0
var _broken: bool = false
var _refloated: bool = false
# con-el-oido-puesto: what is left of the vessel falling to its last share, and the seconds until that is heard (below 0:
# it is not).
var _weak: ThresholdCue = null
var _weak_in_s: float = -1.0
# Its open leaks (id -> where), its riders' states, and the swells that had landed.
var _leaks: Dictionary[int, Vector2] = {}
var _states: Dictionary[int, int] = {}
# cuando-toca-el-agua: the riders who are falling in.
var _plunges := PlungeWatch.new()
var _swells: Dictionary[int, bool] = {}
var _voice_in_s: float = 0.0
# By rope: seconds to its next pull, and whether it was heard made fast. The blows the ropes had taken.
var _pull_in_s: PackedFloat32Array = []
var _made_fast: Array[bool] = []
# How many takes of a pull there are beside the first.
var _haul_takes: int = 0
var _held: int = 0
var _tow_in_s: float = 0.0
var _dice := RandomNumberGenerator.new()
var _bound: bool = false


func _init() -> void:
	name = "SeaSounds"


func _process(delta: float) -> void:
	step(EarClock.s(delta))


func _exit_tree() -> void:
	out.hush()


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	if tuning == null:
		tuning = SeaSoundTuning.standard()
	_weak = ThresholdCue.new(tuning.weak_share, tuning.weak_rearm_share)
	_haul_takes = (load(SoundBank.STANDARD_PATH) as SoundBank).entry(tuning.rope_haul_id).take_count()
	out.bind(run_session, peer_id)
	_dice.randomize()
	_bound = true
	step(0.0)


## One frame of reading, `delta` seconds after the last.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session):
		return
	var crossing: Crossing = Crossing.ridden_by(session, _ear_peer())
	if crossing != null and crossing.rider_state(_ear_peer()) == Crossing.Rider.DEAD:
		crossing = null
	if crossing == null:
		_key = 0
		out.hush()
		return
	if crossing.get_instance_id() != _key or _ear_peer() != _ear:
		_seed(crossing)
		return
	var broke: bool = _step_hull(crossing)
	_step_weak(crossing, delta)
	_step_leaks(crossing)
	_step_riders(crossing, broke, delta)
	_step_ropes(crossing, delta)
	_step_tow(crossing, delta)
	_step_voice(crossing, delta)
	_follow_hands(crossing)
	_at_s = crossing.elapsed_s


# The first sight of `crossing`: its launch if it just left, and no more than what it shows now.
func _seed(crossing: Crossing) -> void:
	var fresh: bool = crossing.get_instance_id() != _key and crossing.elapsed_s <= tuning.fresh_s
	_key = crossing.get_instance_id()
	_ear = _ear_peer()
	_at_s = crossing.elapsed_s
	_drained = 0.0
	var vessel: VesselIntegrity = crossing.vessel_of(_ear_peer())
	_value = vessel.value
	_broken = vessel.broken
	_refloated = vessel.refloated
	_weak.reset()
	_weak_in_s = -1.0
	_look_weak(vessel)
	_leaks = _leaks_of(crossing)
	_states.clear()
	for peer: int in crossing.peers():
		_states[peer] = int(crossing.rider_state(peer))
	_plunges.clear()
	_swells.clear()
	for index: int in crossing.swell.landed:
		_swells[index] = true
	_voice_in_s = _gap(crossing.route.ride_voice)
	_pull_in_s.clear()
	_pull_in_s.resize(crossing.ropes.pulled.size())
	_made_fast.clear()
	for index: int in crossing.ropes.pulled.size():
		_made_fast.append(crossing.ropes.is_tight(index))
	_held = crossing.ropes.held
	_tow_in_s = tuning.tow_after_s
	if fresh:
		out.play(crossing.route.launch_sound_id)
	_follow_hands(crossing)
	_follow_water(crossing)


# --- the hull -------------------------------------------------------------------------------------

# Whether the vessel came apart on this step.
func _step_hull(crossing: Crossing) -> bool:
	var vessel: VesselIntegrity = crossing.vessel_of(_ear_peer())
	var was: float = _value
	# A client's clock runs every frame and hears of its hull once a second.
	_drained += crossing.tuning.leak_drain_per_s * _leaks.size() * maxf(crossing.elapsed_s - _at_s, 0.0)
	var drained: float = _drained
	if vessel.value != was:
		_drained = 0.0
	var broke: bool = vessel.broken and not _broken
	var floats: bool = vessel.refloated and not _refloated
	_value = vessel.value
	_broken = vessel.broken
	_refloated = vessel.refloated
	if not vessel.has_integrity():
		return false
	if broke:
		out.play(tuning.dive_id if CrossingCalls.carrier_lives(crossing) else tuning.break_id)
	elif floats:
		out.play(tuning.refloat_id)
	elif vessel.broken:
		return false
	elif vessel.value > was + tuning.hit_over:
		out.play(tuning.mend_id)
	elif was - vessel.value - drained > tuning.hit_over:
		out.play(hit_sound(crossing))
	return broke


# con-el-oido-puesto: the blow (or the leak) that leaves the vessel at its last is told a moment after it: everybody is
# looking at the waves then. One that broke her has said it already, and a raft that floats again on her last planks is
# good news.
func _step_weak(crossing: Crossing, delta: float) -> void:
	var vessel: VesselIntegrity = crossing.vessel_of(_ear_peer())
	if not vessel.intact():
		_weak.reset()
		_weak_in_s = -1.0
		return
	if _look_weak(vessel):
		_weak_in_s = tuning.weak_after_s
	elif _weak_in_s >= 0.0:
		_weak_in_s -= delta
		if _weak_in_s <= 0.0:
			_weak_in_s = -1.0
			out.play(tuning.weak_id)


# Whether `vessel` came down to its last share since the last look.
func _look_weak(vessel: VesselIntegrity) -> bool:
	return vessel.has_integrity() and _weak.observe(vessel.value / vessel.maximum)


## What a hit on `crossing`'s vessel now sounds like: by the beat that struck it, then by what the vessel is.
func hit_sound(crossing: Crossing) -> StringName:
	var beat: CrossingBeat = struck_by(crossing)
	var id: StringName = tuning.hit_id
	if beat != null:
		match beat.kind:
			CrossingBeat.Kind.SQUALL:
				return tuning.hit_big_id
			CrossingBeat.Kind.ROCK:
				if beat.is_waterspout():
					return tuning.hit_big_id
				id = tuning.hit_rock_id
			CrossingBeat.Kind.DEBRIS:
				id = tuning.hit_sticks_id
	return crossing.route.hit_sound_id if not crossing.route.hit_sound_id.is_empty() else id


## The beat of `crossing`'s plan that takes from a hull nearest to now, or null with none near enough.
func struck_by(crossing: Crossing) -> CrossingBeat:
	var best: CrossingBeat = null
	var best_s: float = tuning.struck_within_s
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		var takes: bool = beat.kind in [CrossingBeat.Kind.SQUALL, CrossingBeat.Kind.ROCK, CrossingBeat.Kind.DEBRIS, CrossingBeat.Kind.SHARK_PASS, CrossingBeat.Kind.SWELL]
		if not takes or beat.is_sargassum() or absf(beat.time_s - crossing.elapsed_s) > best_s:
			continue
		best = beat
		best_s = absf(beat.time_s - crossing.elapsed_s)
	return best


# --- the leaks ------------------------------------------------------------------------------------

func _leaks_of(crossing: Crossing) -> Dictionary[int, Vector2]:
	var open: Dictionary[int, Vector2] = {}
	for leak: Dictionary in crossing.leaks.list:
		if crossing.is_board_route() and int(leak["vessel"]) != _ear_peer():
			continue
		open[int(leak["id"])] = crossing.leak_position(leak)
	return open


func _step_leaks(crossing: Crossing) -> void:
	var now: Dictionary[int, Vector2] = _leaks_of(crossing)
	for id: int in now:
		if not _leaks.has(id):
			out.place(tuning.leak_open_id, now[id])
	for id: int in _leaks:
		if not now.has(id) and not _broken:
			out.place(tuning.leak_plug_id, _leaks[id])
	_leaks = now
	if now.is_empty():
		out.ask(tuning.leak_run_id, 0.0)
		return
	var side: float = 0.0
	for id: int in now:
		side += out.side_of(now[id]) / now.size()
	out.ask(tuning.leak_run_id, minf(tuning.leak_level + tuning.leak_more * (now.size() - 1), 1.0), side)


# --- the riders -----------------------------------------------------------------------------------

# `broke`: the vessel came apart now, and that is the splash everybody makes.
func _step_riders(crossing: Crossing, broke: bool, delta: float) -> void:
	var swept: Array[int] = []
	for index: int in crossing.swell.landed:
		if not _swells.has(index):
			_swells[index] = true
			swept.append_array(crossing.swell.landed[index])
	if broke:
		_plunges.clear()
	for peer: int in crossing.peers():
		var body: PlayerBody = crossing.body_of(peer)
		_plunges.follow(body)
		var now: int = int(crossing.rider_state(peer))
		var was: int = _states.get(peer, now)
		_states[peer] = now
		if now == was:
			continue
		match now:
			Crossing.Rider.IN_WATER:
				# A swell that sweeps this peer's own player off has its own splash (WorldSounds).
				if not broke and not (peer == _ear_peer() and swept.has(peer)):
					_plunges.expect(body)
			Crossing.Rider.TIED:
				_plunges.forget(body)
				_place_rider(tuning.tie_id, crossing, peer)
			Crossing.Rider.ABOARD:
				_plunges.forget(body)
				_place_rider(tuning.untie_id if was == Crossing.Rider.TIED else tuning.climb_id, crossing, peer)
	for body: PlayerBody in _plunges.landed(delta, tuning.splash_late_s):
		_place_rider(tuning.fall_id, crossing, crossing.peer_of(body))


func _place_rider(id: StringName, crossing: Crossing, peer: int, side: float = 0.0) -> void:
	var body: PlayerBody = crossing.body_of(peer)
	if is_instance_valid(body):
		out.place(id, body.global_position, 0.0 if peer == _ear_peer() else tuning.mate_db, side)


# Listens to the hands of everybody aboard (la-gente-se-mueve): their looks tell each stroke as it is drawn.
func _follow_hands(crossing: Crossing) -> void:
	for peer: int in crossing.peers():
		var body: PlayerBody = crossing.body_of(peer)
		var look := body.get_node_or_null(LOOK) as PlayerLook if is_instance_valid(body) else null
		if look != null and not look.gesture_beat.is_connected(_on_gesture_beat):
			look.gesture_beat.connect(_on_gesture_beat.bind(body))


# Listens to what the drawing of the water round the hulls tells: the weed that lets go, the wreck that goes under.
func _follow_water(crossing: Crossing) -> void:
	var weed := crossing.get_node_or_null(WEED) as CrossingWeed
	if weed != null and not weed.loosened.is_connected(_on_seen):
		weed.loosened.connect(_on_seen.bind(crossing.get_instance_id(), tuning.mat_gone_id))
	var wreck := crossing.get_node_or_null(WRECK) as CrossingWreck
	if wreck != null and not wreck.went_under.is_connected(_on_seen):
		wreck.went_under.connect(_on_seen.bind(crossing.get_instance_id(), tuning.wreck_under_id))


# `at` is in the session's own coordinates.
func _on_seen(at: Vector2, crossing_key: int, id: StringName) -> void:
	if crossing_key == _key and is_instance_valid(session):
		out.place(id, session.to_global(at))


func _on_gesture_beat(gesture: StringName, _frame: int, body: PlayerBody) -> void:
	if gesture != ROW or not is_instance_valid(session):
		return
	var crossing: Crossing = Crossing.ridden_by(session, _ear_peer())
	if crossing == null or crossing.get_instance_id() != _key:
		return
	var peer: int = crossing.peer_of(body)
	var side: int = crossing.paddling_side(peer)
	if side != 0:
		_place_rider(crossing.route.paddle_sound_id, crossing, peer, tuning.paddle_pan * side)


# --- the ropes and the tow ------------------------------------------------------------------------

func _step_ropes(crossing: Crossing, delta: float) -> void:
	var ropes: CrossingRopes = crossing.ropes
	var first: int = _first_rope(ropes)
	for index: int in mini(ropes.pulled.size(), _pull_in_s.size()):
		if ropes.is_tight(index) and not _made_fast[index]:
			_made_fast[index] = true
			out.place(tuning.rope_tight_id, ropes.spot_of(crossing, index))
		elif ropes.pulled[index] < SLACK_AGAIN:
			_made_fast[index] = false
		_pull_in_s[index] = maxf(_pull_in_s[index] - delta, 0.0)
		var pullers: int = ropes.hands_on(index)
		if pullers > 0 and _pull_in_s[index] <= 0.0:
			_pull_in_s[index] = tuning.haul_every_s if pullers == 1 else tuning.haul_together_s
			_pull(crossing, index, index == first)
	# The blow that breaks her is nobody's joke (as CrossingRopes.line_for).
	if ropes.held > _held and crossing.integrity.intact():
		out.play(tuning.ropes_held_id)
	_held = ropes.held


# la-mar-con-lo-suyo: one pull of rope `index`, higher the tighter it is, so the ear learns how much is left. `first`:
# the one heard as it is, when hands are on more than one. A rope keeps to one of the takes, which are not all tuned
# alike, and counts its own repeats: two taken up together go on pulling together, and one would hide the other.
func _pull(crossing: Crossing, index: int, first: bool) -> void:
	var ropes: CrossingRopes = crossing.ropes
	var own: bool = ropes.hands.get(_ear_peer(), -1) == index
	var db: float = (0.0 if own else tuning.mate_db) + (0.0 if first else tuning.haul_other_db)
	var pitch: float = lerpf(tuning.haul_slack_pitch, tuning.haul_tight_pitch, ropes.pulled[index])
	var guard := StringName("%s_%d" % [tuning.rope_haul_id, index])
	out.place(tuning.rope_haul_id, ropes.spot_of(crossing, index), db, 0.0, pitch, guard, index % (_haul_takes + 1))


# The rope this player's hands are on, or else the first with any on it; -1 with none.
func _first_rope(ropes: CrossingRopes) -> int:
	var own: int = ropes.hands.get(_ear_peer(), -1)
	if own >= 0:
		return own
	for index: int in ropes.pulled.size():
		if ropes.hands_on(index) > 0:
			return index
	return -1


# As its drawing (CrossingTowLook): a raft astern while the boat is whole.
func _step_tow(crossing: Crossing, delta: float) -> void:
	if not crossing.integrity.intact() or RaftTow.astern(session, crossing.route) == null:
		_tow_in_s = tuning.tow_after_s
		return
	_tow_in_s -= delta
	if _tow_in_s <= 0.0:
		_tow_in_s = _dice.randf_range(tuning.tow_gap_s.x, tuning.tow_gap_s.y)
		out.play(tuning.tow_id, 0.0, _dice.randf_range(-0.3, 0.3))


# --- the vessel's own voice -----------------------------------------------------------------------

func _step_voice(crossing: Crossing, delta: float) -> void:
	var voice: PlaceVoice = crossing.route.ride_voice
	var under_way: bool = voice != null and (not crossing.vessel_of(_ear_peer()).has_integrity() or crossing.vessel_of(_ear_peer()).intact())
	if voice != null and out.is_loop(voice.sound_id):
		out.ask(voice.sound_id, db_to_linear(voice.level_db) if under_way else 0.0)
		out.hush([tuning.leak_run_id, voice.sound_id])
		return
	out.hush([tuning.leak_run_id])
	if not under_way:
		return
	_voice_in_s -= delta
	if _voice_in_s <= 0.0:
		_voice_in_s = _gap(voice)
		# From one side and then the other: whoever rows, breathes or gossips is beside the riders.
		out.play(voice.sound_id, voice.level_db, _dice.randf_range(-0.5, 0.5))


func _gap(voice: PlaceVoice) -> float:
	return _dice.randf_range(voice.gap_min_s, voice.gap_max_s) if voice != null else 0.0


# The peer this one hears with: its own, or the teammate it watches.
func _ear_peer() -> int:
	return EarSpot.peer(session, local_peer)
