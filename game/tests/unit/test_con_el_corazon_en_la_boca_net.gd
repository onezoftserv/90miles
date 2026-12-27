extends GutTest
## con-el-corazon-en-la-boca over the network: real shells for a host and a guest over ENet on localhost (ShellHarness),
## each hearing with the listeners of its own HUD. Life that runs out of the guest beats for the guest, and for whoever
## is dead and watches; the roof is of whoever stands under it; one chooses and both hear the place answer; the family's
## boat is tied, and lost, for both; and who comes back to a boat long gone hears nothing of it. The 1-player cases are
## in test_con_el_corazon_en_la_boca_solo.gd and test_con_el_corazon_en_la_boca_isla_solo.gd. Sound only.

const STORM := preload("res://tests/unit/test_el_ciclon_solo.gd")
const HURT: HurtCueTuning = preload("res://resources/hurt_cue_tuning.tres")
const BEASTS: CreatureSoundTuning = preload("res://resources/creature_sounds.tres")
const BANK: SoundBank = preload("res://resources/sound_bank.tres")
const HOST: int = CoopSession.HOST_ID
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const BOAT: StringName = &"bote_familia"
const PIECE: StringName = &"la_maleta"


## Stands in for the AudioManager of one of the two: what was asked for.
class Ear extends Node:
	var bank: SoundBank = BANK
	var shots: Array[StringName] = []
	var loops: Dictionary[StringName, float] = {}

	func play_sfx(id: StringName, _db: float = 0.0) -> void:
		shots.append(id)

	func play_sfx_at(id: StringName, _db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append(id)

	func set_loop_level(id: StringName, level: float) -> void:
		loops[id] = level

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func stop_loops() -> void:
		loops.clear()


var shells: ShellHarness
var host: GameShell
var papo: GameShell
var papo_id: int = 0
var host_ear: Ear
var papo_ear: Ear
var beats: Dictionary[GameShell, int] = {}


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)
	beats.clear()


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	AudioManager.stop_loops()
	get_tree().paused = false
	NetManager.leave()


# Yuni hosting and Papo, in the run, each with ears of their own.
func _pair() -> bool:
	host = shells.add_host("Yuni", func() -> int: return STORM.RUN_SEED)
	papo = await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null or not await shells.begin_run():
		return false
	papo_id = shells.peer_id(papo)
	host.island.with_creatures = false
	_listen()
	return true


func _listen() -> void:
	host_ear = _ears(host)
	papo_ear = _ears(papo)
	shells.silence_input()


func _ears(shell: GameShell) -> Ear:
	var ear := Ear.new()
	add_child_autofree(ear)
	for id: String in ["CreatureSounds", "RunSounds"]:
		shell.hud.get_node(id).set(&"audio", ear)
	for id: String in ["CornerSounds", "AlarmSounds", "HandSounds", "CompanySounds"]:
		(shell.hud.get_node(id).get(&"out") as CueOut).audio = ear
	beats[shell] = 0
	if not shell.hud.meters.heart_beat.is_connected(_on_beat.bind(shell)):
		shell.hud.meters.heart_beat.connect(_on_beat.bind(shell))
	return ear


func _on_beat(_db: float, shell: GameShell) -> void:
	beats[shell] += 1


func _soon(what: Callable, why: String, seconds: float = SYNC_S) -> bool:
	var ok: bool = await shells.wait(what, seconds)
	assert_true(ok, why)
	return ok


# The host runs Papo's body dry, with `health` left.
func _dry(health: float) -> void:
	var meters: SurvivalMeters = host.session.body(papo_id).meters
	meters.health = health
	meters.thirst = 0.0


func test_the_guests_life_beats_for_the_guest_and_for_the_dead_who_watch() -> void:
	if not await _pair():
		return
	await wait_seconds(2.5)
	_dry(24.0)
	await _soon(func() -> bool: return beats[papo] >= 2, "Papo hears it from what the host sends", 10.0)
	assert_eq(beats[host], 0, "Yuni is well, and it is not hers")
	host.session.body(papo_id).meters.thirst = 80.0
	host.session.body(papo_id).meters.health = 90.0
	await _soon(func() -> bool: return papo.session.body(papo_id).meters.health > 80.0, "saved")
	host.session.body(HOST).meters.dead = true
	var theirs: SurvivalMeters = host.session.body(papo_id).meters
	await _soon(func() -> bool: return host.hud.meters.shown() == theirs, "Yuni is dead and watches Papo")
	await wait_seconds(1.0)
	beats[host] = 0
	_dry(24.0)
	await _soon(func() -> bool: return beats[host] >= 2, "and hears his heart", 10.0)


