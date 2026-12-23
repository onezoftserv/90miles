extends GutTest
## la-cuenta-no-se-tapa with exactly 1 player, offline (ui-shell "What runs out of time is what is shown"): the
## weather window holds one thing at a time, and a fog bank or a squall took the hurricane's countdown and the
## last tide's out of it, which are the two clocks nobody can do without.

const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const NOVENTA_SOLO: GDScript = preload("res://tests/unit/test_las_noventa_millas_solo.gd")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const HURRICANE: StringName = &"huracan"
const FOG: StringName = &"neblina"
const SQUALL: StringName = &"squall"
const RUN_SEED: int = 3
const LAND_S: float = 20.0

var settings_path: String = UserTmp.path("test_la_cuenta_no_se_tapa_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _landed(journey: JourneyData, there: Callable) -> GameShell:
	Journey.use(journey)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return there.call(shell), LAND_S)
	WeatherManager.stop()
	assert_true(there.call(shell), "the lone player lands")
	return shell


# The sky holds `now`, with `next` coming in `left_s`, and the HUD reads it.
func _reads(shell: GameShell, now: StringName, next: StringName = &"", left_s: float = 0.0) -> String:
	shell.session.sky.weather.apply(now, 60.0, next, left_s)
	shell.session.sky.advance(0.0)
	shell.hud.refresh_weather()
	return shell.hud.weather_label.text


func test_solo_fog_does_not_hide_when_the_hurricane_comes() -> void:
	var shell: GameShell = await _landed(CICLON_SOLO.storm_journey(), CICLON_SOLO.on_the_key)
	assert_eq(_reads(shell, FOG, HURRICANE, 100.0), "Ciclón 1:40")
	assert_eq(_reads(shell, WeatherCycle.DEFAULT_ID, HURRICANE, 99.0), "Ciclón 1:39", "the same clock with the fog gone")
	assert_eq(_reads(shell, HURRICANE), "Ciclón", "and once it is in, its name")


func test_solo_a_squall_does_not_hide_how_long_the_sand_has() -> void:
	var shell: GameShell = await _landed(NOVENTA_SOLO.final_journey(), NOVENTA_SOLO.on_the_bar)
	var keeper := TideKeeper.of(shell.session)
	keeper.advance_bar(60.0 - keeper.bar_clock_s)
	assert_eq(_reads(shell, SQUALL), "Marea 5:00")
	assert_eq(_reads(shell, FOG), "Marea 5:00")
	keeper.advance_bar(360.0 - keeper.bar_clock_s)
	assert_eq(_reads(shell, SQUALL), "Turbonada", "with nothing left to count, the sky's name again")
