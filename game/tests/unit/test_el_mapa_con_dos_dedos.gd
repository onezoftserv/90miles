extends GutTest
## el-mapa-con-dos-dedos: on a phone the map opens on what is known, a finger drags it, two bring it nearer, and
## a tap on a mark or on its name says what it is. Everything here is 1 player, offline.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const MAP_SCENE: PackedScene = preload("res://scenes/shell/map_page.tscn")
const SCREENS: Array[Vector2i] = [Vector2i(2400, 1080), Vector2i(1920, 1080)]
const SEED: int = 5

var settings_path: String = UserTmp.path("test_el_mapa_con_dos_dedos.cfg")
var window_size: Vector2i = Vector2i.ZERO
var frame: PhoneFrame = null
var page: MapPage = null
var map: FingerMap = null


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


# A run of one on a phone, with the map open from the menu.
func _open(screen: Vector2i = SCREENS[0]) -> void:
	get_window().size = screen
	frame = FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	await _frames(2)
	(frame.shell.screen as TitleScreen).solo_requested.emit()
	await FingerChecks.loaded(frame)
	frame.go_back()
	await _frames(2)
	var menu: PauseMenu = frame.shell.hud.pause_menu
	menu.open_map()
	page = menu.view as MapPage
	map = page.find_children("*", "FingerMap", true, false)[0] as FingerMap
	await _frames(3)


# A wide reef known whole, as with the charts, in the page that is open.
func _reef() -> void:
	var made: Dictionary = IslandSource.resolve(&"reef_traps", 5, SEED)
	var data := made["layout"] as IslandLayoutData
	page.keeper.use(IslandLayout.build(data), data)
	page.keeper.chart()
	await _frames(3)


func _frames(count: int) -> void:
	for index: int in count:
		await get_tree().process_frame


func _touch(at: Vector2, down: bool, finger: int = 0) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = frame.picture.position + at * frame.fit.scale
	event.pressed = down
	Input.parse_input_event(event)
	await _frames(2)


func _slide(at: Vector2, finger: int = 0) -> void:
	var event := InputEventScreenDrag.new()
	event.index = finger
	event.position = frame.picture.position + at * frame.fit.scale
	Input.parse_input_event(event)
	await _frames(2)


func _middle() -> Vector2:
	return map.get_global_rect().get_center()


# The cell of the island that is drawn at `at` of the picture.
func _cell_at(at: Vector2) -> Vector2:
	return (at - map.chart.global_position - page.chart_origin(map.cell_px())) / map.cell_px()


func _name(kind: StringName) -> Button:
	return map.names.get_node_or_null(NodePath(kind)) as Button


# --- what is seen -----------------------------------------------------------------------------------

func test_a_finger_can_use_all_of_it_in_both_languages_and_on_every_screen() -> void:
	for screen: Vector2i in SCREENS:
		await _open(screen)
		await _reef()
		for locale: String in ["es", "en"]:
			page.session = null
			page.locale = locale
			page.follow()
			await _frames(3)
			assert_eq(FingerChecks.slips(page), PackedStringArray(), "%s in %s" % [screen, locale])
			for button: Button in map.names.get_children():
				assert_eq(button.text, page.tuning.word(button.name, locale))
				assert_gte(button.size.y, FingerMenus.TALL)
		frame.free()


func test_it_opens_on_what_a_walk_has_shown() -> void:
	await _open()
	assert_gt(map.cell_px(), map.whole_px(), "nearer than the whole island")
	var shown := Rect2(_cell_at(map.global_position), map.size / map.cell_px())
	var known: int = 0
	for y: int in page.keeper.layout.size.y:
		for x: int in page.keeper.layout.size.x:
			if page.keeper.known_at(Vector2i(x, y)) != MapKeeper.Known.UNSEEN:
				known += 1
				assert_true(shown.encloses(Rect2(x, y, 1.0, 1.0)), "%d, %d is in sight" % [x, y])
	assert_gt(known, 50)


func test_the_list_names_only_what_is_on_the_chart() -> void:
	await _open()
	var here: Array[StringName] = []
	for mark: Dictionary in page.keeper.landmarks():
		if not here.has(mark["kind"]):
			here.append(mark["kind"])
	assert_eq(map.names.get_child_count(), here.size() + 1, "those and the player")
	assert_not_null(_name(&"you"))
	assert_null(_name(&"mate"), "alone there are no others")
	await _reef()
	for mark: Dictionary in page.keeper.landmarks():
		assert_not_null(_name(mark["kind"]), "%s is named" % mark["kind"])


