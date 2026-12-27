class_name RunSounds
extends Node
## sound-pass design D5: one per peer, under the run's HUD. Each frame it reads the run state this
## peer already holds and asks AudioManager for the cues it implies. It writes nothing to the
## session, its bodies, creatures, crossings or the weather, adds no synced property or RPC, and its
## random thunder gaps come from its own generator, so sound never changes the simulation.
## - Own events (this peer's player only): a bag that gains an item (pickup; lo-callado: not the lamp left
##   empty in the hand, which HandSounds tells; a-la-pelota: nor what another sound tells already, ToldGains;
##   que-no-canse: one after another they climb a scale), thirst
##   falling to the Sed bar's pulse step (thirst_low) and the broken compass's needle rattling (compass_rattle).
##   The hurt and use cues come from MetersHud, which follows the body the meters show.
## - World events (every peer, from synced state): the sea, wind and night loops; thunder when a
##   squall is warned (far), breaks, and now and then while it blows; the patrol motor (PatrolSwell,
##   the loudest boat) and what the patrol's news is to the ear (GuardWord), for whoever is on the island
##   and not for whoever has left it (la-mar-con-lo-suyo); the end of this player's
##   crossing alive (arrival; tired and lower when the current carried them past, la-balsa-suena; none for whoever
##   lives to see the landing that ends the run, que-la-musica-respire).
##   What the vessel itself does is SeaSounds'.
## - el-megafono: the coast guard cutter of the crossing this player rides (CutterSwell): its engine
##   on the patrol_motor loop, which is its alone at sea (la-mar-con-lo-suyo), heard from its side, the
##   loudhailer on each of its lines, the siren once when it spots the vessel, the sigh of whoever was not
##   caught as it loses her (con-otra-melodia), and the arrest line in
##   place of the arrival when the ram ends the crossing. The American cutter has an engine and a siren
##   of its own (CutterTuning "Sounds", lo-que-trae-la-mar).
## - lo-que-trae-la-mar: a lost ship's horn now and then in fog, on an island and at sea.
## - con-el-corazon-en-la-boca: under a roof the rain and the wind are further away.
## The first state seen of a bag, thirst or boat only seeds, so a joiner hears nothing old;
## on a client, whose body or boat may show a default for a moment before the host's state
## lands, everything new only seeds for CLIENT_SETTLE_S.
## Freed with the HUD when the run ends, it lets the run's loops go out (AudioManager.stop_run_loops).

const TILE_PX: float = 16.0
## Seconds a client lets a new body or boat settle before it trusts a change in it.
const CLIENT_SETTLE_S: float = 1.5
## el-bote-del-68: the Miami fisherman's diesel, on the Strait.
const FISHERMAN_MOTOR: StringName = &"pesquero_motor"
## la-balsa-suena: a party carried past its island comes ashore to the same tune, lower and tired.
const OVERSHOT_PITCH: float = 0.8
const OVERSHOT_DB: float = -3.0
const PICKUP: StringName = &"pickup"
## The patrol boats' motor loop, which the cutter shares.
const PATROL_MOTOR: StringName = &"patrol_motor"

var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var bank: SoundBank = null
## Where the cues go: the AudioManager service unless a test hands each peer its own.
var audio: Node = null
## Seconds from first sight in which a new body's bag and thirst and a boat only seed:
## below 0 (the default) picks it at bind, 0 on the host and solo, CLIENT_SETTLE_S on a client.
var settle_s: float = -1.0
## This peer's sky, read each frame; tests replace them.
var phase_source: Callable = func() -> DataEnums.DayPhase: return WeatherManager.phase()
var weather_source: Callable = func() -> StringName: return WeatherManager.weather_id()
var pending_source: Callable = func() -> StringName:
	var pending: WeatherData = WeatherManager.sky.weather.pending
	return pending.id if pending != null else &""
## la-candela-y-el-ciclon: how far the norte has built on this island (WorldSky.norte).
var norte_source: Callable = func() -> int: return WeatherManager.sky.norte

## recien-llegao: what the patrol's news is to the ear; the shell hands it the lines of LureWatch.
var guard := GuardWord.new()
## a-la-pelota: what the bag and the meters gain and another sound tells; the shell shows it to the meters' cues.
var gains := ToldGains.new()

