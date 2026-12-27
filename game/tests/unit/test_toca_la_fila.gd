extends GutTest
## toca-la-fila: on a phone a finger works the windows of a run: a tap lights a choice, a tap on the lit one does
## it, and the crafting list is pulled. Everything here is 1 player, offline.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const WIDE_PHONE: Vector2 = Vector2(2400.0, 1080.0)
## As low as a choice gets: the trader with eight of them, and every other window.
const LEAST_PX: Dictionary[String, float] = {"trade": 17.0, "choice": 28.0, "piece": 28.0, "locker": 22.0}

var settings_path: String = UserTmp.path("test_toca_la_fila.cfg")
var window_size: Vector2i = Vector2i.ZERO
var frame: PhoneFrame = null
var windows: RunWindows = null


func before_each() -> void:
	window_size = get_window().size
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	Habla.set_locale("es")
	get_window().size = window_size
	get_tree().paused = false
	NetManager.leave()
	WeatherManager.stop()
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A run of one on a wide phone, on its feet.
func _run() -> void:
	get_window().size = Vector2i(WIDE_PHONE)
	frame = FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	await _frames(2)
	(frame.shell.screen as TitleScreen).solo_requested.emit()
	await FingerChecks.loaded(frame)
	windows = RunWindows.new(frame.shell)


func _frames(count: int) -> void:
	for index: int in count:
		await get_tree().process_frame


# Opens it and waits until it takes taps.
func _open(which: String) -> Control:
	var window: Control = windows.open(which)
	assert_not_null(window, which)
	await _frames(3)
	await get_tree().create_timer(FingerPanels.JUST_OPENED_MS / 1000.0 + 0.05).timeout
	await _frames(1)
	return window