# --- nearer and farther -----------------------------------------------------------------------------

func test_the_two_buttons_go_from_the_whole_island_to_the_nearest_and_back() -> void:
	await _open()
	await _reef()
	map.go_to(map.whole_px(), map.size / 2.0)
	assert_true(map.farther.disabled, "the whole island is as far as it goes")
	var steps: Array[int] = [map.cell_px()]
	while not map.nearer.disabled:
		var before: Vector2 = _cell_at(_middle())
		map.nearer.pressed.emit()
		assert_lt(_cell_at(_middle()).distance_to(before), 1.0, "round the middle")
		steps.append(map.cell_px())
		assert_eq(page.cell_px(), map.cell_px(), "the page draws it that near")
	assert_eq(steps[-1], FingerMap.STEPS[-1])
	assert_gt(steps.size(), 3)
	while not map.farther.disabled:
		map.farther.pressed.emit()
		steps.append(map.cell_px())
	assert_eq(map.cell_px(), map.whole_px())
	assert_eq(map.chart.position, Vector2.ZERO)
	assert_eq(map.chart.size, map.size, "the frame stands round it again")


func test_two_fingers_bring_it_nearer_round_what_is_between_them() -> void:
	await _open()
	await _reef()
	map.go_to(map.whole_px(), map.size / 2.0)
	var between: Vector2 = _middle() + Vector2(-60.0, -20.0)
	var cell: Vector2 = _cell_at(between)
	await _touch(between - Vector2(40.0, 0.0), true, 0)
	await _touch(between + Vector2(40.0, 0.0), true, 1)
	var far: int = map.cell_px()
	await _slide(between - Vector2(100.0, 0.0), 0)
	await _slide(between + Vector2(100.0, 0.0), 1)
	assert_eq(map.cell_px(), roundi(far * 2.5))
	assert_lt(_cell_at(between).distance_to(cell), 0.5)
	assert_eq(map.lit, &"", "and it was no tap")
	# One lifts: the other goes on dragging, and what it leaves behind lights nothing.
	await _touch(between + Vector2(100.0, 0.0), false, 1)
	var from: Vector2 = map.chart.position
	await _slide(between - Vector2(120.0, 10.0), 0)
	assert_eq(map.chart.position, from - Vector2(20.0, 10.0))
	await _touch(between - Vector2(120.0, 10.0), false, 0)
	assert_eq(map.lit, &"")
	await _touch(between - Vector2(100.0, 0.0), true, 0)
	await _touch(between + Vector2(100.0, 0.0), true, 1)
	await _slide(between - Vector2(5.0, 0.0), 0)
	await _slide(between + Vector2(5.0, 0.0), 1)
	assert_eq(map.cell_px(), map.whole_px(), "together again, no farther than the whole")
	await _touch(between, false, 0)
	await _touch(between, false, 1)


func test_a_finger_drags_it_and_never_past_its_edge() -> void:
	await _open()
	await _reef()
	map.go_to(8, map.size / 2.0)
	var from: Vector2 = map.chart.position
	await _touch(_middle(), true)
	await _slide(_middle() + Vector2(5.0, 0.0))
	assert_eq(map.chart.position, from, "a tap is never still")
	await _slide(_middle() + Vector2(-50.0, 30.0))
	assert_eq(map.chart.position, from + Vector2(-50.0, 30.0))
	for turn: int in 8:
		await _slide(_middle() + Vector2(900.0 * (turn % 2), 900.0 * (turn % 2)))
		assert_true(Rect2(map.chart.position, map.chart.size).encloses(Rect2(Vector2.ZERO, map.size)))
	await _touch(_middle(), false)
	assert_eq(map.lit, &"")


func test_a_slow_finger_drags_it_as_far_as_it_goes() -> void:
	await _open()
	assert_eq(page.get_viewport().gui_get_focus_owner(), page.back_button, "and a gamepad has where to start")
	await _reef()
	map.go_to(8, map.size / 2.0)
	var from: Vector2 = map.chart.position
	map.press(0, _middle())
	map.drag(0, _middle() + Vector2(0.0, -9.0))
	for step: int in range(1, 61):
		map.drag(0, _middle() + Vector2(step / 3.0, -9.0 - step / 5.0))
	assert_almost_eq(map.chart.position, from + Vector2(20.0, -21.0), Vector2.ONE)
	assert_eq(map.chart.position, map.chart.position.round(), "and it stands on whole pixels")
	map.release(0)


