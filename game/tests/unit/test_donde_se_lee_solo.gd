extends GutTest
## donde-se-lee with exactly 1 player, offline (ui-shell "Under cover where the sea stays out", npcs-dialogue "What
## falls at any hour names no sun", endings-progression "A lone landing is told as one", weather-daynight "The heat
## dome", island-generation "Someone else's signal fire"): texts that were true where they were written and not where
## they are read, seen in whole runs and in another reading of the storm key.

const CICLON: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHAIN: StringName = &"storm_family"
const LAND_S: float = 20.0
const SURGE_RING: int = 2
## The meters that fall by night as by day. Heat is the sun's.
const AT_ANY_HOUR: Array[String] = ["thirst", "hunger", "energy", "morale"]
var settings_path: String = UserTmp.path("test_donde_se_lee_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON.storm_journey())
	ChainVariants.pin(CHAIN, &"")


func after_each() -> void:
	ChainVariants.unpin_all()
	WeatherManager.sky.set_norte(0)
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _on_the_key() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 1
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON.on_the_key(shell), LAND_S)
	if not CICLON.on_the_key(shell):
		return null
	WeatherManager.stop()
	shell.session.body(1).player_input.enabled = false
	shell.session.body(1).auto_advance = false
	return shell


# What the player says as the hurricane comes in with them on `cell`.
func _said_on(shell: GameShell, cell: Vector2i) -> String:
	var body := shell.session.body(1)
	var watch := shell.hud.hurricane_watch
	watch.set_process(false)
	body.global_position = IslandLayout.cell_center(cell)
	assert_true(body.terrain.is_sheltered(cell), "it shelters as the storm comes in")
	watch.step()
	CICLON._turn(shell, CICLON.WARNING_S + 1.0)
	watch.step()
	assert_eq(watch.told.back(), HurricaneWatch.STARTED, "it came in")
	return watch.last_line


func test_solo_a_pit_the_sea_will_fill_is_no_cover() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var terrain: GridTerrain = shell.session.body(1).terrain
	var pit: Vector2i = CICLON._ring_cell(TideKeeper.of(shell.session), SURGE_RING)
	terrain.structure_shade[pit] = 1
	assert_eq(_said_on(shell, pit), HurricaneTuning.standard().line(HurricaneWatch.STARTED, "es"), "the surge takes that pit: get inside")


func test_solo_a_pit_in_the_scrub_is() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var pit: Vector2i = CICLON._open_scrub(shell)
	shell.session.body(1).terrain.structure_shade[pit] = 1
	assert_eq(_said_on(shell, pit), HurricaneTuning.standard().line(HurricaneWatch.COVERED, "es"))


# The water comes in under a roof on the shore and the roof still keeps the wind off.
func test_solo_a_roof_on_the_shore_is() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var cell: Vector2i = CICLON._ring_cell(TideKeeper.of(shell.session), SURGE_RING)
	shell.session.body(1).terrain.shaded[cell] = true
	assert_eq(_said_on(shell, cell), HurricaneTuning.standard().line(HurricaneWatch.COVERED, "es"))


# Thirst comes at sea at midnight too.
func test_what_falls_at_any_hour_is_not_blamed_on_the_sun() -> void:
	var voices := load("res://resources/dialogue/meter_voices.tres") as DialogueData
	var sun := RegEx.create_from_string("(?i)\\b(sol|solazo|sun)\\b")
	var read: int = 0
	for state: DialogueStateData in voices.states:
		if not AT_ANY_HOUR.any(func(meter: String) -> bool: return String(state.state).begins_with(meter)):
			continue
		for line: DialogueLineData in state.lines:
			read += 1
			for text: String in [line.text_es, line.text_en]:
				assert_null(sun.search(text), "%s: %s" % [line.id, text])
	assert_gt(read, 40, "the pools were read")


# Its narrator says "you" to the one player who lands with nobody.
func test_a_lone_landing_is_told_as_one() -> void:
	var ending := load("res://resources/dialogue/ending_solo.tres") as DialogueData
	var us_es := RegEx.create_from_string("(?i)\\b(nos|nosotros|nuestr[oa]s?|pisamos|llegamos|estamos|somos|vamos)\\b")
	var us_en := RegEx.create_from_string("(?i)\\b(we|us|our|we're|we've)\\b")
	var read: int = 0
	for state: DialogueStateData in ending.states:
		for line: DialogueLineData in state.lines:
			if line.speaker_id != &"narrator":
				continue
			read += 1
			assert_null(us_es.search(line.text_es), "%s: %s" % [line.id, line.text_es])
			assert_null(us_en.search(line.text_en), "%s: %s" % [line.id, line.text_en])
	assert_gt(read, 20, "the scene was read")


# A day of heat that begins under a norte's clouds speaks of the clouds, ashore and at sea.
func test_a_hot_day_under_a_norte_names_no_shade() -> void:
	var caloron := GameState.content.get_entry(&"weather", &"caloron") as WeatherData
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	var watch := WeatherWatch.new()
	add_child_autofree(watch)
	watch.bind(session, CoopSession.HOST_ID, null)
	assert_eq(watch.line_for(caloron), caloron.start_line, "the sun is out")
	WeatherManager.sky.set_norte(NorteTuning.standard().cloud_from_level)
	assert_eq(watch.line_for(caloron), caloron.clouded_line)
	assert_eq(caloron.clouded_line.size(), 2, "Spanish then English")


# The smoke's sign at the edge of the view points at people: the fire that brings the guards has another word.
func test_the_signal_fire_is_not_called_smoke() -> void:
	var text := load("res://resources/hud_text.tres") as HudText
	for key: StringName in [Humareda.LIT_NORTH, Humareda.LIT_SOUTH, Humareda.LIT_EAST, Humareda.LIT_WEST]:
		for locale: String in ["es", "en"]:
			var line: String = text.line(key, locale).to_lower()
			assert_false(line.contains("humo") or line.contains("smoke"), line)


# Its window is narrow: a sentence that ends in its seconds leaves an "s." alone on the last row.
func test_the_call_back_to_the_game_keeps_its_seconds_off_the_end() -> void:
	var text := load("res://resources/hud_text.tres") as HudText
	for locale: String in ["es", "en"]:
		var line: String = text.line(&"luna_call_words", locale)
		assert_string_contains(line, "%d s")
		assert_false(line.ends_with("s."), "%s: %s" % [locale, line])
