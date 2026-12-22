extends GutTest
## el-aire-de-todos (survival-meters "Catching your breath", "A background's manía"): the energy an
## oficio's manía wears is not an effort, so whoever pays it still gets their breath back standing
## still. The real body of exactly 1 player, offline (no hosting, no port, no second peer), stepped as
## the island's host steps it.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const STEP_S: float = 0.1

var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	session.climate.phase = DataEnums.DayPhase.NIGHT
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	body.intent = MoveIntent.new()


func after_each() -> void:
	NetManager.leave()


# `seconds` of the host's step ashore: the crafter (and with it the oficio's manía), then the meters.
func _stand(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		body._tick_meters(STEP_S)


# The oficios whose manía wears energy, as the game ships them.
func _who_tires() -> Array[BackgroundData]:
	var found: Array[BackgroundData] = []
	for id: StringName in GameState.content.list_ids(Oficio.CONTENT_TYPE):
		var data := GameState.content.get_entry(Oficio.CONTENT_TYPE, id) as BackgroundData
		if data.meter_drain_per_min.get(DataEnums.Meter.ENERGY, 0.0) > 0.0:
			found.append(data)
	return found


func test_the_game_has_oficios_that_tire_sooner() -> void:
	var ids: Array[StringName] = []
	for data: BackgroundData in _who_tires():
		ids.append(data.id)
	assert_has(ids, &"ex_militar")
	assert_has(ids, &"el_recomendado")


func test_solo_every_oficio_that_tires_sooner_still_gets_its_breath_back() -> void:
	for data: BackgroundData in _who_tires():
		body.background_id = data.id
		body.meters.energy = 0.0
		body.meters._still_s = 0.0
		_stand(30.0)
		# 5 s of wait, 25 s at half a point, less half a minute of the manía at most.
		assert_between(body.meters.energy, 11.5, 12.6, "%s: 30 s of standing still from 0" % data.id)
		assert_true(body.meters.breathing(), "%s: and the breath goes on" % data.id)


func test_solo_the_breath_goes_up_to_the_cap_and_stays_there() -> void:
	for data: BackgroundData in _who_tires():
		body.background_id = data.id
		body.meters.energy = 0.0
		_stand(90.0)
		assert_almost_eq(body.meters.energy, body.meters.tuning.breather_energy_cap, 0.05, "%s: held at the cap" % data.id)


func test_solo_the_mania_still_wears_what_its_file_says() -> void:
	for data: BackgroundData in _who_tires():
		body.background_id = data.id
		body.meters.energy = 80.0
		_stand(60.0)
		assert_almost_eq(80.0 - body.meters.energy, data.meter_drain_per_min[DataEnums.Meter.ENERGY], 0.01, "%s: a minute of it" % data.id)


func test_solo_the_mania_alone_can_empty_the_strength_and_goes_no_lower() -> void:
	body.background_id = &"ex_militar"
	body.meters.energy = 0.005
	body.intent = MoveIntent.create(Vector2.RIGHT)
	_stand(5.0)
	assert_eq(body.meters.energy, 0.0)


func test_solo_an_effort_still_starts_the_wait_again() -> void:
	body.background_id = &"ex_militar"
	body.meters.energy = 5.0
	_stand(4.0)
	body.meters.add(DataEnums.Meter.ENERGY, -1.0)
	_stand(4.0)
	assert_lt(body.meters.energy, 4.01, "a blow swung at second 4: nothing yet 4 s later")
	_stand(3.0)
	assert_gt(body.meters.energy, 4.5, "and the breath once 5 s have gone by")
