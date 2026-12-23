extends GutTest
## el-palo-arde (art-pass "What a bolt leaves at sea"; audio "The sail is heard"), with exactly 1 player,
## offline, on hand-written plans: a struck sail burns, smokes and is left black, the blow alone leaves
## rags, a sail lowered in time is spared, a bolt in the water throws up a burst that goes; and what is
## heard of each.

const K := CrossingBeat.Kind
const S := CrossingSail.State
const VELA: Array[StringName] = [&"raft_vela"]

var heard: Array[StringName] = []
var falls: int = 0


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	AudioManager.reset_guard()
	heard.clear()
	falls = 0
	AudioManager.sfx_placed.connect(_on_placed)


func after_each() -> void:
	AudioManager.sfx_placed.disconnect(_on_placed)
	WeatherManager.stop()


func _on_placed(id: StringName, _db_offset: float, _pan: float, _pitch: float) -> void:
	heard.append(id)


func _raft(sail: bool = true) -> Crossing:
	var beats: Array[RefCounted] = [CrossingRig.beat(5.0, K.SQUALL_WARN), CrossingRig.beat(10.0, K.SQUALL)]
	var none: Array[StringName] = []
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, beats, VELA if sail else none)
	crossing.tie(1)
	crossing.lightning.fell.connect(func(_point: Vector2, _strike: int) -> void: falls += 1)
	return crossing


func _look(crossing: Crossing) -> CrossingStrikeLook:
	var look := crossing.get_node(^"Strikes") as CrossingStrikeLook
	look.set_process(false)
	look.step(0.0)
	return look


# Steps the crossing until the first bolt has fallen, or `limit_s` has gone.
func _to_first_fall(crossing: Crossing, limit_s: float = 20.0) -> void:
	for i: int in ceili(limit_s / CrossingRig.STEP_S):
		if falls > 0:
			return
		crossing.advance(CrossingRig.STEP_S)


func test_solo_a_struck_sail_burns_smokes_and_is_left_black() -> void:
	var crossing := _raft()
	var look := _look(crossing)
	assert_eq(look.fire_frame(), -1, "no fire before the squall")
	_to_first_fall(crossing)
	assert_eq(crossing.sail.state, S.RIPPED)
	assert_between(look.fire_frame(), 0, CrossingStrikeLook.FLAMES - 1, "flames at once")
	look.step(0.0)
	assert_true(look._smoke.feeding and look._smoke.tone == SmokeColumn.Tone.DARK, "their smoke over them")
	assert_eq(crossing.sail.mast.look(), &"ripped", "the rags under the flames")
	var tuning := LightningTuning.standard()
	CrossingRig.run(crossing, tuning.sea_fire_s - 0.5)
	assert_true(crossing.lightning.mast_burns(), "to the end of its seconds")
	CrossingRig.run(crossing, 1.0)
	assert_gte(look.fire_frame(), CrossingStrikeLook.FLAMES, "then smoke")
	assert_eq(crossing.sail.mast.look(), &"burnt", "over black rags")
	assert_not_null(PropLook.frame_of(SailPoint.ART, &"burnt"))
	CrossingRig.run(crossing, tuning.sea_smoke_s)
	assert_eq(look.fire_frame(), -1, "and it goes out")
	look.step(0.0)
	assert_false(look._smoke.feeding, "its last smoke climbs out")
	assert_eq(crossing.sail.mast.look(), &"burnt", "the rags stay")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")


func test_solo_the_blow_alone_leaves_rags() -> void:
	LightningKeeper.enabled = false
	var crossing := _raft()
	CrossingRig.run(crossing, 20.0)
	LightningKeeper.enabled = true
	assert_eq(falls, 0)
	assert_eq(crossing.sail.state, S.RIPPED)
	assert_eq(crossing.sail.mast.look(), &"ripped")
	assert_eq(_look(crossing).fire_frame(), -1)


func test_solo_a_sail_lowered_in_time_only_smokes() -> void:
	var crossing := _raft()
	var look := _look(crossing)
	crossing.sail.toggle(crossing)
	crossing.lightning.fell.emit(crossing.session().to_local(crossing.sail.mast.global_position), 1)
	assert_false(crossing.lightning.mast_burns())
	assert_gte(look.fire_frame(), CrossingStrikeLook.FLAMES, "smoke, no flame")
	assert_eq(crossing.sail.mast.look(), &"furled")


func test_solo_a_bolt_in_the_sea_leaves_a_burst_that_goes() -> void:
	var crossing := _raft(false)
	var look := _look(crossing)
	_to_first_fall(crossing)
	assert_eq(look.falls.size(), 1)
	assert_eq(look.fire_frame(), -1, "no mast, no fire")
	look.step(0.5)
	assert_eq(look.falls.size(), 1, "still falling back")
	look.step(0.5)
	assert_eq(look.falls.size(), 0, "gone within a second")


func test_solo_what_is_heard_of_the_sail() -> void:
	var crossing := _raft()
	var reader := WorldSounds.new()
	reader.set_process(false)
	add_child_autofree(reader)
	reader.bind(crossing.session(), CoopSession.HOST_ID)
	assert_false(heard.has(&"sail_cloth"), "the first sight only seeds")
	for times: int in 2:
		crossing.sail.toggle(crossing)
		AudioManager.reset_guard()
		reader.step(0.1)
	assert_eq(heard.count(&"sail_cloth"), 2, "furled and set again")
	for i: int in 250:
		crossing.advance(CrossingRig.STEP_S)
		AudioManager.reset_guard()
		reader.step(CrossingRig.STEP_S)
	assert_eq(heard.count(&"sail_rip"), 1, "torn once")
	var crackles: int = heard.count(&"smoke_crackle")
	assert_between(crackles, 5, 8, "the fire crackles about every second of its seven")
	assert_gt(heard.count(&"big_splash"), 0, "the later bolts fall in the sea")
	assert_eq(heard.count(&"sail_cloth"), 2)
