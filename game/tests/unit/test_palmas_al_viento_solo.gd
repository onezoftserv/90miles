extends GutTest
## palmas-al-viento end to end with exactly 1 player, offline (specs/art-pass "Palms lean in the
## trade wind", specs/audio "The trade wind blows on the island"): a solo run started from the
## shell, its island's palms drawn by their own looks and its sound by the HUD's own RunSounds,
## reading the real shared sky. Nothing needs a teammate: the one player is the host.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const BRISA: WeatherData = preload("res://resources/weather/brisa.tres")

var settings_path: String = UserTmp.path("test_palmas_al_viento_solo.cfg")
var shell: GameShell
var sounds: RunSounds
var bank: SoundBank
var tuning: ArtTuning
var reduce_flashes_was: bool = false


func before_each() -> void:
	reduce_flashes_was = HurtCues.reduce_flashes
	HurtCues.reduce_flashes = false
	NetManager.start_solo()
	WeatherManager.stop()
	AudioManager.stop_loops()
	AudioManager.reset_guard()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	# The test holds the sky: it starts the brisa and runs its clock by hand.
	WeatherManager.stop()
	var body := shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	bank = load(SoundBank.STANDARD_PATH) as SoundBank
	tuning = ArtTuning.standard()
	sounds = shell.hud.get_node_or_null(^"RunSounds") as RunSounds
	sounds.set_process(false)


func after_each() -> void:
	HurtCues.reduce_flashes = reduce_flashes_was
	AudioManager.stop_loops()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# Every palm on the island, with where it stands.
func _palms() -> Dictionary[Palm, Vector2]:
	var found: Dictionary[Palm, Vector2] = {}
	for node: Node in shell.island.get_node(^"Palms").get_children():
		if node is Palm:
			found[node as Palm] = (node as Palm).global_position
	return found


# The palm's look, drawn now.
func _look(palm: Palm) -> StructureLook:
	var look := palm.get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook
	look.step()
	return look


func test_a_solo_players_island_leans_every_palm_east_and_breathes_wind_in_the_brisa_then_stands_still_in_calm() -> void:
	var palms := _palms()
	assert_gt(palms.size(), 3, "the sandbar's palms")
	var weather: WeatherCycle = WeatherManager.sky.weather
	weather.start_weather(&"calm")
	sounds.step(0.1)
	assert_eq(AudioManager.loop_target(&"wind"), 0.0, "calm ashore: no wind")
	for palm: Palm in palms:
		assert_eq(_look(palm).still.skew, 0.0, "calm: upright")
	# The trade wind rises (after a squall, or a reef morning) and blows a few seconds.
	weather.start_weather(&"brisa")
	weather.advance(tuning.palm_lean_ease_s + 1.0)
	assert_eq(WeatherManager.weather_id(), &"brisa")
	sounds.step(0.1)
	assert_eq(AudioManager.loop_target(&"wind"), bank.wind_breeze, "the brisa ashore: the wind, softly")
	assert_true(AudioManager.loop_playing(&"wind"), "the wind loop plays")
	var low: float = tuning.palm_lean_rad - tuning.palm_sway_rad
	var high: float = tuning.palm_lean_rad + tuning.palm_sway_rad
	for palm: Palm in palms:
		var look := _look(palm)
		assert_between(look.still.skew, low, high, "a palm at %s leans east" % palms[palm])
		assert_eq(look.coconuts.skew, look.still.skew, "its coconuts with it")
		assert_eq(look.nest.skew, look.still.skew, "its nest with it")
		assert_eq(palm.global_position, palms[palm], "its trunk base stays put")
	# The brisa blows its time out and calm follows.
	weather.advance(BRISA.duration_s)
	assert_eq(WeatherManager.weather_id(), &"calm", "calm after the brisa")
	sounds.step(0.1)
	assert_eq(AudioManager.loop_target(&"wind"), 0.0, "calm again: the wind stops")
	for palm: Palm in palms:
		assert_eq(_look(palm).still.skew, 0.0, "calm again: upright")


func test_a_solo_players_palms_lean_into_the_brisa_and_out_of_it_over_its_first_and_last_seconds() -> void:
	var palm: Palm = _palms().keys()[0]
	var weather: WeatherCycle = WeatherManager.sky.weather
	HurtCues.reduce_flashes = true
	weather.start_weather(&"brisa")
	assert_eq(_look(palm).still.skew, 0.0, "the wind just risen")
	weather.advance(tuning.palm_lean_ease_s / 2.0)
	assert_almost_eq(_look(palm).still.skew, tuning.palm_lean_rad / 2.0, 0.0001, "half way over")
	weather.advance(tuning.palm_lean_ease_s)
	assert_almost_eq(_look(palm).still.skew, tuning.palm_lean_rad, 0.0001, "all the way over")
	weather.advance(BRISA.duration_s - tuning.palm_lean_ease_s * 2.0)
	assert_almost_eq(_look(palm).still.skew, tuning.palm_lean_rad / 2.0, 0.0001, "half way back")
