extends GutTest
## con-el-telefono-callao: a phone with its volume at zero writes what is heard, where no thumb is. 1 player,
## offline.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const SOUND: PackedScene = preload("res://scenes/shell/sound_screen.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
const SCREENS: Array[Vector2] = [Vector2(2400.0, 1080.0), Vector2(2340.0, 1080.0), Vector2(1600.0, 720.0), Vector2(1920.0, 1080.0), Vector2(2560.0, 1600.0)]
const HOLE_PX: float = 128.0

var settings_path: String = UserTmp.path("test_con_el_telefono_callao.cfg")
var window_size: Vector2i = Vector2i.ZERO
var volume: int = 0


func before_each() -> void:
	window_size = get_window().size
	volume = 0
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	TouchNames.away = false
	PlayerInput.one_press = false
	WrittenSounds.on = false
	WrittenSounds.unasked = false
	WrittenSounds.corner = WrittenSounds.CORNER
	WrittenSounds.at_right = false
	WrittenSounds.room_px = WrittenSounds.ROOM_PX
	RecipeNote.right_px = RecipeNote.VIEW_WIDTH_PX - RecipeNote.EDGE_PX
	Letra.size = Letra.Size.NORMAL
	get_window().size = window_size
	get_tree().paused = false
	NetManager.leave()
	Habla.set_locale("es")
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _frame(screen: Vector2i = WIDE_PHONE) -> PhoneFrame:
	get_window().size = screen
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	frame.quiet.volume = func() -> int: return volume
	add_child_autofree(frame)
	return frame


func _written() -> WrittenSounds:
	var written := WrittenSounds.new()
	written.set_process(false)
	add_child_autofree(written)
	return written


# --- when -------------------------------------------------------------------------------------------

func test_a_silent_phone_writes_with_nobody_asking() -> void:
	var frame := _frame()
	await wait_process_frames(2)
	assert_false(frame.shell.settings.written_sounds, "the box is not ticked")
	var written := _written()
	assert_true(WrittenSounds.writes())
	written.step(0.0)
	AudioManager.play_sfx_at(&"dog_bark", -6.0, -0.7)
	written.step(0.0)
	assert_eq(written.texts(), ["Teléfono callao", "Ladrido"] as Array[String])
	assert_eq(written.side_of("Ladrido"), -1)
	volume = 4
	await wait_seconds(PhoneQuiet.LOOK_S + 0.3)
	assert_false(WrittenSounds.writes(), "the volume is up")
	written.step(0.0)
	assert_false(written.visible)


func test_a_phone_with_its_volume_up_writes_nothing() -> void:
	volume = 1
	_frame()
	await wait_process_frames(2)
	assert_false(WrittenSounds.writes())


func test_a_phone_that_does_not_say_is_one_that_sounds() -> void:
	volume = PhoneQuiet.UNKNOWN
	_frame()
	await wait_process_frames(2)
	assert_false(WrittenSounds.writes())


func test_the_box_shows_what_is_so_and_touching_it_decides() -> void:
	var frame := _frame()
	await wait_process_frames(2)
	var screen := SOUND.instantiate() as SoundScreen
	add_child_autofree(screen)
	screen.ask(frame.shell.settings)
	assert_true(screen.written_box.button_pressed, "sounds are being written")
	screen.written_box.button_pressed = false
	frame.shell.apply_volume()
	await wait_process_frames(2)
	assert_false(WrittenSounds.writes(), "unticked with the phone still silent")
	assert_true(GameSettings.load_from(settings_path).written_chosen, "and it is kept")
	screen.written_box.button_pressed = true
	frame.shell.apply_volume()
	volume = 5
	await wait_seconds(PhoneQuiet.LOOK_S + 0.3)
	assert_true(WrittenSounds.writes(), "ticked: whatever the volume")


