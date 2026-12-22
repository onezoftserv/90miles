extends GutTest
## SeaLightning's own answers, past what test_el_rayo_en_el_palo and test_el_palo_arde play: who it
## reaches, whose lightning a player rides, and what it remembers of a strike. 1 player, offline.

const K := CrossingBeat.Kind
const S := CrossingSail.State
const VELA: Array[StringName] = [&"raft_vela"]

var falls: int = 0


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	falls = 0


func after_each() -> void:
	WeatherManager.stop()


func _raft() -> Crossing:
	var beats: Array[RefCounted] = [CrossingRig.beat(5.0, K.SQUALL_WARN), CrossingRig.beat(10.0, K.SQUALL)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, beats, VELA)
	crossing.lightning.fell.connect(func(_point: Vector2, _strike: int) -> void: falls += 1)
	return crossing


func _strike_mast(crossing: Crossing) -> void:
	crossing.lightning.fell.emit(crossing.session().to_local(crossing.sail.mast.global_position), 1)


func test_solo_a_rider_tied_down_at_the_mast_is_not_struck() -> void:
	var crossing := _raft()
	var body := crossing.body_of(1)
	crossing.tie(1)
	var health: float = body.meters.health
	for i: int in 200:
		if falls > 0:
			break
		body.global_position = crossing.sail.mast.global_position
		crossing.advance(CrossingRig.STEP_S)
	assert_eq(falls, 1)
	assert_eq(crossing.sail.state, S.RIPPED, "the bolt did find the mast")
	assert_lte(body.global_position.distance_to(crossing.sail.mast.global_position), LightningTuning.standard().splash_tiles * Crossing.TILE_PX, "within the splash")
	assert_eq(crossing.lightning.hits, 0)
	assert_eq(body.meters.health, health)


func test_solo_the_lightning_a_player_rides_is_their_crossings() -> void:
	var crossing := _raft()
	var session := crossing.session()
	assert_eq(SeaLightning.ridden(session, 1), crossing.lightning)
	assert_null(SeaLightning.ridden(session, 2), "a peer not on it")
	crossing.finished = true
	assert_null(SeaLightning.ridden(session, 1), "the crossing is over")


func test_solo_only_a_rider_on_the_vessel_is_aboard() -> void:
	var crossing := _raft()
	assert_true(crossing.lightning.is_aboard(1))
	crossing.tie(1)
	assert_true(crossing.lightning.is_aboard(1), "tied is aboard")
	assert_false(crossing.lightning.is_aboard(2))
	crossing.throw_in(1)
	assert_false(crossing.lightning.is_aboard(1), "in the water")


func test_solo_it_is_active_only_around_the_blow() -> void:
	var crossing := _raft()
	var lightning := crossing.lightning
	var hit: float = crossing.plan.squall_hit_s()
	var lead: float = lightning.weather.warning_lead_s
	crossing.elapsed_s = hit - lead - 0.5
	assert_false(lightning.is_active(), "before the tell")
	crossing.elapsed_s = hit - lead
	assert_true(lightning.is_active(), "a tell early")
	crossing.elapsed_s = hit + crossing.tuning.squall_blow_s - lead
	assert_false(lightning.is_active(), "and ended a tell early")
	crossing.elapsed_s = hit
	crossing.finished = true
	assert_false(lightning.is_active(), "nothing once landed")


func test_solo_a_mast_never_struck_has_nothing_to_show() -> void:
	var crossing := _raft()
	crossing.lightning.fell.emit(crossing.session().to_local(crossing.deck_center()) + Vector2(96.0, 0.0), 1)
	assert_eq(crossing.lightning.since_struck_s(), -1.0, "a bolt in the water is not a strike")
	assert_false(crossing.lightning.mast_burns())
	assert_false(crossing.lightning.mast_smokes())
	assert_false(crossing.lightning.sail_is_ash())


func test_solo_a_burnt_sail_is_ash_only_after_it_has_burnt() -> void:
	var crossing := _raft()
	var tuning := LightningTuning.standard()
	_strike_mast(crossing)
	assert_true(crossing.lightning.mast_burns())
	assert_false(crossing.lightning.sail_is_ash(), "still alight")
	crossing.elapsed_s += tuning.sea_fire_s + 0.1
	assert_true(crossing.lightning.sail_is_ash())
	assert_true(crossing.lightning.mast_smokes())
	crossing.elapsed_s += tuning.sea_smoke_s
	assert_false(crossing.lightning.mast_smokes(), "it goes out")
	assert_true(crossing.lightning.sail_is_ash(), "the rags stay")


func test_solo_a_furled_sail_smokes_from_the_strike_and_is_no_ash() -> void:
	var crossing := _raft()
	var tuning := LightningTuning.standard()
	crossing.sail.toggle(crossing)
	_strike_mast(crossing)
	assert_true(crossing.lightning.mast_smokes(), "at once")
	assert_false(crossing.lightning.sail_is_ash())
	crossing.elapsed_s += tuning.sea_smoke_s + 0.1
	assert_false(crossing.lightning.mast_smokes())
