extends GutTest
## el-rayo-en-el-palo (crossing "Lightning at sea"), with exactly 1 player, offline, on hand-written
## plans unless a test says two riders: a squall at sea brings its lightning; a bolt goes for the mast
## of a sail left set, burns it and strikes whoever stands by it and is not low; with the sail down, or
## none, every bolt falls in the water and hurts nobody.

const K := CrossingBeat.Kind
const S := CrossingSail.State
const VELA: Array[StringName] = [&"raft_vela"]

var marks: Array[Vector2] = []
var falls: Array[Vector2] = []
var fell_at: Array[float] = []


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	marks.clear()
	falls.clear()
	fell_at.clear()


func after_each() -> void:
	WeatherManager.stop()
	LightningKeeper.enabled = true


func _raft(sail: bool, players: int = 1, squall: bool = true) -> Crossing:
	var beats: Array[RefCounted] = []
	if squall:
		beats = [CrossingRig.beat(10.0, K.SQUALL_WARN), CrossingRig.beat(20.0, K.SQUALL)]
	var none: Array[StringName] = []
	var crossing := CrossingRig.make(self, &"raft", players, 100.0, 90.0, beats, VELA if sail else none)
	crossing.lightning.marked.connect(func(point: Vector2, _strike: int) -> void: marks.append(point))
	crossing.lightning.fell.connect(func(point: Vector2, _strike: int) -> void:
		falls.append(point)
		fell_at.append(crossing.elapsed_s))
	return crossing


func _mast(crossing: Crossing) -> Vector2:
	return crossing.session().to_local(crossing.sail.mast.global_position)


# Runs until the first bolt has just fallen, `body` kept where it is told on every step.
func _to_first_fall(crossing: Crossing, body: PlayerBody, at: Vector2, crouch: bool = false) -> void:
	for i: int in 400:
		if not falls.is_empty():
			return
		body.intent = MoveIntent.create(Vector2.ZERO, false, crouch, false)
		body.global_position = at
		crossing.advance(CrossingRig.STEP_S)


func test_solo_a_squall_brings_bolts_that_fall_in_the_water_round_a_raft_with_no_sail() -> void:
	var crossing := _raft(false)
	crossing.tie(1)
	var health: float = crossing.body_of(1).meters.health
	CrossingRig.run(crossing, 18.0)
	assert_eq(marks.size(), 0, "nothing before the tell")
	CrossingRig.run(crossing, 20.0)
	assert_between(falls.size(), 3, 5, "a strike about every 5 s of the 15 s blow")
	assert_eq(falls.size(), marks.size(), "every mark falls")
	assert_almost_eq(fell_at[0], 20.0, 0.15, "the first falls with the blow")
	assert_lt(fell_at[-1], 35.01, "none after it")
	var centre: Vector2 = crossing.session().to_local(crossing.deck_center())
	for point: Vector2 in falls:
		assert_between(point.distance_to(centre) / 16.0, 3.9, 7.1)
	assert_eq(crossing.lightning.hits, 0)
	assert_eq(crossing.integrity.value, 70.0, "only the squall's 30")
	assert_eq(crossing.body_of(1).meters.health, health)
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")


func test_no_squall_no_lightning() -> void:
	var crossing := _raft(true, 1, false)
	CrossingRig.run(crossing, 60.0)
	assert_eq(marks.size(), 0)


func test_solo_a_sail_left_set_draws_the_first_bolt_and_burns_once() -> void:
	var crossing := _raft(true)
	var body := crossing.body_of(1)
	_to_first_fall(crossing, body, crossing.sail.mast.global_position)
	assert_eq(marks[0], _mast(crossing), "the mark warns at the mast")
	assert_eq(crossing.sail.state, S.RIPPED)
	assert_eq(crossing.lightning.hits, 1, "standing at the mast")
	crossing.tie(1)
	CrossingRig.run(crossing, 1.0)
	assert_eq(crossing.integrity.value, 60.0, "the squall's 30 and one rip of 10, not two")
	CrossingRig.run(crossing, 20.0)
	assert_eq(crossing.lightning.hits, 1)
	for index: int in range(1, falls.size()):
		assert_ne(falls[index], _mast(crossing), "with the sail gone the rest fall in the water")


func test_solo_the_harm_is_the_storm_keys_and_named() -> void:
	var crossing := _raft(true)
	var body := crossing.body_of(1)
	body.meters.health = 15.0
	_to_first_fall(crossing, body, crossing.sail.mast.global_position)
	assert_eq(body.meters.health, 0.0, "20 health")
	assert_eq(body.meters._last_harm, DeathCause.LIGHTNING)


