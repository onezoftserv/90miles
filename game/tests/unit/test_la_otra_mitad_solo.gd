extends GutTest
## la-otra-mitad with exactly 1 player, offline: the second half of the older rules read against the game. The pause
## of a run alone leaves the mouse its pointer and the window its key; the suitcase's first aid wears a green cross.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SUITCASE: String = "res://assets/art/structures/la_maleta.png"
const FRAMES: int = 4

var settings_path: String = UserTmp.path("test_la_otra_mitad_solo_settings.cfg")
var shell: GameShell = null


func after_each() -> void:
	get_tree().paused = false
	if is_instance_valid(shell):
		shell.free()
	shell = null
	InputLabels.current = InputLabels.Device.KEYBOARD
	KeyBinds.apply({}, {})
	NetManager.leave()
	WeatherManager.stop()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A run alone with its menu open, so the whole tree stands still.
func _pause_a_run() -> void:
	shell = SHELL.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.framed = true
	add_child(shell)
	shell.start_solo()
	assert_true(await wait_until(func() -> bool: return shell.pointer.in_run, 10.0), "the run is on")


func test_solo_the_pointer_comes_back_in_the_paused_menu() -> void:
	await _pause_a_run()
	var pointer: GamePointer = shell.pointer
	pointer._process(GamePointer.REST_S * 2.0)
	assert_true(shell.pointer_hidden, "it rested while they walked with the keys")
	assert_true(shell.hud.pause_menu.open())
	assert_true(get_tree().paused)
	var moved := InputEventMouseMotion.new()
	moved.position = Vector2(300.0, 150.0)
	shell.get_viewport().push_input(moved)
	assert_false(shell.pointer_hidden, "the mouse moves, and there it is")
	pointer._process(GamePointer.REST_S * 2.0)
	assert_false(shell.pointer_hidden, "and in a menu it stays")
	shell.hud.pause_menu.resume()
	pointer._process(GamePointer.REST_S * 2.0)
	assert_true(shell.pointer_hidden, "back in the run it rests as before")


func test_solo_a_gamepad_picked_up_in_the_pause_is_noticed() -> void:
	await _pause_a_run()
	shell.hud.pause_menu.open()
	var press := InputEventJoypadButton.new()
	press.button_index = JOY_BUTTON_DPAD_DOWN
	press.pressed = true
	shell.get_viewport().push_input(press)
	assert_eq(InputLabels.current, InputLabels.Device.GAMEPAD)
	assert_true(shell.pointer_hidden)


func test_solo_the_key_for_the_whole_screen_works_in_the_paused_menu() -> void:
	await _pause_a_run()
	var was: bool = shell.settings.fullscreen
	shell.hud.pause_menu.open()
	watch_signals(shell.settings)
	shell.get_viewport().push_input(_f11(true))
	shell.get_viewport().push_input(_f11(false))
	assert_eq(shell.settings.fullscreen, not was)
	assert_signal_emit_count(shell.settings, "fullscreen_switched", 1)
	shell.hud.pause_menu.resume()
	shell.get_viewport().push_input(_f11(true))
	assert_eq(shell.settings.fullscreen, was, "and in play once for each press, as before")


static func _f11(down: bool) -> InputEventKey:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_F11
	key.keycode = KEY_F11
	key.pressed = down
	return key


# npcs-dialogue "The people of the tour boat": on beach, hammock or the edge of the roots.
func test_the_tour_boats_people_may_stand_on_the_sand() -> void:
	for id: StringName in [&"yamile", &"suset", &"turista"]:
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		var grounds: Array[DataEnums.Terrain] = []
		for rule: NpcSpawnRuleData in npc.spawn_rules:
			grounds.append_array(rule.stand_terrains)
		assert_false(grounds.has(DataEnums.Terrain.DEEP), "%s: nobody stands in the sea" % id)
		for ground: DataEnums.Terrain in [DataEnums.Terrain.BEACH, DataEnums.Terrain.HAMMOCK, DataEnums.Terrain.MANGROVE]:
			assert_true(NpcPlacement.stands_on(ground, grounds), "%s on %d" % [id, ground])


