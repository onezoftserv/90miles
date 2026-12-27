extends GutTest
## la-marea-avisada with exactly 1 player, offline (ui-shell "Telling the last tide"): on the last bar and
## on the buoy the sea takes the ground in six minutes, and the first word of it came at three. The lone
## player says it on landing, the weather window counts the time the sand has left from the first moment
## to the last, and a step that comes under a screen breaks its wave then and is told after it.

const NOVENTA_SOLO: GDScript = preload("res://tests/unit/test_las_noventa_millas_solo.gd")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHAIN: StringName = &"final_sandbar"
const BUOY: StringName = &"boya"
const RUN_SEED: int = 3
const LAND_S: float = 20.0


## Counts the waves the watch breaks.
class Ears:
	extends Node
	var heard: Array[StringName] = []

	func play_sfx(id: StringName, _db: float = 0.0) -> void:
		heard.append(id)


var settings_path: String = UserTmp.path("test_la_marea_avisada_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(NOVENTA_SOLO.final_journey())


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _on_the_last_island(face: StringName) -> GameShell:
	ChainVariants.pin(CHAIN, face)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return NOVENTA_SOLO.on_the_bar(shell), LAND_S)
	if not NOVENTA_SOLO.on_the_bar(shell):
		return null
	shell.session.body(1).player_input.enabled = false
	return shell


func test_the_lone_player_lands_and_says_the_tide_is_coming() -> void:
	var shell: GameShell = await _on_the_last_island(&"")
	assert_not_null(shell, "the lone player lands on the last bar")
	if shell == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var watch: VariantWatch = shell.hud.variant_watch
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told, [CHAIN] as Array[StringName], "said once on landing")
	assert_string_contains(watch.last_line, "la marea ya viene subiendo")
	# lo-nunca-leido: a run can land here with nothing left to build a raft of, so the line names none.
	assert_string_contains(watch.last_line, "A salir de aquí")
	assert_false(watch.last_line.contains("balsa"))
	var keeper := TideKeeper.of(shell.session)
	assert_eq(keeper.bar_step, 0, "with the whole bar still dry")
	assert_gt(keeper.bar_left_s(), 350.0, "and nearly six minutes left")


func test_the_window_counts_the_sand_down_from_the_landing() -> void:
	var shell: GameShell = await _on_the_last_island(&"")
	assert_not_null(shell)
	if shell == null:
		return
	var hud := shell.hud
	var keeper := TideKeeper.of(shell.session)
	keeper.advance_bar(60.0 - keeper.bar_clock_s)
	assert_eq(hud.flood_watch.hint("es"), "Marea 5:00", "five of the six minutes, before a grain is under")
	assert_eq(hud.flood_watch.hint("en"), "Tide 5:00")
	hud.refresh()
	assert_eq(hud.weather_label.text, "Marea 5:00", "in the weather window, as the hurricane's countdown")
	keeper.advance_bar(180.0 - keeper.bar_clock_s)
	assert_eq(hud.flood_watch.hint("es"), "Sube la marea 3:00", "a step's own words keep the time")
	keeper.advance_bar(270.0 - keeper.bar_clock_s)
	assert_eq(hud.flood_watch.hint("en"), "Only the hump left 1:30")
	keeper.advance_bar(360.0 - keeper.bar_clock_s)
	assert_eq(keeper.bar_left_s(), -1.0)
	assert_eq(hud.flood_watch.hint("es"), "Se fue el banco", "and nothing left to count")


func test_a_step_that_comes_under_a_screen_is_told_after_it() -> void:
	var shell: GameShell = await _on_the_last_island(&"")
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := TideKeeper.of(shell.session)
	var watch := FloodWatch.new()
	watch.set_process(false)
	var ears := Ears.new()
	add_child_autofree(ears)
	add_child_autofree(watch)
	watch.set_process(false)
	watch.audio = ears
	watch.bind(shell.session, 1, shell.hud.notice)
	watch.screen_shown = true
	keeper.advance_bar(180.0 - keeper.bar_clock_s)
	watch.step()
	assert_eq(ears.heard.size(), 1, "the wave breaks when it breaks")
	assert_eq(watch.last_line, "", "nobody talks behind the inventory")
	watch.screen_shown = false
	watch.step(false)
	assert_eq(watch.last_line, "", "nor in the dark")
	watch.step()
	assert_eq(watch.last_line, keeper.flood_line(1, "es"), "told once they can see")
	watch.last_line = ""
	watch.step()
	assert_eq(watch.last_line, "", "and once")
	watch.screen_shown = true
	keeper.advance_bar(270.0 - keeper.bar_clock_s)
	watch.step()
	keeper.bar_step = 3
	watch.step()
	watch.screen_shown = false
	watch.step()
	assert_eq(watch.last_line, keeper.flood_line(3, "es"), "two steps under one screen: the tide as it stands")
	assert_eq(ears.heard.size(), 3)


