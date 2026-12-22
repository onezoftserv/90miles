extends GutTest
## amigo-sin-senal (coop-networking "A silent teammate is said") with exactly 1 player, offline: solo has
## no line to lose, so nothing is ever silent and no line shows; and the count itself (LineWatch).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_amigo_sin_senal_settings.cfg")


func test_a_solo_player_reads_nothing() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child(shell)
	shell.start_solo()
	await wait_seconds(PlayerNet.SILENCE_S + 0.5)
	assert_false(shell.session.is_silent(CoopSession.HOST_ID))
	assert_false(shell.session.body(CoopSession.HOST_ID).net.net_silent)
	var line: String = HudText.load_default().line(FriendWatch.SILENT, CoopSession.locale_of(shell.session))
	assert_false(shell.hud.notice.has_line(line % shell.session.player_name(CoopSession.HOST_ID)))
	shell._end_run()
	shell.free()
	NetManager.leave()
	WeatherManager.stop()
	get_tree().paused = false
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_the_count() -> void:
	var line := LineWatch.new()
	line.step(60.0)
	assert_false(line.is_silent(7), "one never heard is still arriving, not silent")
	line.hear(7)
	line.step(PlayerNet.SILENCE_S - 0.1)
	assert_false(line.is_silent(7))
	line.step(0.2)
	assert_true(line.is_silent(7))
	line.hear(7)
	assert_false(line.is_silent(7), "one word is enough")
	line.step(PlayerNet.SILENCE_S)
	line.forget(7)
	assert_false(line.is_silent(7), "given up, not silent")


func test_the_word_gives_way_to_a_worse_one() -> void:
	var player := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as PlayerBody
	add_child_autofree(player)
	assert_eq(RunHud.state_word(player, false, true), "Sin señal")
	assert_eq(RunHud.state_word(player, true, true), "Desconectado")
	player.set_downed(true)
	assert_eq(RunHud.state_word(player, false, true), "Caído")
