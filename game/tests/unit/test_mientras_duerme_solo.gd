extends GutTest
## mientras-duerme (rest-and-sleep), offline: rules of lying down and getting up that no test looked at, found by
## breaking them on purpose. With exactly 1 player: what a siesta and the hurricane allow, the fire that burns low a
## second time, what the island's end leaves on the screen, the mark over the head, the picture over closed eyes and the
## hint on the strip. With a friend whose player is moved by hand: the hour in the bed beside the count, the second
## game at the table, and whose sleep a companion's death breaks.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const P := DataEnums.DayPhase
const S := RestKeeper.State
const N := RestKeeper.Note
const By := RestPicture.By
const STEP_S: float = 0.1
const FRIEND: int = 2
const ROOF: Vector2i = Vector2i(2, 2)
const OPEN: Vector2i = Vector2i(8, 2)
const MORNING_S: float = 100.0
const SIESTA_S: float = 200.0

var tuning: RestTuning = RestTuning.standard()
var holder: Node
var fade: ScreenFade
var session: CoopSession
var keeper: RestKeeper
var body: PlayerBody
var warned: bool = false
var blowing: bool = false
var raft_waits: bool = false


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	warned = false
	blowing = false
	raft_waits = false
	holder = Node.new()
	add_child_autofree(holder)
	fade = FADE_SCENE.instantiate() as ScreenFade
	holder.add_child(fade)
	fade.set_process(false)
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(ROOF, Vector2i.ONE))
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	holder.add_child(session)
	session.start()
	await wait_process_frames(2)
	body = session.body(1)
	_still(body, ROOF)
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	keeper.storm_source = func() -> bool: return warned or blowing
	keeper.blowing_source = func() -> bool: return blowing
	keeper.wait_source = func() -> bool: return raft_waits
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.set_process(false)
	keeper.setup(session)


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()


func _still(who: PlayerBody, cell: Vector2i) -> void:
	who.player_input.enabled = false
	who.set_physics_process(false)
	who.global_position = session.to_global(IslandLayout.cell_center(cell))


func _clock(phase: DataEnums.DayPhase, time_s: float) -> void:
	session.climate.phase = phase
	session.climate.time_of_day_s = time_s


func _night() -> void:
	_clock(P.NIGHT, DayClock.NIGHT_START_S)
	keeper.step(STEP_S)


# A lit fire beside `cell`, whose wood is moved by hand.
func _fire_by(cell: Vector2i) -> Fire:
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = session.to_global(IslandLayout.cell_center(cell + Vector2i(1, 0)))
	fire._burn()
	fire.low = false
	return fire


func _friend(cell: Vector2i) -> PlayerBody:
	session._add_player(FRIEND)
	_still(session.body(FRIEND), cell)
	return session.body(FRIEND)


# This player's screen, until the eyes are shut.
func _close_eyes() -> void:
	for frame: int in 3:
		keeper._process(STEP_S)
	_run_fade(tuning.close_eyes_s)
	keeper._process(STEP_S)


# The fade takes no longer a step than its own.
func _run_fade(seconds: float) -> void:
	for step: int in ceili(seconds / fade.tuning.max_step_s) + 1:
		fade.advance(fade.tuning.max_step_s)


func _labels_over(who: PlayerBody) -> int:
	return who.get_children().filter(func(child: Node) -> bool: return child is Label and (child as Label).text == tuning.mark_text).size()


# --- what the sky allows ----------------------------------------------------------------------------

func test_solo_a_siesta_is_still_a_siesta_with_a_hurricane_on_its_way() -> void:
	_clock(P.DAY, SIESTA_S)
	warned = true
	assert_eq(keeper.rest_for(1), N.NONE, "only the wait for the dark is refused")
	assert_eq(keeper.state_of(1), S.SIESTA)
	keeper.wake_for(1, N.NONE)
	_clock(P.DAY, MORNING_S)
	raft_waits = true
	assert_eq(keeper.rest_for(1), N.WAIT_WARNED)


func test_solo_a_siesta_that_turns_into_the_wait_is_seen_as_one() -> void:
	_clock(P.DAY, SIESTA_S)
	raft_waits = true
	assert_eq(keeper.rest_for(1), N.NONE)
	assert_eq(body.rest_state, S.SIESTA)
	_clock(P.DAY, tuning.siesta_end_s)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.WAIT)
	assert_eq(body.rest_state, S.WAIT, "whoever looks at the body is told the same")


