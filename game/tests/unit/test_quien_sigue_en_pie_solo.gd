extends GutTest
## rest-and-sleep, offline, two rules that nothing looked at: with exactly 1 player, the run key alone gets whoever
## sleeps up, as any other key does; and once the coast guard has taken a friend off the island, whoever is left is the
## whole party again: they sleep alone and the night runs.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const S := RestKeeper.State
const N := RestKeeper.Note
const STEP_S: float = 0.1
const FRIEND: int = 2
const CAMP: Vector2i = Vector2i(8, 2)

var tuning: RestTuning = RestTuning.standard()
var session: CoopSession
var keeper: RestKeeper
var rates: Array[float] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	rates.clear()
	var holder := Node.new()
	add_child_autofree(holder)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	holder.add_child(session)
	session.start()
	await wait_process_frames(2)
	_still(session.body(1))
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(rate: float) -> void: rates.append(rate)
	keeper.threat_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, [] as Array[Vector2i])
	session.climate.phase = DataEnums.DayPhase.NIGHT
	session.climate.time_of_day_s = DayClock.NIGHT_START_S
	var fire := Node2D.new()
	session.add_child(fire)
	fire.global_position = session.to_global(IslandLayout.cell_center(CAMP + Vector2i(1, 0)))
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	keeper.step(STEP_S)


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()


func _still(body: PlayerBody) -> void:
	body.player_input.enabled = false
	body.set_physics_process(false)
	body.global_position = session.to_global(IslandLayout.cell_center(CAMP))


func test_solo_the_run_key_gets_them_up() -> void:
	assert_eq(keeper.rest_for(1), N.NONE)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.SLEEP)
	session.body(1).intent = MoveIntent.create(Vector2.ZERO, true, false, false)
	assert_true(session.body(1).intent.run)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(rates.back(), 1.0, "and the night is back to its pace")


func test_a_friend_who_was_taken_keeps_nobody_awake() -> void:
	session._add_player(FRIEND)
	_still(session.body(FRIEND))
	assert_eq(keeper.rest_for(1), N.NONE)
	keeper.step(STEP_S)
	assert_false(keeper.all_asleep(), "the friend is up")
	session.body(FRIEND).taken = true
	keeper.step(STEP_S)
	assert_true(keeper.all_asleep(), "nobody else is left here")
	assert_eq(rates.back(), tuning.sleep_rate)