func test_the_box_follows_the_phones_own_keys_until_it_is_touched() -> void:
	var frame := _frame()
	await wait_process_frames(2)
	var screen := SOUND.instantiate() as SoundScreen
	add_child_autofree(screen)
	screen.ask(frame.shell.settings)
	for level: int in [5, 0]:
		volume = level
		await wait_seconds(PhoneQuiet.LOOK_S + 0.3)
		assert_eq(screen.written_box.button_pressed, level == 0, "volume %d" % level)
	assert_false(frame.shell.settings.written_chosen, "nobody has chosen")


func test_why_is_said_once_for_each_silence_and_in_english_too() -> void:
	Habla.set_locale("en")
	var written := _written()
	WrittenSounds.unasked = true
	written.step(0.0)
	assert_eq(written.texts(), ["Phone on mute"] as Array[String])
	written.step(WrittenSounds.WHY_S + 0.1)
	written.step(0.0)
	assert_eq(written.texts(), [] as Array[String])
	WrittenSounds.unasked = false
	written.step(0.0)
	WrittenSounds.unasked = true
	written.step(0.0)
	assert_eq(written.texts().size(), 1)
	for text: String in WrittenSounds.WHY.values():
		assert_lte(text.length(), WrittenSounds.GLYPHS)


func test_a_computer_asks_no_volume_and_keeps_its_corner() -> void:
	var written := _written()
	assert_false(WrittenSounds.writes())
	WrittenSounds.on = true
	AudioManager.play_sfx(&"thunder")
	written.step(0.0)
	assert_eq(written.texts(), ["Trueno"] as Array[String], "no word about a phone")
	assert_eq(written.position + Vector2(0.0, written.size.y), WrittenSounds.CORNER)


# --- where ------------------------------------------------------------------------------------------

# Each phone, with its camera hole at the left, at the right or nowhere.
func _fits() -> Array[PhoneFit]:
	var fits: Array[PhoneFit] = []
	for screen: Vector2 in SCREENS:
		for safe: Rect2 in [Rect2(), Rect2(HOLE_PX, 0.0, screen.x - HOLE_PX, screen.y), Rect2(0.0, 0.0, screen.x - HOLE_PX, screen.y)]:
			fits.append(PhoneFit.new(screen, safe))
	return fits


func test_what_is_written_is_clear_of_thumbs_and_bag_on_every_phone() -> void:
	WrittenSounds.on = true
	for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
		Letra.size = size
		_on_every_phone()


func _on_every_phone() -> void:
	var written := _written()
	for fit: PhoneFit in _fits():
		for left_handed: bool in [false, true]:
			var controls := TouchControls.new()
			add_child_autofree(controls)
			controls.set_process(false)
			controls.left_handed = left_handed
			controls.lay_out(fit)
			for mode: TouchControls.Mode in [TouchControls.Mode.PLAY, TouchControls.Mode.WINDOW]:
				controls.set_mode(mode)
				controls.place_written(true)
				# As wide as a row gets.
				for word: String in ["Mosquitos cerca", "Chapoteo grande", "Motor de lancha"]:
					written.say(word, 60.0, 0.0, word.begins_with("Motor"))
				written.step(0.0)
				assert_gte(written.texts().size(), 2)
				assert_true(written.texts().has("Motor de lancha"), "a warning that goes on is not the one left out")
				_is_clear(controls, Rect2(written.position, written.size), "%s, hole %s, left-handed %s, %s" % [fit.screen, fit.inset_left, left_handed, mode])


func _is_clear(controls: TouchControls, here: Rect2, called: String) -> void:
	assert_true(Rect2(Vector2.ZERO, PhoneFit.BASE).encloses(here), "%s: %s" % [called, here])
	assert_eq(here.get_center().x > PhoneFit.BASE.x / 2.0, controls.left_handed and controls.mode == TouchControls.Mode.PLAY, called)
	assert_lte(here.end.y, TouchBag.TOP_PX, "%s: over the bag" % called)
	var discs: Array[Rect2] = []
	if controls.mode == TouchControls.Mode.PLAY:
		discs.append(Rect2(controls.stick_rest(), Vector2.ZERO).grow(TouchControls.STICK_RADIUS))
	for made: TouchButton in controls.buttons:
		if made.shown:
			discs.append(Rect2(made.center, Vector2.ZERO).grow(made.radius))
	if controls.mode == TouchControls.Mode.WINDOW:
		for window: Rect2 in [HudHoldPanel.tallest(), CraftList.window(), RecipeNote.rect_for(4, CraftList.window())]:
			assert_false(window.intersects(here), "%s: the window %s over %s" % [called, window, here])
	for disc: Rect2 in discs:
		var on_picture := Rect2(controls.fit.to_picture(disc.position * controls.fit.scale), disc.size)
		assert_false(on_picture.intersects(here), "%s: %s over %s" % [called, on_picture, here])


