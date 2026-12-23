extends GutTest
## ui-shell "The oficio window's place" and "The mirror of Tu pinta" (openspec change cada-oficio-su-lugar):
## each oficio beside the place it comes from with the player's own figure in it, the pictures of what it
## carries and makes, a window that keeps its height, and rows that step both ways beside a mirror.

const OFICIO_SCENE: PackedScene = preload("res://scenes/shell/oficio_screen.tscn")
const PINTA_SCENE: PackedScene = preload("res://scenes/shell/pinta_screen.tscn")
const LOBBY_SCENE: PackedScene = preload("res://scenes/shell/lobby_screen.tscn")
const WOMAN: String = "body_woman:1:hair_3"
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const PLACE: Vector2 = Vector2(112.0, 64.0)
# GUT's own window lies over the view and takes its clicks.
const GUT_LAYER: NodePath = ^"/root/GutRunner/GutLayer"

var settings_path: String = UserTmp.path("test_cada_oficio_su_lugar.cfg")


func after_each() -> void:
	Habla.set_locale("es")
	_show_gut(true)
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _show_gut(shown: bool) -> void:
	var layer := get_node_or_null(GUT_LAYER) as CanvasLayer
	if layer != null:
		layer.visible = shown


func _oficios(settings: GameSettings) -> OficioScreen:
	var screen := OFICIO_SCENE.instantiate() as OficioScreen
	add_child_autofree(screen)
	screen.ask(settings)
	return screen


func _pinta(settings: GameSettings) -> PintaScreen:
	var screen := PINTA_SCENE.instantiate() as PintaScreen
	add_child_autofree(screen)
	screen.ask(settings)
	return screen


func test_every_oficio_has_its_place_and_its_tool() -> void:
	var seen: Array[Texture2D] = []
	for id: StringName in OficioScreen.background_ids(GameState.content):
		var data := GameState.content.get_entry(&"backgrounds", id) as BackgroundData
		assert_not_null(data.portrait, "%s: a place" % id)
		assert_not_null(data.icon, "%s: an icon" % id)
		if data.portrait == null or data.icon == null:
			continue
		assert_eq(data.portrait.get_size(), PLACE, "%s" % id)
		assert_eq(data.icon.get_size(), Vector2(16.0, 16.0), "%s" % id)
		assert_false(seen.has(data.portrait) or seen.has(data.icon), "%s: its own" % id)
		seen.append_array([data.portrait, data.icon])


## With exactly 1 player, offline: they see themselves in each trade, in the look they picked, and pick one.
func test_alone_the_player_stands_in_the_place_of_each_oficio() -> void:
	var settings := GameSettings.new(settings_path)
	settings.pinta = WOMAN
	var screen := _oficios(settings)
	watch_signals(screen)
	var worn := LookComposer.compose(Pinta.apply(BodyArt.standard().look_for_slot(0), WOMAN)).frames
	for at: int in screen.ids.size():
		var id: StringName = screen.ids[at]
		screen.buttons()[at].grab_focus()
		var data := GameState.content.get_entry(&"backgrounds", id) as BackgroundData
		assert_eq(screen.place.texture, data.portrait, "%s" % id)
		assert_eq(screen.buttons()[at].icon, data.icon, "%s" % id)
		assert_eq(screen.place.figure.sprite_frames, worn, "in their own look")
		assert_eq(screen.place.figure.visible, not screen.is_locked(id), "%s: nobody in a closed place" % id)
		assert_eq(screen.place.shut, screen.is_locked(id), "%s" % id)
	screen.buttons()[screen.ids.find(&"medico")].pressed.emit()
	assert_signal_emitted_with_parameters(screen, "picked", [&"medico"])
	assert_eq(GameSettings.load_from(settings_path).background_id, &"medico")


func test_what_it_carries_and_makes_shows_as_pictures() -> void:
	var screen := _oficios(GameSettings.new(settings_path))
	screen.describe(&"medico")
	assert_eq(_pictures(screen, ^"%KitItems"), [HudText.item_picture(&"aloe"), HudText.item_picture(&"cloth")])
	assert_eq(_pictures(screen, ^"%KnowsItems"), [HudText.item_picture(&"suero_casero")])
	for id: StringName in screen.ids:
		var data := GameState.content.get_entry(&"backgrounds", id) as BackgroundData
		assert_eq(OficioScreen.kit_pictures(GameState.content, id).size(), data.starting_items.size(), "%s: a picture an item" % id)
		assert_eq(OficioScreen.knows_pictures(GameState.content, id).size(), OficioScreen.recipes_of(GameState.content, id).size(), "%s: a picture a recipe" % id)
	Perfil.load_from(Perfil.path_beside(settings_path)).keep_win()
	screen.ask(GameSettings.new(settings_path))
	screen.describe(&"el_recomendado")
	assert_false((screen.get_node(^"%KitItems") as Control).visible, "nothing but what he wears")


func _pictures(screen: OficioScreen, box: NodePath) -> Array:
	return screen.get_node(box).get_children().map(func(item: Node) -> Texture2D: return (item as TextureRect).texture)


