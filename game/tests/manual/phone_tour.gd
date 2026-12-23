extends Node
## con-los-dedos: the phone's version played by fingers on a computer, with a picture of each step:
##   xvfb-run -a -s "-screen 0 2400x1080x24" godot --path game --rendering-driver opengl3 \
##     --resolution 2400x1080 res://tests/manual/phone_tour.tscn -- --out=<folder> [--lang=en] [--trial] [--left]
## Prints "PHONE ok|BAD <what>" for each thing checked and "PHONE done <bad>".

const FRAME: PackedScene = preload("res://scenes/phone/phone_frame.tscn")

var out: String = "user://phone"
var frame: PhoneFrame = null
var bad: int = 0
var _shot: int = 0


func _ready() -> void:
	var lang: String = "es"
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
		elif arg.begins_with("--lang="):
			lang = arg.trim_prefix("--lang=")
	DirAccess.make_dir_recursive_absolute(out)
	var path: String = out.path_join("settings.cfg")
	RunSave.new(Perfil.path_beside(path)).forget()
	for left: String in [path, Perfil.path_beside(path)]:
		if FileAccess.file_exists(left):
			DirAccess.remove_absolute(left)
	var settings := GameSettings.new(path)
	settings.language = lang
	settings.name_asked = false
	settings.text_size = Letra.Size.LARGE
	settings.one_press = true
	settings.left_handed = "--left" in OS.get_cmdline_user_args()
	settings.save()
	frame = FRAME.instantiate() as PhoneFrame
	frame.settings_path = path
	add_child(frame)
	if "--trial" in OS.get_cmdline_user_args():
		frame.say_speed()
	await wait(1.0)
	await tour()
	print("PHONE done %d" % bad)
	get_tree().quit(1 if bad > 0 else 0)


func check(ok: bool, what: String) -> void:
	print("PHONE %s %s" % ["ok" if ok else "BAD", what])
	bad += 0 if ok else 1


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true).timeout


func shot(called: String) -> void:
	await RenderingServer.frame_post_draw
	_shot += 1
	get_window().get_texture().get_image().save_png(out.path_join("%02d_%s.png" % [_shot, called]))


## A finger at `at`, a point of the 640×360 picture.
func on_picture(at: Vector2) -> Vector2:
	return frame.picture.position + at * frame.fit.scale


