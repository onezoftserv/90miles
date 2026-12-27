extends GutTest
## a-la-medida-del-dedo: on a phone every menu can be read and used with a finger, and on a computer each
## window is still the one its scene draws.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const RECUERDOS_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
const PHONE_WITH_NO_BARS: Vector2i = Vector2i(1920, 1080)
# Where tools/build/check_android.py taps (NAME, NAME_DONE and OFICIO).
const CHECKS_NAME: Vector2 = Vector2(320.0, 170.0)
const CHECKS_NAME_DONE: Vector2 = Vector2(254.0, 209.0)
const CHECKS_OFICIO: Vector2 = Vector2(104.0, 57.0)

var settings_path: String = UserTmp.path("test_a_la_medida_del_dedo.cfg")
var window_size: Vector2i = Vector2i.ZERO


func before_each() -> void:
	window_size = get_window().size
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	Input.emulate_touch_from_mouse = false
	get_window().size = window_size
	get_tree().paused = false
	NetManager.leave()
	Habla.set_locale("es")
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _frame(screen: Vector2i = WIDE_PHONE) -> PhoneFrame:
	# The headless window is 64 pixels wide.
	get_window().size = screen
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	return frame


# A fingertip rolls a little between landing and lifting, by `rolls` of the picture's pixels.
func _tap(frame: PhoneFrame, at: Vector2, rolls: Vector2 = Vector2.ZERO) -> void:
	for down: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = frame.picture.position + (at if down else at + rolls) * frame.fit.scale
		event.pressed = down
		get_window().push_input(event, true)
		await _frames(1)
		if down and rolls != Vector2.ZERO:
			_drag(frame, at + rolls)
			await _frames(1)


func _drag(frame: PhoneFrame, to: Vector2) -> void:
	var drag := InputEventScreenDrag.new()
	drag.position = frame.picture.position + to * frame.fit.scale
	get_window().push_input(drag, true)


func _tap_on(frame: PhoneFrame, button: Button) -> void:
	await _tap(frame, button.get_global_rect().get_center())


# Laid out by its containers, then measured.
func _is_for_a_finger(screen: Control, what: String) -> void:
	await _frames(3)
	assert_eq(FingerChecks.slips(screen), PackedStringArray(), what)


# --- a computer -------------------------------------------------------------------------------------

func test_on_a_computer_every_window_is_the_one_its_scene_draws() -> void:
	assert_false(TouchNames.on)
	for path: String in ["name_prompt", "oficio_screen", "pinta_screen", "invite_screen", "toc_toc_screen", "recuerdos_screen"]:
		var made := (load("res://scenes/shell/%s.tscn" % path) as PackedScene).instantiate() as Control
		assert_true(FingerMenus.knows(made), path)
		var panel := made.get_node(^"Panel") as Control
		var drawn: Array = [panel.offset_left, panel.offset_top, panel.offset_right, panel.offset_bottom]
		var lists: int = made.find_children("*Scroll", "ScrollContainer").size()
		add_child_autofree(made)
		assert_null(made.theme, path)
		assert_eq([panel.offset_left, panel.offset_top, panel.offset_right, panel.offset_bottom], drawn, path)
		assert_eq(made.find_children("*Scroll", "ScrollContainer", true, false).size(), lists, path)


func test_the_games_own_theme_does_not_change() -> void:
	var own: Theme = ThemeDB.get_project_theme()
	var before: Array = [own.get_font_size(&"font_size", &"Button"), own.get_stylebox(&"normal", &"Button").content_margin_top, own.default_font_size]
	var grown: Theme = FingerMenus.theme()
	assert_ne(grown, own)
	assert_ne(grown.get_stylebox(&"normal", &"Button"), own.get_stylebox(&"normal", &"Button"))
	assert_eq([own.get_font_size(&"font_size", &"Button"), own.get_stylebox(&"normal", &"Button").content_margin_top, own.default_font_size], before)


# --- the letters and the rows -----------------------------------------------------------------------

