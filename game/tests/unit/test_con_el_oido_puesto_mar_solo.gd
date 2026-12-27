extends GutTest
## con-el-oido-puesto (audio "A vessel nearly gone is heard", "What has no room at sea is heard falling in", "Florida is
## seen, and each shore has its side", "One's own cut line is heard as its row says it") with exactly 1 player, offline: the hull
## heard once at its last and not when it breaks or floats again, a gift with no room falling in once, the lights seen once
## and each from its side as the raft is paddled over, and no signal of anybody's; then, in one session with no network, a
## friend's things and board, and a guest's own line. Sound only.

const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const SEA: SeaSoundTuning = preload("res://resources/sea_sounds.tres")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const HOST: int = CoopSession.HOST_ID
const MATE: int = 2
const STEP_S: float = CrossingRig.STEP_S
const NONE: Array[StringName] = []


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var levels: Dictionary[StringName, float] = {}
	var pans: Dictionary[StringName, float] = {}
	## Each one-shot: [id, db, pan].
	var shots: Array[Array] = []

	func set_loop_level(id: StringName, level: float) -> void:
		levels[id] = level

	func set_loop_pan(id: StringName, pan: float) -> void:
		pans[id] = pan

	func loop_pan(id: StringName) -> float:
		return pans.get(id, 0.0)

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, pan])

	func of(id: StringName) -> Array[Array]:
		return shots.filter(func(shot: Array) -> bool: return shot[0] == id)

	func count(id: StringName) -> int:
		return of(id).size()


var ear: Ear
var signs: SeaSigns
var hull: SeaSounds
var alarms: AlarmSounds


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ear = Ear.new()
	add_child_autofree(ear)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# A crossing on `route_id` with `riders`, heard by `peer`'s player.
func _aboard(route_id: StringName = &"raft", riders: int = 1, integrity: float = 100.0, length_s: float = 60.0, peer: int = HOST) -> Crossing:
	var crossing := CrossingRig.make(self, route_id, riders, integrity, length_s)
	_listen(crossing, peer)
	return crossing


func _listen(crossing: Crossing, peer: int = HOST) -> void:
	signs = SeaSigns.new()
	hull = SeaSounds.new()
	for node: Node in [signs, hull]:
		(node.get(&"out") as CueOut).audio = ear
		add_child_autofree(node)
		node.set_process(false)
		node.call(&"bind", crossing.session(), peer)
	ear.shots.clear()


func _step(delta: float = STEP_S) -> void:
	signs.step(delta)
	hull.step(delta)


# `seconds` of the crossing, heard at every step.
func _ride(crossing: Crossing, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		CrossingRig.run(crossing, STEP_S)
		_step()


# Takes the vessel down (or up) to `share` of what it can be.
func _to(vessel: VesselIntegrity, share: float) -> void:
	var by: float = vessel.maximum * share - vessel.value
	if by < 0.0:
		vessel.hit(-by)
	else:
		vessel.repair(by)


# --- a vessel nearly gone -------------------------------------------------------------------------

func test_the_share_is_the_one_where_the_bar_turns_red() -> void:
	assert_eq(SEA.weak_share, CrossingHud.ALERT_SHARE)
	assert_eq(SEA.weak_share, RaftReadout.ALERT_SHARE)
	assert_gt(SEA.weak_rearm_share, SEA.weak_share)


func test_a_raft_at_its_last_is_heard_once_after_the_blow() -> void:
	var crossing := _aboard()
	_ride(crossing, 1.0)
	_to(crossing.integrity, 0.4)
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.weak_id), 0, "there is a good piece of her left")
	ear.shots.clear()
	_to(crossing.integrity, 0.2)
	_ride(crossing, 0.1)
	assert_eq(ear.count(SEA.hit_id), 1, "the blow first")
	_ride(crossing, SEA.weak_after_s - 2.0 * STEP_S)
	assert_eq(ear.count(SEA.weak_id), 0)
	_ride(crossing, 3.0 * STEP_S)
	assert_eq(ear.count(SEA.weak_id), 1, "then the raft herself")
	assert_eq(float(ear.of(SEA.weak_id)[0][2]), 0.0, "all round: they stand on it")
	_to(crossing.integrity, 0.1)
	_ride(crossing, 3.0)
	assert_eq(ear.count(SEA.weak_id), 1, "worse is still the same news")
	_to(crossing.integrity, 0.3)
	_ride(crossing, 0.5)
	_to(crossing.integrity, 0.2)
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.weak_id), 1, "one plank and one blow do not start it over")
	_to(crossing.integrity, 0.6)
	_ride(crossing, 0.5)
	_to(crossing.integrity, 0.2)
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.weak_id), 2, "mended in earnest, it is news again")


