extends GutTest
## el-cristal-explicado: "Controles" on a phone shows its own glass with what each button does beside it, and only
## the ones that a run alone has; on a computer it is the list of keys.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const CARD_SCENE: PackedScene = preload("res://scenes/shell/controls_card.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
const PHONE_WITH_NO_BARS: Vector2i = Vector2i(1920, 1080)
const TABLET: Vector2i = Vector2i(2560, 1600)
# A Fold open and an older tablet: almost square.
const SQUARE: Array[Vector2i] = [Vector2i(2176, 1812), Vector2i(2048, 1536)]

var settings_path: String = UserTmp.path("test_el_cristal_explicado.cfg")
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
	get_window().size = screen
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	var title := frame.shell.screen as TitleScreen
	if title.name_prompt != null:
		title.name_prompt.skip()
	# A headless screen counts as one a finger drags only with this.
	Input.emulate_touch_from_mouse = true
	return frame


func _touch(frame: PhoneFrame, at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = frame.picture.position + at * frame.fit.scale
	event.pressed = down
	get_window().push_input(event, true)


func _tap_on(frame: PhoneFrame, button: Button) -> void:
	for down: bool in [true, false]:
		_touch(frame, button.get_global_rect().get_center(), down)
		await _frames(1)


func _is_for_a_finger(screen: Control, what: String) -> void:
	await _frames(3)
	assert_eq(FingerChecks.slips(screen), PackedStringArray(), what)


func _picture(card: ControlsCard) -> GlassPicture:
	return card.find_child("Glass", true, false) as GlassPicture


# Nothing written stands on a button, on the stick or outside the glass.
func _reads_clear(picture: GlassPicture, what: String) -> void:
	var glass: TouchControls = picture.glass
	var discs: Array[Array] = [[picture._from + glass.stick_rest() * picture._px, TouchControls.STICK_RADIUS * picture._px, "the stick"]]
	for id: StringName in picture._words:
		discs.append([picture.place_of(id), glass.button(id).radius * picture._px, String(id)])
	var body := Rect2(picture._from, glass.fit.size() * picture._px)
	for node: Node in picture.get_children():
		var label := node as Label
		var words := Rect2(label.position, label.size)
		assert_true(body.encloses(words), "%s is on the glass, %s" % [label.text, what])
		for disc: Array in discs:
			var near: Vector2 = (disc[0] as Vector2).clamp(words.position, words.end)
			assert_gt(near.distance_to(disc[0]), float(disc[1]), "%s is off %s, %s" % [label.text, disc[2], what])
	for id: StringName in picture._words:
		var line: PackedVector2Array = picture.line_of(id)
		for disc: Array in discs:
			if disc[2] == String(id):
				continue
			for index: int in range(1, line.size()):
				var near: Vector2 = Geometry2D.get_closest_point_to_segment(disc[0], line[index - 1], line[index])
				assert_gt(near.distance_to(disc[0]), float(disc[1]), "the line of %s is off %s, %s" % [id, disc[2], what])


func test_every_button_of_play_is_explained_where_it_is() -> void:
	await _explains_every_button(false)


# segunda-lectura: and with the glass turned round for the left hand.
func test_solo_every_button_is_explained_for_the_left_hand() -> void:
	await _explains_every_button(true)


func _explains_every_button(left_handed: bool) -> void:
	for screen: Vector2i in [WIDE_PHONE, PHONE_WITH_NO_BARS, TABLET] + SQUARE:
		for language: String in ["es", "en"]:
			var frame := _frame(screen)
			frame.shell.settings.left_handed = left_handed
			Habla.set_locale(language)
			frame.shell.show_controls()
			var card := frame.shell.screen as ControlsCard
			await _is_for_a_finger(card, "%s, %s" % [str(screen), language])
			var picture := _picture(card)
			assert_eq(picture.glass.left_handed, left_handed)
			assert_false(card.grid.visible)
			for made: TouchButton in frame.controls.buttons:
				if made.id in TouchControls.NOT_IN_PLAY:
					assert_eq(picture.words_of(made.id), "", String(made.id))
				else:
					assert_ne(picture.words_of(made.id), "", String(made.id))
			assert_eq(picture.words_of(&"hand"), Habla.t("Interactuar"))
			var hand: Vector2 = picture.place_of(&"hand")
			for id: StringName in [&"menu", &"attack", &"use"]:
				var apart: Vector2 = frame.controls.button(id).center - frame.controls.button(&"hand").center
				assert_almost_eq(picture.place_of(id) - hand, apart * picture._px, Vector2.ONE, "%s stands from the hand as on the glass" % id)
			_reads_clear(picture, "%s, %s" % [str(screen), language])
			frame.free()


func test_the_picture_turns_with_the_phone() -> void:
	var frame := _frame()
	var hole: Array[Rect2] = [Rect2(128.0, 0.0, 2272.0, 1080.0)]
	frame.safe_area = func() -> Rect2: return hole[0]
	frame._lay_out()
	frame.shell.show_controls()
	var picture := _picture(frame.shell.screen as ControlsCard)
	await _frames(3)
	var menu: Vector2 = picture.place_of(&"menu")
	hole[0] = Rect2(0.0, 0.0, 2272.0, 1080.0)
	frame._lay_out()
	await _frames(3)
	assert_lt(picture.place_of(&"menu").x, menu.x, "the camera hole is at the other side now")
	_reads_clear(picture, "turned round")


func test_on_a_computer_the_card_is_the_list_of_keys() -> void:
	assert_false(TouchNames.on)
	var card := CARD_SCENE.instantiate() as ControlsCard
	assert_true(FingerMenus.knows(card))
	add_child_autofree(card)
	assert_null(card.theme)
	assert_true(card.grid.visible)
	assert_eq(card.grid.columns, 3)
	assert_null(_picture(card))


func test_alone_in_a_run_the_glass_has_no_chat_to_explain() -> void:
	var frame := _frame()
	var shell: GameShell = frame.shell
	shell.start_solo()
	await FingerChecks.loaded(frame)
	assert_eq(shell.session.peer_ids().size(), 1)
	frame.go_back()
	await _frames(6)
	var menu: PauseMenu = shell.hud.pause_menu
	await _tap_on(frame, menu.controls_button)
	var card := menu.view as ControlsCard
	await _is_for_a_finger(card, "in a run")
	var picture := _picture(card)
	assert_eq(picture.words_of(&"chat"), "")
	assert_eq(picture.words_of(&"rest"), "Descansar, dormir")
	_reads_clear(picture, "in a run")
	await _tap_on(frame, card.back_button)
	assert_null(menu.view)