# la-jaba-dice-que-no: the words stand where the arrow to the raft may be, and it steps aside.
func test_the_arrow_to_the_raft_is_on_show_whatever_is_written() -> void:
	var frame := _frame()
	frame.shell.start_solo()
	await FingerChecks.loaded(frame)
	frame.set_process(false)
	WrittenSounds.on = true
	Letra.size = Letra.Size.LARGE
	var written := _written()
	var arrow := SiteArrow.new()
	arrow.session = frame.shell.session
	add_child_autofree(arrow)
	arrow.sheltering = true
	arrow.shelter = Vector2.ZERO
	var here: Array[Rect2] = [Rect2()]
	arrow.avoid = func() -> Array[Rect2]: return here
	var frame_was: Rect2 = SiteArrow.frame
	var hidden: int = 0
	for fit: PhoneFit in _fits():
		for left_handed: bool in [false, true]:
			var controls := TouchControls.new()
			add_child_autofree(controls)
			controls.set_process(false)
			controls.left_handed = left_handed
			controls.lay_out(fit)
			controls.set_mode(TouchControls.Mode.PLAY)
			controls.place_written(true)
			for word: String in ["Mosquitos cerca", "Motor de lancha"]:
				written.say(word, 60.0, 0.0, word.begins_with("Motor"))
			written.step(0.0)
			here[0] = Rect2(written.position, written.size)
			SiteArrow.frame = controls.arrow_frame()
			for degrees: int in range(0, 360, 2):
				var point: Vector2 = SiteArrow.CENTRE + Vector2.from_angle(deg_to_rad(degrees)) * 900.0
				arrow.to_hud = func(_from: Vector2) -> Vector2: return point
				TouchNames.on = true
				arrow.tick()
				if not arrow.shown() or arrow.arrow_rect().intersects(here[0]) or not SiteArrow.frame.encloses(arrow.arrow_rect()):
					fail_test("%s, hole %s, left-handed %s, %d degrees: %s" % [fit.screen, fit.inset_left, left_handed, degrees, arrow.arrow_rect()])
				TouchNames.on = false
				arrow.tick()
				hidden += 0 if arrow.shown() else 1
	# techo-que-tape: over a roof it means that one, so there it never steps aside.
	arrow.marks = true
	arrow.to_hud = func(_from: Vector2) -> Vector2: return SiteArrow.CENTRE
	here[0] = Rect2()
	TouchNames.on = true
	arrow.tick()
	var over: Rect2 = arrow.arrow_rect()
	here[0] = over
	arrow.tick()
	TouchNames.on = false
	SiteArrow.frame = frame_was
	assert_true(over.has_area(), "the arrow stands over the roof")
	assert_false(arrow.shown(), "a window over the roof hides it")
	assert_gt(hidden, 0, "with no glass it stays away from under a window, as ever")


func test_with_a_gamepad_it_goes_back_to_its_corner() -> void:
	var frame := _frame(Vector2i(1920, 1080))
	await wait_process_frames(2)
	assert_ne(WrittenSounds.corner, WrittenSounds.CORNER)
	frame.put_glass(false)
	assert_eq(WrittenSounds.corner, WrittenSounds.CORNER)
	frame.put_glass(true)
	assert_ne(WrittenSounds.corner, WrittenSounds.CORNER)
	await wait_process_frames(6)
