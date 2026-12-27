extends GutTest
## la-zurda: a phone's glass turned round, with the stick under the right thumb and the buttons under the left
## one, for whoever ticks "Modo zurdo". Whoever does not has the glass there was.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
const PHONE_WITH_NO_BARS: Vector2i = Vector2i(1920, 1080)
const SCREENS: Array[Vector2] = [Vector2(2400.0, 1080.0), Vector2(2340.0, 1080.0), Vector2(1600.0, 720.0), Vector2(1920.0, 1080.0), Vector2(2560.0, 1600.0)]
const HOLE_PX: float = 128.0

var settings_path: String = UserTmp.path("test_la_zurda.cfg")
var window_size: Vector2i = Vector2i.ZERO
var sent: Array[InputEvent] = []


func before_each() -> void:
	window_size = get_window().size
	sent.clear()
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


func _controls(left_handed: bool, fit: PhoneFit) -> TouchControls:
	var controls := TouchControls.new()
	add_child_autofree(controls)
	controls.set_process(false)
	controls.send = func(event: InputEvent) -> void: sent.append(event)
	controls.left_handed = left_handed
	controls.lay_out(fit)
	return controls


func _frame(screen: Vector2i = WIDE_PHONE) -> PhoneFrame:
	get_window().size = screen
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	var title := frame.shell.screen as TitleScreen
	if title.name_prompt != null:
		title.name_prompt.skip()
	Input.emulate_touch_from_mouse = true
	return frame


# Each phone, with its camera hole at the left, at the right or nowhere.
func _fits() -> Array[PhoneFit]:
	var fits: Array[PhoneFit] = []
	for screen: Vector2 in SCREENS:
		for safe: Rect2 in [Rect2(), Rect2(HOLE_PX, 0.0, screen.x - HOLE_PX, screen.y), Rect2(0.0, 0.0, screen.x - HOLE_PX, screen.y)]:
			fits.append(PhoneFit.new(screen, safe))
	return fits


func _axis(axis: JoyAxis) -> float:
	var value: float = 0.0
	for event: InputEvent in sent:
		var pull := event as InputEventJoypadMotion
		if pull != null and pull.axis == axis:
			value = pull.axis_value
	return value


# --- the glass --------------------------------------------------------------------------------------

func test_the_thumbs_change_sides_and_nothing_else_does() -> void:
	for fit: PhoneFit in _fits():
		var right := _controls(false, fit)
		var left := _controls(true, fit)
		var middle: float = (fit.left() + fit.right()) / 2.0
		assert_gt(left.stick_rest().x, middle)
		assert_lt(right.stick_rest().x, middle)
		for id: StringName in [&"hand", &"use", &"attack", &"crouch", &"give", &"card"]:
			assert_lt(left.button(id).center.x, middle, "%s on %s" % [id, fit.screen])
			assert_almost_eq(left.button(id).center.x + right.button(id).center.x, 2.0 * middle, 0.01)
			assert_eq([left.button(id).center.y, left.button(id).radius], [right.button(id).center.y, right.button(id).radius])


func test_every_button_stays_on_the_glass_and_apart() -> void:
	for fit: PhoneFit in _fits():
		var controls := _controls(true, fit)
		var usable := Rect2(fit.left(), 0.0, fit.right() - fit.left(), fit.size().y).grow(0.01)
		for mode: TouchControls.Mode in [TouchControls.Mode.PLAY, TouchControls.Mode.WINDOW, TouchControls.Mode.PLAY]:
			controls.set_mode(mode)
			var shown: Array[TouchButton] = controls.buttons.filter(func(made: TouchButton) -> bool: return made.shown)
			for made: TouchButton in shown:
				var called: String = "%s on %s in %d" % [made.id, fit.screen, mode]
				assert_true(usable.encloses(Rect2(made.center, Vector2.ZERO).grow(made.radius)), called)
				if mode == TouchControls.Mode.PLAY:
					assert_gte(made.center.distance_to(controls.stick_rest()), made.radius + TouchControls.STICK_RADIUS, "%s and the stick" % called)
				for other: TouchButton in shown:
					if other != made:
						assert_gte(made.center.distance_to(other.center), made.radius + other.radius, "%s and %s" % [called, other.id])


