extends GutTest
## la-misma-noche in one process: with exactly 1 player, offline, the tip and the offer are the ones there were,
## the bed names its time and the wait for the dark has a line of its own under a hurricane's warning; with more
## than one player "time flies" is read only where lying down makes it so.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const P := DataEnums.DayPhase
const S := RestKeeper.State
const N := RestKeeper.Note
const STEP_S: float = 0.1
const SPOT: Vector2i = Vector2i(8, 2)
const SHADE: Vector2i = Vector2i(2, 2)

var tuning: RestTuning = RestTuning.standard()
var session: CoopSession
var keeper: RestKeeper
var body: PlayerBody
var storm: bool = false
var blows: bool = false
var waits: bool = false


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	storm = false
	blows = false
	waits = false
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(SHADE, Vector2i.ONE))
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	body = session.body(1)
	_hold(body)
	_stand(body, SPOT)
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	keeper.storm_source = func() -> bool: return storm
	keeper.blowing_source = func() -> bool: return blows
	keeper.wait_source = func() -> bool: return waits
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.set_process(false)
	keeper.setup(session)
	_clock(P.NIGHT, DayClock.NIGHT_START_S)
	keeper.step(STEP_S)


func after_each() -> void:
	RestKeeper._set_engine_rate(1.0)
	WeatherManager.stop()
	NetManager.leave()


func _hold(who: PlayerBody) -> void:
	who.player_input.enabled = false
	who.set_physics_process(false)


func _stand(who: PlayerBody, cell: Vector2i) -> void:
	who.global_position = session.to_global(IslandLayout.cell_center(cell))


func _clock(phase: DataEnums.DayPhase, time_s: float) -> void:
	session.climate.phase = phase
	session.climate.time_of_day_s = time_s


func _friend(peer: int, cell: Vector2i) -> PlayerBody:
	session._add_player(peer)
	var friend: PlayerBody = session.body(peer)
	_hold(friend)
	_stand(friend, cell)
	keeper.step(STEP_S)
	return friend


# A crossing under way with `peer` aboard, off the island.
func _sail(peer: int) -> Crossing:
	session.body(peer).left_island = true
	var crossing := Crossing.new()
	crossing.plan = CrossingPlan.new()
	crossing._peers = [peer]
	crossing.set_process(false)
	crossing.set_physics_process(false)
	session.add_child(crossing)
	keeper.step(STEP_S)
	return crossing


func test_solo_the_tip_is_the_one_there_was() -> void:
	keeper._process(tuning.night_tip_after_s + 0.5)
	assert_eq(keeper.hint_text(), "Fogatica y [R] al lado: descansas y la noche vuela")


func test_with_a_friend_the_tip_asks_for_everyone_and_waits_for_whoever_sails() -> void:
	_friend(2, SPOT)
	keeper._process(tuning.night_tip_after_s + 0.5)
	assert_eq(keeper.hint_text(), "Fogatica y [R] to's: la noche vuela")
	var crossing := _sail(2)
	assert_eq(keeper.hint_text(), "", "alone ashore, and the night keeps its pace: nothing is promised")
	session.remove_child(crossing)
	crossing.free()


func test_time_flies_is_promised_to_the_last_one_up() -> void:
	waits = true
	_clock(P.DAY, 60.0)
	_stand(body, SHADE)
	_friend(2, SHADE)
	_friend(3, SHADE)
	assert_eq(keeper.rest_for(2), N.NONE)
	assert_eq(keeper.hint_text(), "1 de 3 descansan. [R] pa' sumarte", "with this one, two of three: time does not fly yet")
	assert_eq(keeper.rest_for(3), N.NONE)
	assert_eq(keeper.hint_text(), "2 de 3 descansan. [R] y el tiempo vuela")


func test_solo_the_bed_and_the_ground_do_not_contradict_each_other() -> void:
	var bed := (GameState.content.get_entry(&"pois", &"casa_de_la_familia") as PoiData).bed
	storm = true
	keeper.lie_in_bed(1, bed)
	assert_eq(keeper.note_text(keeper.last_note), "Esa cama, pa' cuando pase el ciclón.")
	blows = true
	(session.terrain as GridTerrain).set_shaded(Rect2i(SPOT, Vector2i.ONE))
	assert_eq(keeper.rest_for(1), N.NONE, "under the storm, under a roof, R lies them down")
	keeper.wake_for(1, N.NONE)
	keeper.lie_in_bed(1, bed)
	assert_eq(keeper.note_text(keeper.last_note), "Esa cama, pa' cuando pase el ciclón.", "true then too")


func test_solo_no_waiting_for_the_dark_with_a_hurricane_on_its_way() -> void:
	waits = true
	_clock(P.DAY, 60.0)
	_stand(body, SHADE)
	assert_eq(keeper.rest_for(1), N.NONE)
	storm = true
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(keeper.last_note, N.WAIT_WARNED)
	assert_eq(keeper.note_text(N.WAIT_WARNED), "Con el ciclón en camino nadie se echa a esperar la noche.")
	assert_eq(keeper.rest_for(1), N.WAIT_WARNED)


func test_solo_the_fire_says_the_tens_it_has_left() -> void:
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.burn_s = 73.0
	fire._burn()
	fire._physics_process(0.1)
	assert_eq(fire.tens_left, 7)
	fire._physics_process(3.0)
	assert_eq(fire.tens_left, 6, "never more than there is")
	fire.put_out()
	fire._physics_process(0.1)
	assert_eq(fire.tens_left, 0)