func test_a_leak_that_drains_her_so_low_is_heard_too() -> void:
	var crossing := _aboard()
	_to(crossing.integrity, 0.27)
	_ride(crossing, 1.0)
	ear.shots.clear()
	crossing.leaks.open(0, false, 3)
	for i: int in 600:
		if ear.count(SEA.weak_id) > 0 or crossing.integrity.broken:
			break
		_ride(crossing, STEP_S)
	assert_eq(ear.count(SEA.weak_id), 1)
	assert_eq(ear.count(SEA.hit_id), 0, "with no blow at all")


func test_the_blow_that_breaks_her_says_it_all() -> void:
	var crossing := _aboard()
	_ride(crossing, 1.0)
	_to(crossing.integrity, 0.5)
	_ride(crossing, 1.0)
	ear.shots.clear()
	_to(crossing.integrity, 0.0)
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.break_id), 1)
	assert_eq(ear.count(SEA.weak_id), 0, "at once from half to nothing")
	assert_true(crossing.integrity.refloat(crossing.integrity.maximum * 0.2))
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.refloat_id), 1)
	assert_eq(ear.count(SEA.weak_id), 0, "afloat again on her last planks is good news")


## La Vieja does not come apart: she dives, and no rope pops nor plank cracks.
func test_the_turtle_tires_like_any_and_goes_with_a_splash() -> void:
	var crossing := _aboard(&"turtle", 1, 80.0)
	assert_true(CrossingCalls.carrier_lives(crossing))
	_ride(crossing, 1.0)
	_to(crossing.integrity, 0.2)
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.weak_id), 1)
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	assert_eq(bank.entry(SEA.weak_id).caption_es, "Casi no aguanta", "its words fit her too")
	_to(crossing.integrity, 0.0)
	_ride(crossing, 1.0)
	assert_eq(ear.count(SEA.dive_id), 1)
	assert_eq(ear.count(SEA.break_id), 0)


func test_two_blows_in_a_row_are_not_told_after_the_wreck() -> void:
	var crossing := _aboard()
	_to(crossing.integrity, 0.5)
	_ride(crossing, 1.0)
	_to(crossing.integrity, 0.2)
	_ride(crossing, 0.3)
	_to(crossing.integrity, 0.0)
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.break_id), 1)
	assert_eq(ear.count(SEA.weak_id), 0)


func test_a_raft_launched_or_joined_so_low_and_swimmers_hear_none() -> void:
	var crossing := _aboard()
	hull.free()
	signs.free()
	_to(crossing.integrity, 0.2)
	_listen(crossing)
	_ride(crossing, 3.0)
	assert_eq(ear.count(SEA.weak_id), 0, "the bar was red when they first saw it")
	for route: StringName in [&"binoculars_swim", &"dolphins"] as Array[StringName]:
		ear.shots.clear()
		var swum := _aboard(route, 1, 0.0)
		_ride(swum, 3.0)
		assert_eq(ear.count(SEA.weak_id), 0, "%s has no hull" % route)