func test_with_no_bars_a_windows_buttons_stay_off_its_rows() -> void:
	var fit := PhoneFit.new(Vector2(PHONE_WITH_NO_BARS))
	var left := _controls(true, fit)
	var right := _controls(false, fit)
	for controls: TouchControls in [left, right]:
		controls.set_mode(TouchControls.Mode.WINDOW)
	for id: StringName in [&"hand", &"back", &"up", &"down"]:
		assert_eq(left.button(id).center, right.button(id).center, "the rows are at the left: %s" % id)
	var room: Vector2 = left.bag_room(TouchBag.TOP_PX)
	left.set_mode(TouchControls.Mode.PLAY)
	assert_eq(left.bag_room(TouchBag.TOP_PX), room, "the bag's row is laid out for play whatever is open")
	assert_lt(left.button(&"hand").center.x, 100.0)
	for id: StringName in TouchControls.NEVER_TURNED_ON_PICTURE:
		assert_eq(left.button(id).center, right.button(id).center, "off the player's numbers: %s" % id)


func test_left_is_at_the_left_of_right() -> void:
	for fit: PhoneFit in _fits():
		var controls := _controls(true, fit)
		for mode: TouchControls.Mode in [TouchControls.Mode.PLAY, TouchControls.Mode.WINDOW]:
			controls.set_mode(mode)
			for watching: bool in [false, true]:
				controls._watching = watching
				controls._put_sideways()
				assert_lt(controls.button(&"left").center.x, controls.button(&"right").center.x, "%s in %d, watching %s" % [fit.screen, mode, watching])


func test_the_bags_row_fits_between_them() -> void:
	for fit: PhoneFit in _fits():
		var controls := _controls(true, fit)
		# The other hand's glass with the camera hole at the other side too.
		var mirrored := _controls(false, PhoneFit.new(fit.screen, Rect2(fit.inset_right * fit.scale, 0.0, fit.screen.x - (fit.inset_left + fit.inset_right) * fit.scale, fit.screen.y)))
		var room: Vector2 = controls.bag_room(TouchBag.TOP_PX)
		var usual: Vector2 = mirrored.bag_room(TouchBag.TOP_PX)
		var called: String = "%s: %s where the other hand has %s" % [fit.screen, room, usual]
		assert_almost_eq(room.y - room.x, usual.y - usual.x, 2.0, called)
		var row: Rect2 = TouchBag.row_of(GlassPicture.SLOTS, room)
		for id: StringName in [&"hand", &"use", &"attack", &"crouch"]:
			var made: TouchButton = controls.button(id)
			var center: Vector2 = fit.to_picture(made.center * fit.scale)
			assert_gt(center.distance_to(center.clamp(row.position, row.end)), made.radius, "%s, %s" % [called, id])


# --- the thumbs -------------------------------------------------------------------------------------

func test_the_right_thumb_walks_and_runs_every_way() -> void:
	for fit: PhoneFit in _fits():
		var controls := _controls(true, fit)
		controls.set_mode(TouchControls.Mode.PLAY)
		var rest: Vector2 = controls.stick_rest()
		assert_false(controls.press(3, Vector2(fit.bar() + 200.0, 250.0)), "the other half is the picture's")
		for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN, Vector2(1.0, 1.0).normalized()]:
			var edge: Vector2 = (rest + way * 60.0).clamp(Vector2.ZERO, fit.size() - Vector2(2.0, 2.0))
			assert_true(controls.press(0, rest))
			controls.drag(0, rest + way * 25.0)
			assert_almost_eq(Vector2(_axis(JOY_AXIS_LEFT_X), _axis(JOY_AXIS_LEFT_Y)), way, Vector2(0.01, 0.01), "%s on %s" % [way, fit.screen])
			assert_false(controls._running, "a short push %s walks on %s" % [way, fit.screen])
			controls.drag(0, edge)
			assert_true(controls._running, "to the edge %s runs on %s" % [way, fit.screen])
			controls.release(0)


# --- the phone --------------------------------------------------------------------------------------

func test_the_box_turns_the_glass_at_once_and_is_kept() -> void:
	for screen: Vector2i in [WIDE_PHONE, PHONE_WITH_NO_BARS]:
		for language: String in ["es", "en"]:
			var frame := _frame(screen)
			Habla.set_locale(language)
			frame.shell.show_settings()
			var ajustes := frame.shell.screen as SettingsScreen
			ajustes.open_comfort()
			await _frames(3)
			assert_eq(FingerChecks.slips(ajustes.comfort_screen), PackedStringArray(), language)
			var box := ajustes.comfort_screen.find_child("LeftHand", true, false) as CheckBox
			assert_false(box.button_pressed)
			var hand: Vector2 = frame.controls.button(&"hand").center
			box.button_pressed = true
			await _frames(2)
			assert_lt(frame.controls.button(&"hand").center.x, hand.x)
			assert_true(GameSettings.load_from(settings_path).left_handed)
			ajustes._on_comfort_closed()
			frame.shell.show_controls()
			await _frames(3)
			var picture := (frame.shell.screen as ControlsCard).find_child("Glass", true, false) as GlassPicture
			_reads_clear(picture, "%s, %s" % [str(screen), language])
			frame.free()
			# The next start of the game has it so from its first picture.
			frame = _frame(screen)
			assert_lt(frame.controls.button(&"hand").center.x, hand.x)
			frame.shell.settings.left_handed = false
			frame.shell.settings.save()
			await _frames(2)
			assert_eq(frame.controls.button(&"hand").center, hand)
			frame.free()