func test_the_buoy_says_the_swell_is_building_and_counts_too() -> void:
	var shell: GameShell = await _on_the_last_island(BUOY)
	assert_not_null(shell)
	if shell == null:
		return
	var watch: VariantWatch = shell.hud.variant_watch
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told, [BUOY] as Array[StringName])
	assert_string_contains(watch.last_line, "la marejada viene creciendo")
	var keeper := TideKeeper.of(shell.session)
	keeper.advance_bar(180.0 - keeper.bar_clock_s)
	assert_eq(shell.hud.flood_watch.hint("es"), "Marejada en la orilla 3:00")


func test_no_other_island_counts_a_tide() -> void:
	var watch := FloodWatch.new()
	autofree(watch)
	assert_eq(watch.hint("es"), "", "no island, no tide")
	var tuning := TideTuning.standard()
	assert_eq(tuning.flood_window("", 360.0, "es"), "Marea 6:00")
	assert_eq(tuning.flood_window("", 0.4, "en"), "Tide 0:01", "a second left until it is over")


# al-agua: the last bar has no roof and no shade, so the heat lines there name the water.
func test_where_there_is_no_shade_the_heat_sends_you_to_the_water() -> void:
	var shell: GameShell = await _on_the_last_island(&"")
	assert_not_null(shell)
	if shell == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_false(shell.session.terrain.has_shade(), "nothing on the bar gives shade")
	var voices := shell.hud.meter_voices
	var body := shell.session.body(1)
	body.set_physics_process(false)
	voices.tick(voices.tuning.settle_s + 0.1)
	watch_signals(voices)
	body.meters.heat = 60.0
	voices.tick(0.1)
	assert_signal_emit_count(voices, "line_spoken", 1)
	assert_eq(get_signal_parameters(voices, "line_spoken")[1], &"heat_50_no_shade")
	# cinco-dias-despues: roots are shade and no roof, and the usual lines name a roof.
	(shell.session.terrain as GridTerrain).set_cell(Vector2i.ZERO, DataEnums.Terrain.MANGROVE)
	assert_true(shell.session.terrain.has_shade())
	assert_eq(voices._where_key(voices.lines, &"heat_25", 1, body), &"heat_25_no_shade")
	assert_eq(voices._where_key(voices.lines, &"burnt", 1, body), &"burnt", "a burn's own lines name no roof")
	# The first roof over the bar, and the usual lines are true again.
	(shell.session.terrain as GridTerrain).set_shaded(Rect2i(0, 0, 1, 1))
	assert_true(shell.session.terrain.has_shade())
	var bubble := body.get_node_or_null(^"SpeechBubble")
	if bubble != null:
		bubble.free()
	body.meters.heat = 80.0
	voices.tick(voices.tuning.cooldown_s)
	assert_eq(get_signal_parameters(voices, "line_spoken")[1], &"heat_25")


# cinco-dias-despues: landing from here ends the run, so nobody is told to pack for it.
func test_from_the_last_island_nobody_packs_for_the_landing() -> void:
	var shell: GameShell = await _on_the_last_island(&"")
	assert_not_null(shell)
	if shell == null:
		return
	for job: ShoreJobs.Job in [ShoreJobs.Job.DRINK, ShoreJobs.Job.FOOD] as Array[ShoreJobs.Job]:
		for locale: String in ["es", "en"]:
			var line: String = shell.hud.shore_jobs.line_of(job, locale)
			assert_string_contains(line, "0/")
			assert_false(line.contains("cuando llegues") or line.contains("land"), line)


func test_every_no_shade_line_names_the_water_and_no_shelter() -> void:
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	for key: StringName in [&"heat_50", &"heat_25", &"burnt", &"sunstroke"] as Array[StringName]:
		var bare := StringName(key + MeterVoices.NO_SHADE_SUFFIX)
		assert_gt(lines.count(key), 0, "%s is a line set" % key)
		assert_gt(lines.count(bare), 0, "%s has its own words" % bare)
		for nth: int in lines.count(bare):
			var line := lines.line_for(bare, 0, nth)
			assert_true(line.text_es.contains("agua") or line.text_es.contains("chapuzón"), line.text_es)
			assert_true(line.text_en.contains("water") or line.text_en.contains("dip"), line.text_en)


func test_the_tide_window_stays_behind_with_the_bar() -> void:
	var shell: GameShell = await _on_the_last_island(&"")
	assert_not_null(shell)
	if shell == null:
		return
	shell.island.beach_raft(30.0)
	var keeper := TideKeeper.of(shell.session)
	keeper.advance_bar(360.0 - keeper.bar_clock_s)
	assert_true(shell.session.has_left(1), "the tide takes the raft and its lone player")
	shell.hud.refresh()
	assert_false(shell.hud.weather_label.text.contains("banco"), "the bar's tide is no news at sea: %s" % shell.hud.weather_label.text)