# --- the marks --------------------------------------------------------------------------------------

func test_a_tap_on_a_mark_says_what_it_is() -> void:
	await _open()
	await _reef()
	var raft: Vector2 = map.chart.global_position + map.mark_rect(&"raft", map.spots(&"raft")[0]).get_center()
	await _touch(raft + Vector2(6.0, 4.0), true)
	await _touch(raft + Vector2(6.0, 4.0), false)
	assert_eq(map.lit, &"raft")
	assert_true(_name(&"raft").button_pressed)
	await _touch(raft, true)
	await _touch(raft, false)
	assert_eq(map.lit, &"", "again puts it out")
	assert_false(_name(&"raft").button_pressed)


func test_a_name_brings_the_nearest_of_its_marks_into_sight() -> void:
	await _open()
	await _reef()
	map.go_to(12, map.size / 2.0)
	for kind: StringName in [&"raft", &"palm", &"sign"]:
		var button := _name(kind)
		await _touch(button.get_global_rect().get_center(), true)
		await _touch(button.get_global_rect().get_center(), false)
		assert_eq(map.lit, kind)
		assert_true(button.button_pressed)
		var seen: bool = false
		for spot: Vector2 in map.spots(kind):
			seen = seen or Rect2(-map.chart.position, map.size).encloses(map.mark_rect(kind, spot))
		assert_true(seen, "one %s is in sight" % kind)
	for other: Button in map.names.get_children():
		assert_eq(other.button_pressed, other.name == &"sign")


func test_the_marks_are_where_the_page_draws_them_and_can_be_told_apart() -> void:
	await _open()
	await _reef()
	assert_eq(map.spots(&"raft")[0], page.chart_origin(map.cell_px()) + (Vector2(page.keeper.layout.raft_site) + Vector2(0.5, 0.5)) * map.cell_px())
	assert_eq(map.spots(&"you"), [Vector2(page.party_marks()[0][1])] as Array[Vector2])
	var drawn: Vector2 = map.mark_rect(&"raft", Vector2.ZERO).size
	assert_eq(drawn, MapTuning.standard().mark_art[&"raft"].get_size() * FingerMap.MARK_SCALE, "twice as large")


func test_marks_that_stand_together_share_a_ring() -> void:
	await _open()
	await _reef()
	map.go_to(map.whole_px(), map.size / 2.0)
	for kind: StringName in [&"palm", &"sign", &"raft"]:
		map.light(kind)
		var boxes: Array[Rect2] = map.rings()
		for spot: Vector2 in map.spots(kind):
			assert_eq(boxes.filter(func(box: Rect2) -> bool: return box.encloses(map.mark_rect(kind, spot))).size(), 1)
		for i: int in boxes.size():
			for j: int in i:
				assert_false(boxes[i].grow(FingerMap.RING_PX * 2.0).intersects(boxes[j]), "no ring over another")
	assert_eq(map.rings().size(), 1)


# --- the rest ---------------------------------------------------------------------------------------

func test_a_call_or_the_way_out_with_a_finger_on_it_leaves_nothing_held() -> void:
	await _open()
	await _touch(_middle(), true)
	frame.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _slide(_middle() + Vector2(60.0, 0.0))
	await _touch(_middle(), false)
	assert_eq(map.lit, &"")
	await _touch(_middle(), true)
	page.back_requested.emit()
	await _frames(2)
	await _slide(_middle_of_picture())
	await _touch(_middle_of_picture(), false)
	assert_null(frame._map())


func _middle_of_picture() -> Vector2:
	return PhoneFit.BASE / 2.0


func test_a_computer_has_the_page_its_scene_draws() -> void:
	var plain := MAP_SCENE.instantiate() as MapPage
	add_child_autofree(plain)
	await _frames(2)
	assert_eq(plain.find_children("*", "FingerMap", true, false).size(), 0)
	assert_true((plain.get_node(^"%Legend") as Control).visible)
	assert_same(plain.tuning, MapTuning.standard())
