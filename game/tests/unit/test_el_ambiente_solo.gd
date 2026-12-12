extends GutTest
## el-ambiente end to end with exactly 1 player, offline (specs/audio "Day birds and rain", "Boss and
## night music", "Effects duck the beds"): a solo run started from the shell, with the HUD's own
## RunSounds, DangerMusic and CreatureSounds. Each check reads what AudioManager was asked for.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_el_ambiente_solo.cfg")
var shell: GameShell
var body: PlayerBody
var music: DangerMusic
var sounds: RunSounds
var bank: SoundBank
var phase: DataEnums.DayPhase = DataEnums.DayPhase.DAY
var weather: StringName = &"calm"


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	AudioManager.stop_loops()
	AudioManager.reset_guard()
	phase = DataEnums.DayPhase.DAY
	weather = &"calm"
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	body = shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	bank = load(SoundBank.STANDARD_PATH) as SoundBank
	music = shell.hud.get_node_or_null(^"DangerMusic") as DangerMusic
	music.set_process(false)
	music.phase_source = func() -> DataEnums.DayPhase: return phase
	sounds = shell.hud.get_node_or_null(^"RunSounds") as RunSounds
	sounds.set_process(false)
	sounds.phase_source = func() -> DataEnums.DayPhase: return phase
	sounds.weather_source = func() -> StringName: return weather
	sounds.pending_source = func() -> StringName: return &""


func after_each() -> void:
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func test_birds_sing_on_the_island_by_day_and_stop_at_night() -> void:
	sounds.step(0.1)
	assert_eq(AudioManager.loop_target(&"birds_day"), bank.birds_day_level)
	assert_true(AudioManager.loop_playing(&"birds_day"))
	phase = DataEnums.DayPhase.NIGHT
	sounds.step(0.1)
	assert_eq(AudioManager.loop_target(&"birds_day"), 0.0)
	assert_eq(AudioManager.loop_target(&"night"), bank.night_level)


func test_a_squall_brings_the_rain_and_silences_the_birds() -> void:
	weather = &"squall"
	sounds.step(0.1)
	assert_eq(AudioManager.loop_target(&"rain"), bank.rain_level)
	assert_eq(AudioManager.loop_target(&"birds_day"), 0.0)


func test_the_night_stem_plays_only_at_night_when_calm() -> void:
	music.step(0.1)
	assert_eq(AudioManager.music_target(&"music_night"), 0.0, "by day: no night stem")
	phase = DataEnums.DayPhase.NIGHT
	music.step(0.1)
	assert_eq(AudioManager.music_target(&"music_night"), music.tuning.calm_level)
	assert_true(AudioManager.loop_playing(&"music_night"))


func test_the_boss_stem_takes_over_while_its_bar_shows() -> void:
	var data := GameState.content.get_entry(&"creatures", &"el_tigre") as CreatureData
	var tiger := shell.session.spawn_creature(data, shell.session.to_local(body.global_position) + Vector2(5.0 * TILE, 0.0))
	tiger.set_physics_process(false)
	var bar := tiger.get_node(NodePath(String(BossBar.NODE_NAME))) as BossBar
	body.player_input.enabled = true
	bar.step()
	music.step(0.1)
	assert_true(bar.shown)
	assert_eq(AudioManager.music_target(&"music_boss"), music.tuning.boss_level)
	assert_eq(AudioManager.music_target(&"music_danger"), 0.0, "the boss stem replaces the danger stem")
	tiger.global_position = body.global_position + Vector2(40.0 * TILE, 0.0)
	bar.step()
	music.step(0.1)
	assert_eq(AudioManager.music_target(&"music_boss"), 0.0, "out of the bar's reach")
	body.player_input.enabled = false


func test_a_finished_build_knocks_where_it_stands() -> void:
	var cues := shell.hud.get_node(^"CreatureSounds") as CreatureSounds
	cues.set_process(false)
	cues.played.clear()
	var puff := BuildPuff.new()
	shell.session.add_child(puff)
	puff.global_position = body.global_position + Vector2(2.0 * TILE, 0.0)
	await wait_process_frames(1)
	assert_has(cues.played, &"build_done")


func test_the_beds_duck_under_the_effects() -> void:
	var compressor: AudioEffectCompressor = AudioBuses.duck()
	assert_not_null(compressor, "the Ambiente bus carries the duck")
	assert_eq(compressor.sidechain, AudioBuses.SFX)
	assert_eq(compressor.ratio, AudioBuses.DUCK_RATIO)