func test_solo_whoever_waits_out_the_storm_rests_and_sleeps_when_night_falls() -> void:
	_clock(P.DAY, MORNING_S)
	blowing = true
	body.meters.energy = 50.0
	assert_eq(keeper.rest_for(1), N.NONE)
	assert_eq(keeper.state_of(1), S.WAIT)
	keeper.step(1.0)
	assert_almost_eq(body.meters.energy, 50.0 + tuning.siesta_energy_per_s, 0.01, "lying there rests as a siesta does")
	_night()
	assert_eq(keeper.state_of(1), S.SLEEP)
	assert_eq(body.rest_state, S.SLEEP, "whoever looks at the body is told the same")


func test_solo_a_fire_that_was_fed_wakes_them_again_the_next_time_it_burns_low() -> void:
	body.global_position = session.to_global(IslandLayout.cell_center(OPEN))
	_night()
	var fire := _fire_by(OPEN)
	body.inventory.add(body.inventory.tuning.fire_feed_item_id, 3)
	fire.low = true
	assert_eq(keeper.rest_for(1), N.NONE)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.SLEEP, "they lay down knowing it")
	fire.low = false
	keeper.step(STEP_S)
	fire.low = true
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(keeper.last_note, N.WOKE_LOW)


func test_whoever_was_taken_does_not_lie_down() -> void:
	_night()
	body.taken = true
	assert_eq(keeper.rest_for(1), N.NOT_TIME)
	assert_eq(keeper.state_of(1), S.AWAKE)


# --- on this player's screen --------------------------------------------------------------------------

func test_solo_the_island_goes_and_nobody_is_left_with_their_eyes_closed() -> void:
	_night()
	keeper.rest_for(1)
	_close_eyes()
	assert_true(fade.is_opaque())
	keeper.get_parent().remove_child(keeper)
	assert_eq(fade.phase, ScreenFade.Phase.IN, "the light comes back by itself")
	assert_eq(body.rest_state, S.AWAKE)
	assert_eq(_labels_over(body), 0)
	keeper.free()


func test_solo_once_up_their_eyes_are_open() -> void:
	_night()
	keeper.rest_for(1)
	_close_eyes()
	assert_true(keeper.shuts_eyes())
	keeper.wake_for(1, N.NONE)
	keeper._process(STEP_S)
	_run_fade(tuning.open_eyes_s)
	keeper.overlay._process(STEP_S)
	keeper._process(STEP_S)
	assert_false(fade.is_busy())
	assert_false(keeper.shuts_eyes(), "what is drawn and heard on the island is theirs again")


func test_solo_one_mark_over_the_head_and_none_once_up() -> void:
	_clock(P.DAY, SIESTA_S)
	raft_waits = true
	keeper.rest_for(1)
	var mark := body.get_node(NodePath(RestKeeper.MARK_NAME)) as Label
	assert_eq(mark.text, tuning.mark_text)
	# The rest is told again as it changes.
	_clock(P.DAY, tuning.siesta_end_s)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.WAIT)
	keeper._dirty = true
	keeper.step(STEP_S)
	assert_eq(_labels_over(body), 1, "the same one")
	keeper.wake_for(1, N.NONE)
	assert_eq(_labels_over(body), 0)
	assert_false(is_instance_valid(mark), "and nothing of it is kept")


func test_solo_nobody_is_told_who_rests_when_nothing_changed() -> void:
	_night()
	var told: Array[int] = [0]
	keeper.rest_changed.connect(func() -> void: told[0] += 1)
	keeper.rest_for(1)
	assert_eq(told[0], 1)
	for i: int in 10:
		keeper.step(STEP_S)
	assert_eq(told[0], 1)


func test_solo_a_gamepad_in_hand_changes_the_button_of_the_hint() -> void:
	_night()
	body.global_position = session.to_global(IslandLayout.cell_center(ROOF))
	var keys: String = keeper.hint_text()
	assert_string_contains(keys, "[R]")
	var pressed := InputEventJoypadButton.new()
	pressed.button_index = JOY_BUTTON_LEFT_SHOULDER
	pressed.pressed = true
	keeper._input(pressed)
	var pad: String = keeper.hint_text()
	assert_false(pad.is_empty())
	assert_false(pad.contains("[R]"), pad)


func test_solo_the_hint_follows_them_around() -> void:
	_clock(P.DAY, SIESTA_S)
	body.global_position = session.to_global(IslandLayout.cell_center(OPEN))
	keeper._process(STEP_S)
	assert_eq(keeper.overlay.line_shown(), "")
	body.global_position = session.to_global(IslandLayout.cell_center(ROOF))
	keeper._process(RestKeeper.HINT_EVERY_S)
	assert_eq(keeper.overlay.line_shown(), keeper.hint_text())
	assert_ne(keeper.hint_text(), "")
	body.global_position = session.to_global(IslandLayout.cell_center(OPEN))
	keeper._process(RestKeeper.HINT_EVERY_S)
	assert_eq(keeper.overlay.line_shown(), "")