# endings-progression "Ending selection": whoever stood by the road speaks first, and El Chino, who came, ends it.
func test_solo_el_chino_has_the_last_word_after_the_ones_who_were_helped() -> void:
	var fates: Dictionary[StringName, int] = {&"el_chino": EndingRoleData.NpcEndState.ARRIVED}
	var told: Dictionary[StringName, bool] = {&"balseros_ayudados": true}
	var alone: Array[DialogueLineData] = EndingScene.slot_lines(DataEnums.Ending.TODOS, &"credits", fates, GameState.content)
	var both: Array[DialogueLineData] = EndingScene.slot_lines(DataEnums.Ending.TODOS, &"credits", fates, GameState.content, told)
	assert_gt(alone.size(), 0, "he has his say")
	assert_gt(both.size(), alone.size(), "and somebody besides him")
	assert_same(both[-1], alone[-1], "his is the last word")


# inventory-hud "B closes the windows of a run": with B given to interact, B chooses and Start closes, and the foot says so.
func test_solo_the_foot_names_start_for_whoever_works_things_with_b() -> void:
	var pad := InputLabels.Device.GAMEPAD
	assert_eq(InputLabels.close_label(pad), InputLabels.label_for(&"ui_cancel", pad))
	var before: String = InputLabels.close_label(InputLabels.Device.KEYBOARD)
	KeyBinds.apply({}, {&"interact": "b%d" % JOY_BUTTON_B, &"crouch": "b%d" % JOY_BUTTON_A})
	assert_eq(InputLabels.close_label(pad), InputLabels.label_for(&"pause", pad))
	assert_ne(InputLabels.label_for(&"pause", pad), InputLabels.label_for(&"ui_cancel", pad))
	assert_eq(InputLabels.close_label(InputLabels.Device.KEYBOARD), before, "a keyboard's foot is the same")


# death-revival "La cruz": the cross a guest reads may be the host's; only their own takes theirs out of the profile.
func test_solo_a_cross_of_somebody_elses_leaves_mine_in_the_profile() -> void:
	shell = SHELL.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child(shell)
	shell.start_solo()
	var places := AnimoPlaces.of(shell.session)
	var libreta := LibretaKeeper.of(shell.session)
	var line: StringName = places.lines.line_for(AnimoPlaces.EPITAPH, 0, 0).id
	assert_true(libreta.perfil.keep_cruz(&"coast_cay", 2, Vector2i(3, 3), line))
	var theirs: AnimoPlace = places.raise_cross(shell.session.body(1).global_position, line, AnimoPlaces.CrossKind.REMEMBERED)
	assert_true(theirs.remembered)
	AnimoPlaces.visited(libreta, theirs)
	assert_true(libreta.perfil.has_cruz(), "mine still waits on its own island")


# art-pass "Somebody's home": nobody lives in the yacht club's shed, so no lamp burns there and nobody passes its window.
func test_nobody_is_at_home_in_the_yacht_clubs_shed() -> void:
	var shelters: Dictionary[StringName, PackedScene] = ShelterArtData.standard().shelters
	for id: StringName in shelters:
		var look: Node = autofree(shelters[id].instantiate())
		var lived_in: bool = id in [&"coast_cay:caserio", &"lighthouse_caridad", &"storm_family"]
		assert_eq(look.find_children("*", "WindowLights", true, false).size(), int(lived_in), "%s" % id)


# art-pass "Icons that need no name": a red cross is an emblem protected by law.
func test_the_suitcases_first_aid_wears_a_green_cross() -> void:
	var sheet: Image = ArtChecks.read_png(SUITCASE)
	var wide: int = sheet.get_width() / FRAMES
	for frame: int in FRAMES:
		var picture: Image = sheet.get_region(Rect2i(frame * wide, 0, wide, sheet.get_height()))
		assert_eq(_crosses(picture, Color8(172, 50, 50)), 0, "picture %d" % frame)
		assert_eq(_crosses(picture, Color8(55, 148, 110)), 1 if frame in [1, 2] else 0, "picture %d" % frame)


# How many crosses of five pixels of `colour`, their corners of another.
static func _crosses(image: Image, colour: Color) -> int:
	var count: int = 0
	for y: int in range(1, image.get_height() - 1):
		for x: int in range(1, image.get_width() - 1):
			var arms: bool = true
			var corners: bool = false
			for step: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				arms = arms and image.get_pixelv(Vector2i(x, y) + step).is_equal_approx(colour)
			for step: Vector2i in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
				corners = corners or image.get_pixelv(Vector2i(x, y) + step).is_equal_approx(colour)
			count += int(arms and not corners)
	return count