func test_solo_low_or_away_from_the_mast_is_safe() -> void:
	var low := _raft(true)
	_to_first_fall(low, low.body_of(1), low.sail.mast.global_position, true)
	assert_eq(low.lightning.hits, 0, "crouched at the mast")
	falls.clear()
	var away := _raft(true)
	var deck := away.deck_rect()
	_to_first_fall(away, away.body_of(1), Vector2(deck.end.x - 2.0, deck.position.y + 4.0))
	assert_eq(away.lightning.hits, 0, "at the deck's edge")


func test_solo_a_lowered_sail_is_left_alone_and_one_raised_in_the_blow_is_not() -> void:
	var crossing := _raft(true)
	CrossingRig.run(crossing, 9.0)
	crossing.sail.toggle(crossing)
	crossing.tie(1)
	CrossingRig.run(crossing, 13.0)
	assert_eq(crossing.sail.state, S.FURLED)
	assert_eq(falls.size(), 1)
	assert_ne(falls[0], _mast(crossing))
	crossing.sail.toggle(crossing)
	CrossingRig.run(crossing, 9.0)
	assert_true(falls.has(_mast(crossing)), "raised again with the blow still on: the next one finds it")
	assert_eq(crossing.sail.state, S.RIPPED)


func test_two_riders_only_the_one_by_the_mast_is_struck() -> void:
	var crossing := _raft(true, 2)
	var deck := crossing.deck_rect()
	crossing.body_of(2).global_position = Vector2(deck.position.x + 2.0, deck.position.y + 4.0)
	var health: float = crossing.body_of(2).meters.health
	_to_first_fall(crossing, crossing.body_of(1), crossing.sail.mast.global_position)
	assert_eq(crossing.lightning.hits, 1)
	assert_eq(crossing.body_of(2).meters.health, health)


func test_solo_the_rider_says_the_line_once_a_crossing() -> void:
	var crossing := _raft(false)
	var watch := LightningWatch.new()
	add_child_autofree(watch)
	watch.bind(crossing.session(), 1, null)
	watch.step()
	crossing.tie(1)
	CrossingRig.run(crossing, 38.0)
	assert_eq(watch.said, 1)


func test_solo_a_rider_in_the_water_is_not_told_to_get_down() -> void:
	var crossing := _raft(false)
	var watch := LightningWatch.new()
	add_child_autofree(watch)
	watch.bind(crossing.session(), 1, null)
	watch.step()
	crossing.throw_in(1)
	crossing.lightning.fell.emit(crossing.session().to_local(crossing.deck_center()), 1)
	assert_eq(watch.said, 0)


func test_the_same_run_draws_the_same_bolts() -> void:
	var first := _raft(false)
	first.tie(1)
	CrossingRig.run(first, 38.0)
	var kept: Array[Vector2] = falls.duplicate()
	falls.clear()
	var second := _raft(false)
	second.tie(1)
	CrossingRig.run(second, 38.0)
	assert_eq(falls, kept)


# la-ola-manda: a bolt in the water strikes nobody, so nobody is told to get down; the lesson waits for the mast.
func test_solo_a_bolt_in_the_water_gives_no_order_and_one_on_the_mast_does() -> void:
	var crossing := _raft(true)
	var watch := LightningWatch.new()
	add_child_autofree(watch)
	watch.bind(crossing.session(), 1, null)
	watch.step()
	var beside: Vector2 = crossing.session().body(1).position + Vector2(64.0, 0.0)
	assert_false(crossing.lightning.is_mast(beside))
	var water: Array[String] = [watch.tuning.water_line("es")]
	var in_english: Array[String] = [watch.tuning.water_line("en")]
	for line: DialogueLineData in OtrosOjos.ways().pool(&"rayo_al_agua"):
		water.append(line.text_es)
		in_english.append(line.text_en)
	assert_eq(water.size(), 3, "three ways")
	for i: int in water.size():
		assert_false(water[i].to_lower().contains("piso"), "no order: %s" % water[i])
		assert_false(in_english[i].to_lower().contains("get down"), "no order: %s" % in_english[i])
	crossing.lightning.fell.emit(beside, 1)
	assert_has(water, watch.last_line)
	crossing.lightning.fell.emit(beside, 2)
	assert_eq(watch.said, 1, "a sight once a crossing")
	crossing.lightning.fell.emit(_mast(crossing), 3)
	assert_eq(watch.said, 2)
	assert_does_not_have(water, watch.last_line, "the mast is another matter: get down")
	crossing.lightning.fell.emit(beside, 4)
	assert_eq(watch.said, 2, "and that is the last word")
