extends GutTest
## vuelve-a-entrar (ui-shell "Host-lost screen"; coop-networking "A silent host is said") with exactly 1
## player at this machine: a client whose connection is lost in a run is told their body waits and is one
## press from the same host again; with nothing to go back to, the screen is as it was; and a solo player
## never waits for a host nor reads the line.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_vuelve_a_entrar_settings.cfg")
var _shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = settings_path
	add_child(_shell)
	_shell.start_solo()


func after_each() -> void:
	_shell._end_run()
	_shell.free()
	NetManager.leave()
	WeatherManager.stop()
	get_tree().paused = false
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_a_lost_client_is_one_press_from_their_run() -> void:
	var target := NetJoinTarget.at_address("127.0.0.1", 1)
	_shell._request = NetRequest.new(NetRequest.Kind.JOIN, 0, target)
	_shell._on_host_lost()
	var lost: HostLostScreen = _shell.host_lost_screen
	assert_true(_shell._backdrop.visible, "over the menus' sea, not a black screen")
	assert_true(lost.return_button.is_visible_in_tree())
	assert_eq(get_viewport().gui_get_focus_owner(), lost.return_button, "the way back has the focus")
	assert_eq(lost.next_step.text, "Si la partida sigue abierta, tu cuerpo te espera hasta 90 segundos. " + HostLostScreen.RUN_WAITS)
	await wait_process_frames(2)
	var window := (lost.get_node(^"%Window") as Control).get_global_rect()
	for part: Control in [lost.next_step, lost.return_button, lost.back_button]:
		assert_true(window.encloses(part.get_global_rect()), "%s inside the window" % part.name)
	lost.return_button.pressed.emit()
	assert_null(_shell.host_lost_screen)
	var join := _shell.screen as JoinScreen
	assert_not_null(join, "the join screen says how it goes")
	if join == null:
		return
	assert_eq(join.address_field.text, "127.0.0.1:1", "the same host")
	assert_eq(join.status.text, JoinScreen.CONNECTING)
	assert_eq(_shell._request.target, target)
	assert_true(NetManager.is_online(), "and the client is connecting")
	join.back_requested.emit()
	assert_eq(_shell.flow, GameShell.Flow.TITLE, "Volver still leaves")


func test_with_nowhere_to_return_the_screen_is_as_it_was() -> void:
	_shell._request = null
	_shell._on_host_lost()
	var lost: HostLostScreen = _shell.host_lost_screen
	assert_false(lost.return_button.visible)
	assert_eq(get_viewport().gui_get_focus_owner(), lost.back_button)
	assert_eq(lost.next_step.text, HostLostScreen.NEXT_STEP)


func test_a_solo_player_waits_for_nobody() -> void:
	var body := _shell.session.body(1)
	await wait_seconds(PlayerNet.SILENCE_S + 0.5)
	assert_false(body.net.waits_for_host())
	assert_false(_shell.hud.host_watch.waiting)
	for text: String in ["es", "en"]:
		assert_false(_shell.hud.notice.has_line(HudText.load_default().line(HostWatch.SILENT, text)))