func test_whatever_is_pressed_is_a_finger_tall_by_itself() -> void:
	var root := Control.new()
	root.theme = FingerMenus.theme()
	add_child_autofree(root)
	var picker := OptionButton.new()
	picker.add_item("Español")
	var box := CheckBox.new()
	box.text = "Letra"
	var button := Button.new()
	button.text = "Volver"
	for control: Control in [picker, box, button, LineEdit.new()]:
		root.add_child(control)
		assert_between(control.get_combined_minimum_size().y, FingerMenus.TALL, FingerMenus.TALL + FingerMenus.GAP, control.get_class())
		assert_eq(control.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX, control.get_class())
	assert_eq(picker.get_popup().get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX)
	var title := Label.new()
	title.theme_type_variation = &"TitleLabel"
	root.add_child(title)
	assert_eq(title.get_theme_font_size(&"font_size"), ThemeDB.get_project_theme().get_font_size(&"font_size", &"TitleLabel"), "the title is no smaller")


# --- every window, in both languages -----------------------------------------------------------------

func test_the_name_the_oficios_and_the_questions_fit_a_finger() -> void:
	for screen: Vector2i in [WIDE_PHONE, PHONE_WITH_NO_BARS]:
		for language: String in ["es", "en"]:
			var frame := _frame(screen)
			Habla.set_locale(language)
			var title := frame.shell.screen as TitleScreen
			await _is_for_a_finger(title.name_prompt, "the name, %s" % language)
			title.name_prompt.skip()
			title.ask_oficio()
			for id: StringName in title.oficio_screen.ids:
				title.oficio_screen.describe(id)
				await _is_for_a_finger(title.oficio_screen, "%s, %s" % [id, language])
			title.oficio_screen.close()
			# Runs only made up: the title is not to look for them.
			title.look_again = Callable()
			title.offer_run(3, 12)
			title.ask_solo()
			await _is_for_a_finger(title._question, "the question, %s" % language)
			title._close_question(&"Solo")
			title.offer_group_run(4, 23, ["Yusimí", "Maikel", "Dayana"])
			title.ask_host()
			assert_true(title._question.other_button.visible)
			await _is_for_a_finger(title._question, "the question with three answers, %s" % language)
			frame.free()
			DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


func test_the_looks_and_the_invitation_fit_a_finger() -> void:
	for language: String in ["es", "en"]:
		var frame := _frame()
		Habla.set_locale(language)
		var root := (frame.shell.screen as TitleScreen)
		var pinta := (load("res://scenes/shell/pinta_screen.tscn") as PackedScene).instantiate() as PintaScreen
		root.add_child(pinta)
		pinta.ask(frame.shell.settings)
		await _is_for_a_finger(pinta, "the looks, %s" % language)
		assert_eq(pinta.preview_box.size, PintaScreen.MIRROR_PX * FingerMenus.FIGURE_SCALE, "a big mirror")
		assert_eq(pinta.preview.scale, Vector2.ONE * FingerMenus.FIGURE_SCALE, "and the figure as big in it")
		var stands: Vector2 = pinta.preview.position
		assert_eq((stands / FingerMenus.FIGURE_SCALE + Vector2(0.0, PlayerLook.FEET_PX)), PintaScreen.MIRROR_FEET, "on its floor")
		pinta.step(2, 1)
		assert_eq(pinta.preview.position, stands, "the figure stays where it was")
		await _is_for_a_finger(pinta, "a look of one's own, %s" % language)
		pinta.free()
		var invite := (load("res://scenes/shell/invite_screen.tscn") as PackedScene).instantiate() as InviteScreen
		root.add_child(invite)
		invite.bind(frame.shell.settings, 7777, "192.168.100.123")
		for written: String in ["", "1.2.3", "192.168.1.5"]:
			invite.field.text = written
			assert_false(invite.give())
			await _is_for_a_finger(invite, "the invitation with \"%s\", %s" % [written, language])
		for said: RouterPort.State in InviteScreen.ROUTER_LINES:
			invite._router.state = said
			invite._show_router()
			await _is_for_a_finger(invite, "the invitation with the router's line %d, %s" % [said, language])
		invite._router.state = RouterPort.State.CLOSED
		invite.free()
		var knock := (load("res://scenes/shell/toc_toc_screen.tscn") as PackedScene).instantiate() as TocTocScreen
		root.add_child(knock)
		knock.bind(frame.shell.settings, HouseNote.of(HouseNote.Kind.INVITES, "203.0.113.5", [], 7777), "203.0.113.5")
		for said: RouterPort.State in TocTocScreen.ROUTER_LINES:
			knock._router.state = said
			knock._show_router()
			knock.show_failed(NetManager.failure_text(NetFailure.Reason.NOBODY_CALLED, [], language))
			await _is_for_a_finger(knock, "toc, toc with the router's line %d, %s" % [said, language])
		knock._router.state = RouterPort.State.CLOSED
		frame.free()


