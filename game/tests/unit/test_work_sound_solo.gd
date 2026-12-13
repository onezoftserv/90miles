extends GutTest
## work-wobble, radio-de-faena and el-monte-suena as the shell wires them, with exactly 1 player,
## offline: a solo run started from the title has one WorkFx in the world under the day's tint, and
## one WorkRadio and one MonteAmbience under the HUD; the radio reads the DangerMusic's own state and
## hears the work tells; and when the run ends nothing of them is left playing.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_work_sound_solo.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	AudioManager.stop_loops()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_physics_frames(3)


func after_each() -> void:
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func test_a_solo_run_has_the_three_layers_wired() -> void:
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	assert_true(shell.session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "no hosting, no port")
	var fx := shell.tint.get_node_or_null(NodePath(WorkFx.NODE_NAME)) as WorkFx
	var radio := shell.hud.get_node_or_null(^"WorkRadio") as WorkRadio
	var monte := shell.hud.get_node_or_null(^"MonteAmbience") as MonteAmbience
	var music := shell.hud.get_node_or_null(^"DangerMusic") as DangerMusic
	assert_not_null(fx, "the work tells are in the world, under the tint")
	assert_not_null(radio, "the work radio is under the HUD")
	assert_not_null(monte, "the place beds are under the HUD")
	if fx == null or radio == null or monte == null:
		return
	assert_true(fx.prompt == shell.hud.prompt, "the work tells read this peer's prompt")
	assert_true(radio.danger_state == music.state, "the radio reads the music's danger state")
	assert_true(fx.ticked.is_connected(radio.note_work), "and hears the work tells")
	assert_eq(fx.local_peer, CoopSession.HOST_ID)
	assert_true(monte.reading != null)
	assert_gt(AudioManager.loop_target(&"surf"), 0.0, "on the first sandbar the surf is heard from the start")


func test_ending_the_run_leaves_nothing_playing() -> void:
	shell.back_to_title()
	await wait_physics_frames(2)
	# 2026-12-13, change la-musica: only the title's loop plays, back under the title.
	assert_eq(AudioManager.playing_loops(), [AudioManager.bank.title_music] as Array[StringName])
	assert_eq(AudioManager.loop_pan(&"surf"), 0.0)
