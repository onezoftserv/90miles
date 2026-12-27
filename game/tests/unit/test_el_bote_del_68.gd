extends GutTest
## el-bote-del-68 (crossing "The fisherman's boat"; audio "The fisherman's diesel"), with exactly 1
## player, offline: his boat comes from the west before his beat, holds ahead with his line on the
## vessel, lets go when his page says so and leaves east; his motor is heard from his side; the same
## crossing without him shows and plays nothing.

const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const P := FishermanTow.Phase
const AT_S: float = 30.0
const MOTOR: StringName = RunSounds.FISHERMAN_MOTOR

var tuning: EstrechoTuning = EstrechoTuning.standard()
var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _crossing(with_him: bool = true) -> Crossing:
	var beats: Array[RefCounted] = []
	if with_him:
		beats.append(CrossingRig.beat(AT_S, CrossingBeat.Kind.FISHERMAN))
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, beats)
	crossing.set_physics_process(false)
	return crossing


static func _look(crossing: Crossing) -> CrossingFishermanLook:
	for child: Node in crossing.get_children():
		if child is CrossingFishermanLook:
			return child as CrossingFishermanLook
	return null


# The crossing's clock at `at_s`, and the look stepped there.
static func _at(crossing: Crossing, look: CrossingFishermanLook, at_s: float) -> void:
	crossing.elapsed_s = at_s
	look.step()


func test_he_comes_tows_lets_go_with_his_page_and_leaves() -> void:
	var let_go: float = tuning.fisherman_let_go_s()
	assert_eq(FishermanTow.phase_at(AT_S - tuning.fisherman_lead_s - 0.1, AT_S, tuning), P.NONE)
	assert_eq(FishermanTow.phase_at(AT_S - 0.1, AT_S, tuning), P.COMING)
	assert_eq(FishermanTow.phase_at(AT_S, AT_S, tuning), P.TOWING)
	assert_eq(FishermanTow.phase_at(AT_S + let_go + 0.1, AT_S, tuning), P.LEAVING)
	assert_eq(FishermanTow.phase_at(AT_S + let_go + tuning.fisherman_leave_s, AT_S, tuning), P.NONE)
	assert_eq(tuning.fisherman_line(let_go - 0.1, "es"), tuning.fisherman_pages[0], "his line thrown")
	assert_eq(tuning.fisherman_line(let_go + 0.1, "es"), tuning.fisherman_pages[tuning.fisherman_pages.size() - 2], "he lets go")
	assert_lte(let_go + tuning.fisherman_leave_s, tuning.extra_s - tuning.tow_s(), "gone by the reef line")


func test_solo_his_boat_crosses_the_sea_from_west_to_east() -> void:
	var crossing := _crossing()
	var look := _look(crossing)
	assert_not_null(look)
	if look == null:
		return
	var sea: Rect2 = crossing.sea_rect()
	_at(crossing, look, 5.0)
	assert_false(look.hull.visible, "not here yet")
	_at(crossing, look, AT_S - tuning.fisherman_lead_s + 0.01)
	assert_true(look.hull.visible)
	# por-donde-viene-la-ola: the picture's edge, not the sea's own, which lies well inside it.
	assert_almost_eq(look.hull_rect().end.x, CrossingArt.picture(crossing).position.x, 2.0, "from the west edge")
	assert_eq(look.rope_points().size(), 0, "no line yet")
	_at(crossing, look, AT_S + 1.0)
	var rect: Rect2 = look.hull_rect()
	assert_true(sea.encloses(rect), "wholly on the sea")
	assert_false(rect.intersects(crossing.deck_rect()), "clear of the deck")
	assert_lt(rect.end.y, crossing.deck_rect().position.y, "ahead of it")
	var rope: PackedVector2Array = look.rope_points()
	assert_gt(rope.size(), 2, "his line is on")
	assert_true(rect.has_point(rope[0]), "from his stern")
	assert_true(crossing.deck_rect().has_point(rope[rope.size() - 1]), "to the raft")
	_at(crossing, look, AT_S + tuning.fisherman_let_go_s() + tuning.fisherman_leave_s * 0.9)
	assert_eq(look.rope_points().size(), 0, "let go")
	assert_gt(look.hull_rect().position.x, rect.position.x, "off to the east")
	_at(crossing, look, AT_S + tuning.fisherman_let_go_s() + tuning.fisherman_leave_s - 0.01)
	assert_almost_eq(look.hull_rect().position.x, CrossingArt.picture(crossing).end.x, 2.0, "and out over the east edge")
	_at(crossing, look, AT_S + 20.0)
	assert_false(look.hull.visible, "gone")


func test_solo_his_diesel_is_heard_from_his_side_and_only_with_him() -> void:
	var crossing := _crossing()
	var recorder: Node = MANAGER_SCRIPT.new()
	add_child_autofree(recorder)
	var sounds := RunSounds.new()
	sounds.audio = recorder
	add_child_autofree(sounds)
	sounds.bind(crossing.get_parent() as CoopSession, CoopSession.HOST_ID)
	crossing.elapsed_s = 5.0
	sounds.step(0.1)
	assert_lte(float(recorder.call(&"loop_target", MOTOR)), 0.0, "silent before him")
	crossing.elapsed_s = AT_S - tuning.fisherman_lead_s * 0.8
	sounds.step(0.1)
	var far: float = recorder.call(&"loop_target", MOTOR)
	assert_gt(far, 0.0, "heard coming")
	assert_lt(float(recorder.call(&"loop_pan", MOTOR)), 0.0, "from the west")
	crossing.elapsed_s = AT_S + 1.0
	sounds.step(0.1)
	assert_gt(float(recorder.call(&"loop_target", MOTOR)), far, "louder alongside")
	assert_lte(float(recorder.call(&"loop_target", &"patrol_motor")), 0.0, "never the patrol's motor")
	crossing.elapsed_s = AT_S + tuning.fisherman_let_go_s() + tuning.fisherman_leave_s * 0.5
	sounds.step(0.1)
	assert_gt(float(recorder.call(&"loop_pan", MOTOR)), 0.0, "away to the east")
	crossing.elapsed_s = AT_S + 20.0
	sounds.step(0.1)
	assert_eq(float(recorder.call(&"loop_target", MOTOR)), 0.0, "and gone")


func test_a_crossing_without_him_shows_and_plays_nothing() -> void:
	var crossing := _crossing(false)
	var look := _look(crossing)
	_at(crossing, look, AT_S + 1.0)
	assert_false(look.hull.visible)
	assert_eq(FishermanTow.motor_level(crossing, bank), 0.0)
	assert_eq(FishermanTow.motor_level(null, bank), 0.0, "nor ashore")
	assert_eq(crossing.integrity.value, 100.0)