func _long_played(frame: PhoneFrame) -> Perfil:
	var perfil := Perfil.load_from(Perfil.path_beside(frame.settings_path))
	perfil.runs = 23
	perfil.landings = 4
	perfil.best_mile = 90
	perfil.puntos = 7
	perfil.experiencia_level = 5
	for keepsake: KeepsakeData in Recuerdos.all():
		perfil.keepsakes.append(String(keepsake.id))
	perfil.endings.append(String(Finales.ids()[0]))
	perfil.run_log.assign([
		{"number": 23, "landed": true, "days": 14, "islands": 6, "end": "", "ending": String(Finales.ids()[0])},
		{"number": 22, "landed": false, "days": 9, "islands": 4, "end": "Sed", "ending": ""},
	])
	return perfil


func test_recuerdos_and_every_ending_fit_a_finger() -> void:
	for language: String in ["es", "en"]:
		var frame := _frame(PHONE_WITH_NO_BARS)
		Habla.set_locale(language)
		for old: bool in [false, true]:
			var perfil: Perfil = _long_played(frame) if old else Perfil.new(Perfil.path_beside(settings_path))
			var screen := RECUERDOS_SCENE.instantiate() as RecuerdosScreen
			frame.shell.screen.add_child(screen)
			screen.show_profile(perfil)
			assert_eq(screen.get_node(^"%List").get_child_count(), screen.ids.size(), "still found by its name")
			for id: StringName in screen.ids:
				screen.describe(id)
				await _is_for_a_finger(screen, "%s, %s" % [id, language])
			for boost: StringName in Puntos.tuning().boosts:
				screen.describe_boost(boost)
				await _is_for_a_finger(screen, "%s, %s" % [boost, language])
			screen.turn_page(true)
			for id: StringName in screen.ending_ids:
				screen.describe_ending(id)
				await _is_for_a_finger(screen, "%s, %s" % [id, language])
			screen.show_side(RecuerdosScreen.PageSide.SEEN)
			for sight: Sight in screen.seen_page.sights:
				screen.seen_page.describe(sight)
				await _is_for_a_finger(screen, "%s, %s" % [sight.name, language])
			assert_gt(screen.seen_page.words.size.x, 280.0, "nothing of the other sides takes its room")
			var closed: Button = screen.seen_page.buttons()[0]
			assert_eq(closed.theme_type_variation, RecuerdosScreen.LOCKED_LOOK)
			var pale := ThemeDB.get_project_theme().get_stylebox(&"normal", RecuerdosScreen.LOCKED_LOOK) as StyleBoxTexture
			assert_eq((closed.get_theme_stylebox(&"normal") as StyleBoxTexture).modulate_color, pale.modulate_color, "what is locked looks locked")
			assert_ne((screen.back_button.get_theme_stylebox(&"normal") as StyleBoxTexture).modulate_color, pale.modulate_color)
			screen.show_side(RecuerdosScreen.PageSide.RAFT)
			await _is_for_a_finger(screen, "RAFT, %s" % language)
			screen.show_side(RecuerdosScreen.PageSide.KEEPSAKES)
			await _is_for_a_finger(screen, "back to the first side, %s" % language)
			assert_true(FingerChecks.seen(screen.buttons()[0]).has_area())
			screen.free()
		frame.free()


