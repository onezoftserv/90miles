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


# --- a run with friends -------------------------------------------------------------------------------

# A friend's own body on their phone: what it tells the host in one second, and how far it goes.
func _second_of_a_friend(steps: int, room: int = PredictionBuffer.MAX_PENDING) -> Dictionary:
	var told: Array[PendingIntent] = []
	var body := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as PlayerBody
	(body.get_node(^"PlayerNet") as PlayerNet).attach(7, PlayerNet.Role.PREDICTED, func(intents: Array[PendingIntent]) -> void:
		for one: PendingIntent in intents:
			if told.is_empty() or one.seq > told[told.size() - 1].seq:
				told.append(one))
	add_child_autofree(body)
	body.player_input.enabled = false
	body.intent = MoveIntent.create(Vector2.RIGHT)
	for full: int in PredictionBuffer.MAX_PENDING - room:
		body.net.buffer.push(MoveIntent.new(), 1.0 / PhonePace.FULL)
	var before: int = Engine.physics_ticks_per_second
	Engine.physics_ticks_per_second = steps
	for step: int in steps:
		body.net._physics_process(1.0 / steps)
	Engine.physics_ticks_per_second = before
	return {"told": told, "walked": body.position.x, "waits": body.net.buffer.size()}


func test_a_friend_on_a_phone_tells_the_same_steps_and_walks_as_far() -> void:
	var computer: Dictionary = _second_of_a_friend(PhonePace.FULL)
	var phone: Dictionary = _second_of_a_friend(PhonePace.EVEN)
	var told: Array[PendingIntent] = phone["told"]
	assert_eq(told.size(), PhonePace.FULL, "a sixtieth of a second each, by whose number every copy draws them")
	assert_eq(told.size(), (computer["told"] as Array[PendingIntent]).size())
	for one: PendingIntent in told:
		assert_eq(one.delta, 1.0 / PhonePace.FULL)
	assert_gt(phone["walked"], 16.0)
	assert_almost_eq(phone["walked"], computer["walked"], 0.001)


func test_a_friend_whose_line_is_cut_drops_no_step() -> void:
	var phone: Dictionary = _second_of_a_friend(PhonePace.EVEN, 7)
	var told: Array[PendingIntent] = phone["told"]
	assert_eq(phone["waits"], PredictionBuffer.MAX_PENDING)
	assert_eq(told[told.size() - 1].seq, PredictionBuffer.MAX_PENDING)
	assert_almost_eq(phone["walked"], (_second_of_a_friend(PhonePace.FULL, 7) as Dictionary)["walked"], 0.001)


func test_a_phone_that_hosts_takes_its_thirty_and_a_friend_s_sixty() -> void:
	var before: int = Engine.physics_ticks_per_second
	var frame := _frame()
	frame.shell.settings.saves_battery = true
	frame.shell.start_solo()
	await FingerChecks.loaded(frame)
	frame.shell.session.call(&"_add_player", 2)
	await _frames(4)
	assert_eq(Engine.physics_ticks_per_second, PhonePace.EVEN)
	var friend: PlayerBody = frame.shell.session.body(2)
	var from: Vector2 = friend.position
	for step: int in PhonePace.FULL / 2:
		friend.net.enqueue(friend.net.last_queued_seq() + 1, MoveIntent.create(Vector2.RIGHT), 1.0 / PhonePace.FULL)
		friend.net.enqueue(friend.net.last_queued_seq() + 1, MoveIntent.create(Vector2.RIGHT), 1.0 / PhonePace.FULL)
		friend.net._physics_process(1.0 / PhonePace.EVEN)
	assert_eq(friend.net.net_ack_seq, PhonePace.FULL)
	assert_gt(friend.position.distance_to(from), 16.0)
	frame.free()
	assert_eq(Engine.physics_ticks_per_second, before)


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


# --- what a press reaches --------------------------------------------------------------------------------

func test_only_what_may_be_near_is_asked_how_long_it_is() -> void:
	# The longest thing there is: a raft, worked from any side of its cell and lying to any side of it.
	for way: int in [-1, 0, 1]:
		for rows: int in RaftBed.DROP_ROWS + 1:
			for lies: Vector2i in RaftBed.cells(Vector2i.ZERO, way, rows):
				for side: Vector2i in Raft.SIDES:
					var far := Vector2((lies - side).abs()) * IslandLayout.TILE + Vector2.ONE * IslandLayout.TILE / 2.0
					assert_lte(far.length(), Interactable.LONGEST_PX, "%s from %s" % [lies, side])
	var thing := Interactable.new()
	add_child_autofree(thing)
	for far: float in [0.0, 23.9, 24.1, 80.0, 400.0]:
		assert_eq(thing.reaches(Vector2(far, 0.0), InteractionPicker.REACH_PX), thing.distance_from(Vector2(far, 0.0)) <= InteractionPicker.REACH_PX, str(far))


# --- what is drawn again --------------------------------------------------------------------------------

# How often each of `items` is drawn while `what` runs for some pictures.
func _drawn(items: Array[CanvasItem], what: Callable, pictures: int = 6) -> int:
	await _frames(3)
	var times: Array[int] = [0]
	var count: Callable = func() -> void: times[0] += 1
	for item: CanvasItem in items:
		item.draw.connect(count)
	for picture: int in pictures:
		what.call()
		await get_tree().process_frame
	for item: CanvasItem in items:
		item.draw.disconnect(count)
	return times[0]


