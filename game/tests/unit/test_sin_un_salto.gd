extends GutTest
## sin-un-salto: from the tap on the icon to the title a phone shows one ground, and the title comes up out of it.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const PHONE: Vector2i = Vector2i(2400, 1080)
const PRESETS: String = "res://export_presets.cfg"
const OPTIONS: String = "preset.2.options"

var settings_path: String = UserTmp.path("test_sin_un_salto.cfg")
var window_size: Vector2i = Vector2i.ZERO


func before_each() -> void:
	window_size = get_window().size
	NetManager.start_solo()


func after_each() -> void:
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	get_window().size = window_size
	NetManager.leave()
	Habla.set_locale("es")
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _frame() -> PhoneFrame:
	get_window().size = PHONE
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	return frame


func test_alone_the_title_is_made_under_the_ground_and_comes_up_out_of_it() -> void:
	var frame := _frame()
	assert_null(frame.get_node_or_null(^"Opening"), "only when the phone opens the game")
	var draws: SubViewport.UpdateMode = frame.view.render_target_update_mode
	var opening := frame.open_softly()
	watch_signals(opening)
	opening.set_process(false)
	assert_eq(opening.ground.color, RenderingServer.get_default_clear_color(), "the bars beside the title are of the same")
	assert_eq(opening.ground.get_global_rect().size, Vector2(PHONE), "the whole glass")
	assert_gt(opening.layer, (frame.get_node(^"Glass") as CanvasLayer).layer, "the buttons too")
	opening._process(0.016)
	assert_eq(frame.view.render_target_update_mode, SubViewport.UPDATE_DISABLED, "the first picture is the ground and no more")
	for picture: int in PhoneOpening.UNDER:
		opening._process(2.0)
		assert_eq(frame.view.render_target_update_mode, draws, "the title is drawn")
		assert_eq(opening.ground.modulate.a, 1.0, "under it, slow as it may be")
	opening._process(2.0)
	assert_between(opening.ground.modulate.a, 0.5, 0.999, "one slow picture is not all of it")
	var before: float = opening.ground.modulate.a
	var pictures: int = 0
	while not opening.is_queued_for_deletion() and pictures < 60:
		opening._process(1.0 / 30.0)
		assert_lte(opening.ground.modulate.a, before)
		before = opening.ground.modulate.a
		pictures += 1
	assert_almost_eq(before, 0.0, 0.0001)
	assert_signal_emit_count(opening, "cleared", 1)
	assert_between(pictures, 8, 20, "under half a second at 30 pictures")


func test_a_finger_on_the_title_is_the_titles_from_the_first_picture() -> void:
	# Somebody whose name the game knows: nothing is asked over the title.
	var settings := GameSettings.load_from(settings_path)
	settings.player_name = "Yunior"
	settings.save()
	var frame := _frame()
	var opening := frame.open_softly()
	await wait_process_frames(2)
	assert_true(is_instance_valid(opening))
	assert_eq(opening.ground.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	var solo := frame.shell.screen.get_node(^"Menu/Solo") as Button
	var at: Vector2 = frame.picture.position + solo.get_global_rect().get_center() * frame.fit.scale
	watch_signals(solo)
	var finger := InputEventScreenTouch.new()
	finger.position = at
	finger.pressed = true
	get_window().push_input(finger, true)
	finger = finger.duplicate() as InputEventScreenTouch
	finger.pressed = false
	get_window().push_input(finger, true)
	await wait_process_frames(2)
	assert_signal_emitted(solo, "pressed")


func test_the_phones_own_first_picture_the_engines_ground_and_the_bars_are_of_one_colour() -> void:
	var presets := ConfigFile.new()
	assert_eq(presets.load(PRESETS), OK)
	assert_eq(presets.get_value("preset.2", "name"), "Android")
	var ground: Color = RenderingServer.get_default_clear_color()
	for option: String in ["splash_screen/background_color", "screen/background_color"]:
		var asked: Color = presets.get_value(OPTIONS, option)
		assert_true(asked.is_equal_approx(ground), "%s is %s" % [option, asked])
	assert_true(presets.get_value(OPTIONS, "splash_screen/disable_godot_boot_splash"), "nothing of the engine's between them")
	# desde-que-abre: a computer's copy opens on the title's picture. Between a phone's own and the title it is a jump more.
	assert_eq(ProjectFile.value("application/boot_splash/show_image.mobile"), false)
	assert_true((ProjectFile.value("application/boot_splash/bg_color.mobile") as Color).is_equal_approx(ground))
