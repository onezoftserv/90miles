extends GutTest
## el-parte-del-ciclon with exactly 1 player, offline (ui-shell "Telling the hurricane", "Telling a chain
## variant", "Telling the half-built hotel"): at the hotel nobody but the player's own voice warns of the
## hurricane, and it used to be said under the crossing's black and then talked over. The lone player now
## reads the warning whole once the picture is clear, then the hotel's line, which says which way the
## hotel lies, true on every seed held; a moment that comes under a screen is told after it.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const CHAIN: StringName = &"storm_family"
const HOTEL: StringName = &"hotel"
const SHELL: StringName = &"hotel_a_medio_hacer"
const RUN_SEED: int = 3
const SEEDS: Array[int] = [1, 2, 3, 4, 5, 11]
const LAND_S: float = 20.0
## The picture runs this many times faster in the one test that watches it.
const PACE: float = 6.0
var settings_path: String = UserTmp.path("test_el_parte_del_ciclon_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON_SOLO.storm_journey())
	ChainVariants.pin(CHAIN, HOTEL)


func after_each() -> void:
	Engine.time_scale = 1.0
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _at_the_hotel() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON_SOLO.on_the_key(shell), LAND_S)
	WeatherManager.stop()
	shell.session.body(1).player_input.enabled = false
	return shell if CICLON_SOLO.on_the_key(shell) else null


static func _bubble(shell: GameShell) -> SpeechBubble:
	return shell.session.body(1).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble


func test_the_lone_player_reads_the_warning_first_then_where_the_hotel_is() -> void:
	var shell: GameShell = await _at_the_hotel()
	assert_not_null(shell, "the lone player lands at the hotel")
	if shell == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var hud := shell.hud
	# cada-loco-con-su-tema: nobody came to this beach on a raft.
	var warning: String = HurricaneTuning.standard().line(HurricaneWatch.NO_RAFT, "es")
	assert_true(hud.screen_covered(), "the crossing's black is still over the picture")
	assert_true(hud.hurricane_watch.told.is_empty(), "nothing is said under it")
	await wait_until(func() -> bool: return not hud.screen_covered(), LAND_S)
	await wait_process_frames(2)
	assert_eq(hud.hurricane_watch.told, [HurricaneWatch.WARNED] as Array[StringName], "the warning as soon as they can see")
	assert_eq(_bubble(shell).text, warning)
	Engine.time_scale = PACE
	await wait_seconds(VariantWatch.DELAY_S * 2.0)
	assert_eq(_bubble(shell).text, warning, "nothing talks over it")
	assert_true(hud.variant_watch.told.is_empty(), "the hotel waits its turn")
	await wait_until(func() -> bool: return not hud.variant_watch.told.is_empty(), 20.0 * PACE)
	Engine.time_scale = 1.0
	assert_eq(hud.variant_watch.told, [HOTEL] as Array[StringName], "then the hotel")
	assert_eq(hud.variant_watch.last_line, "¡Un hotel a medio hacer, allá pa'l sureste! Si aguantó tanto ciclón, aguanta otro conmigo adentro.")
	assert_eq(_bubble(shell).text, hud.variant_watch.last_line)


func test_the_way_it_names_is_the_way_the_hotel_lies() -> void:
	assert_eq(VariantWatch.heading_key(Vector2i(5, -20)), &"heading_north")
	assert_eq(VariantWatch.heading_key(Vector2i(-9, 22)), &"heading_south")
	assert_eq(VariantWatch.heading_key(Vector2i(20, 3)), &"heading_east")
	assert_eq(VariantWatch.heading_key(Vector2i(-20, 3)), &"heading_west")
	var words := HudText.load_default()
	assert_eq(words.line(&"heading_west", "es"), "oeste")
	assert_eq(words.line(&"heading_west", "en"), "west")
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	for run_seed: int in SEEDS:
		var island := IslandSource.reef_island(chain, 5, run_seed, GameState.content)
		assert_eq(ChainVariants.signature_poi(island.layout), SHELL, "seed %d: the hotel's own" % run_seed)
		var way: Vector2i = island.built.poi_cells[SHELL] - island.built.landing_cells()[0]
		var named: String = VariantWatch.heading_key(way)
		assert_true(named.contains("north") == (way.y < 0) or absi(way.y) * 2 < absi(way.x), "seed %d: %s" % [run_seed, way])
		assert_true(named.contains("east") == (way.x > 0) or absi(way.x) * 2 < absi(way.y), "seed %d: %s" % [run_seed, way])


func test_a_line_that_names_a_way_has_somewhere_to_point() -> void:
	var pointing: int = 0
	for id: StringName in GameState.content.list_ids(&"chains"):
		var chain := GameState.content.get_entry(&"chains", id) as ChainData
		if chain == null:
			continue
		assert_eq(chain.landing_line("es").contains(VariantWatch.HEADING), chain.landing_line("en").contains(VariantWatch.HEADING), "%s in both languages" % id)
		if chain.landing_line("es").contains(VariantWatch.HEADING):
			pointing += 1
			assert_false(chain.signature_poi_id.is_empty(), "%s" % id)
		for variant: ChainVariantData in chain.variants:
			assert_eq(variant.landing_line("es").contains(VariantWatch.HEADING), variant.landing_line("en").contains(VariantWatch.HEADING), "%s in both languages" % variant.id)
			if variant.landing_line("es").contains(VariantWatch.HEADING):
				pointing += 1
				assert_false(variant.signature_poi_id.is_empty() and chain.signature_poi_id.is_empty(), "%s" % variant.id)
	assert_eq(pointing, 7, "the hotel's, pa-donde-queda's five and the yacht graveyard's")


func test_what_the_storm_does_under_a_screen_is_told_after_it() -> void:
	var shell: GameShell = await _at_the_hotel()
	assert_not_null(shell)
	if shell == null:
		return
	var watch: HurricaneWatch = shell.hud.hurricane_watch
	watch.screen_shown = true
	watch.step()
	assert_true(watch.told.is_empty(), "nothing while a screen is over the run")
	watch.screen_shown = false
	watch.step()
	assert_eq(watch.told, [HurricaneWatch.WARNED] as Array[StringName], "told once it goes")
	watch.screen_shown = true
	CICLON_SOLO._turn(shell, 151.0)
	watch.step()
	assert_eq(watch.told.size(), 1)
	watch.screen_shown = false
	watch.step()
	assert_eq(watch.told.back(), HurricaneWatch.STARTED, "and the storm that came in meanwhile")