func test_solo_what_stands_beside_the_sleeper_is_what_they_sleep_by() -> void:
	_clock(P.DAY, SIESTA_S)
	keeper.rest_for(1)
	_close_eyes()
	assert_eq(keeper.overlay.picture()._by, By.ROOF, "a siesta asks for shade")
	assert_eq(keeper.overlay.picture()._who.size(), 1, "the lone sleeper, once")
	keeper.wake_for(1, N.NONE)
	_clock(P.DAY, MORNING_S)
	raft_waits = true
	keeper.rest_for(1)
	_close_eyes()
	assert_eq(keeper.overlay.picture()._by, By.ROOF, "and so does the wait for the dark")
	raft_waits = false
	blowing = true
	keeper.step(STEP_S)
	_close_eyes()
	assert_eq(keeper.state_of(1), S.WAIT)
	assert_eq(keeper.overlay.picture()._by, By.NOTHING, "not the wait for the storm to pass")
	blowing = false
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	_night()
	keeper.rest_for(1)
	_close_eyes()
	assert_eq(keeper.overlay.picture()._by, By.NOTHING, "a night on a roof with no fire")
	_fire_by(ROOF)
	_close_eyes()
	assert_eq(keeper.overlay.picture()._by, By.FIRE)


func test_solo_a_siesta_by_a_fire_is_drawn_under_the_roof() -> void:
	_clock(P.DAY, SIESTA_S)
	_fire_by(ROOF)
	keeper.rest_for(1)
	_close_eyes()
	assert_eq(keeper.overlay.picture()._by, By.ROOF)


# --- with a friend ------------------------------------------------------------------------------------

func test_the_bed_holds_only_whoever_lies_in_it_and_says_how_many_sleep() -> void:
	_friend(OPEN)
	_night()
	_fire_by(OPEN)
	var bed := BedData.new()
	bed.day_s = DayClock.DAY_S / 2.0
	assert_eq(keeper.lie_in_bed(1, bed), N.NONE)
	assert_eq(keeper.bed_text("es"), "%s · %s" % [HudText.load_default().line(&"rest_bed_until_tomorrow", "es") % RestKeeper.clock_text(keeper.bed_until_s), keeper.count_text()])
	assert_ne(keeper.count_text(), "")
	assert_eq(keeper.rest_for(FRIEND), N.NONE)
	_close_eyes()
	assert_eq(keeper.overlay.picture()._by, By.BED)
	assert_eq(keeper.overlay.picture()._who.size(), 1, "the friend sleeps by the fire")
	keeper.wake_for(FRIEND, N.NONE)
	keeper.lie_in_bed(FRIEND, bed)
	_close_eyes()
	assert_eq(keeper.overlay.picture()._who.size(), 2)


func test_a_friend_asleep_by_the_fire_is_drawn_beside_them() -> void:
	_friend(OPEN)
	body.global_position = session.to_global(IslandLayout.cell_center(OPEN))
	_night()
	_fire_by(OPEN)
	keeper.rest_for(1)
	keeper.rest_for(FRIEND)
	_close_eyes()
	assert_eq(keeper.overlay.picture()._by, By.FIRE)
	assert_eq(keeper.overlay.picture()._who.size(), 2)


func test_a_second_game_at_the_table_ends_as_the_first() -> void:
	_friend(OPEN)
	body.global_position = session.to_global(IslandLayout.cell_center(OPEN))
	_night()
	_fire_by(OPEN)
	for game: int in 2:
		assert_eq(keeper.sit_at_table([1, FRIEND]).size(), 2)
		keeper.step(STEP_S)
		assert_eq(keeper.table_peers(), [1, FRIEND] as Array[int])
		keeper.wake_for(FRIEND, N.NONE)
		assert_eq(keeper.table_peers(), [] as Array[int], "one gets up and the game is over, game %d" % game)
		assert_eq(keeper.last_note, N.TABLE_BROKEN)
		keeper.last_note = N.NONE


func test_no_hint_is_left_on_the_strip_at_the_table_or_with_one_eye_open() -> void:
	_friend(OPEN)
	body.global_position = session.to_global(IslandLayout.cell_center(OPEN))
	_night()
	_fire_by(OPEN)
	keeper._process(RestKeeper.HINT_EVERY_S)
	assert_ne(keeper.overlay._hint, "")
	keeper.rest_for(1)
	keeper._process(STEP_S)
	assert_true(keeper.waits_for_friends())
	assert_eq(keeper.overlay._hint, "", "with one eye open")
	keeper.wake_for(1, N.NONE)
	keeper._process(STEP_S)
	keeper._process(RestKeeper.HINT_EVERY_S)
	assert_ne(keeper.overlay._hint, "")
	keeper.sit_at_table([1, FRIEND])
	keeper._process(STEP_S)
	assert_eq(keeper.overlay._hint, "", "at the table")