func test_a_finger_drags_the_list_by_a_button_and_then_a_tap_chooses() -> void:
	var frame := _frame()
	# A headless screen counts as one a finger drags only with this.
	Input.emulate_touch_from_mouse = true
	var perfil: Perfil = _long_played(frame)
	var screen := RECUERDOS_SCENE.instantiate() as RecuerdosScreen
	frame.shell.screen.add_child(screen)
	screen.show_profile(perfil)
	await _frames(3)
	var list := screen.get_node(^"%List").get_parent().get_parent() as ScrollContainer
	assert_not_null(list)
	assert_eq(list.scroll_deadzone, FingerMenus.DEADZONE)
	var at: Vector2 = frame.picture.position + screen.buttons()[4].get_global_rect().get_center() * frame.fit.scale
	var finger := InputEventScreenTouch.new()
	finger.position = at
	finger.pressed = true
	get_window().push_input(finger, true)
	for step: int in 10:
		var drag := InputEventScreenDrag.new()
		drag.position = at - Vector2(0.0, 8.0 * (step + 1) * frame.fit.scale)
		get_window().push_input(drag, true)
		await _frames(1)
	var up := InputEventScreenTouch.new()
	up.position = at - Vector2(0.0, 80.0 * frame.fit.scale)
	get_window().push_input(up, true)
	await _frames(2)
	assert_gt(list.scroll_vertical, 60)
	assert_eq(perfil.chosen().size(), 0, "nothing is chosen on the way")
	list.scroll_vertical = 0
	await _frames(3)
	await _tap_on(frame, screen.buttons()[1])
	assert_eq(Array(perfil.chosen()), [screen.ids[1]])


# A finger's screen, a long profile in it and its list.
func _recuerdos(frame: PhoneFrame) -> RecuerdosScreen:
	Input.emulate_touch_from_mouse = true
	var perfil: Perfil = _long_played(frame)
	var screen := RECUERDOS_SCENE.instantiate() as RecuerdosScreen
	frame.shell.screen.add_child(screen)
	screen.show_profile(perfil)
	return screen


func test_a_tap_beside_a_row_that_rolls_is_still_a_tap() -> void:
	var frame := _frame()
	var screen := _recuerdos(frame)
	await _frames(3)
	var list := screen.get_node(^"%List").get_parent().get_parent() as ScrollContainer
	var first: Button = screen.buttons()[0]
	for above: float in [5.0, 9.0, 13.0]:
		await _tap(frame, first.get_global_rect().position + Vector2(40.0, -above), Vector2(0.7, 0.0))
		assert_true(screen.perfil.chosen().has(String(screen.ids[0])), "%d pixels above it" % above)
		await _tap_on(frame, first)
		assert_eq(screen.perfil.chosen().size(), 0)
	assert_eq(list.scroll_vertical, 0, "and the list did not move")


func test_a_row_cut_by_the_lists_edge_is_chosen_where_it_is() -> void:
	var frame := _frame()
	var screen := _recuerdos(frame)
	await _frames(3)
	var list := screen.get_node(^"%List").get_parent().get_parent() as ScrollContainer
	var bottom: float = list.get_global_rect().end.y
	for scrolled: int in [0, 10, 25]:
		list.scroll_vertical = scrolled
		await _frames(2)
		var cut: Array[Button] = screen.buttons().filter(func(button: Button) -> bool:
			var rect: Rect2 = button.get_global_rect()
			return rect.position.y < bottom - 4.0 and rect.end.y > bottom)
		if cut.is_empty():
			continue
		var row: Button = cut[0]
		var top: float = row.get_global_rect().position.y
		for part: float in [0.5, 0.9]:
			var before: int = screen.perfil.chosen().size()
			await _tap(frame, Vector2(60.0, lerpf(top, bottom, part)))
			assert_ne(screen.perfil.chosen().size(), before, "%s at %.1f of what shows, scrolled %d" % [row.text, part, scrolled])
			assert_eq(list.scroll_vertical, scrolled, "the list stays")
	assert_true(list.follow_focus, "for a gamepad it follows again")