func test_the_window_never_moves_going_down_the_list() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		for landed: bool in [false, true]:
			if landed:
				var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
				perfil.runs = 40
				perfil.landings = 12
				perfil.add_count(Perfil.LANDED_AS_COUNT % "pescador", 12)
				perfil.save()
				perfil.keep_win()
			elif FileAccess.file_exists(Perfil.path_beside(settings_path)):
				DirAccess.remove_absolute(Perfil.path_beside(settings_path))
			var screen := _oficios(GameSettings.new(settings_path))
			await wait_process_frames(3)
			var panel := screen.get_node(^"%Panel") as Control
			var held: Rect2 = panel.get_global_rect()
			assert_true(VIEW.encloses(held), "%s: %s" % [locale, held])
			for at: int in screen.ids.size():
				screen.buttons()[at].grab_focus()
				await wait_process_frames(2)
				assert_eq(panel.get_global_rect(), held, "%s %s" % [locale, screen.ids[at]])
				assert_eq(screen.landings.text.is_empty(), not landed or screen.is_locked(screen.ids[at]), "its landings are counted once a run landed")
				for label: Label in [screen.description, screen.skill, screen.knows, screen.kit, screen.mania, screen.landings]:
					assert_true(held.encloses(label.get_global_rect()), "%s %s: %s" % [locale, screen.ids[at], label.name])
			screen.queue_free()
			await wait_process_frames(1)


func test_a_row_goes_on_with_a_press_and_back_by_its_left_arrow() -> void:
	var settings := GameSettings.new(settings_path)
	_show_gut(false)
	var screen := _pinta(settings)
	await wait_process_frames(2)
	var start: String = screen.shown_pinta()
	var row: Button = screen.rows()[2]
	await _click(row, row.size.x * 0.5)
	assert_eq(settings.pinta, Pinta.stepped(start, 2, 1), "a press goes on")
	await _click(row, 6.0)
	assert_eq(settings.pinta, start, "its left arrow goes back")
	row.grab_focus()
	await _press(&"ui_right")
	assert_eq(settings.pinta, Pinta.stepped(start, 2, 1))
	await _press(&"ui_left")
	await _press(&"ui_left")
	assert_eq(settings.pinta, Pinta.stepped(start, 2, -1), "and round to the last one")
	await _press(&"ui_accept")
	assert_eq(settings.pinta, start, "Enter goes on, whatever the last click was")
	# Pressed on the left arrow and let go off the row: nothing changes, and it is forgotten.
	await _click(row, 6.0, row.size.y * 6.0)
	assert_eq(settings.pinta, start)
	row.grab_focus()
	await _press(&"ui_accept")
	assert_eq(settings.pinta, Pinta.stepped(start, 2, 1), "Enter goes on")


# A click `x` in from `button`'s left end, let go `off` pixels under where it was pressed.
func _click(button: Button, x: float, off: float = 0.0) -> void:
	for down: bool in [true, false]:
		if not down and off != 0.0:
			var away := InputEventMouseMotion.new()
			away.button_mask = MOUSE_BUTTON_MASK_LEFT
			away.position = button.global_position + Vector2(x, button.size.y * 0.5 + off)
			away.global_position = away.position
			get_viewport().push_input(away, true)
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = button.global_position + Vector2(x, button.size.y * 0.5 + (0.0 if down else off))
		event.global_position = event.position
		get_viewport().push_input(event, true)
	await wait_process_frames(1)


func _press(action: StringName) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		get_viewport().push_input(event)
	await wait_process_frames(1)


func test_the_figure_stands_in_the_mirror_and_turns_round() -> void:
	var screen := _pinta(GameSettings.new(settings_path))
	await wait_process_frames(2)
	assert_eq((screen.preview_box as TextureRect).texture.get_size(), PintaScreen.MIRROR_PX)
	assert_eq(screen.preview_box.size, PintaScreen.MIRROR_PX * PintaScreen.PREVIEW_SCALE, "the mirror's pixels are the figure's")
	var feet: Vector2 = screen.preview.position + Vector2(0.0, PlayerLook.FEET_PX * PintaScreen.PREVIEW_SCALE)
	assert_true(Rect2(Vector2.ZERO, screen.preview_box.size).has_point(feet), "on the floor of the room it shows")
	var seen: Array[Array] = []
	for quarter: int in 4:
		seen.append([screen.preview.animation, screen.preview.flip_h])
		screen.turn()
	assert_eq(seen, [[&"walk_down", false], [&"walk_side", true], [&"walk_up", false], [&"walk_side", false]] as Array[Array])
	assert_eq(screen.preview.animation, &"walk_down", "and round again")
	for row: int in 3:
		screen.turn()
		screen.turn()
		screen.step(row, 1)
		assert_eq([screen.preview.animation, screen.preview.flip_h], [&"walk_down", false], "a change is seen from the front")


func test_the_lobby_names_the_oficio_with_its_tool() -> void:
	var lobby := LOBBY_SCENE.instantiate() as LobbyScreen
	lobby.is_host = true
	var settings := GameSettings.new(settings_path)
	settings.background_id = &"mecanico"
	lobby.settings = settings
	add_child_autofree(lobby)
	assert_eq(lobby.oficio_button.icon, (GameState.content.get_entry(&"backgrounds", &"mecanico") as BackgroundData).icon)
