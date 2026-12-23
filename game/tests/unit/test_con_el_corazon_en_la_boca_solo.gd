extends GutTest
## con-el-corazon-en-la-boca (audio "A heart beats as life runs out", "A loss that goes on is not an
## alarm clock", "Ánimo is heard") with exactly 1 player, offline: a MetersHud bound to one body's meters and stepped by
## hand, on the clock of the test; then the same in a run started from the shell, with the alarms that speak of the same
## Salud; and once with a friend to watch, in one session and no network. Sound only.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const HURT: HurtCueTuning = preload("res://resources/hurt_cue_tuning.tres")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const S := DataEnums.Status
const TILE: float = 16.0
const STEP_S: float = 0.05
const NEVER: float = -INF

var settings_path: String = UserTmp.path("test_con_el_corazon_en_la_boca_solo.cfg")
var now_s: float = 0.0
var hud: MetersHud
var meters: SurvivalMeters
var alarms: AlarmSounds
# Each beat: [when, how loud, Salud then]; and each sound there was: [when, id].
var beats: Array[Array] = []
var sounds: Array[Array] = []
var cued: Array[StringName] = []
var _clock: Callable


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	HurtCues.reduce_flashes = false
	now_s = 0.0
	alarms = null
	_clock = AudioManager.clock
	AudioManager.clock = func() -> float: return now_s
	AudioManager.reset_guard()
	AudioManager.sfx_played.connect(_on_played)
	for list: Array in [beats, sounds, cued]:
		list.clear()


func after_each() -> void:
	AudioManager.sfx_played.disconnect(_on_played)
	AudioManager.clock = _clock
	AudioManager.reset_guard()
	AudioManager.stop_loops()
	HurtCues.reduce_flashes = false
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _on_played(id: StringName) -> void:
	sounds.append([now_s, id])


func _follow(shown: MetersHud) -> void:
	hud = shown
	hud.set_process(false)
	hud.heart_beat.connect(func(db: float) -> void: beats.append([now_s, db, hud.shown().health]))
	hud.hurt_cued.connect(func(id: StringName) -> void: cued.append(id))


func _start(health: float = 100.0) -> void:
	_follow(HUD_SCENE.instantiate() as MetersHud)
	add_child_autofree(hud)
	hud.set_process(false)
	meters = _meters(health)
	hud.bind(meters)
	hud.step(STEP_S)


func _meters(health: float) -> SurvivalMeters:
	var made := SurvivalMeters.new()
	add_child_autofree(made)
	made.health = health
	return made


# `seconds` of the world, as the HUD draws them; `tick` false holds the body as it is.
func _live(seconds: float, tick: bool = false, context: MeterContext = MeterContext.new()) -> void:
	for i: int in roundi(seconds / STEP_S):
		now_s += STEP_S / Engine.time_scale
		if tick:
			meters.tick(STEP_S, context)
		if alarms != null:
			alarms.step(STEP_S)
		hud.step(STEP_S)