func test_a_board_each_is_heard_by_its_own_rider() -> void:
	var crossing := _aboard(&"tabla", 2)
	_ride(crossing, 1.0)
	_to(crossing.vessel_of(MATE), 0.2)
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.weak_id), 0, "a mate's board is theirs")
	_to(crossing.vessel_of(HOST), 0.2)
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.weak_id), 1)


func test_whoever_starts_to_watch_a_mate_is_told_nothing_old() -> void:
	var crossing := _aboard(&"tabla", 2)
	_to(crossing.vessel_of(MATE), 0.2)
	_ride(crossing, 1.0)
	ear.shots.clear()
	crossing.session().watched = crossing.body_of(MATE)
	for i: int in 20:
		_step()
	assert_eq(ear.count(SEA.weak_id), 0)


# --- what has no room -----------------------------------------------------------------------------

func test_a_gift_with_no_room_goes_over_the_side_with_one_plop() -> void:
	var crossing := _aboard()
	var body := crossing.body_of(HOST)
	_ride(crossing, 1.0)
	body.inventory.overflowed.emit(&"caldero", 1, -1, -1.0)
	assert_eq(crossing.overboard.adrift.size(), 1)
	# 2026-12-27, change cuando-toca-el-agua: it flies over the side as a thrown thing does, and plops as it is seen to land.
	_ride(crossing, AdriftPoint.FLY_S - 1.5 * STEP_S)
	assert_eq(ear.count(SEA.plop_id), 0, "what it was comes first")
	_ride(crossing, 3.0 * STEP_S)
	assert_eq(ear.count(SEA.plop_id), 1)
	assert_eq(float(ear.of(SEA.plop_id)[0][1]), 0.0, "their own")
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.plop_id), 1, "once")
	# Two things that fall together are one plop, and the next is heard again.
	body.inventory.overflowed.emit(&"caldero", 1, -1, -1.0)
	body.inventory.overflowed.emit(&"rope", 1, -1, -1.0)
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.plop_id), 2)


func test_what_they_held_as_they_fell_in_is_still_one_plop() -> void:
	var crossing := _aboard()
	var body := crossing.body_of(HOST)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"rope", 1)
	body.held_slot = 0
	_ride(crossing, 1.0)
	ear.shots.clear()
	crossing.throw_in(HOST)
	body.global_position = crossing.deck_center() + Vector2(120.0, -120.0)
	_ride(crossing, 2.0)
	assert_eq(crossing.overboard.adrift.size(), 1)
	assert_eq(ear.count(SEA.plop_id), 1)
	assert_eq(ear.count(SEA.fall_id), 1)


func test_what_is_thrown_over_is_one_plop_and_a_crossing_joined_has_none() -> void:
	var crossing := _aboard()
	var body := crossing.body_of(HOST)
	body.inventory.add(&"rope", 1)
	_ride(crossing, 1.0)
	crossing.session().set_down_for(HOST, 0)
	# 2026-12-27, change cuando-toca-el-agua: not at once, out of the hand, but when its flight ends (AdriftPoint.FLY_S).
	_step(0.01)
	assert_eq(ear.count(SEA.plop_id), 0, "out of the hand")
	_ride(crossing, AdriftPoint.FLY_S + STEP_S)
	assert_eq(ear.count(SEA.plop_id), 1, "into the water")
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.plop_id), 1)
	body.inventory.overflowed.emit(&"caldero", 1, -1, -1.0)
	hull.free()
	signs.free()
	_listen(crossing)
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.plop_id), 0, "it was floating there already")


func test_a_friends_things_fall_in_softer() -> void:
	var crossing := _aboard(&"raft", 2)
	_ride(crossing, 1.0)
	crossing.body_of(MATE).inventory.overflowed.emit(&"caldero", 1, -1, -1.0)
	_ride(crossing, 2.0)
	assert_eq(ear.count(SEA.plop_id), 1)
	assert_almost_eq(float(ear.of(SEA.plop_id)[0][1]), SEA.mate_db, 0.6)