func touch(finger: int, at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = at
	event.pressed = down
	Input.parse_input_event(event)


func slide(finger: int, at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = finger
	event.position = at
	Input.parse_input_event(event)


func tap(at: Vector2, finger: int = 0) -> void:
	touch(finger, at, true)
	await wait(0.08)
	touch(finger, at, false)
	await wait(0.25)


func tap_button(button: BaseButton) -> void:
	await tap(on_picture(button.get_global_rect().get_center()))


func glass(id: StringName) -> Vector2:
	return frame.controls.button(id).center * frame.fit.scale


# Put beside the bench of the first camp: the list opens, the arrows and a tap on a row point, and back closes.
func _craft(shell: GameShell, body: PlayerBody) -> void:
	for found: Node in shell.find_children("*", "Workbench", true, false):
		var bench := found as Workbench
		body.global_position = bench.global_position + Vector2(0.0, 18.0)
		await wait(0.6)
		# Its own prompt may be a sign's or a find's turn first: the list is asked for by name.
		shell.hud.prompt.bench_pressed.emit(bench)
	await wait(0.4)
	var list: CraftList = shell.hud.craft_list
	check(list.is_open() and frame.controls.mode == TouchControls.Mode.WINDOW, "the bench's list opens with its arrows")
	await shot("craft")
	if not list.is_open():
		return
	var first: int = list.highlighted
	await tap(glass(&"down"))
	check(list.highlighted != first, "the arrow moves down the list")
	await tap(glass(&"back"))
	await wait(0.2)
	check(not list.is_open(), "back closes the list")


func tour() -> void:
	var shell: GameShell = frame.shell
	check(shell.flow == GameShell.Flow.TITLE, "the title shows")
	await shot("title")
	var title := shell.screen as TitleScreen
	if title.name_prompt != null:
		await shot("name")
		frame.go_back()
		await wait(0.4)
	check(title.name_prompt == null, "the back gesture skips the name")
	await tap_button(title.buttons()[4])
	check(shell.flow == GameShell.Flow.SETTINGS, "a tap opens Ajustes")
	await shot("settings")
	var ajustes := shell.screen as SettingsScreen
	await tap_button(ajustes.language_picker)
	var popup: PopupMenu = ajustes.language_picker.get_popup()
	check(popup.visible and popup.is_embedded(), "a list to choose from opens inside the picture")
	await shot("language")
	await tap(on_picture(Vector2(popup.position) + Vector2(popup.size) * Vector2(0.5, 0.75)))
	check(shell.settings.language == "en", "a tap picks from it")
	await wait(0.3)
	ajustes = shell.screen as SettingsScreen
	await tap_button(ajustes.language_picker)
	popup = ajustes.language_picker.get_popup()
	await tap(on_picture(Vector2(popup.position) + Vector2(popup.size) * Vector2(0.5, 0.25)))
	check(shell.settings.language == "es", "and back")
	# With no bars there is no such button over a menu, but the phone's own gesture.
	if frame.fit.has_bars():
		await tap(glass(&"back"))
	else:
		frame.go_back()
		await wait(0.2)
	check(shell.flow == GameShell.Flow.TITLE, "back leaves Ajustes")
	title = shell.screen as TitleScreen
	await tap_button(title.buttons()[0])
	await wait(0.3)
	await shot("oficio")
	check(title.oficio_screen != null, "a tap on Jugar a solas asks the oficio")
	for node: Node in title.find_children("*", "BaseButton", true, false):
		if title.oficio_screen != null and title.oficio_screen.is_ancestor_of(node) and (node as BaseButton).is_visible_in_tree():
			await tap_button(node as BaseButton)
			check(shell.flow == GameShell.Flow.TITLE and title.oficio_screen != null, "the first tap only shows an oficio")
			await shot("oficio_shown")
			tap_button(node as BaseButton)
			while not frame.shell.load_wait.is_up():
				await get_tree().process_frame
			await shot("un_momentico")
			break
	await wait(3.0)
	check(shell.flow == GameShell.Flow.RUN, "the second tap on it starts the run")
	if shell.flow != GameShell.Flow.RUN:
		await shot("stuck")
		return
	await wait(2.0)
	await shot("run")
	var body: PlayerBody = shell.hud.strip.body
	var from: Vector2 = body.global_position
	var rest: Vector2 = frame.controls.stick_rest() * frame.fit.scale
	touch(1, rest, true)
	slide(1, rest + Vector2(30.0 * frame.fit.scale, 0.0))
	await wait(1.0)
	await shot("walking")
	check(body.intent.direction.x > 0.9, "the stick walks right")
	check(not body.intent.run, "a short push walks")
	slide(1, rest + Vector2(-60.0 * frame.fit.scale, 0.0))
	await wait(0.6)
	check(body.intent.run and body.intent.direction.x < -0.9, "a long push runs left")
	await shot("running")
	# A second finger taps a slot while the thumb walks.
	var slots: int = shell.hud.strip.slot_count()
	await tap(on_picture(frame.bag.slot_rect(3, slots).get_center()), 2)
	check(shell.hud.strip.selected == 3, "a second finger picks a slot while walking (%d)" % shell.hud.strip.selected)
	touch(1, rest, false)
	touch(2, on_picture(frame.bag.slot_rect(3, slots).get_center()), true)
	await wait(0.1)
	slide(2, on_picture(frame.bag.slot_rect(0, slots).get_center()))
	await wait(0.1)
	await shot("bag_sliding")
	await wait(TouchBag.HOLD_S + 0.1)
	check(shell.hud.strip.selected == 0 and shell.hud.strip.card_shown(), "a finger that slides along the bag picks, and one that rests reads the card")
	await shot("bag_card")
	touch(2, on_picture(frame.bag.slot_rect(0, slots).get_center()), false)
	await wait(0.2)
	check(body.intent.direction == Vector2.ZERO and not body.intent.run, "letting go stops")
	check(body.global_position.distance_to(from) > 1.0, "the player moved")
	await tap(glass(&"crouch"))
	await wait(0.2)
	check(body.intent.crouch, "a tap crouches and stays crouched")
	await shot("crouched")
	await tap(glass(&"crouch"))
	await wait(0.2)
	check(not body.intent.crouch, "another tap stands up")
	await _craft(shell, body)
	await tap(glass(&"map"))
	await wait(0.5)
	await shot("map")
	check(shell.hud.pause_menu.visible, "the map opens")
	frame.go_back()
	await wait(0.5)
	check(not shell.hud.pause_menu.visible, "the back gesture closes the map")
	frame.go_back()
	await wait(0.5)
	check(shell.hud.pause_menu.visible, "the back gesture in play opens the menu")
	await shot("pause")
	await tap_button(shell.hud.pause_menu.resume_button)
	check(not shell.hud.pause_menu.visible, "a tap on Seguir goes on")
