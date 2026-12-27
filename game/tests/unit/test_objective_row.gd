extends GutTest
## hud-clarity, ui-shell "Objective row" and "HUD layout", with exactly 1 player, offline: the row
## shows under the top window inside (206,32)-(434,42) (el-tablero: the window centred on the screen,
## with the clock's line and the journey's in it), centred, in the session's language; it hides while
## a sign note is open and while a screen is over the run, and shows again after.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const BAND: Rect2 = Rect2(206.0, 32.0, 228.0, 10.0)
const CLOCK_RECT: Rect2 = Rect2(206.0, 4.0, 228.0, 26.0)
const MORNING_S: float = 90.0

var settings_path: String = UserTmp.path("test_objective_row_settings.cfg")


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _shell() -> GameShell:
	NetManager.start_solo()
	WeatherManager.stop()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(MORNING_S)
	# la-travesia: a run opens on the libreta's paper card, in the sign note's place, and the rows
	# under the clock yield to it as they do to a sign note (RunHud.paper_over_rows). These tests are
	# about the row once the card is read, so the card leaves first.
	for child: Node in shell.hud.get_children():
		if child.has_method(&"card_rect") and child.has_method(&"clear"):
			child.call(&"clear")
	return shell


func _row(shell: GameShell) -> ObjectiveRow:
	return shell.hud.get_node(^"ObjectiveRow") as ObjectiveRow


func test_the_row_shows_under_the_clock() -> void:
	var shell := _shell()
	await wait_process_frames(2)
	var row := _row(shell)
	assert_not_null(row, "the objective row")
	if row == null:
		return
	assert_true(row.is_visible_in_tree())
	# primera-hora: the row asks for what the stage being built still lacks; the tubes come first.
	assert_eq(row.label.text, "Arma la balsa: 0/2 cámaras")
	assert_eq(row.theme_type_variation, &"HudPanelThin")
	var rect := row.get_global_rect()
	assert_true(BAND.encloses(rect), "inside the band: %s" % rect)
	assert_false(rect.intersects(CLOCK_RECT), "under the clock row")
	assert_almost_eq(rect.get_center().x, CLOCK_RECT.get_center().x, 1.0, "centred under the clock")
	assert_eq(rect.size.y, 10.0)


func test_the_row_follows_the_goal() -> void:
	var shell := _shell()
	await wait_process_frames(2)
	shell.session.body(1).inventory.add(&"inner_tube", 2)
	await wait_process_frames(2)
	assert_eq(_row(shell).label.text, "Arma la balsa: 0/1 sogas")
	assert_true(BAND.encloses(_row(shell).get_global_rect()), "resized, still inside the band")


func test_english() -> void:
	var shell := _shell()
	shell.session.locale = "en"
	await wait_process_frames(2)
	assert_eq(_row(shell).label.text, "Build the raft: 0/2 tubes")


func test_a_sign_note_covers_the_row() -> void:
	var shell := _shell()
	await wait_process_frames(2)
	var sign := IslandSign.new()
	sign.line_es = "Pa'l que venga detrás."
	shell.session.add_child(sign)
	sign.global_position = shell.session.body(1).global_position + Vector2(0.0, -8.0)
	shell.hud.sign_note.open(sign)
	await wait_process_frames(2)
	assert_true(shell.hud.sign_note.is_open())
	assert_false(_row(shell).is_visible_in_tree(), "hidden while the note is open")
	shell.hud.sign_note.close()
	await wait_process_frames(2)
	assert_true(_row(shell).is_visible_in_tree(), "shown again after")


func test_a_screen_hides_the_row() -> void:
	var shell := _shell()
	await wait_process_frames(2)
	shell.hud.set_screen_shown(true)
	await wait_process_frames(2)
	assert_false(_row(shell).is_visible_in_tree())
	shell.hud.set_screen_shown(false)
	await wait_process_frames(2)
	assert_true(_row(shell).is_visible_in_tree())


# desde-la-otra-orilla: "En la orilla. Esperando a: ..." with three long names is wider than the band.
func test_a_row_wider_than_its_band_stays_in_the_middle() -> void:
	var shell := _shell()
	await wait_process_frames(2)
	var row := _row(shell)
	row.show_line("En la orilla. Esperando a: Maricusa, Papo (desconectado), chela")
	assert_gt(row.size.x, BAND.size.x)
	assert_almost_eq(row.get_rect().get_center().x, BAND.get_center().x, 1.0)
