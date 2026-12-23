extends GutTest
## la-pinta with exactly 1 player, offline, through the real shell: the look picked in Ajustes is the
## look the solo run's player is drawn in.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_la_pinta_solo.cfg")
var shell: GameShell


func before_each() -> void:
	var stored := GameSettings.new(settings_path)
	stored.name_asked = true
	stored.save()
	NetManager.start_solo()
	WeatherManager.stop()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_the_look_picked_in_ajustes_walks_the_solo_run() -> void:
	shell.show_settings()
	var ajustes := shell.screen as SettingsScreen
	ajustes.open_pinta()
	var picker := ajustes.pinta_screen
	assert_not_null(picker, "Tu pinta opens over Ajustes")
	picker.step(0, 1)
	picker.step(2, 1)
	var picked: String = shell.settings.pinta
	assert_ne(picked, "", "a look of the player's own")
	picker.close()
	shell.show_title()
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_physics_frames(2)
	var body := shell.session.body(CoopSession.HOST_ID)
	assert_not_null(body)
	assert_eq(body.pinta, picked, "the run's player carries it")
	var look := body.get_node(^"Look") as PlayerLook
	look.step(0.0)
	assert_eq(look.look_data.body_id, Pinta.body_of(picked))
	assert_eq(look.look_data.hair_id, Pinta.hair_of(picked))
	assert_eq(look.look_data.outfit_id, Pinta.CLOTHES[&"body_woman"], "the clothes in a woman's cut (se-ve-el-cambio)")
	assert_eq((look.sprite.material as ShaderMaterial).get_shader_parameter(&"slot_row"), 1, "in the slot's colour")
	# se-ve-el-cambio: the card of what they say to the coast guard shows the same person.
	var capture := CaptureScene.of(shell.session)
	capture.current_speaker_id = CaptureScene.PLAYER_SPEAKER
	capture.current_speaker_peer = CoopSession.HOST_ID
	var portrait: Texture2D = ScenePanel.portrait_for(capture, shell.session)
	assert_same(portrait, ScenePanel.player_portrait(0, picked), "the portrait of the picked look")
	assert_ne(portrait.get_image().get_data(), ScenePanel.player_portrait(0).get_image().get_data(), "not the seat's man")
	assert_same(ScenePanel.player_portrait(0, "nadie"), ScenePanel.player_portrait(0), "a look off the lists is the seat's")