# "Controles": nothing written stands on a button, on the stick or outside the glass.
func _reads_clear(picture: GlassPicture, what: String) -> void:
	var glass: TouchControls = picture.glass
	var discs: Array[Array] = [[picture._from + glass.stick_rest() * picture._px, TouchControls.STICK_RADIUS * picture._px, "the stick"]]
	for id: StringName in picture._words:
		discs.append([picture.place_of(id), glass.button(id).radius * picture._px, String(id)])
	var body := Rect2(picture._from, glass.fit.size() * picture._px)
	var labels: Array[Node] = picture.get_children()
	for node: Node in labels:
		var label := node as Label
		var words := Rect2(label.position, label.size)
		assert_true(body.encloses(words), "%s is on the glass, %s" % [label.text, what])
		for disc: Array in discs:
			var near: Vector2 = (disc[0] as Vector2).clamp(words.position, words.end)
			assert_gt(near.distance_to(disc[0]), float(disc[1]), "%s is off %s, %s" % [label.text, disc[2], what])
		for other: Node in labels:
			if other != node:
				assert_false(words.intersects(Rect2((other as Label).position, (other as Label).size)), "%s and %s, %s" % [label.text, (other as Label).text, what])


# que-se-vea-de-lejos: the map's button and the chat's stand lower with no bars, at the side of a left-hander's stick.
func test_the_stick_begins_under_the_buttons_that_never_turn() -> void:
	for fit: PhoneFit in _fits():
		var controls := _controls(true, fit)
		controls.set_mode(TouchControls.Mode.PLAY)
		if fit.has_bars():
			continue
		for id: StringName in TouchControls.NEVER_TURNED_ON_PICTURE:
			var made: TouchButton = controls.button(id)
			assert_false(controls._is_sticks(made.center + Vector2(0.0, made.radius + TouchControls.SLACK - 1.0)), "%s, %s" % [id, str(fit.size())])
		assert_true(controls._is_sticks(controls.stick_rest()))
		assert_true(controls._is_sticks(controls.stick_rest() - Vector2(0.0, 100.0)), "with room over it")


func test_a_run_alone_is_walked_with_the_right_thumb() -> void:
	var settings := GameSettings.new(settings_path)
	settings.left_handed = true
	settings.save()
	var frame := _frame()
	frame.shell.start_solo()
	await FingerChecks.loaded(frame)
	assert_eq(frame.shell.session.peer_ids().size(), 1)
	await _frames(4)
	assert_eq(frame.controls.mode, TouchControls.Mode.PLAY)
	var body: PlayerBody = frame.controls.body()
	var from: Vector2 = body.global_position
	var rest: Vector2 = frame.controls.stick_rest() * frame.fit.scale
	assert_gt(rest.x, WIDE_PHONE.x / 2.0)
	for step: Vector2 in [Vector2.ZERO, Vector2(-90.0, 0.0)]:
		var event: InputEvent = InputEventScreenDrag.new() if step != Vector2.ZERO else InputEventScreenTouch.new()
		event.set(&"position", rest + step)
		if event is InputEventScreenTouch:
			(event as InputEventScreenTouch).pressed = true
		get_window().push_input(event, true)
	for i: int in 40:
		await get_tree().physics_frame
	assert_lt(body.global_position.x, from.x - 4.0, "it walks to the left")
	var up := InputEventScreenTouch.new()
	up.position = rest
	get_window().push_input(up, true)
	await _frames(2)


func test_a_computer_has_no_such_box() -> void:
	var screen := (load("res://scenes/shell/comfort_screen.tscn") as PackedScene).instantiate() as ComfortScreen
	add_child_autofree(screen)
	screen.ask(GameSettings.new(settings_path))
	await _frames(2)
	assert_null(screen.find_child("LeftHand", true, false))