func test_a_roof_is_of_whoever_stands_under_it() -> void:
	if not await _pair():
		return
	for shell: GameShell in [host, papo]:
		(shell.hud.get_node(^"RunSounds") as RunSounds).weather_source = func() -> StringName: return &"squall"
	var spot: Vector2 = host.session.body(papo_id).global_position
	host.session.body(HOST).global_position = spot + Vector2(3.0 * IslandLayout.TILE, 0.0)
	host.session.body(HOST).net.landed(host.session.body(HOST).position)
	var cell: Vector2i = papo.session.body(papo_id).cell()
	for shell: GameShell in [host, papo]:
		(shell.session.body(papo_id).terrain as GridTerrain).indoors[cell] = true
	await _soon(func() -> bool: return is_equal_approx(papo_ear.loops.get(&"rain", 0.0), BANK.rain_level * BANK.rain_indoors), "Papo is inside")
	await _soon(func() -> bool: return is_equal_approx(host_ear.loops.get(&"rain", 0.0), BANK.rain_level), "and Yuni out in it")


func test_one_chooses_and_both_hear_the_place_answer() -> void:
	if not await _pair():
		return
	var piece := GameState.content.get_entry(&"set_pieces", PIECE) as SetPieceData
	var sites: Array[SetPieceSite] = []
	for shell: GameShell in [host, papo]:
		var site := SetPieceSite.new()
		site.name = "SetPiece_test"
		site.setup(piece, shell.session.body(papo_id).cell(), null)
		shell.session.add_child(site)
		site.global_position = host.session.body(papo_id).global_position
		sites.append(site)
	host.session.body(HOST).global_position = host.session.body(papo_id).global_position
	host.session.body(HOST).net.landed(host.session.body(HOST).position)
	await wait_seconds(0.5)
	papo_ear.shots.clear()
	host_ear.shots.clear()
	sites[1].send_ask(&"suero")
	await _soon(func() -> bool: return not sites[0].is_open() and not sites[1].is_open(), "taken on both screens")
	await wait_seconds(0.5)
	for ear: Ear in [host_ear, papo_ear]:
		assert_eq(ear.shots.count(&"chest_open"), 1, "%s" % [ear.shots])


# --- the family's boat ----------------------------------------------------------------------------

static func _boat(shell: GameShell) -> RouteSighting:
	return shell.session.get_node_or_null(RouteSighting.node_name(BOAT)) as RouteSighting if is_instance_valid(shell.session) else null


func _on_the_key(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and STORM.on_the_key(shell) and HurricaneKeeper.of(shell.session) != null and _boat(shell) != null


# Both on the storm key, beside the family's boat, with the sky's clock stopped.
func _by_the_boat() -> bool:
	Journey.use(STORM.storm_journey())
	ChainVariants.pin(&"storm_family", &"")
	if not await _pair():
		return false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_key(host) and _on_the_key(papo) and papo.session.body(papo_id) != null
	if not await _soon(landed, "both on the storm key", LAND_S):
		return false
	WeatherManager.stop()
	_listen()
	for id: int in [HOST, papo_id]:
		host.session.body(id).global_position = _boat(host).global_position
		host.session.body(id).net.landed(host.session.body(id).position)
	await wait_seconds(BEASTS.care_settle_s + 0.5)
	papo_ear.shots.clear()
	host_ear.shots.clear()
	return true


func _turn(seconds: float) -> void:
	STORM._turn(host, seconds)
	host.session.send_sky()
	var own := TideKeeper.of(papo.session)
	if own != null:
		own.step()


func test_the_knot_the_guest_ties_holds_for_both_and_no_rope_snaps() -> void:
	if not await _by_the_boat():
		return
	_boat(host).use(host.session.body(papo_id))
	await _soon(func() -> bool: return _boat(papo).freed, "tied on both screens")
	await wait_seconds(0.5)
	for ear: Ear in [host_ear, papo_ear]:
		assert_eq([ear.shots.count(&"rope_tight"), ear.shots.count(&"net_cut")], [1, 0], "%s" % [ear.shots])


func test_the_boat_the_storm_takes_is_lost_for_both_and_no_news_to_who_comes_back() -> void:
	if not await _by_the_boat():
		return
	_turn(STORM.WARNING_S + 1.0)
	await _soon(func() -> bool: return _boat(host).gone and _boat(papo).gone, "gone on both screens")
	await _soon(func() -> bool: return host_ear.shots.has(&"washed_off") and papo_ear.shots.has(&"washed_off"), "and heard to go")
	var placed: Array[StringName] = []
	var note := func(id: StringName, _db: float, _pan: float, _pitch: float) -> void: placed.append(id)
	shells.drop(papo)
	await _soon(func() -> bool: return host.session.is_dropped(papo_id), "Papo dropped")
	AudioManager.sfx_placed.connect(note)
	host_ear.shots.clear()
	shells.rejoin(papo)
	var back := func() -> bool: return shells.peer_id(papo) != papo_id and _on_the_key(papo) and _boat(papo).gone
	await _soon(back, "back on the key with no boat", LAND_S)
	await wait_seconds(BEASTS.care_settle_s + BEASTS.carrier_lost_after_s + 0.5)
	AudioManager.sfx_placed.disconnect(note)
	assert_does_not_have(placed, &"washed_off", "it went long ago")
	assert_does_not_have(host_ear.shots, &"washed_off")