var _rng := RandomNumberGenerator.new()
var _thirst: ThresholdCue = null
var _bag := InventoryGain.new()
# The bag gained something since the last step.
var _gained: bool = false
var _spent: Dictionary[StringName, StringName] = {}
# que-no-canse: how many pick-ups came before the last one in its run, when that was, and what the run is tuned to.
var _climbed: int = 0
var _picked_s: float = -INF
var _tuned: float = 1.0
var _serials := ChangeWatch.new()
# el-megafono: each crossing's loudhailer lines started and whether its cutter has spotted the vessel; con-otra-melodia: and
# whether it has lost her.
var _hails := ChangeWatch.new()
var _spots := ChangeWatch.new()
var _losses := ChangeWatch.new()
# el-megafono: the side the cutter of the crossing ridden was last heard from (for the arrest line).
var _cutter_pan: float = 0.0
# el-bote-del-68: whether the Miami fisherman's motor was asked for on the last step.
var _diesel_heard: bool = false
# que-la-musica-respire: with whose ears the last step was heard: as a run ends nobody is watched any more.
var _ear_peer: int = 0
var _body: PlayerBody = null
var _inventory: Inventory = null
var _was_squall: bool = false
var _was_pending: StringName = &""
var _thunder_in_s: float = INF
# lo-que-trae-la-mar: seconds to the lost ship's next horn, below 0 out of the fog.
var _horn_in_s: float = -1.0
var _bound: bool = false
var _now_s: float = 0.0
var _body_since_s: float = 0.0
# lo-que-no-suena: the patrols' own motor loops heard this run (not patrol_motor).
var _motor_loops: Array[StringName] = []


func _init() -> void:
	name = "RunSounds"


func _process(delta: float) -> void:
	step(EarClock.s(delta))


func _exit_tree() -> void:
	# la-musica: the title's and endings' loops belong to the shell and outlive the run.
	var out: Node = _out()
	if out.has_method(&"stop_run_loops"):
		out.call(&"stop_run_loops")
	else:
		out.stop_loops()


## Follows `run_session` from now on as `peer_id`'s player, and `needle` (the HUD's compass needle)
## if there is one. The weather as it is now only seeds: a joiner arriving in a squall hears no break.
func bind(run_session: CoopSession, peer_id: int, needle: CompassNeedle = null) -> void:
	session = run_session
	local_peer = peer_id
	if bank == null:
		var service_bank: SoundBank = _out().get(&"bank") as SoundBank
		bank = service_bank if service_bank != null else load(SoundBank.STANDARD_PATH) as SoundBank
	_thirst = ThresholdCue.new(bank.thirst_low_at, bank.thirst_rearm_above)
	if settle_s < 0.0:
		settle_s = 0.0 if run_session.multiplayer.is_server() else CLIENT_SETTLE_S
	_serials.settle_s = settle_s
	_hails.settle_s = settle_s
	_spots.settle_s = settle_s
	_losses.settle_s = settle_s
	guard.bank = bank
	guard.settle_s = settle_s
	guard.bind(session, local_peer, _now_s)
	_rng.randomize()
	if needle != null and not needle.rattled.is_connected(_on_rattled):
		needle.rattled.connect(_on_rattled)
	gains.bind(session, local_peer)
	_was_squall = RunAmbience.is_squall(weather_source.call(), bank)
	_was_pending = pending_source.call()
	_thunder_in_s = _next_gap() if _was_squall else INF
	_bound = true
	step(0.0)


## One frame of reading: the local body, the ambience, the thunder, the patrol and the crossings.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session):
		return
	_now_s += delta
	gains.step(_now_s)
	_follow_body()
	_step_pickup()
	_step_ambience()
	_step_thunder(delta)
	_step_fog(delta)
	_step_patrol()
	_step_crossings()
	_step_cutter()
	_ear_peer = EarSpot.peer(session, local_peer)


# --- own events ----------------------------------------------------------------------------------

func _follow_body() -> void:
	var body: PlayerBody = session.body(local_peer)
	if body != _body:
		if is_instance_valid(_inventory) and _inventory.changed.is_connected(_on_bag_changed):
			_inventory.changed.disconnect(_on_bag_changed)
		_body = body
		_body_since_s = _now_s
		_inventory = body.inventory if body != null else null
		_thirst.reset()
		_bag.reset()
		if _inventory != null:
			_inventory.changed.connect(_on_bag_changed)
			_bag.observe(InventoryGain.counts(_inventory))
	if _body == null:
		return
	if _settling():
		_thirst.reset()
		_thirst.observe(_body.meters.thirst)
		_bag.reset()
		_bag.observe(InventoryGain.counts(_inventory))
	elif not _body.meters.dead and _thirst.observe(_body.meters.thirst):
		_out().play_sfx(&"thirst_low")


