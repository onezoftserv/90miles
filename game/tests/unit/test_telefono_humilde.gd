extends GutTest
## telefono-humilde: a phone that draws 30 pictures a second also steps the world 30 times, looks at what only
## tells in turns, and draws 30 whenever nobody touches it. A computer does what it did, and so do the rules.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)

var settings_path: String = UserTmp.path("test_telefono_humilde.cfg")
var window_size: Vector2i = Vector2i.ZERO


class Teller extends Node:
	var heard_s: float = 0.0
	var times: int = 0

	func _process(delta: float) -> void:
		heard_s += delta
		times += 1


func before_each() -> void:
	window_size = get_window().size
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	get_window().size = window_size
	get_tree().paused = false
	NetManager.leave()
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _frame() -> PhoneFrame:
	get_window().size = WIDE_PHONE
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	var title := frame.shell.screen as TitleScreen
	if title.name_prompt != null:
		title.name_prompt.skip()
	return frame


# --- the pace -----------------------------------------------------------------------------------------

func test_a_phone_nobody_touches_is_shown_thirty_and_sixty_at_the_first_touch() -> void:
	var pace := PhonePace.new()
	pace.pass_time(PhonePace.UNTOUCHED_S - 0.1, false)
	assert_eq(pace.limit(), PhonePace.FULL, "a pause between two taps is no rest")
	pace.pass_time(0.2, false)
	assert_eq(pace.limit(), PhonePace.EVEN)
	pace.pass_time(0.03, true)
	assert_eq(pace.limit(), PhonePace.FULL)
	pace.pass_time(60.0, true)
	assert_eq(pace.limit(), PhonePace.FULL, "a thumb that rests on the stick is steering")


func test_alone_the_world_steps_as_often_as_it_is_drawn_and_with_friends_sixty_times() -> void:
	var pace := PhonePace.new()
	assert_eq(pace.steps(false), PhonePace.FULL)
	pace.saves = true
	assert_eq(pace.steps(false), PhonePace.EVEN)
	assert_eq(pace.steps(true), PhonePace.FULL)


func test_getting_loose_by_holding_taps_as_often_a_second() -> void:
	var before: int = Engine.physics_ticks_per_second
	assert_eq(PlayerInput.steps_of(PlayerInput.HOLD_TAP_TICKS), PlayerInput.HOLD_TAP_TICKS, "a computer's are what they were")
	Engine.physics_ticks_per_second = PhonePace.EVEN
	var half: int = PlayerInput.steps_of(PlayerInput.HOLD_TAP_TICKS)
	var least: int = PlayerInput.steps_of(1)
	Engine.physics_ticks_per_second = before
	assert_eq(half, PlayerInput.HOLD_TAP_TICKS / 2)
	assert_eq(least, 1)


# --- a run alone --------------------------------------------------------------------------------------

func test_alone_on_a_phone_that_draws_thirty_the_world_goes_as_fast() -> void:
	var before: int = Engine.physics_ticks_per_second
	var frame := _frame()
	frame.shell.settings.saves_battery = true
	frame.shell.start_solo()
	await FingerChecks.loaded(frame)
	await _frames(4)
	assert_eq(frame.shell.session.peer_ids().size(), 1)
	assert_eq(Engine.physics_ticks_per_second, PhonePace.EVEN)
	var body: PlayerBody = frame.shell.session.body(1)
	var walked: Array[float] = []
	var from: Vector2 = body.position
	for steps: int in [PhonePace.FULL, PhonePace.EVEN]:
		body.position = from
		body.velocity = Vector2.ZERO
		body.intent = MoveIntent.new()
		body.intent.direction = Vector2.RIGHT
		for step: int in steps / 2:
			body.advance(1.0 / steps)
		walked.append(body.position.distance_to(from))
	assert_gt(walked[0], 16.0, "it walks")
	assert_almost_eq(walked[1], walked[0], 2.0)
	# Asleep: the night takes the steps it needs, and the frame leaves them alone (el-sueno-cunde).
	var keeper := frame.shell.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	keeper.process_mode = Node.PROCESS_MODE_DISABLED
	keeper.rate_sink.call(RestTuning.standard().sleep_rate)
	await _frames(3)
	assert_almost_eq(Engine.time_scale / Engine.physics_ticks_per_second, RestTuning.standard().longest_step_s, 0.0001)
	assert_eq(Engine.max_physics_steps_per_frame, PhoneFrame.FAST_STEPS)
	keeper.rate_sink.call(1.0)
	await _frames(3)
	assert_eq(Engine.physics_ticks_per_second, PhonePace.EVEN, "and awake it has its own again")
	assert_eq(Engine.max_physics_steps_per_frame, PhoneFrame.MAX_STEPS)
	frame.free()
	assert_eq(Engine.physics_ticks_per_second, before, "a computer's is what it was")