func test_a_finger_on_a_list_that_glides_only_stops_it() -> void:
	var frame := _frame()
	var screen := _recuerdos(frame)
	await _frames(3)
	var list := screen.get_node(^"%List").get_parent().get_parent() as ScrollContainer
	var from: Vector2 = screen.buttons()[5].get_global_rect().get_center()
	var finger := InputEventScreenTouch.new()
	finger.position = frame.picture.position + from * frame.fit.scale
	finger.pressed = true
	get_window().push_input(finger, true)
	for step: int in 6:
		_drag(frame, from - Vector2(0.0, 12.0 * (step + 1)))
		await _frames(1)
	var up := InputEventScreenTouch.new()
	up.position = frame.picture.position + (from - Vector2(0.0, 72.0)) * frame.fit.scale
	get_window().push_input(up, true)
	await _frames(1)
	assert_eq(frame._gliding, [list] as Array[ScrollContainer], "let go, it still moves")
	var points: int = screen.perfil.puntos
	await _tap(frame, list.get_global_rect().get_center())
	assert_eq([screen.perfil.chosen().size(), screen.perfil.puntos], [0, points], "nothing chosen and nothing spent")
	assert_eq(frame._gliding.size(), 0, "and it stopped")
	await _tap(frame, list.get_global_rect().get_center())
	assert_ne([screen.perfil.chosen().size(), screen.perfil.puntos], [0, points], "the next tap chooses")


func test_the_checks_themselves_find_what_is_wrong() -> void:
	var frame := _frame()
	var root := Control.new()
	root.theme = FingerMenus.theme()
	root.size = PhoneFit.BASE
	frame.shell.screen.add_child(root)
	var button := func(at: Vector2, words: String = "Volver") -> Button:
		var made := Button.new()
		made.text = words
		made.position = at
		return made
	var label := func(at: Vector2, words: String = "Un viaje largo") -> Label:
		var made := Label.new()
		made.text = words
		made.position = at
		return made
	var trimmed := func(control: Control) -> Control:
		control.set(&"text_overrun_behavior", TextServer.OVERRUN_TRIM_ELLIPSIS)
		control.custom_minimum_size.x = 50.0
		control.set_deferred(&"size", Vector2(50.0, FingerMenus.TALL))
		return control
	var covering := PanelContainer.new()
	covering.size = Vector2(200.0, 80.0)
	var small := PanelContainer.new()
	small.size = Vector2(60.0, 40.0)
	var held := Control.new()
	held.add_child(label.call(Vector2(20.0, 0.0)))
	small.add_child(held)
	var cutting := Control.new()
	cutting.clip_contents = true
	cutting.size = Vector2(40.0, 40.0)
	cutting.add_child(label.call(Vector2.ZERO))
	for wrong: Array in [
		["is over", [button.call(Vector2.ZERO), button.call(Vector2(10.0, 10.0))]],
		["is over", [button.call(Vector2.ZERO), label.call(Vector2(10.0, 10.0))]],
		["is over", [label.call(Vector2.ZERO), label.call(Vector2(10.0, 4.0))]],
		["is over", [button.call(Vector2.ZERO), covering]],
		["loses its end", [trimmed.call(label.call(Vector2.ZERO))]],
		["loses its end", [trimmed.call(button.call(Vector2.ZERO, "Un viaje muy largo"))]],
		["runs out of", [small]],
		["runs out of", [cutting]],
		["is off the picture", [label.call(Vector2(600.0, 0.0))]],
	]:
		for control: Control in wrong[1]:
			root.add_child(control)
		await _frames(3)
		var found: PackedStringArray = FingerChecks.slips(root)
		assert_eq(found.size(), 1, str(found))
		assert_true(" ".join(found).contains(wrong[0]), "%s: %s" % [wrong[0], found])
		for control: Control in wrong[1]:
			control.free()
	root.add_child(button.call(Vector2.ZERO))
	root.add_child(label.call(Vector2(0.0, 60.0)))
	await _frames(3)
	assert_eq(FingerChecks.slips(root), PackedStringArray(), "nothing wrong, nothing found")