func _on_bag_changed() -> void:
	if not is_instance_valid(_inventory):
		return
	if _settling():
		_bag.reset()
		_bag.observe(InventoryGain.counts(_inventory))
	elif _bag.observe(InventoryGain.counts(_inventory), _spent_lights()):
		_gained = true


# lo-callado: what each light leaves in the hand once it is dry -> that light.
func _spent_lights() -> Dictionary[StringName, StringName]:
	if _spent.is_empty():
		for kind: LightKind in LightTuning.standard().kinds:
			var item: ItemData = _inventory.item_for(kind.item_id) if kind != null else null
			if item != null and not item.remainder_item_id.is_empty():
				_spent[item.remainder_item_id] = kind.item_id
	return _spent


# A frame late, because on the host a throw or a deal is in the bag before anybody is told it was one.
func _step_pickup() -> void:
	if not _gained:
		return
	_gained = false
	if not gains.takes_bag():
		_climb()
		_out().play_sfx_at(PICKUP, bank.pickup_db(_climbed), 0.0, _tuned * bank.pickup_pitch(_climbed))


# Where on the scale the pick-up of now stands. One that comes sooner than the bank lets the sound repeat is not
# heard, so it takes no step.
func _climb() -> void:
	var sound: SoundData = bank.entry(PICKUP)
	var since_s: float = _now_s - _picked_s
	if sound != null and since_s < sound.min_interval_s:
		return
	_climbed = _climbed + 1 if since_s <= bank.pickup_run_s else 0
	if _climbed == 0:
		_tuned = 1.0 + _rng.randf_range(-bank.pickup_spread, bank.pickup_spread)
	_picked_s = _now_s


# True while the local body is new enough that its state may still be arriving (a client only).
func _settling() -> bool:
	return _now_s - _body_since_s < settle_s


func _on_rattled() -> void:
	_out().play_sfx(&"compass_rattle")


# --- world events ----------------------------------------------------------------------------------

func _step_ambience() -> void:
	var weather_id: StringName = weather_source.call()
	var squall: bool = RunAmbience.is_squall(weather_id, bank)
	var breeze: bool = RunAmbience.is_breeze(weather_id, bank)
	var fog: bool = bank.fog_weathers.has(weather_id)
	var at_sea: bool = riding() != null
	var levels: Dictionary[StringName, float] = RunAmbience.levels(at_sea, phase_source.call(), squall, bank, breeze, fog, norte_source.call())
	if not at_sea and _under_a_roof():
		levels[&"rain"] *= bank.rain_indoors
		levels[&"wind"] *= bank.wind_indoors
	for id: StringName in levels:
		_out().set_loop_level(id, levels[id])


# con-el-corazon-en-la-boca: whether the ears are where the rain is drawn thinner too (StormOverlay.sheltered): under a
# roof or in a house. A pit keeps the hurricane off and not the rain. The loops' own fades take a door slowly.
func _under_a_roof() -> bool:
	var body: PlayerBody = EarSpot.body(session, local_peer)
	var ear: Variant = EarSpot.at(session, local_peer)
	if not is_instance_valid(body) or body.terrain == null or ear == null:
		return false
	return body.terrain.is_indoors(Vector2i((session.to_local(ear as Vector2) / TILE_PX).floor()))


# lo-que-trae-la-mar: a ship lost somewhere in the fog, now and then, from anywhere. Nobody ever finds it.
func _step_fog(delta: float) -> void:
	if not bank.fog_weathers.has(weather_source.call()):
		_horn_in_s = -1.0
		return
	if _horn_in_s < 0.0:
		_horn_in_s = _rng.randf_range(bank.fog_horn_first_s.x, bank.fog_horn_first_s.y)
	_horn_in_s -= delta
	if _horn_in_s <= 0.0:
		_horn_in_s = _rng.randf_range(bank.fog_horn_gap_s.x, bank.fog_horn_gap_s.y)
		_out().play_sfx_at(bank.fog_horn_id, _rng.randf_range(bank.fog_horn_db.x, bank.fog_horn_db.y), _rng.randf_range(-0.7, 0.7))


