extends GutTest
## la-musica end to end with exactly 1 player, offline (no hosting, no port, no second peer): the
## title's loop under the menus, silent in a run; a lone Músico hears his own song's loop while it
## plays and nothing once it ends. The checks read what AudioManager was asked for, never an audio
## device.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_la_musica_solo.cfg")
var shell: GameShell


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	AudioManager.stop_loops()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)


func after_each() -> void:
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_a_lone_musico_hears_his_song_and_the_title_waits_in_the_menu() -> void:
	var title_id: StringName = AudioManager.bank.title_music
	assert_eq(AudioManager.loop_target(title_id), 1.0, "the title's loop under the title screen")
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	assert_eq(AudioManager.loop_target(title_id), 0.0, "silent in a run")
	var music := shell.hud.get_node_or_null(^"SaborMusic") as SaborMusic
	assert_not_null(music, "the shell attaches the song's music to the HUD")
	music.set_process(false)
	var body := shell.session.body(CoopSession.HOST_ID)
	body.auto_advance = false
	var sabor := Sabor.of(body)
	sabor.auto = false
	music.step()
	assert_eq(music.heard_loop(), &"", "no song yet")
	assert_eq(AudioManager.loop_target(&"song_son"), 0.0)
	body.background_id = &"musico"
	sabor.value = sabor.tuning.songs[0].threshold
	assert_true(sabor.play(), "the son starts")
	music.step()
	assert_eq(music.heard_loop(), &"song_son")
	assert_eq(AudioManager.loop_target(&"song_son"), AudioManager.bank.song_level, "he hears his own son")
	assert_eq(AudioManager.loop_target(&"song_bolero"), 0.0, "and no other song")
	sabor.song_id = &""
	music.step()
	assert_eq(AudioManager.loop_target(&"song_son"), 0.0, "the song over, the loop silent")
