extends GutTest
## danger-music at sea, with exactly 1 rider (specs/danger-music "A real threat starts the danger
## stem": the shark near the raft): a warned fin is the threat until it is shooed or its strike is
## behind, read from the crossing state every peer holds.

var crossing: Crossing
var music: DangerMusic
var tuning: DangerMusicTuning
var levels: Dictionary[StringName, float] = {}


func before_each() -> void:
	AudioManager.stop_loops()
	crossing = CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(20.0, CrossingBeat.Kind.SHARK_PASS)])
	music = DangerMusic.new()
	music.audio = self
	crossing.session().add_child(music)
	music.set_process(false)
	music.bind(crossing.session(), 1)
	# 2026-12-23, change otra-conga: two tunes by turns, and the dice say which begins.
	music.begin_with(0)
	tuning = music.tuning


func after_each() -> void:
	AudioManager.stop_loops()


# Stands in for AudioManager: keeps what was asked.
func set_music_level(id: StringName, level: float) -> void:
	levels[id] = level


func _run(seconds: float) -> void:
	for i: int in roundi(seconds * 10.0):
		CrossingRig.run(crossing, 0.1)
		music.step(0.1)


func test_a_warned_fin_is_the_threat_until_its_strike_is_behind() -> void:
	_run(1.0)
	assert_false(music.threat_now(), "open sea")
	assert_eq(levels.get(tuning.danger_id, 0.0), 0.0)
	_run(20.0 - crossing.tuning.shark_lead_s)
	assert_true(crossing.fins.has(0), "the fin is warned")
	assert_true(music.threat_now())
	_run(1.0)
	assert_true(music.in_danger())
	assert_eq(levels[tuning.danger_id], tuning.danger_level)
	_run(crossing.tuning.shark_lead_s + tuning.shark_linger_s + 0.5)
	assert_false(music.threat_now(), "the pass is behind")
	assert_true(music.in_danger(), "the stem holds for a while")
	# 2026-12-27, change con-otra-melodia: at sea it holds for `sea_calm_after_s`, and it held for `calm_after_s` as on an island.
	_run(tuning.sea_calm_after_s + 0.5)
	assert_false(music.in_danger())
	assert_eq(levels[tuning.danger_id], 0.0)


func test_a_shooed_fin_is_no_threat() -> void:
	_run(20.0 - crossing.tuning.shark_lead_s + 0.5)
	assert_true(DangerMusic.shark_near(crossing, tuning))
	assert_true(crossing.shoo_shark(0))
	assert_false(DangerMusic.shark_near(crossing, tuning))
	assert_false(music.threat_now())


# 2026-12-27, change con-otra-melodia: with no cutter about, that is: one has the march (test_con_otra_melodia_solo.gd).
func test_no_patrol_layer_at_sea() -> void:
	_run(1.0)
	assert_eq(music.patrol_raw(), 0.0)
	assert_eq(levels.get(tuning.patrol_id, 0.0), 0.0)