func _step_thunder(delta: float) -> void:
	var pending: StringName = pending_source.call()
	if pending != _was_pending and RunAmbience.is_squall(pending, bank):
		_out().play_sfx(&"thunder", bank.thunder_far_db)
	_was_pending = pending
	var squall: bool = RunAmbience.is_squall(weather_source.call(), bank)
	if squall and not _was_squall:
		_out().play_sfx(&"thunder")
		_thunder_in_s = _next_gap()
	elif squall:
		_thunder_in_s -= delta
		if _thunder_in_s <= 0.0:
			_out().play_sfx(&"thunder")
			_thunder_in_s = _next_gap()
	else:
		_thunder_in_s = INF
	_was_squall = squall


# recien-llegao: the lines of somebody else's signal fire, whose keeper comes and goes with each island.
func _hear_humareda() -> void:
	var fire := Humareda.of(session)
	if fire != null and not fire.told.is_connected(guard.told):
		fire.told.connect(guard.told.bind(true))


func _say(id: StringName) -> void:
	if not id.is_empty():
		_out().play_sfx(id)


func _step_patrol() -> void:
	var ear: Variant = EarSpot.at(session, local_peer)
	var eye: Vector2 = ear as Vector2 if ear != null else Vector2.ZERO
	# la-mar-con-lo-suyo: a boat's horizon warning swells wherever the ear is, so it was heard far out at sea too, as if
	# it were the cutter. The boats are still read there: what they called meanwhile is not news at the next landing.
	var near_the_boats: bool = _hears_the_island()
	var loudest: float = 0.0
	# lo-que-no-suena: a patrol whose motor is another loop (the jet-ski) is heard on that loop,
	# the loudest of its kind; every other loop heard before falls silent when none is near.
	var others: Dictionary[StringName, float] = {}
	for id: StringName in _motor_loops:
		others[id] = 0.0
	var seen: Array[int] = []
	var boats: Array[Creature] = []
	_hear_humareda()
	guard.look(_now_s)
	for node: Node in session.entities.get_children():
		var boat := node as Creature
		if boat == null or boat.is_queued_for_deletion() or not boat.is_patrol():
			continue
		var key: int = boat.get_instance_id()
		seen.append(key)
		boats.append(boat)
		if _serials.observe(key, float(boat.alert_serial), _now_s) > 0.0:
			# la-guardia-y-los-bichos: what it calls out about is told by ear too: it has seen somebody, or it has not.
			var word: StringName = guard.of_call(boat)
			if near_the_boats:
				_say(word)
		if not near_the_boats:
			continue
		var warning_s: float = boat.data.patrol.horizon_warning_s
		var distance_tiles: float = boat.global_position.distance_to(eye) / TILE_PX
		var level: float = PatrolSwell.level(boat.state_id, boat.route_t, warning_s, distance_tiles, bank)
		var motor: StringName = boat.data.patrol.motor_sound_id
		if motor.is_empty() or motor == PATROL_MOTOR:
			loudest = maxf(loudest, level)
		else:
			others[motor] = maxf(others.get(motor, 0.0), level)
	_serials.keep_only(seen)
	if not near_the_boats:
		guard.drop_calm()
	var due: StringName = guard.due(boats)
	if near_the_boats:
		_say(due)
	# el-megafono: the cutter of the crossing this player rides runs its own motor, the patrol's own on the
	# Cuban one and another on the American (lo-que-trae-la-mar), and is heard from its side.
	var ride: Crossing = riding()
	var cutter: float = CutterSwell.level(ride, bank)
	var side: float = CutterSwell.pan(ride, bank)
	var engine: StringName = ride.cutter.tuning.motor_sound_id if ride != null else PATROL_MOTOR
	if engine != PATROL_MOTOR and (cutter > 0.0 or others.has(engine)):
		others[engine] = maxf(others.get(engine, 0.0), cutter)
		_out().set_loop_pan(engine, side)
		cutter = 0.0
	for id: StringName in others:
		if not _motor_loops.has(id):
			_motor_loops.append(id)
		_out().set_loop_level(id, others[id])
	# While the cutter is the louder, the patrol's loop is heard from its side.
	side = side if cutter > loudest else 0.0
	_out().set_loop_level(&"patrol_motor", maxf(loudest, cutter))
	if not is_equal_approx(float(_out().loop_pan(&"patrol_motor")), side):
		_out().set_loop_pan(&"patrol_motor", side)
	# el-bote-del-68: the Miami fisherman's old diesel is a loop of its own: nobody takes him for a patrol.
	var diesel: float = FishermanTow.motor_level(ride, bank)
	if diesel > 0.0 or _diesel_heard:
		_out().set_loop_level(FISHERMAN_MOTOR, diesel)
		_out().set_loop_pan(FISHERMAN_MOTOR, FishermanTow.motor_pan(ride, bank))
	_diesel_heard = diesel > 0.0


