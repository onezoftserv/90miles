extends GutTest
## lo-que-quedaba-suelto: small faults the candidate for v1 showed when it was gone through by hand. Exactly 1
## player, offline, in the real shell. The report of a run already left is in test_contar_un_fallo.gd.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
## Two controls whose middles are within this many pixels stand in one row.
const SAME_ROW_PX: float = 5.0
const SIDES: Dictionary[Side, String] = {SIDE_LEFT: "left", SIDE_TOP: "up", SIDE_RIGHT: "right", SIDE_BOTTOM: "down"}

var settings_path: String = UserTmp.path("test_lo_que_quedaba_suelto.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	_clear_files()
	var settings := GameSettings.new(settings_path)
	settings.player_name = "Yuni"
	settings.name_asked = true
	settings.save()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	await wait_process_frames(2)


func after_each() -> void:
	get_tree().paused = false
	NetManager.leave()
	Habla.set_locale("es")
	_clear_files()


func _clear_files() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# Every control that the arrows (or a gamepad's cross) reach from the focused one.
func _reached() -> Array[Control]:
	var seen: Array[Control] = []
	var queue: Array[Control] = [get_viewport().gui_get_focus_owner()]
	while not queue.is_empty():
		var at: Control = queue.pop_front()
		if at == null or seen.has(at):
			continue
		seen.append(at)
		for side: Side in SIDES:
			queue.append(at.find_valid_focus_neighbor(side))
	return seen


# The list that scrolls and holds `at`; null outside one.
func _list_of(at: Node) -> ScrollContainer:
	while at != null and not at is ScrollContainer:
		at = at.get_parent()
	return at as ScrollContainer


# What stands next to `of` in its row, on that `side`; null with nothing there. A row scrolled out of its list lies
# under what is drawn below it: that is no neighbor.
func _beside(of: Control, side: Side, among: Array[Control]) -> Control:
	var here: Rect2 = of.get_global_rect()
	var found: Control = null
	for other: Control in among:
		var there: Rect2 = other.get_global_rect()
		var past: bool = there.position.x >= here.end.x - 1.0 if side == SIDE_RIGHT else there.end.x <= here.position.x + 1.0
		if other == of or not past or _list_of(other) != _list_of(of) or absf(there.get_center().y - here.get_center().y) > SAME_ROW_PX:
			continue
		if found == null or absf(there.get_center().x - here.get_center().x) < absf(found.get_global_rect().get_center().x - here.get_center().x):
			found = other
	return found


# In the window on top, left and right go to what stands beside, never to a wide box above or below.
func _walk(window: String, pairs: int) -> void:
	await wait_process_frames(3)
	var all: Array[Control] = _reached()
	var walked: int = 0
	for at: Control in all:
		for side: Side in [SIDE_LEFT, SIDE_RIGHT]:
			var beside: Control = _beside(at, side, all)
			if beside == null:
				continue
			walked += 1
			var got: Control = at.find_valid_focus_neighbor(side)
			assert_eq(got, beside, "%s: %s from %s '%s'" % [window, SIDES[side], at.name, at.get("text")])
	assert_gte(walked, pairs, "%s: every row was walked" % window)


func test_left_and_right_go_along_every_row_of_the_menus() -> void:
	for locale: String in Habla.LOCALES:
		shell.settings.language = locale
		shell.apply_language()
		shell.show_title()
		await _walk("title", 4)
		shell.show_settings()
		var screen := shell.screen as SettingsScreen
		await _walk("Ajustes", 8)
		screen.open_sound()
		await _walk("Sonido", 10)
		screen.sound_screen.closed.emit()
		screen.open_report()
		await _walk("Contar un fallo", 4)
		shell.show_controls()
		await _walk("Controles", 2)
		(shell.screen as ControlsCard).open_keys()
		await _walk("Cambiar teclas", 4)
		shell.show_recuerdos()
		await _walk("Recuerdos", 6)
		shell.show_join()
		await _walk("Unirse", 4)
	shell.start_solo()
	await wait_process_frames(3)
	shell.hud.pause_menu.open()
	shell.hud.pause_menu.open_settings()
	await _walk("Ajustes in a run", 6)


## Down the keys and down the buttons, as they are read.
func test_the_keys_are_walked_in_their_columns() -> void:
	shell.show_controls()
	(shell.screen as ControlsCard).open_keys()
	await wait_process_frames(3)
	var keys: KeysScreen = (shell.screen as ControlsCard).keys_screen
	for column: Array in [keys.key_buttons.values(), keys.pad_buttons.values()]:
		for i: int in range(1, column.size()):
			assert_eq((column[i - 1] as Button).find_valid_focus_neighbor(SIDE_BOTTOM), column[i])
			assert_eq((column[i] as Button).find_valid_focus_neighbor(SIDE_TOP), column[i - 1])
	assert_true(_reached().has(keys.reset_button), "and out below")
	assert_true(_reached().has(keys.back_button))


## From "Música -" to "Música +" and back, with the arrows and nothing else.
func test_a_volume_goes_up_and_down_without_leaving_its_row() -> void:
	shell.show_settings()
	(shell.screen as SettingsScreen).open_sound()
	var sound: SoundScreen = (shell.screen as SettingsScreen).sound_screen
	for part: StringName in SoundScreen.ROWS:
		assert_eq(sound.downs[part].find_valid_focus_neighbor(SIDE_RIGHT), sound.ups[part], "%s, louder" % part)
		assert_eq(sound.ups[part].find_valid_focus_neighbor(SIDE_LEFT), sound.downs[part], "%s, softer" % part)


## The host copies the invitation of the house, then the one for another house: the first button offers its own again.
func test_the_copy_button_says_copied_only_while_it_is_so() -> void:
	shell.port = 0
	shell.start_host()
	await wait_process_frames(3)
	var lobby := shell.screen as LobbyScreen
	lobby.set_addresses(PackedStringArray(["192.168.1.40"]))
	lobby._on_copy()
	assert_eq(lobby.copy_button.text, LobbyScreen.COPIED_TEXT)
	lobby.ask_invite()
	await wait_process_frames(2)
	lobby.invite_screen.back_requested.emit()
	assert_eq(lobby.copy_button.text, LobbyScreen.COPY_TEXT)


# --- found by whoever played it alone ------------------------------------------------------------

## A step past its foot the hut is drawn over whoever stands there. It opened only eight pixels further in, and on the
## doorstep they were gone.
func test_nobody_is_gone_on_the_doorstep() -> void:
	shell.start_solo()
	await wait_process_frames(2)
	var body: PlayerBody = shell.session.body(CoopSession.HOST_ID)
	var buildings: Array[Node2D] = [shell.island.get_node(^"Shelter") as Node2D]
	for piece: Node in shell.island.get_node("Decor/%s" % DecorView.PIECES_NAME).get_children():
		if piece.has_node(NodePath(SeeThrough.NODE)) and not (piece.get_node(NodePath(SeeThrough.NODE)) as SeeThrough)._low:
			buildings.append(piece as Node2D)
	assert_gt(buildings.size(), 1, "the hut and what stands about the cay")
	for building: Node2D in buildings:
		var through := building.get_node(NodePath(SeeThrough.NODE)) as SeeThrough
		for past: float in [0.5, 1.0, 4.0, 7.0, 8.0]:
			body.global_position = building.global_position + Vector2(0.0, through.foot_px - past)
			assert_true(_opens(through, body), "%s: %s px past its foot" % [building.name, past])
		body.global_position = building.global_position + Vector2(0.0, through.foot_px + 1.0)
		assert_false(_opens(through, body), "%s: before it" % building.name)


# Whether `through`'s picture has a hole round `body`, as its shader reads what it is given.
func _opens(through: SeeThrough, body: PlayerBody) -> bool:
	through.look_behind()
	var look := (through.get_parent() as CanvasItem).material as ShaderMaterial
	var foot: float = look.get_shader_parameter(&"foot")
	var seen: Variant = look.get_shader_parameter(&"seen")
	return seen is PackedVector3Array and Array(seen).any(func(point: Vector3) -> bool:
		return point.z > 0.0 and Vector2(point.x, point.y).is_equal_approx(body.global_position) and foot > point.y + SeeThrough.BEHIND_PX)


# The libreta open in a run of one, with a note on every animal at its foot.
func _libreta_full_of_notes() -> LibretaPage:
	shell.start_solo()
	await wait_process_frames(2)
	var notes: Apuntes = (shell.travel.get_node(^"Apuntes") as ApuntesKeeper).apuntes
	var known: Array[StringName] = []
	for row: Apunte in notes.table.rows:
		known.append(row.creature_id)
	notes.observe(known, notes.table.watch_s)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open()
	menu.open_libreta()
	await wait_process_frames(3)
	return menu.view as LibretaPage


# The animal whose note has the highlight, "" when it is on none; that note is whole on the page.
func _note_lit(page: LibretaPage, about: String) -> StringName:
	var lit: Control = get_viewport().gui_get_focus_owner()
	if lit == null or not lit.has_meta(&"apunte"):
		return &""
	assert_true(page.scroll.get_global_rect().grow(1.0).encloses(lit.get_global_rect()), "%s is on the page" % about)
	return lit.get_meta(&"apunte")


## Left and right walk the notes at the foot of the libreta: the page goes along, or Enter ticks one nobody sees.
func test_the_libreta_goes_where_the_highlight_goes() -> void:
	var page: LibretaPage = await _libreta_full_of_notes()
	assert_true(page.more_below(), "more than the page holds")
	assert_true(page.back_button.has_focus())
	for press: int in page.apunte_buttons().size():
		var at: Control = get_viewport().gui_get_focus_owner()
		at.find_valid_focus_neighbor(SIDE_RIGHT).grab_focus()
		await wait_process_frames(2)
		assert_ne(_note_lit(page, "note %d" % press), &"", "note %d" % press)


## Enter ticks the lit note where it is, and Enter again unticks it: the page stays, so its tick is seen.
func test_ticking_a_note_leaves_the_page_where_it_is() -> void:
	var page: LibretaPage = await _libreta_full_of_notes()
	page.apunte_buttons()[-1].grab_focus()
	await wait_process_frames(2)
	var creature: StringName = _note_lit(page, "the last note")
	var at: int = page.scroll.scroll_vertical
	assert_gt(at, 0, "the last note is far down the page")
	for ticked: bool in [true, false]:
		(get_viewport().gui_get_focus_owner() as Button).pressed.emit()
		await wait_process_frames(3)
		assert_eq(page.apuntes.in_use.has(creature), ticked)
		assert_eq(_note_lit(page, "the note just pressed"), creature, "the highlight stays on it")
		assert_almost_eq(page.scroll.scroll_vertical, at, 8, "the page stays")


## What is written anew while a note is lit (somebody comes back with an errand, a thing one can make now) leaves
## the highlight on it.
func test_a_page_written_anew_keeps_the_lit_note() -> void:
	var page: LibretaPage = await _libreta_full_of_notes()
	page.apunte_buttons()[-1].grab_focus()
	await wait_process_frames(2)
	var creature: StringName = _note_lit(page, "the last note")
	(shell.travel.get_node(^"Apuntes") as ApuntesKeeper).apuntes.version += 1
	page.follow()
	await wait_process_frames(3)
	assert_eq(_note_lit(page, "the lit note"), creature)


## la-nota-no-se-corre: what is written over the notes makes the page longer; the lit one stays where it is read.
func test_what_is_written_over_the_notes_does_not_push_the_lit_one_away() -> void:
	var page: LibretaPage = await _libreta_full_of_notes()
	page.apunte_buttons()[-1].grab_focus()
	await wait_process_frames(2)
	var creature: StringName = _note_lit(page, "the last note")
	var at: int = page.scroll.scroll_vertical
	var stood: float = get_viewport().gui_get_focus_owner().get_global_rect().position.y
	var libreta: Libreta = (shell.travel.get_node(^"Libreta") as LibretaKeeper).libreta
	for day: int in 4:
		var id := StringName("mojada_%d" % day)
		libreta.write_note(id, 1, 1, _wet_day(id))
		page.follow()
		await wait_process_frames(3)
		assert_eq(_note_lit(page, "the lit note"), creature)
		assert_almost_eq(get_viewport().gui_get_focus_owner().get_global_rect().position.y, stood, 1.0, "day %d" % day)
	assert_gt(page.scroll.scroll_vertical, at + 40, "the page did grow")
	# And from then on the page goes where the player takes it.
	page.scroll.scroll_vertical = 0
	(page.get_node(^"%Lines") as Container).queue_sort()
	await wait_process_frames(3)
	assert_eq(page.scroll.scroll_vertical, 0)
	# What is written between the top being read and the note below it moves neither.
	libreta.write_note(&"seca", 1, 1, _wet_day(&"seca"))
	page.follow()
	await wait_process_frames(3)
	assert_eq(get_viewport().gui_get_focus_owner().get_meta(&"apunte", &""), creature, "lit, out of view")
	assert_eq(page.scroll.scroll_vertical, 0, "with the top of the page read")


func _wet_day(id: StringName) -> DialogueLineData:
	var line := DialogueLineData.new()
	line.id = id
	line.text_es = "Se me cayó la libreta al agua y la puse a secar al sol, con una piedra encima pa' que no se me fuera."
	line.text_en = "I dropped the notebook in the water and left it out in the sun to dry, with a rock on it so it wouldn't take off."
	return line


func _press(action: StringName) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		get_viewport().push_input(event)
		await wait_process_frames(2)


func test_solo_enter_shows_a_note_scrolled_away_before_it_ticks_it() -> void:
	var page: LibretaPage = await _libreta_full_of_notes()
	var last: Button = page.apunte_buttons()[-1]
	last.grab_focus()
	await wait_process_frames(2)
	var creature: StringName = _note_lit(page, "the last note")
	for press: int in 6:
		await _press(&"ui_up")
	assert_true(last.has_focus(), "the highlight stays behind")
	assert_false(page.scroll.get_global_rect().encloses(last.get_global_rect()))
	await _press(&"ui_accept")
	assert_false(page.apuntes.in_use.has(creature), "nobody saw it")
	assert_eq(_note_lit(page, "the note, back"), creature)
	await _press(&"ui_accept")
	assert_true(page.apuntes.in_use.has(creature), "and now it is ticked")


## The last row of the summary's list ends inside it, with the pixel its "g" hangs under.
func test_the_summary_shows_the_tail_of_its_last_line() -> void:
	shell.start_solo()
	await wait_process_frames(2)
	shell.session.body(CoopSession.HOST_ID).meters._die(&"thirst")
	assert_true(await wait_until(func() -> bool: return shell.flow == GameShell.Flow.SUMMARY, 10.0))
	var summary := shell.screen as SummaryScreen
	await wait_process_frames(3)
	summary.scroll.scroll_vertical = 10000
	await wait_process_frames(2)
	assert_lte(summary._rows.get_global_rect().end.y, summary.scroll.get_global_rect().end.y - 1.0)