func _touch(at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = 0
	event.position = frame.picture.position + at * frame.fit.scale
	event.pressed = down
	Input.parse_input_event(event)


func _slide(at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = 0
	event.position = frame.picture.position + at * frame.fit.scale
	Input.parse_input_event(event)


func _tap(at: Vector2) -> void:
	_touch(at, true)
	await _frames(2)
	_touch(at, false)
	await _frames(2)


# --- the rows ---------------------------------------------------------------------------------------

func test_a_choice_is_tall_enough_for_a_finger_and_nothing_leaves_the_window() -> void:
	await _run()
	for english: bool in [false, true]:
		Habla.set_locale("en" if english else "es")
		for which: String in ["trade", "choice", "piece", "locker"]:
			var panel := await _open(which) as HudHoldPanel
			var rect: Rect2 = panel.panel_rect()
			assert_lt(rect.size.y, FingerPanels.WINDOW_PX + 1.0, "%s is not taller than its room" % which)
			assert_true(FingerChecks.PICTURE.encloses(rect), "%s is on the picture: %s" % [which, rect])
			var last: float = rect.position.y
			for index: int in panel.choice_count():
				var choice: Rect2 = panel.choice_rect(index)
				assert_gt(choice.size.y, LEAST_PX[which] - 0.5, "%s %d" % [which, index])
				assert_gt(choice.position.y, last - 0.5, "%s %d is under the one before" % [which, index])
				last = choice.end.y
			assert_lt(last, rect.end.y - Letra.list_row_px(), "%s leaves the keys their row" % which)
			windows.shut(panel)
			await _frames(2)


func test_on_a_computer_every_window_is_as_it_was() -> void:
	await _run()
	TouchNames.on = false
	for which: String in ["trade", "choice", "piece", "locker"]:
		var panel := windows.open(which) as HudHoldPanel
		for index: int in panel.choice_count():
			assert_eq(fmod(panel.choice_rect(index).size.y, Letra.list_row_px()), 0.0, "%s: whole rows" % which)
		windows.shut(panel)
	assert_eq(CraftList.names_row_px(), Letra.list_row_px())


# --- taps -------------------------------------------------------------------------------------------

func test_a_tap_lights_a_choice_and_a_tap_on_the_lit_one_does_it() -> void:
	await _run()
	var panel := await _open("locker") as CajonPanel
	var ropes: Vector2 = panel.choice_rect(2).get_center()
	var held: int = windows.body.inventory.count_id(&"rope")
	await _tap(ropes)
	assert_eq(panel.highlighted, 2)
	assert_eq(windows.body.inventory.count_id(&"rope"), held, "the first tap only lights it")
	await _tap(ropes)
	assert_eq(windows.body.inventory.count_id(&"rope"), held + 2, "the second takes the ropes out")
	assert_true(panel.is_open())
	# The slots drawn beside the rows are the same choices.
	await _tap(panel._slots[0].position + Vector2(8.0, 8.0))
	assert_eq(panel.highlighted, 1)


func test_a_finger_that_moves_away_chooses_nothing() -> void:
	await _run()
	var panel := await _open("locker") as CajonPanel
	var held: int = windows.body.inventory.count_id(&"rope")
	var ropes: Vector2 = panel.choice_rect(2).get_center()
	await _tap(ropes)
	_touch(ropes, true)
	await _frames(2)
	_slide(ropes + Vector2(0.0, 60.0))
	await _frames(1)
	_touch(ropes, false)
	await _frames(2)
	assert_eq(windows.body.inventory.count_id(&"rope"), held)


# 2026-12-23, change a-la-pelota: a key's press on the lit choice was heard, and a finger's was not.
func test_a_tap_on_the_lit_choice_is_heard_as_a_key_is() -> void:
	await _run()
	var heard: Array[StringName] = []
	var hear := func(id: StringName) -> void:
		if [&"ui_press", &"ui_tick", &"pickup", &"refuse", &"trade_done"].has(id):
			heard.append(id)
	var panel := await _open("choice") as ChoicePanel
	AudioManager.sfx_played.connect(hear)
	await _tap(panel.choice_rect(1).get_center())
	assert_eq(heard, [&"ui_tick"] as Array[StringName], "lit")
	heard.clear()
	await _tap(panel.choice_rect(1).get_center())
	assert_false(panel.is_open())
	assert_eq(heard, [&"ui_press"] as Array[StringName], "and chosen")
	await _frames(3)
	# A deal answers for itself, and so does what comes out of a locker.
	var trade := await _open("trade") as TradePanel
	heard.clear()
	await _tap(trade.choice_rect(trade.highlighted).get_center())
	await _frames(3)
	assert_does_not_have(heard, &"ui_press")
	assert_eq(heard.size(), 1, "one sound: %s" % [heard])
	windows.shut(trade)
	await _frames(3)
	var locker := await _open("locker") as CajonPanel
	await _tap(locker.choice_rect(2).get_center())
	heard.clear()
	await _tap(locker.choice_rect(2).get_center())
	await _frames(3)
	assert_eq(heard, [&"pickup"] as Array[StringName])
	AudioManager.sfx_played.disconnect(hear)


func test_a_window_that_opens_under_a_tapping_finger_waits_a_moment() -> void:
	await _run()
	var panel := windows.open("choice") as ChoicePanel
	await _frames(2)
	await _tap(panel.choice_rect(0).get_center())
	assert_true(panel.is_open(), "the tap was meant for the talk")
	await get_tree().create_timer(FingerPanels.JUST_OPENED_MS / 1000.0).timeout
	await _tap(panel.choice_rect(0).get_center())
	assert_false(panel.is_open(), "this one is an answer")


# la-jaba-dice-que-no: an arrow on the glass goes along rows, and a paper or a talk has none.
func test_the_arrows_are_on_the_glass_while_there_is_something_to_choose() -> void:
	await _run()
	for which: String in ["said", "note", "choice", "trade", "piece", "locker", "dials", "sky", "list"]:
		var window: Control = windows.open(which)
		await _frames(3)
		assert_eq(frame.controls.mode, TouchControls.Mode.WINDOW, which)
		var chooses: bool = not (window is NpcTalkPanel or window is SignNote)
		for id: StringName in [&"up", &"down"]:
			assert_eq(frame.controls.button(id).shown, chooses, "%s, %s" % [which, id])
		for id: StringName in [&"hand", &"back"]:
			assert_true(frame.controls.button(id).shown, "%s, %s" % [which, id])
		windows.shut(window)
		await _frames(3)


func test_a_talk_stands_clear_of_a_notice_of_two_rows() -> void:
	await _run()
	for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
		Letra.size = size
		var talk := windows.open("said") as NpcTalkPanel
		await _frames(2)
		assert_lt(talk.panel_rect().end.y, HudNotice.two_rows_y())
		assert_gt(talk.panel_rect().position.y, 100.0, "and of the windows at the top")
		windows.shut(talk)
		await _frames(2)


func test_a_tap_on_a_talk_goes_on_and_on_a_note_closes_it() -> void:
	await _run()
	var talk := await _open("said") as NpcTalkPanel
	var middle: Vector2 = talk.panel_rect().get_center()
	await _tap(middle)
	assert_eq(talk.revealed_chars(), talk.shown_text().length(), "the whole line")
	assert_eq(talk._index, 0)
	await _tap(middle)
	assert_eq(talk._index, 1, "and the next")
	windows.shut(talk)
	await _frames(3)
	var note := await _open("note") as SignNote
	await _tap(note.card_rect().get_center())
	assert_false(note.is_open())


# al-alcance-del-dedo: the capture's card reaches into where the thumb may put the stick, at either side.
func test_a_tap_anywhere_on_the_captures_card_goes_on_with_either_hand_and_the_bag_is_away() -> void:
	await _run()
	var shell: GameShell = frame.shell
	var body := shell.session.body(1)
	assert_not_null(frame.bag.strip())
	CaptureRules.capture(body, body, (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol)
	var scene := CaptureScene.of(shell.session)
	scene.on_captured(body, null)
	await _frames(3)
	var card: ScenePanel = shell.hud.scene_panel
	assert_true(card.visible)
	assert_null(frame.bag.strip(), "the scene has the picture to itself")
	assert_false(frame.bag.takes(Vector2(320.0, TouchBag.TOP_PX + 8.0)))
	for left_handed: bool in [false, true]:
		shell.settings.left_handed = left_handed
		await _frames(2)
		assert_eq(frame.controls.left_handed, left_handed)
		# What is at the end where the thumb of that hand puts the stick.
		for part: Rect2 in [card.arrow_rect(), card.key_rect()] if left_handed else [card.portrait_rect()]:
			await get_tree().create_timer(FingerPanels.JUST_OPENED_MS / 1000.0 + 0.05).timeout
			var before: int = scene.current_serial
			await _tap(part.get_center())
			assert_gt(scene.current_serial, before, "%s, left-handed %s" % [part, left_handed])


func test_the_dominoes_turn_under_a_finger() -> void:
	await _run()
	var dials := await _open("dials") as DominoDialPanel
	assert_gt(dials.dial_rect(0).size.x, 40.0)
	assert_lt(dials.dial_rect(3).end.x, dials.panel_rect().end.x)
	await _tap(dials.dial_rect(2).get_center())
	assert_eq(dials.selected, 2)
	assert_eq(dials.dials[2], 0, "the first tap takes it in hand")
	await _tap(dials.dial_rect(2).get_center() - Vector2(0.0, 12.0))
	assert_eq(dials.dials[2], 1)
	await _tap(dials.dial_rect(2).get_center() + Vector2(0.0, 12.0))
	await _tap(dials.dial_rect(2).get_center() + Vector2(0.0, 12.0))
	assert_eq(dials.dials[2], 6)


func test_a_star_is_pointed_at_with_two_taps() -> void:
	await _run()
	var sky := await _open("sky") as SkyPanel
	var other: PolarisSky.Star = null
	for star: PolarisSky.Star in sky.sky.in_view(sky.turn):
		if star.id != sky.highlighted:
			other = star
	watch_signals(sky)
	var at: Vector2 = sky.view.position + sky.sky.place(other, sky.turn)
	await _tap(at)
	assert_eq(sky.highlighted, other.id)
	assert_signal_not_emitted(sky, "pointed")
	await _tap(at)
	assert_signal_emitted_with_parameters(sky, "pointed", [other.id])


func test_the_crafting_list_is_pulled_and_a_tap_makes_only_what_is_lit() -> void:
	await _run()
	var list := await _open("list") as CraftList
	var shown: int = list.row_texts().size()
	assert_gt(list.recipe_count(), shown, "there is more than fits")
	assert_eq(list.row_label(0).size.y, CraftList.FINGER_ROW_PX)
	assert_lt(list.row_label(shown - 1).position.y + CraftList.FINGER_ROW_PX, CraftList.window().end.y)
	var from: Vector2 = list.row_label(shown - 1).position + Vector2(30.0, 12.0)
	watch_signals(list)
	_touch(from, true)
	await _frames(2)
	_slide(from - Vector2(0.0, CraftList.FINGER_ROW_PX * 2.0))
	await _frames(1)
	_touch(from - Vector2(0.0, CraftList.FINGER_ROW_PX * 2.0), false)
	await _frames(2)
	assert_eq(list._first_row, 2, "two rows up, with the finger")
	assert_eq(list.highlighted, shown - 1, "the lit one goes with it")
	assert_true(list.is_open())
	assert_signal_not_emitted(list, "craft_sent")
	await _tap(list.row_label(3).position + Vector2(30.0, 12.0))
	assert_eq(list.highlighted, 3)
	assert_signal_not_emitted(list, "craft_sent")