# --- the lights of Florida ------------------------------------------------------------------------

func _last_crossing() -> Crossing:
	var crossing := _aboard(&"raft", 1, 100.0, 100.0)
	crossing.fe.set_final(true)
	return crossing


func test_the_lights_are_seen_once() -> void:
	var crossing := _last_crossing()
	_ride(crossing, crossing.fe.window(crossing).x - 0.5)
	assert_eq(ear.count(SEA.shore_seen_id), 0)
	_ride(crossing, 1.0)
	assert_eq(ear.count(SEA.shore_seen_id), 1, "there they are")
	assert_almost_eq(float(ear.of(SEA.shore_seen_id)[0][1]), SEA.shore_seen_db, 0.001)
	_ride(crossing, 20.0)
	assert_eq(ear.count(SEA.shore_seen_id), 1)
	hull.free()
	signs.free()
	_listen(crossing)
	_ride(crossing, 1.0)
	assert_eq(ear.count(SEA.shore_seen_id), 0, "whoever joins finds them there")
	assert_gt(float(ear.levels[SEA.shore_id]), 0.0)


func test_a_clock_set_back_does_not_bring_them_up_again() -> void:
	var crossing := _last_crossing()
	var from_s: float = crossing.fe.window(crossing).x
	_ride(crossing, from_s + 0.5)
	assert_eq(ear.count(SEA.shore_seen_id), 1)
	# A guest's clock runs on by itself, and the host's word of a moment ago sets it right.
	crossing.elapsed_s = from_s - 1.5
	assert_false(crossing.fe.true_shown(crossing))
	_ride(crossing, 4.0)
	assert_true(crossing.fe.true_shown(crossing))
	assert_eq(ear.count(SEA.shore_seen_id), 1, "they are seen once")


func test_no_other_crossing_has_them() -> void:
	var crossing := _aboard(&"raft", 1, 100.0, 40.0)
	crossing.fe.set_final(false)
	_ride(crossing, 38.0)
	assert_eq(ear.count(SEA.shore_seen_id), 0)
	assert_eq(float(ear.levels.get(SEA.shore_id, 0.0)), 0.0)


func test_each_shore_is_heard_from_where_it_is_drawn() -> void:
	var crossing := _last_crossing()
	crossing.body_of(HOST).meters.morale = 100.0
	_ride(crossing, crossing.fe.window(crossing).x + 1.0)
	assert_true(crossing.fe.false_shown(crossing))
	var off: float = crossing.fe.false_lane(crossing)
	crossing.steer.position = 0.0
	_step()
	assert_eq(float(ear.pans[SEA.shore_id]), 0.0, "dead ahead on the line")
	assert_eq(signf(float(ear.pans[SEA.false_shore_id])), signf(off), "the false ones off it")
	crossing.steer.position = off * 0.5
	_step()
	assert_eq(signf(float(ear.pans[SEA.shore_id])), -signf(off), "paddled after the false ones, Florida is behind the shoulder")
	assert_eq(signf(float(ear.pans[SEA.false_shore_id])), signf(off))
	crossing.steer.position = off
	_step()
	assert_almost_eq(float(ear.pans[SEA.false_shore_id]), 0.0, 0.001, "and now those are ahead")
	crossing.steer.position = 64.0
	_step()
	assert_gte(float(ear.pans[SEA.shore_id]), -SEA.lane_pan, "never more than the lanes' own")


# --- a guest's own line ---------------------------------------------------------------------------

# A guest's player hears its alarms in one session with the host's.
func _guest() -> PlayerNet:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 60.0)
	alarms = AlarmSounds.new()
	alarms.out.audio = ear
	alarms.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	add_child_autofree(alarms)
	alarms.set_process(false)
	alarms.bind(crossing.session(), MATE)
	var net: PlayerNet = crossing.body_of(MATE).net
	net.role = PlayerNet.Role.PREDICTED
	_wait(ALARMS.settle_s + 1.0)
	ear.shots.clear()
	return net