func test_an_arrow_goes_back_to_the_look_before() -> void:
	var frame := _frame()
	var screen := (load("res://scenes/shell/pinta_screen.tscn") as PackedScene).instantiate() as PintaScreen
	frame.shell.screen.add_child(screen)
	screen.ask(frame.shell.settings)
	await _frames(3)
	var first: String = screen.shown_pinta()
	var arrows: Node = screen.hair_button.get_parent()
	await _tap_on(frame, arrows.get_child(2) as Button)
	assert_ne(screen.shown_pinta(), first)
	await _tap_on(frame, arrows.get_child(0) as Button)
	assert_eq(screen.shown_pinta(), first)


# --- the glass and one player -----------------------------------------------------------------------

func test_back_is_in_the_bar_and_never_over_a_menu() -> void:
	var controls := TouchControls.new()
	controls.send = func(_event: InputEvent) -> void: pass
	add_child_autofree(controls)
	controls.set_process(false)
	var shell := GameShell.new()
	autofree(shell)
	shell.flow = GameShell.Flow.LOBBY
	controls.shell = shell
	var wide := PhoneFit.new(Vector2(WIDE_PHONE))
	controls.lay_out(wide)
	controls.set_mode(TouchControls.Mode.WINDOW)
	var beside_the_hand: Vector2 = controls.button(&"back").center
	controls.set_mode(TouchControls.Mode.MENU)
	var back: TouchButton = controls.button(&"back")
	assert_true(back.shown)
	assert_gte(back.center.x - back.radius, wide.bar() + PhoneFit.BASE.x, "off the picture")
	# The camera hole in that bar, a shorter phone, and both.
	for glass: Array in [[Vector2(2400.0, 1080.0), 2272.0], [Vector2(2160.0, 1080.0), 2160.0], [Vector2(2340.0, 1080.0), 2260.0], [Vector2(1480.0, 720.0), 1480.0]]:
		var narrow := PhoneFit.new(glass[0], Rect2(Vector2.ZERO, Vector2(glass[1], glass[0].y)))
		assert_true(narrow.has_bars(), str(glass))
		controls.lay_out(narrow)
		assert_gte(back.center.x - back.radius, narrow.bar() + PhoneFit.BASE.x - 0.01, "off the picture on %s" % str(glass))
		assert_lte(back.center.x + back.radius, narrow.right() + 0.01, "and on the glass on %s" % str(glass))
		assert_gte(back.radius, 15.0, "and still a finger's")
	controls.lay_out(wide)
	controls.set_mode(TouchControls.Mode.WINDOW)
	assert_eq(back.center, beside_the_hand)
	controls.lay_out(PhoneFit.new(Vector2(PHONE_WITH_NO_BARS)))
	controls.set_mode(TouchControls.Mode.MENU)
	assert_false(back.shown, "every menu has its own way out")


func test_alone_with_fingers_from_the_name_to_a_run() -> void:
	var frame := _frame()
	var shell: GameShell = frame.shell
	var title := shell.screen as TitleScreen
	await _frames(3)
	assert_true(title.name_prompt.field.get_global_rect().has_point(CHECKS_NAME))
	assert_true(title.name_prompt.done_button.get_global_rect().has_point(CHECKS_NAME_DONE))
	title.name_prompt.field.text = "Yusimí"
	await _tap(frame, CHECKS_NAME_DONE)
	assert_null(title.name_prompt)
	assert_eq(shell.settings.player_name, "Yusimí")
	await _tap_on(frame, title.buttons()[0])
	await _frames(3)
	var first: Button = title.oficio_screen.buttons()[0]
	assert_true(first.get_global_rect().has_point(CHECKS_OFICIO))
	await _tap(frame, CHECKS_OFICIO)
	assert_eq(shell.flow, GameShell.Flow.TITLE, "the first tap only shows it")
	await _tap(frame, CHECKS_OFICIO)
	await FingerChecks.loaded(frame)
	assert_eq(shell.flow, GameShell.Flow.RUN)
	assert_eq(shell.session.peer_ids().size(), 1)
