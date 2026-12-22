extends GutTest
## desde-que-abre (ui-shell "The game's own pointer", "The picture the program opens on"): the pointer's
## pictures, the glove over what a click presses, the pointer that rests away in a run, and the boot picture
## that is the title's own. Exactly 1 player, offline.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TITLE: PackedScene = preload("res://scenes/shell/title_screen.tscn")
const SKY: Texture2D = preload("res://assets/art/ui/title_sky.png")
const BOOT: String = "application/boot_splash/"

var settings_path: String = UserTmp.path("test_desde_que_abre_settings.cfg")
var shell: GameShell = null


func after_each() -> void:
	if is_instance_valid(shell):
		shell.queue_free()
		await wait_process_frames(2)
	shell = null
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


func _open_shell() -> void:
	shell = SHELL.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child(shell)
	await wait_process_frames(2)


func test_each_picture_points_with_a_pixel_of_its_own() -> void:
	await _open_shell()
	var seen: Dictionary[Texture2D, bool] = {}
	for shape: Input.CursorShape in GamePointer.TIPS:
		var picture: Texture2D = shell.pointer.picture(shape)
		assert_not_null(picture)
		seen[picture] = true
		assert_eq(picture.get_size(), Vector2.ONE * GamePointer.CELL_PX)
		assert_gt(picture.get_image().get_pixelv(Vector2i(GamePointer.TIPS[shape])).a, 0.0, "shape %d points with a drawn pixel" % shape)
	assert_eq(seen.size(), GamePointer.TIPS.size(), "each shape has its own")


func test_it_is_enlarged_by_whole_pixels() -> void:
	await _open_shell()
	var small: Image = shell.pointer.arrow.get_image()
	var large: Image = GamePointer.enlarged(shell.pointer.arrow, 3).get_image()
	assert_eq(large.get_size(), small.get_size() * 3)
	var wrong: int = 0
	for y: int in large.get_height():
		for x: int in large.get_width():
			wrong += int(large.get_pixel(x, y) != small.get_pixel(floori(x / 3.0), floori(y / 3.0)))
	assert_eq(wrong, 0, "no pixel in between")


func test_the_glove_stands_over_what_a_click_presses() -> void:
	var button: Button = autofree(Button.new())
	var slider: HSlider = autofree(HSlider.new())
	var words: Label = autofree(Label.new())
	for over: Control in [button, slider, words] as Array[Control]:
		GamePointer.point_at(over)
	assert_true(GamePointer.is_pressed_by_clicks(button))
	assert_true(GamePointer.is_pressed_by_clicks(slider))
	assert_false(GamePointer.is_pressed_by_clicks(words))
	assert_false(GamePointer.is_pressed_by_clicks(null))
	button.disabled = true
	slider.editable = false
	GamePointer.point_at(button)
	GamePointer.point_at(slider)
	assert_false(GamePointer.is_pressed_by_clicks(button), "one that is off keeps the arrow")
	assert_false(GamePointer.is_pressed_by_clicks(slider))


func test_in_a_run_it_goes_when_it_rests_and_comes_back_as_it_moves() -> void:
	await _open_shell()
	var pointer: GamePointer = shell.pointer
	pointer._process(GamePointer.REST_S * 2.0)
	assert_false(shell.pointer_hidden, "it stays over the title")
	shell.start_solo()
	assert_true(await wait_until(func() -> bool: return pointer.in_run, 10.0), "the run is on")
	var strip: InventoryStrip = shell.hud.strip
	assert_true(GamePointer.is_pressed_by_clicks(strip.slot_view(0)), "a slot takes a click")
	pointer._process(GamePointer.REST_S * 0.5)
	assert_false(shell.pointer_hidden)
	pointer._process(GamePointer.REST_S)
	assert_true(shell.pointer_hidden, "three seconds still")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_D
	pointer.heard(key)
	assert_true(shell.pointer_hidden, "walking does not bring it back")
	pointer.heard(InputEventMouseMotion.new())
	assert_false(shell.pointer_hidden, "the mouse does")


func test_the_program_opens_on_the_titles_picture() -> void:
	var path: String = str(ProjectSettings.get_setting(BOOT + "image"))
	assert_false(bool(ProjectSettings.get_setting(BOOT + "use_filter")), "enlarged by whole pixels")
	var picture: Image = (load(path) as Texture2D).get_image()
	assert_eq(picture.get_size(), DisplayFit.BASE_SIZE)
	var title := TITLE.instantiate() as TitleScreen
	add_child_autofree(title)
	await wait_process_frames(1)
	var logo: Image = title.logo.texture.get_image()
	var at := Vector2i(title.logo.position)
	assert_eq(_unlike(picture, logo, at, Rect2i(Vector2i.ZERO, logo.get_size())), 0, "the logo where the title has it: run capture_menus.tscn --only=boot_splash")
	# Left of the logo and over the clouds, nothing moves.
	assert_eq(_unlike(picture, SKY.get_image(), Vector2i.ZERO, Rect2i(0, 0, at.x, 90)), 0, "the title's sky: run capture_menus.tscn --only=boot_splash")


# How many opaque pixels of `part` inside `box` are another colour in `picture`, where it stands at `at`.
func _unlike(picture: Image, part: Image, at: Vector2i, box: Rect2i) -> int:
	var count: int = 0
	for y: int in range(box.position.y, box.end.y):
		for x: int in range(box.position.x, box.end.x):
			var wanted: Color = part.get_pixel(x, y)
			if wanted.a > 0.5 and picture.get_pixel(at.x + x, at.y + y).to_rgba32() != wanted.to_rgba32():
				count += 1
	return count
