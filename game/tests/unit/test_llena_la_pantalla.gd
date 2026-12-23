extends GutTest
## llena-la-pantalla: on a phone whose screen is between two whole sizes the picture takes all of it; where a
## whole number fills it, nothing changes.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const TALL_PHONE: Vector2i = Vector2i(2992, 1344)
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
## A Pixel 8 Pro and 9 Pro, two Xiaomi, a Fold open, and the smallest phones that still run the game.
const BETWEEN: Array[Vector2] = [
	Vector2(2992.0, 1344.0), Vector2(2856.0, 1280.0), Vector2(2712.0, 1220.0), Vector2(2670.0, 1200.0),
	Vector2(2176.0, 1812.0), Vector2(960.0, 540.0), Vector2(854.0, 480.0),
]
const HOLE_PX: float = 128.0

var settings_path: String = UserTmp.path("test_llena_la_pantalla.cfg")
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


func _frame(screen: Vector2i) -> PhoneFrame:
	get_window().size = screen
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	var title := frame.shell.screen as TitleScreen
	if title.name_prompt != null:
		title.name_prompt.skip()
	Input.emulate_touch_from_mouse = true
	return frame


func _touch(at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = down
	get_window().push_input(event, true)


func _controls(fit: PhoneFit, left_handed: bool) -> TouchControls:
	var controls := TouchControls.new()
	add_child_autofree(controls)
	controls.set_process(false)
	controls.send = func(_event: InputEvent) -> void: pass
	controls.left_handed = left_handed
	controls.lay_out(fit)
	return controls


# --- an almost square screen ------------------------------------------------------------------------

# On a phone that folds, open, and on a tablet the picture has night over it: the buttons of the top corner go by
# the picture, under its band of windows and the names of the others.
func test_the_top_corners_buttons_hang_from_the_picture() -> void:
	var was: TouchControls = _controls(PhoneFit.new(Vector2(1920.0, 1080.0)), false)
	for screen: Vector2 in [Vector2(2176.0, 1812.0), Vector2(2560.0, 1600.0), Vector2(2048.0, 1536.0)]:
		var fit := PhoneFit.new(screen)
		assert_false(fit.has_bars())
		assert_gt(fit.over_picture(), 10.0)
		var controls: TouchControls = _controls(fit, false)
		for id: StringName in [&"menu", &"map", &"rest", &"chat"]:
			var at: Vector2 = fit.to_picture(controls.button(id).center * fit.scale)
			assert_almost_eq(at.y, was.button(id).center.y, 1.0, "%s, %s" % [id, screen])
			assert_gte(at.x, was.button(id).center.x - 1.0, "%s, %s" % [id, screen])


# --- the size ---------------------------------------------------------------------------------------

func test_a_screen_between_two_whole_sizes_is_filled() -> void:
	for screen: Vector2 in BETWEEN:
		var fit := PhoneFit.new(screen)
		var picture: Rect2 = fit.picture()
		var called: String = str(screen)
		assert_false(fit.is_whole(), called)
		assert_true(Rect2(Vector2.ZERO, screen).grow(0.01).encloses(picture), called)
		assert_true(is_equal_approx(picture.size.x, screen.x) or is_equal_approx(picture.size.y, screen.y), "%s is filled one way" % called)
		assert_gte(fit.scale, DisplayFit.best_scale(Vector2i(screen)) * PhoneFit.WORTH_FILLING, called)
		assert_almost_eq(fit.to_picture(picture.end), PhoneFit.BASE, Vector2(0.01, 0.01), called)
	var tall := PhoneFit.new(Vector2(TALL_PHONE))
	assert_almost_eq(tall.bar(), PhoneFit.new(Vector2(WIDE_PHONE)).bar(), 1.0, "and the buttons have the room they had")


func test_a_screen_a_whole_number_fills_keeps_it() -> void:
	for case: Array in [
		[Vector2(2400.0, 1080.0), 3.0], [Vector2(1920.0, 1080.0), 3.0], [Vector2(1600.0, 720.0), 2.0], [Vector2(3120.0, 1440.0), 4.0],
		[Vector2(2560.0, 1600.0), 4.0], [Vector2(2480.0, 1116.0), 3.0], [Vector2(2048.0, 1536.0), 3.0], [Vector2(600.0, 300.0), 1.0],
	]:
		var fit := PhoneFit.new(case[0])
		assert_eq(fit.scale, case[1], str(case[0]))
		assert_true(fit.is_whole(), str(case[0]))


func test_every_button_is_on_the_glass_and_apart() -> void:
	for screen: Vector2 in BETWEEN:
		for safe: Rect2 in [Rect2(), Rect2(HOLE_PX, 0.0, screen.x - HOLE_PX, screen.y)]:
			for left_handed: bool in [false, true]:
				var fit := PhoneFit.new(screen, safe)
				var controls := _controls(fit, left_handed)
				var usable := Rect2(fit.left(), 0.0, fit.right() - fit.left(), fit.size().y).grow(0.01)
				for mode: TouchControls.Mode in [TouchControls.Mode.PLAY, TouchControls.Mode.WINDOW]:
					controls.set_mode(mode)
					var shown: Array[TouchButton] = controls.buttons.filter(func(made: TouchButton) -> bool: return made.shown)
					for made: TouchButton in shown:
						var called: String = "%s on %s" % [made.id, screen]
						assert_true(usable.encloses(Rect2(made.center, Vector2.ZERO).grow(made.radius)), called)
						for other: TouchButton in shown:
							if other != made:
								assert_gte(made.center.distance_to(other.center), made.radius + other.radius, "%s and %s" % [called, other.id])


# --- the picture ------------------------------------------------------------------------------------

func test_only_a_picture_between_two_sizes_has_its_dots_evened() -> void:
	var frame := _frame(TALL_PHONE)
	var evens := frame.picture.material as ShaderMaterial
	assert_eq(evens.shader, PhoneFrame.EVEN_DOTS)
	assert_almost_eq(float(evens.get_shader_parameter(&"zoom")), 1344.0 / 360.0, 0.001)
	assert_eq(frame.picture.texture_filter, CanvasItem.TEXTURE_FILTER_LINEAR)
	assert_eq(frame.view.size, Vector2i(PhoneFit.BASE), "the game draws the picture it drew")
	# Its screen set to fewer pixels, as some phones do to save battery.
	get_window().size = WIDE_PHONE
	await _frames(2)
	assert_eq(frame.fit.scale, 3.0)
	assert_null(frame.picture.material)
	assert_eq(frame.picture.texture_filter, CanvasItem.TEXTURE_FILTER_NEAREST)


# --- one player -------------------------------------------------------------------------------------

func test_one_player_starts_a_run_walks_and_picks_a_slot_on_such_a_screen() -> void:
	var frame := _frame(TALL_PHONE)
	await _frames(2)
	var title := frame.shell.screen as TitleScreen
	var solo: Vector2 = title.buttons()[0].get_global_rect().get_center()
	for down: bool in [true, false]:
		_touch(frame.picture.position + solo * frame.fit.scale, down)
		await _frames(2)
	assert_not_null(title.oficio_screen, "a tap lands on the button it is on")
	frame.shell.start_solo()
	await FingerChecks.loaded(frame)
	assert_eq(frame.shell.session.peer_ids().size(), 1)
	await _frames(4)
	var body: PlayerBody = frame.controls.body()
	var from: Vector2 = body.global_position
	var rest: Vector2 = frame.controls.stick_rest() * frame.fit.scale
	_touch(rest, true)
	var drag := InputEventScreenDrag.new()
	drag.position = rest + Vector2(-120.0, 0.0)
	get_window().push_input(drag, true)
	for i: int in 40:
		await get_tree().physics_frame
	assert_lt(body.global_position.x, from.x - 4.0, "it walks")
	_touch(rest, false)
	await _frames(2)
	var strip: InventoryStrip = frame.bag.strip()
	var third: Vector2 = frame.bag.slot_rect(2, strip.slot_count()).get_center()
	for down: bool in [true, false]:
		_touch(frame.picture.position + third * frame.fit.scale, down)
		await _frames(2)
	assert_eq(strip.selected, 2)