func test_a_run_alone_tells_everything_in_half_the_looks() -> void:
	var frame := _frame()
	frame.shell.settings.saves_battery = true
	frame.shell.start_solo()
	await FingerChecks.loaded(frame)
	await _frames(4)
	assert_true(frame.thrift.on)
	assert_gt(frame.thrift.count(), 20)
	var sounds: Node = frame.shell.find_children("*", "RunSounds", true, false)[0]
	assert_false(sounds.is_processing())
	frame.shell.settings.saves_battery = false
	frame.pace.pass_time(0.0, true)
	await _frames(2)
	assert_true(sounds.is_processing(), "at sixty each looks for itself")
	assert_eq(Engine.physics_ticks_per_second, PhonePace.FULL)


# --- in turns -----------------------------------------------------------------------------------------

func test_each_is_told_of_both_pictures_at_once() -> void:
	var thrift := PhoneThrift.new()
	var tellers: Array[Teller] = []
	for index: int in 3:
		var teller := Teller.new()
		add_child_autofree(teller)
		thrift.take(teller)
		tellers.append(teller)
	thrift.picture(0.03, false)
	assert_true(tellers[0].is_processing())
	for picture: int in 10:
		thrift.picture(0.03, true)
	for teller: Teller in tellers:
		assert_false(teller.is_processing())
		assert_eq(teller.times, 5)
		assert_almost_eq(teller.heard_s, 0.3, 0.031, "no time is lost")
	assert_ne(tellers[0].heard_s, tellers[1].heard_s, "not all in the same picture")
	var late := Teller.new()
	add_child_autofree(late)
	thrift.take(late)
	assert_false(late.is_processing())
	remove_child(tellers[0])
	assert_eq(thrift.count(), 3)
	assert_true(tellers[0].is_processing(), "whoever leaves looks for itself again")
	add_child(tellers[0])
	thrift.picture(0.03, false)
	assert_true(late.is_processing())


func test_a_paused_run_tells_nothing() -> void:
	var thrift := PhoneThrift.new()
	var teller := Teller.new()
	add_child_autofree(teller)
	thrift.take(teller)
	teller.process_mode = Node.PROCESS_MODE_DISABLED
	thrift.picture(0.03, true)
	thrift.picture(0.03, true)
	assert_eq(teller.times, 0)


func test_nothing_that_waits_for_a_button_is_looked_at_in_turns() -> void:
	var paths: Array[String] = PhoneThrift.TELLERS.duplicate()
	for file: String in DirAccess.get_files_at(PhoneThrift.SOUNDS):
		if file.ends_with(".gd") and not PhoneThrift.AT_ONCE.has(PhoneThrift.SOUNDS + file):
			paths.append(PhoneThrift.SOUNDS + file)
	for path: String in paths:
		assert_true(ResourceLoader.exists(path), path)
		var code: String = (load(path) as GDScript).source_code
		if not code.contains("\nfunc _process("):
			assert_true(path.begins_with(PhoneThrift.SOUNDS), "%s has nothing to look at" % path)
			continue
		for word: String in ["Input.", "just_pressed", "set_process("]:
			assert_false(code.contains(word), "%s: %s" % [path, word])


# --- the measure --------------------------------------------------------------------------------------

func test_the_measure_stands_in_places_that_exist_and_in_a_profile_of_its_own() -> void:
	assert_false(PhoneMeasure.asked, "nobody is measured who did not ask")
	for place: Dictionary in PhoneMeasure.PLACES:
		if place.has("island"):
			assert_true(IslandSource.is_chain(place["island"]) or GameState.content.get_entry(&"islands", place["island"]) != null, str(place["name"]))
		if place.has("route"):
			assert_not_null(GameState.content.get_entry(&"routes", place["route"]), str(place["name"]))
	assert_ne(PhoneMeasure.PATH, GameSettings.DEFAULT_PATH)
	assert_ne(Perfil.path_beside(PhoneMeasure.PATH), Perfil.path_beside(GameSettings.DEFAULT_PATH))
	PhoneMeasure.write_settings()
	assert_true(FileAccess.file_exists(PhoneMeasure.PATH))
	PhoneMeasure.forget_files()
	assert_false(FileAccess.file_exists(PhoneMeasure.PATH))


func test_a_player_s_copy_has_no_measure() -> void:
	var frame := _frame()
	await _frames(2)
	assert_null(frame.measure)
	assert_false(frame.readout.visible)