func _wait(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		alarms.step(STEP_S)


# What the guest walks reaches nobody: its own buffer fills.
func _fill(net: PlayerNet) -> void:
	while not net.buffer.is_full():
		net.buffer.push(MoveIntent.new(), 1.0 / 60.0)


func test_a_line_cut_one_way_is_heard_with_its_row() -> void:
	var net: PlayerNet = _guest()
	_fill(net)
	assert_false(net.waits_for_host(), "the host is heard")
	assert_true(net.is_cut_off(), "and hears nothing")
	_wait(3.0)
	assert_eq(ear.count(ALARMS.signal_gone_id), 1)
	assert_eq(ear.count(ALARMS.signal_back_id), 0)
	net.buffer.clear()
	_wait(ALARMS.signal_good_s - 2.0 * STEP_S)
	assert_eq(ear.count(ALARMS.signal_back_id), 0, "is it?")
	_wait(4.0 * STEP_S)
	assert_eq(ear.count(ALARMS.signal_back_id), 1, "it is")
	assert_eq(ear.count(ALARMS.signal_gone_id), 1)


func test_the_hosts_phone_is_heard_too_with_its_window_in_place_of_the_row() -> void:
	var net: PlayerNet = _guest()
	var row := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(row)
	row.set_process(false)
	var watch := HostWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(alarms.session, MATE, row)
	alarms.session.host_away = true
	net.silent_s = PlayerNet.SILENCE_S
	watch.step()
	_wait(3.0)
	assert_false(watch.waiting, "a window says it")
	assert_eq(ear.count(ALARMS.signal_gone_id), 1)
	alarms.session.host_away = false
	net.silent_s = 0.0
	_wait(2.0)
	assert_eq(ear.count(ALARMS.signal_back_id), 1)
	assert_eq(ear.count(ALARMS.signal_gone_id), 1)


func test_a_line_that_comes_and_goes_is_one_cut() -> void:
	var net: PlayerNet = _guest()
	for i: int in 12:
		net.silent_s = PlayerNet.SILENCE_S + 0.1
		_wait(0.3)
		net.silent_s = 0.0
		_wait(0.4)
	assert_eq(ear.count(ALARMS.signal_gone_id), 1)
	assert_eq(ear.count(ALARMS.signal_back_id), 0)
	_wait(2.0)
	assert_eq(ear.count(ALARMS.signal_back_id), 1)


func test_alone_there_is_no_line_to_lose() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	alarms = AlarmSounds.new()
	alarms.out.audio = ear
	alarms.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	add_child_autofree(alarms)
	alarms.set_process(false)
	alarms.bind(crossing.session(), HOST)
	_wait(1.0)
	var net: PlayerNet = crossing.body_of(HOST).net
	_fill(net)
	net.silent_s = 60.0
	_wait(3.0)
	assert_eq(ear.count(ALARMS.signal_gone_id), 0)


# --- nothing changed ------------------------------------------------------------------------------

func test_listening_changes_nothing() -> void:
	var ends: Array[Array] = []
	for listening: bool in [false, true]:
		var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 100.0, [CrossingBeat.create(6.0, CrossingBeat.Kind.ROCK), CrossingBeat.create(12.0, CrossingBeat.Kind.DEBRIS)])
		crossing.fe.set_final(true)
		if listening:
			_listen(crossing)
		for i: int in 900:
			if i == 30:
				crossing.body_of(HOST).inventory.overflowed.emit(&"caldero", 1, -1, -1.0)
			if i == 50:
				_to(crossing.integrity, 0.24)
			CrossingRig.run(crossing, STEP_S)
			if listening:
				_step()
		ends.append([crossing.elapsed_s, crossing.integrity.value, crossing.steer.position, crossing.play_state()])
	assert_eq(ends[0], ends[1])
	assert_ne(ear.shots.size(), 0)