func test_a_bar_that_says_the_same_is_not_written_again() -> void:
	var hud := (load("res://scenes/ui/meters_hud.tscn") as PackedScene).instantiate() as Control
	add_child_autofree(hud)
	hud.process_mode = Node.PROCESS_MODE_DISABLED
	var bar := hud.find_children("*", "MeterBar", true, false)[0] as MeterBar
	bar.show_value(40.0)
	var words: Array[CanvasItem] = [bar.label, bar.value_label, bar.outline]
	assert_eq(await _drawn(words, bar.show_value.bind(40.0)), 0)
	assert_eq(bar.label_color(), HudStyle.ORANGE)
	assert_gt(await _drawn(words, bar.show_value.bind(20.0)), 0)
	assert_eq(bar.label_color(), HudStyle.ALERT, "and a new colour is seen at once")
	bar.show_value(90.0)
	assert_eq(bar.label_color(), HudStyle.CREAM)


func test_a_glass_nobody_touches_is_not_drawn_again() -> void:
	var frame := _frame()
	frame.shell.start_solo()
	await FingerChecks.loaded(frame)
	await _frames(6)
	assert_eq(frame.shell.session.peer_ids().size(), 1)
	frame.shell.session.process_mode = Node.PROCESS_MODE_DISABLED
	var glass: Array[CanvasItem] = [frame.controls, frame.bag]
	var nothing: Callable = func() -> void: pass
	assert_eq(await _drawn(glass, nothing), 0)
	var thumb: Array[Vector2] = [frame.controls.stick_rest()]
	assert_gt(await _drawn(glass, func() -> void: frame.controls.press(3, thumb[0])), 0, "a finger on it is seen")
	assert_gt(await _drawn(glass, func() -> void:
		thumb[0].x += 1.0
		frame.controls.drag(3, thumb[0])), 4, "and followed")
	frame.controls.release(3)
	var strip: InventoryStrip = frame.bag.strip()
	assert_not_null(strip)
	assert_gt(await _drawn([frame.bag] as Array[CanvasItem], strip.select.bind(1)), 0, "so is another slot in hand")
	await _frames(20)
	assert_eq(await _drawn(glass, nothing), 0)


func test_a_palm_in_still_air_is_not_drawn_again() -> void:
	var palm := (load("res://scenes/levels/palm.tscn") as PackedScene).instantiate() as Node2D
	add_child_autofree(palm)
	var look := palm.get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook
	look.step()
	assert_true(look.still.visible)
	assert_eq(await _drawn([look.still, look.coconuts, look.nest] as Array[CanvasItem], look.step), 0)
	assert_true(look.still.visible)


func test_a_calm_creature_has_no_mood_to_draw_and_a_mark_goes_away() -> void:
	var creature := (load("res://scenes/creatures/creature.tscn") as PackedScene).instantiate() as Creature
	creature.data = GameState.content.get_entry(&"creatures", &"perro_jibaro") as CreatureData
	add_child_autofree(creature)
	creature.process_mode = Node.PROCESS_MODE_DISABLED
	var mood := creature.get_node(^"Mood") as CreatureMood
	var step: Callable = mood.step.bind(0.03)
	step.call()
	assert_eq(await _drawn([mood] as Array[CanvasItem], step), 0)
	creature.voice_serial += 1
	assert_gt(await _drawn([mood] as Array[CanvasItem], step), 4, "a bark is")
	mood.step(CreatureMood.BARK_S)
	await _frames(2)
	assert_eq(await _drawn([mood] as Array[CanvasItem], step), 0)
	assert_eq(mood.bark_left_s, 0.0)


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


func test_what_a_measure_says_is_the_opening_and_not_how_long_it_was_looked_at() -> void:
	var frame := _frame()
	await _frames(2)
	frame.open_softly().cleared.emit()
	var opened: int = PhoneFrame.opened_ms
	assert_gt(opened, 0)
	await wait_seconds(0.2)
	frame.open_softly().cleared.emit()
	assert_eq(PhoneFrame.opened_ms, opened, "once")
	for said: String in PhoneMeasure.what_it_is():
		assert_false(said == "0 MB" or said.begins_with("-"), said)


func test_the_finger_that_puts_its_page_away_presses_nothing_that_was_under_it() -> void:
	var frame := _frame()
	await _frames(2)
	frame.say_speed()
	var title := frame.shell.screen as TitleScreen
	if title.name_prompt != null:
		title.name_prompt.skip()
	await _frames(2)
	frame.show_measure("END")
	for down: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = frame.picture.position + title.buttons()[0].get_global_rect().get_center() * frame.fit.scale
		event.pressed = down
		get_window().push_input(event, true)
		await _frames(2)
	assert_null(title.oficio_screen)
	assert_false(is_instance_valid(frame._found))


func test_a_player_s_copy_has_no_measure() -> void:
	var frame := _frame()
	await _frames(2)
	assert_null(frame.measure)
	assert_false(frame.readout.visible)