# Salud goes down by `per_s` for `seconds`.
func _drain(per_s: float, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		meters.health -= per_s * STEP_S
		_live(STEP_S)


func _louder(a: Array, b: Array) -> bool:
	return float(b[1]) >= float(a[1])


# When the drain's own cue was heard: it is the sound of the heart, so all of them but the beats.
func _cues() -> Array[float]:
	var times: Array[float] = []
	for sound: Array in sounds:
		if sound[1] == HURT.heart_id and not beats.any(func(beat: Array) -> bool: return beat[0] == sound[0]):
			times.append(sound[0])
	return times


# Hurt to 20 Salud at once, and the soft beats for it.
func _hurt_and_safe() -> void:
	_start(60.0)
	_live(2.0)
	beats.clear()
	meters.harm(40.0, &"reef_shark")
	while beats.size() < HURT.heart_rest_beats and now_s < 60.0:
		_live(STEP_S)
	assert_eq(beats.size(), HURT.heart_rest_beats)


# --- the data -------------------------------------------------------------------------------------

func test_the_numbers_of_the_heart_hold_and_a_wrong_one_is_told() -> void:
	assert_eq(HURT.problems(), PackedStringArray())
	assert_lt(HURT.heart_far_db, HURT.heart_db.x, "far from the end it is softer")
	assert_lt(HURT.heart_db.x, HURT.heart_db.y, "and louder the nearer it is")
	assert_lte(HURT.heart_db.y, 0.0, "never over the cue of the drain itself")
	var wrong := HURT.duplicate() as HurtCueTuning
	wrong.heart_id = &"no_such_heart"
	wrong.heart_far_breaths = 0
	wrong.heart_rearm_above = 1.0
	assert_eq(wrong.problems().size(), 3)


# --- life running out -----------------------------------------------------------------------------

func test_solo_thirst_takes_a_player_from_45_to_nothing_and_the_heart_tells_it() -> void:
	_start(45.0)
	meters.thirst = 0.0
	while meters.health > 0.0 and now_s < 60.0:
		_live(STEP_S, true)
	assert_between(now_s, 20.0, 26.0, "it takes some seconds")
	assert_between(beats.size(), 6, 12, "beats: %s" % [beats])
	var near: Array[Array] = beats.filter(func(beat: Array) -> bool: return beat[2] <= HURT.brink_at)
	var far: Array[Array] = beats.filter(func(beat: Array) -> bool: return beat[2] > HURT.brink_at)
	assert_gt(near.size(), far.size(), "faster near the end")
	assert_gt(far.size(), 1, "and it began before the alarm")
	for beat: Array in far:
		assert_eq(beat[1], HURT.heart_far_db)
	for i: int in range(1, far.size()):
		assert_almost_eq(float(far[i][0]) - float(far[i - 1][0]), HURT.heart_far_breaths * HURT.brink_breath_s, STEP_S * 1.5, "far from it, not at every breath")
	for i: int in range(1, near.size()):
		assert_true(_louder(near[i - 1], near[i]), "louder and louder")
		assert_almost_eq(float(near[i][0]) - float(near[i - 1][0]), HURT.brink_breath_s, STEP_S * 1.5, "one a breath of the edge")
	assert_between(float(near[0][1]), HURT.heart_db.x, HURT.heart_db.y)
	assert_gt(float(near.back()[1]), HURT.heart_db.y - 1.0, "as loud as it gets")
	var after: int = beats.size()
	_live(20.0, true)
	assert_eq(beats.size(), after, "and nothing once they are down")


func test_solo_the_heart_keeps_off_the_cue_of_the_drain() -> void:
	_start(38.0)
	meters.thirst = 0.0
	_live(12.0, true)
	assert_eq(sounds[0][1], &"hurt_drain", "the drain is heard as it begins")
	assert_gt(beats.size(), 0)
	assert_gte(float(beats[0][0]) - float(sounds[0][0]), HURT.heart_after_s)
	assert_eq(sounds.size(), 1 + beats.size(), "and never again on top of the heart: %s" % [sounds])


func test_solo_in_and_out_of_the_storm_at_the_end_is_the_heart_and_no_cue_out_of_step() -> void:
	_start(20.0)
	_drain(0.5, 24.0)
	var there: int = beats.size()
	assert_gt(there, 3, "near the end: %s" % [beats])
	assert_eq(_cues().size(), 1, "as it began, and that is over %s s ago" % HURT.drain_sound_gap_s)
	assert_gt(now_s - _cues()[0], HURT.drain_sound_gap_s)
	for i: int in 3:
		_live(HURT.glow_linger_s + 0.5)
		_drain(0.5, 4.0)
		assert_gt(beats.size(), there, "the heart tells it")
		there = beats.size()
	assert_eq(_cues().size(), 1, "and the same sound at full voice does not come as well: %s" % [sounds])


func test_solo_what_begins_after_the_soft_beats_is_told_all_the_same() -> void:
	# Out into the hurricane two seconds after the last of them, and in the very moment of it.
	for wait_s: float in [2.0, 0.2]:
		_hurt_and_safe()
		var last_s: float = beats.back()[0]
		_live(wait_s)
		sounds.clear()
		var began_s: float = now_s
		_drain(0.5, 5.0)
		assert_eq(_cues().size(), 1, "%s s after: %s" % [wait_s, sounds])
		if not _cues().is_empty():
			var due_s: float = maxf(began_s, last_s + HURT.heart_after_s)
			assert_between(_cues()[0], due_s - 0.001, due_s + STEP_S * 2.0, "as it begins, and not on top of a beat")


func test_solo_a_slower_drain_after_the_heart_is_told_by_its_cue() -> void:
	_start(45.0)
	meters.thirst = 0.0
	_live(12.5, true)
	assert_gt(beats.size(), 2)
	# They drink, and walk out into the storm: that takes the rest in forty seconds, which is no heart's.
	meters.thirst = 60.0
	_live(3.0)
	for list: Array in [beats, sounds]:
		list.clear()
	var began_s: float = now_s
	_drain(0.5, 8.0)
	assert_eq(beats.size(), 0, "%s Salud" % meters.health)
	assert_eq(_cues().size(), 1, "%s" % [sounds])
	if not _cues().is_empty():
		assert_between(_cues()[0] - began_s, 0.0, MeterTrend.WINDOW_S + STEP_S * 2.0, "once it is plain that the heart will not")


func test_solo_a_drain_that_is_over_is_not_told_late() -> void:
	_hurt_and_safe()
	sounds.clear()
	_drain(0.5, STEP_S * 2.0)
	_live(20.0)
	assert_eq(_cues().size(), 0, "a drop, and the beat was still in the ear: %s" % [sounds])
	# Out again in the storm near the end, and a blow lays them low before it is plain who tells of it.
	_start(20.0)
	for list: Array in [beats, sounds]:
		list.clear()
	_drain(0.5, 17.0)
	assert_gt(beats.size(), 0)
	_live(HURT.glow_linger_s + 0.5)
	_drain(0.5, 2.3)
	meters.health = 0.0
	meters.downed = true
	_live(10.0)
	assert_eq(_cues().size(), 1, "the first, and none from the ground: %s" % [sounds])


func test_solo_a_storm_that_kills_slowly_is_heard_only_at_the_end() -> void:
	_start(60.0)
	var storm := MeterContext.new()
	storm.storm_harm_per_s = 0.5
	while meters.health > 0.0 and now_s < 200.0:
		_live(STEP_S, true, storm)
	assert_gt(now_s, 100.0, "two minutes of it")
	assert_between(beats.size(), HURT.heart_rest_beats + 6, HURT.heart_rest_beats + 16, "beats: %s" % [beats])
	for i: int in beats.size():
		if i < HURT.heart_rest_beats:
			assert_eq(beats[i][1], HURT.heart_rest_db, "soft, as the edge comes")
		else:
			assert_lte(float(beats[i][2]), 0.5 * HURT.heart_left_s + 0.5, "with the last seconds of it")


func test_solo_an_empty_stomach_and_a_wound_are_no_alarm_clock() -> void:
	_start(24.0)
	meters.hunger = 0.0
	# Two minutes of hunger: too slow to be the end.
	_live(60.0, true)
	assert_lte(beats.size(), HURT.heart_rest_beats, "hunger: %s" % [beats])
	_start(24.0)
	beats.clear()
	meters.set_status(S.BLEEDING, true)
	_live(100.0, true)
	assert_lt(meters.health, 16.0, "it bleeds")
	assert_lte(beats.size(), HURT.heart_rest_beats, "a wound: %s" % [beats])
	_start(6.0)
	beats.clear()
	meters.set_status(S.BLEEDING, true)
	_live(110.0, true)
	assert_eq(meters.health, meters.tuning.bleeding_floor, "down to where a wound stops")
	assert_lte(beats.size(), 16, "the last of a wound: %s" % [beats])


func test_solo_a_drink_in_time_stops_the_heart() -> void:
	_start(45.0)
	meters.thirst = 0.0
	_live(14.0, true)
	assert_lt(meters.health, HURT.brink_at)
	var there: int = beats.size()
	assert_gt(there, 2)
	meters.thirst = 60.0
	_live(HURT.glow_linger_s + STEP_S)
	there = beats.size()
	_live(60.0)
	assert_eq(beats.size(), there, "saved, and still as hurt as they were: %s" % [beats])


# --- hurt, and nothing that goes on ---------------------------------------------------------------

func test_solo_ten_minutes_hurt_are_three_soft_beats_and_silence() -> void:
	_start(60.0)
	_live(2.0)
	meters.harm(40.0, &"reef_shark")
	_live(600.0)
	assert_eq(meters.health, 20.0)
	assert_eq(beats.size(), HURT.heart_rest_beats, "%s" % [beats])
	for beat: Array in beats:
		assert_eq(beat[1], HURT.heart_rest_db)
	assert_gte(float(beats[0][0]) - 2.0, HURT.heart_rest_after_s, "after the blow and its alarm")
	assert_lt(float(beats.back()[0]) - 2.0, 12.0, "as the edge comes")
	# A little better and a little worse is no news; well again and hurt again is.
	for health: float in [28.0, 22.0]:
		meters.health = health
		_live(10.0)
	assert_eq(beats.size(), HURT.heart_rest_beats)
	meters.health = 60.0
	_live(2.0)
	meters.harm(40.0, &"reef_shark")
	_live(20.0)
	assert_eq(beats.size(), HURT.heart_rest_beats * 2)


func test_solo_blows_one_after_another_are_no_drain() -> void:
	_start(90.0)
	for i: int in 6:
		meters.harm(10.0, &"land_crab")
		_live(2.0)
	assert_eq(meters.health, 30.0)
	assert_eq(beats.size(), 0, "over the edge, and nothing takes the rest: %s" % [beats])


func test_solo_blows_on_an_empty_stomach_are_no_pace() -> void:
	_start(60.0)
	meters.hunger = 0.0
	_live(2.0, true)
	for i: int in 3:
		meters.harm(10.0, &"land_crab")
		_live(1.0, true)
	_live(8.0, true)
	assert_between(meters.health, 25.5, 29.9, "the edge is red, for something goes on taking it")
	assert_eq(beats.size(), 0, "hunger leaves them two minutes, whatever the crab took: %s" % [beats])


func test_solo_a_run_gone_on_with_hurt_says_nothing() -> void:
	_start(15.0)
	_live(30.0)
	assert_eq(beats.size(), 0, "they were hurt already")


func test_solo_nobody_who_is_down_or_dead_has_this_heart() -> void:
	for field: StringName in [&"downed", &"last_stand", &"dead"]:
		_start(18.0)
		beats.clear()
		meters.set(field, true)
		_drain(1.0, 10.0)
		assert_eq(beats.size(), 0, "%s: %s" % [field, beats])


func test_solo_the_heart_is_for_the_ears_whatever_the_eyes_asked_for() -> void:
	var told: Array[Array] = []
	for reduced: bool in [false, true]:
		HurtCues.reduce_flashes = reduced
		now_s = 0.0
		AudioManager.reset_guard()
		beats.clear()
		_start(45.0)
		meters.thirst = 0.0
		_live(24.0, true)
		told.append(beats.duplicate(true))
	assert_gt(told[0].size(), 5)
	assert_eq(told[0], told[1], "the same with fewer flashes")


func test_solo_a_night_that_goes_by_fast_does_not_make_it_pant() -> void:
	Engine.time_scale = 4.0
	_start(60.0)
	_live(8.0)
	meters.health = 20.0
	_live(80.0)
	assert_eq(beats.size(), HURT.heart_rest_beats)
	for i: int in range(1, beats.size()):
		assert_almost_eq(float(beats[i][0]) - float(beats[i - 1][0]), HURT.brink_breath_s, STEP_S, "a breath of the player's own time")


# --- in a run ------------------------------------------------------------------------------------

func _run_alone() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	var body: PlayerBody = shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	meters = body.meters
	_follow(shell.hud.meters)
	alarms = shell.hud.get_node("AlarmSounds") as AlarmSounds
	alarms.set_process(false)
	for node: Node in shell.hud.get_children():
		if node != alarms and node != hud and node.name.ends_with("Sounds"):
			node.set_process(false)
	_live(ALARMS.settle_s + 1.0)
	for list: Array in [beats, sounds, cued]:
		list.clear()


func test_solo_in_a_run_no_beat_falls_on_the_alarm() -> void:
	await _run_alone()
	meters.health = 45.0
	_live(3.0)
	sounds.clear()
	meters.thirst = 0.0
	while meters.health > 0.5 and now_s < 60.0:
		_live(STEP_S, true)
	var spoken: Array[Array] = sounds.filter(func(sound: Array) -> bool: return HURT.heart_waits_for.has(sound[1]))
	assert_eq(spoken.filter(func(sound: Array) -> bool: return sound[1] == &"health_low").size(), 1, "the alarm at 25: %s" % [sounds])
	assert_between(beats.size(), 6, 12, "%s" % [beats])
	for beat: Array in beats:
		for said: Array in spoken:
			var after: float = float(beat[0]) - float(said[0])
			assert_false(after >= 0.0 and after < HURT.heart_after_s - 0.001, "a beat %.2f s after %s" % [after, said[1]])
	meters.health = 0.0
	meters.tick(STEP_S, MeterContext.new())
	var there: int = beats.size()
	_live(10.0)
	assert_eq(beats.size(), there, "the last stand has a heart of its own")


func test_solo_a_beat_gives_way_to_each_thing_the_body_says() -> void:
	var body_says: Array[StringName] = [&"hurt_hit", &"hurt_big", &"thirst_low", ALARMS.health_id, ALARMS.hunger_id, ALARMS.tired_id, ALARMS.winded_id, ALARMS.sunstroke_id]
	body_says.append_array(ALARMS.status_ids.values())
	for id: StringName in body_says:
		assert_has(HURT.heart_waits_for, id)
	for id: StringName in HURT.heart_waits_for:
		_start(24.0)
		beats.clear()
		meters.thirst = 0.0
		while beats.size() < 2 and now_s < 600.0:
			_live(STEP_S, true)
		var last_s: float = beats.back()[0]
		_live(HURT.brink_breath_s - 0.3, true)
		AudioManager.play_sfx(id)
		_live(HURT.brink_breath_s + 0.4, true)
		assert_eq(beats.size(), 3, "%s: %s" % [id, beats])
		assert_almost_eq(float(beats.back()[0]) - last_s, HURT.brink_breath_s * 2.0, STEP_S * 1.5, "%s: one left out, and the next on time" % id)


# --- with a friend to watch ----------------------------------------------------------------------

func test_whoever_watches_a_friend_hears_the_heart_of_the_friend() -> void:
	_start(100.0)
	var friend: SurvivalMeters = _meters(20.0)
	hud.bind(friend)
	_live(20.0)
	assert_eq(beats.size(), 0, "how the friend is when first seen is no news")
	meters.thirst = 0.0
	meters.health = 20.0
	for i: int in roundi(8.0 / STEP_S):
		meters.tick(STEP_S, MeterContext.new())
		_live(STEP_S)
	assert_eq(beats.size(), 0, "their own is not on the screen")
	meters = friend
	friend.thirst = 0.0
	_live(8.0, true)
	assert_gt(beats.size(), 2, "the friend's is")


# --- Ánimo that comes back -----------------------------------------------------------------------

# Ánimo goes by `per_s` for `seconds`, as beside a fire.
func _climb(per_s: float, seconds: float) -> void:
	var rest := MeterContext.new()
	for i: int in roundi(seconds / STEP_S):
		meters.morale += per_s * STEP_S
		meters.tick(0.0, rest)
		_live(STEP_S)


func test_solo_a_slow_climb_into_a_better_tier_is_heard_once() -> void:
	_start()
	meters.morale = 40.0
	_climb(0.0, 1.0)
	assert_eq(meters.animo_tier, 1, "in the bajón")
	cued.clear()
	_climb(0.0667, 240.0)
	assert_eq(meters.animo_tier, 0, "and out of it")
	assert_eq(cued, [&"morale_up"] as Array[StringName])
	_climb(0.0667, 120.0)
	assert_eq(cued.size(), 1, "and what comes after is no news")


func test_solo_a_jump_out_of_it_is_heard_once_and_not_twice() -> void:
	_start()
	meters.morale = 50.0
	_climb(0.0, 1.0)
	meters.morale = 49.0
	_climb(0.0, 1.0)
	cued.clear()
	meters.morale = 60.0
	_climb(0.0, 1.0)
	assert_eq(meters.animo_tier, 0)
	assert_eq(cued, [&"morale_up"] as Array[StringName], "the jump's own")
	# A jump that stops short, and the fire does the rest a moment later.
	meters.morale = 49.0
	_climb(0.0, 90.0)
	cued.clear()
	meters.morale = 54.0
	_climb(0.0667, 40.0)
	assert_eq(meters.animo_tier, 0)
	assert_eq(cued, [&"morale_up"] as Array[StringName], "one for the two of them")


func test_solo_a_lift_that_another_sound_tells_counts_for_the_minute() -> void:
	for told: bool in [false, true]:
		_start()
		meters.morale = 49.0
		meters.hunger = 40.0
		_climb(0.0, 1.0)
		cued.clear()
		# A meal lifts the two of them and is heard as a meal; a hit at the ball game is told by the bat.
		hud.gains_told = func() -> bool: return told
		meters.morale += 5.0
		meters.hunger += 0.0 if told else 20.0
		_climb(0.0, 1.0)
		var heard: Array[StringName] = []
		if not told:
			heard.append(&"use_done")
		assert_eq(cued, heard)
		_climb(0.0667, 30.0)
		assert_eq(meters.animo_tier, 0, "over the line half a minute later")
		assert_eq(cued, heard, "the same good news")
		_climb(-1.0, 8.0)
		_climb(0.0, HURT.animo_up_gap_s)
		cued.clear()
		_climb(1.0, 8.0)
		assert_eq(cued, [&"morale_up"] as Array[StringName], "and after a minute it is news")


func test_solo_over_and_back_in_a_minute_is_one() -> void:
	_start()
	meters.morale = 49.0
	_climb(0.0, 1.0)
	cued.clear()
	_climb(1.0, 7.0)
	_climb(-1.0, 8.0)
	assert_eq(meters.animo_tier, 1, "back in it")
	_climb(1.0, 8.0)
	assert_eq(meters.animo_tier, 0)
	assert_eq(cued.count(&"morale_up"), 1, "%s" % [cued])
	_climb(-1.0, 8.0)
	_climb(0.0, HURT.animo_up_gap_s)
	_climb(1.0, 8.0)
	assert_eq(cued.count(&"morale_up"), 2, "a minute later it is news again")


func test_solo_nobody_cheers_from_the_ground() -> void:
	for field: StringName in [&"downed", &"last_stand", &"dead"]:
		_start()
		meters.morale = 49.0
		_climb(0.0, 1.0)
		cued.clear()
		meters.set(field, true)
		_climb(1.0, 10.0)
		assert_eq(cued.count(&"morale_up"), 0, String(field))


func test_solo_a_night_beside_a_fire_gives_the_colour_back_out_loud() -> void:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	body.climate = ClimateState.new()
	body.climate.phase = DataEnums.DayPhase.NIGHT
	body.set_physics_process(false)
	_follow(HUD_SCENE.instantiate() as MetersHud)
	add_child_autofree(hud)
	hud.set_process(false)
	meters = body.meters
	meters.morale = 21.0
	hud.bind(meters)
	_sit(body, 30.0)
	assert_eq(meters.animo_tier, 2, "alone at night and with no fire")
	assert_eq(cued, [&"morale_down"] as Array[StringName])
	cued.clear()
	var fire := Node2D.new()
	fire.position = Vector2(2.0 * TILE, 0.0)
	add_child_autofree(fire)
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	_sit(body, 150.0)
	assert_eq(meters.animo_tier, 1, "better beside it: %s" % meters.morale)
	assert_eq(cued, [&"morale_up"] as Array[StringName], "heard once")


func _sit(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / 0.25):
		body._physics_process(0.25)
		now_s += 0.25
		hud.step(0.25)


# --- nothing changed -----------------------------------------------------------------------------

func test_solo_listening_changes_nothing() -> void:
	var ends: Array[Array] = []
	for heard: bool in [false, true]:
		seed(5)
		_start(45.0)
		meters.thirst = 0.0
		meters.morale = 49.0
		for i: int in roundi(15.0 / STEP_S):
			meters.tick(STEP_S, MeterContext.new())
			if heard:
				_live(STEP_S)
		ends.append([meters.health, meters.morale, meters.thirst, meters.hunger, randi()])
	assert_gt(beats.size(), 0)
	assert_eq(ends[0], ends[1])