# Whether the ears are where the island's boats are: not on a route off it, nor waiting on the next shore. Whoever the
# squad rowed out is aboard one of them, and hears it go; and a crab is ashore, whomever its player watched.
func _hears_the_island() -> bool:
	if EarSpot.as_crab(session, local_peer):
		return true
	var peer: int = EarSpot.peer(session, local_peer)
	if session.has_left(peer):
		return false
	var body: PlayerBody = session.body(peer)
	return not is_instance_valid(body) or not body.left_island or body.taken


func _step_crossings() -> void:
	for node: Node in session.get_children():
		var crossing := node as Crossing
		if crossing != null and not crossing.is_queued_for_deletion() and not crossing.ended.is_connected(_on_crossing_ended):
			crossing.ended.connect(_on_crossing_ended.bind(crossing.route))


# el-megafono: the cutter of the crossing this player rides: the loudhailer on each new line and the
# siren once when it spots the vessel, both from its side; and, once it has lost them in the dark, what is heard ashore
# when the guards give a chase up. A pass that saw nobody says nothing. A crossing first seen (a joiner, a new
# launch) only seeds, and on a client so does every change while it settles.
func _step_cutter() -> void:
	var seen: Array[int] = []
	var ride: Crossing = riding()
	if ride != null and ride.cutter.beat(ride) != null:
		var key: int = ride.get_instance_id()
		seen.append(key)
		_cutter_pan = CutterSwell.pan(ride, bank)
		if _hails.observe(key, float(CutterSwell.hails(ride)), _now_s) > 0.0:
			_out().play_sfx_at(&"loudhailer", 0.0, _cutter_pan)
		if _spots.observe(key, 1.0 if CutterSwell.spotted(ride) else 0.0, _now_s) > 0.0:
			_out().play_sfx_at(ride.cutter.tuning.siren_sound_id, 0.0, _cutter_pan)
		if _losses.observe(key, 1.0 if ride.cutter.phase(ride) == CrossingCutter.Phase.LOST else 0.0, _now_s) > 0.0:
			_say(guard.tuning.lost_id)
	_hails.keep_only(seen)
	_spots.keep_only(seen)
	_losses.keep_only(seen)


func _on_crossing_ended(result: CrossingResult, route: RouteData) -> void:
	var ear_peer: int = _ear_peer if session.run_over else EarSpot.peer(session, local_peer)
	if result == null or not result.riders.has(ear_peer) or EarSpot.as_crab(session, local_peer):
		return
	var rider: Dictionary = result.riders[ear_peer]
	if bool(rider.get("dead", false)):
		return
	# el-megafono: the ram ends the crossing in the step it comes, so its arrest line is the
	# loudhailer's last call here, and a captive has not arrived anywhere.
	if result.caught:
		_out().play_sfx_at(&"ram_crunch", 0.0, _cutter_pan)
		_out().play_sfx_at(&"loudhailer", 0.0, _cutter_pan)
		return
	# que-la-musica-respire: the landing that ends the run has a tune of its own, up already (SummaryScreen). A dead player
	# who watches it has none, and hears the vessel come ashore.
	var own: PlayerBody = session.body(local_peer)
	if session.run_over and is_instance_valid(own) and not own.meters.dead:
		return
	if CrossingDrift.result_overshot(result, route):
		_out().play_sfx_at(&"arrival", OVERSHOT_DB, 0.0, OVERSHOT_PITCH)
		return
	_out().play_sfx(&"arrival")


## The live crossing this peer's player rides, or null (on an island). con-otra-melodia: a crab is ashore, whomever its
## player watched, and hears neither the cutter of that friend's crossing nor how it ends.
func riding() -> Crossing:
	if EarSpot.as_crab(session, local_peer):
		return null
	var ear_peer: int = EarSpot.peer(session, local_peer)
	for node: Node in session.get_children():
		var crossing := node as Crossing
		if crossing != null and not crossing.finished and not crossing.is_queued_for_deletion() \
				and crossing.peers().has(ear_peer) and crossing.rider_state(ear_peer) != Crossing.Rider.DEAD:
			return crossing
	return null


func _out() -> Node:
	return audio if audio != null else AudioManager


func _next_gap() -> float:
	return _rng.randf_range(bank.thunder_gap_min_s, bank.thunder_gap_max_s)
