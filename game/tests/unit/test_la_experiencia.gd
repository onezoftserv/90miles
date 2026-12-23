extends GutTest
## la-experiencia (endings-progression "Experiencia levels"): the world eases a little after every
## lost run and tightens after a landing. The rules, the profile, a reef's extra driftwood and
## coconuts, and through the shell with exactly 1 player, offline: the profile's level sets the
## run's, the meters and the patrol read it, and a lost run raises it and says so on the summary.
## Every profile here is a scratch file, wiped.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const PAGE_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const TOLERANCE: float = 0.0001

var settings_path: String = UserTmp.path("test_la_experiencia_settings.cfg")
var perfil_path: String = UserTmp.path("test_la_experiencia_perfil.cfg")


func before_each() -> void:
	_forget()
	GameState.experiencia_level = 0
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	GameState.experiencia_level = 0
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path), perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# --- the rules --------------------------------------------------------------------------------

func test_a_loss_adds_a_level_and_a_landing_takes_two_within_0_to_8() -> void:
	assert_eq(Experiencia.next_level(0, false), 1)
	assert_eq(Experiencia.next_level(3, false), 4)
	assert_eq(Experiencia.next_level(8, false), 8, "capped at 8")
	assert_eq(Experiencia.next_level(3, true), 1)
	assert_eq(Experiencia.next_level(1, true), 0, "never under 0")
	assert_eq(Experiencia.clamp_level(-4), 0)
	assert_eq(Experiencia.clamp_level(40), 8)


func test_what_each_level_does() -> void:
	assert_almost_eq(Experiencia.drain_factor(0), 1.0, TOLERANCE)
	assert_almost_eq(Experiencia.drain_factor(3), 0.884736, TOLERANCE, "x0.96 three times")
	assert_almost_eq(Experiencia.drain_factor(8), pow(0.96, 8), TOLERANCE)
	assert_gte(Experiencia.drain_factor(99), 0.72, "never under the floor")
	assert_almost_eq(Experiencia.downed_bonus_s(4), 20.0, TOLERANCE)
	assert_almost_eq(Experiencia.patrol_bonus_s(2), 20.0, TOLERANCE)
	# sin-regalo: a share of the island's own stock, rounded to the nearest unit.
	var stock: Dictionary[StringName, int] = {&"coco": 8, &"driftwood": 8, &"rope": 4}
	assert_eq(Experiencia.island_extras(0, stock), {} as Dictionary[StringName, int], "nothing at level 0")
	assert_eq(Experiencia.island_extras(3, stock), {&"coco": 6, &"driftwood": 6} as Dictionary[StringName, int], "3/4 of 8; rope has no share")
	assert_eq(Experiencia.island_extras(8, stock), {&"coco": 16, &"driftwood": 16} as Dictionary[StringName, int], "three times the island's own at the top")
	assert_eq(Experiencia.island_extras(1, {&"coco": 2, &"driftwood": 0} as Dictionary[StringName, int]), {&"coco": 1} as Dictionary[StringName, int], "1/4 of 2 is 0.5, rounded to 1; an item the island lays none of gets none")
	assert_eq(Experiencia.extra_units(1, &"coco", 1), 0, "a grove of one gains nothing at level 1")
	assert_almost_eq(Experiencia.island_share(3, &"coco"), 0.75, TOLERANCE)
	assert_almost_eq(Experiencia.island_share(99, &"driftwood"), 2.0, TOLERANCE, "held to the cap")


func test_every_level_has_a_line_in_both_languages() -> void:
	var tuning := Experiencia.tuning()
	assert_eq(tuning.level_lines_es.size(), tuning.max_level + 1)
	assert_eq(tuning.level_lines_en.size(), tuning.max_level + 1)
	for line: String in tuning.level_lines_es:
		assert_false(line.is_empty())
	assert_eq(tuning.level_line(99), tuning.level_lines_es[tuning.max_level], "past the end, the last line")


# --- the profile ------------------------------------------------------------------------------

func test_the_profile_counts_runs_and_moves_the_level() -> void:
	var perfil := Perfil.load_from(perfil_path)
	assert_eq(perfil.experiencia_level, 0, "a new profile starts at 0")
	assert_eq(perfil.keep_run(false, 2), 1)
	assert_eq(perfil.keep_run(false, 4), 2)
	assert_eq(perfil.keep_run(false, 3), 3)
	assert_eq(perfil.keep_run(true, 6), 1, "a landing takes two")
	var read := Perfil.load_from(perfil_path)
	assert_eq(read.experiencia_level, 1)
	assert_eq(read.runs, 4)
	assert_eq(read.landings, 1)
	assert_eq(read.best_island, 6)


func test_a_broken_profile_reads_as_level_0() -> void:
	var config := ConfigFile.new()
	config.set_value(Perfil.META, "version", 1)
	config.set_value(Perfil.EXPERIENCIA_SECTION, "level", "ocho")
	config.set_value(Perfil.EXPERIENCIA_SECTION, "runs", -3)
	config.save(perfil_path)
	var read := Perfil.load_from(perfil_path)
	assert_eq(read.experiencia_level, 0)
	assert_eq(read.runs, 0)
	config.set_value(Perfil.EXPERIENCIA_SECTION, "level", 50)
	config.save(perfil_path)
	assert_eq(Perfil.load_from(perfil_path).experiencia_level, 8, "held to the cap")


# --- an island at a level ---------------------------------------------------------------------

func test_party_pickups_add_the_extras_only_to_what_the_island_lays() -> void:
	var pickups: Array[Dictionary] = [
		{"item_id": &"driftwood", "count": 2, "cell": Vector2i(1, 1)},
		{"item_id": &"driftwood", "count": 1, "cell": Vector2i(2, 1)},
		{"item_id": &"rope", "count": 1, "cell": Vector2i(3, 1)},
	]
	var extras: Dictionary[StringName, int] = {&"driftwood": 3, &"coco": 3}
	var got: Array[Dictionary] = SandbarIsland.party_pickups(pickups, DifficultyScaling.for_players(1), 0, false, null, extras)
	assert_eq(got.size(), 3, "no coconut appears where none is laid")
	assert_eq(got[0]["count"] + got[1]["count"], 6, "3 more driftwood")
	assert_eq(got[2]["count"], 1, "the rope is untouched")


func test_party_coconuts_share_the_extra_round_the_palms() -> void:
	var palms: Array[int] = [2, 2, 1]
	var shared: Array[int] = SandbarIsland.party_coconuts(palms, DifficultyScaling.for_players(1), 0, 4)
	var total: int = 0
	for count: int in shared:
		total += count
	assert_eq(total, 9)


func test_solo_a_reef_at_level_8_holds_three_times_its_own() -> void:
	var reef: GeneratedIsland = ReefSamples.island(1)
	var plain := _placed(reef.layout)
	var wood: int = _units(plain, &"driftwood")
	var nuts: int = _nuts(plain)
	assert_gt(wood, 0, "the reef lays driftwood")
	GameState.experiencia_level = 8
	var eased := _placed(reef.layout)
	assert_eq(_units(eased, &"driftwood"), wood * 3)
	if not eased.palms.is_empty():
		assert_eq(_nuts(eased), nuts * 3)


# sin-regalo (the harsh review's Incoherent 5): one flat coconut a level made island 6's one
# coconut nine at level 8. As a share of each island's own, the late islands stay thinner.
func test_solo_the_late_reefs_stay_thinner_than_the_early_ones_at_the_top_level() -> void:
	var early: GeneratedIsland = ReefSamples.dressed(1, 3)
	var late: GeneratedIsland = ReefSamples.dressed(1, 6)
	var early_plain: int = _nuts(_placed(early.layout, 3))
	var late_plain: int = _nuts(_placed(late.layout, 6))
	assert_gt(early_plain, late_plain, "the ramp thins the late reef")
	GameState.experiencia_level = 8
	var early_eased: int = _nuts(_placed(early.layout, 3))
	var late_eased: int = _nuts(_placed(late.layout, 6))
	assert_eq(late_eased, late_plain * 3, "three times its own, not eight more")
	assert_eq(early_eased, early_plain * 3)
	assert_gt(early_eased, late_eased, "still thinner at the top level")


func test_a_party_of_four_grows_by_its_own_stock() -> void:
	var sandbar: IslandLayoutData = load("res://resources/islands/sandbar.tres")
	var solo_plain := _placed(sandbar, 1, 1)
	var four_plain := _placed(sandbar, 1, 4)
	var solo_nuts: int = _nuts(solo_plain)
	var four_nuts: int = _nuts(four_plain)
	var four_wood: int = _units(four_plain, &"driftwood")
	assert_gt(four_nuts, solo_nuts, "four share a bigger grove")
	GameState.experiencia_level = 8
	var four_eased := _placed(sandbar, 1, 4)
	assert_eq(_nuts(four_eased), four_nuts * 3, "three times the party's own coconuts")
	assert_eq(_units(four_eased, &"driftwood"), four_wood * 3)
	assert_gt(_nuts(four_eased) - four_nuts, _nuts(_placed(sandbar, 1, 1)) - solo_nuts, "a party of four gains more than one player")


func test_the_secret_cay_never_grows() -> void:
	var cay: IslandLayoutData = load("res://resources/islands/cayo_sin_norte.tres")
	assert_true(cay.off_graph)
	var plain := _placed(cay, 1)
	GameState.experiencia_level = 8
	var eased := _placed(cay, 1)
	assert_eq(_units(eased, &"driftwood"), _units(plain, &"driftwood"))
	assert_eq(_nuts(eased), _nuts(plain))


# --- the page says what a level does (sin-regalo) ------------------------------------------------

func test_the_recuerdos_page_says_what_the_level_eases_and_how_it_moves() -> void:
	var at_3: String = RecuerdosScreen.easing_text(3)
	assert_string_contains(at_3, "Sed y hambre −12%")
	assert_string_contains(at_3, "coco y madera +75% por isla")
	assert_string_contains(at_3, "30 s más")
	assert_string_contains(at_3, "aguantas 15 s más")
	assert_string_contains(at_3, "pierde 15% menos con cada golpe y 30% menos al llegar")
	assert_string_contains(at_3, "Si pierdes, la ayuda sube un nivel; si llegas, baja dos niveles; si lo dejas a medias, igual.")
	var at_8: String = RecuerdosScreen.easing_text(8)
	assert_string_contains(at_8, "Sed y hambre −28%")
	assert_string_contains(at_8, "coco y madera +200% por isla")
	assert_string_contains(at_8, "80 s más")
	assert_string_contains(at_8, "aguantas 40 s más")
	assert_string_contains(at_8, "pierde 40% menos con cada golpe y 80% menos al llegar")
	var at_0: String = RecuerdosScreen.easing_text(0)
	assert_false(at_0.contains("%"), "level 0 eases nothing")
	assert_string_contains(at_0, "Si pierdes, la ayuda sube un nivel; si llegas, baja dos niveles; si lo dejas a medias, igual.")
	var perfil := Perfil.load_from(perfil_path)
	perfil.experiencia_level = 3
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	assert_string_contains(page.level.text, "Ayuda del mar: 3 de 8")
	assert_string_contains(page.level.text, at_3, "under the level and its line")


# An offline session of `players` with `layout` furnished as island `index` of the journey and its
# pick-ups placed (one player unless asked).
func _placed(layout: IslandLayoutData, index: int = -1, players: int = 1) -> SandbarIsland:
	var session := CrossingRig.make_session(self, players)
	var scene := ISLAND_SCENE.instantiate() as SandbarIsland
	scene.layout = layout
	if index > 0:
		scene.journey_index = index
	scene.with_creatures = false
	session.get_parent().add_child(scene)
	autofree(scene)
	session.terrain = scene.terrain
	scene.furnish(session)
	scene.place_pickups(session)
	return scene


func _units(scene: SandbarIsland, item_id: StringName) -> int:
	var units: int = 0
	for node: Node in scene._session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion():
			units += item.count
	return units


func _nuts(scene: SandbarIsland) -> int:
	var total: int = 0
	for palm: Node in scene.palms:
		total += palm.get(&"coconuts")
	return total


# --- exactly 1 player, offline, through the shell -------------------------------------------------

func _shell(level: int) -> GameShell:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.save()
	if level > 0:
		var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
		perfil.experiencia_level = level
		perfil.save()
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


func test_solo_a_new_profile_plays_at_full_difficulty() -> void:
	var shell := _shell(0)
	var player: PlayerBody = shell.session.body(1)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_eq(GameState.experiencia_level, 0)
	assert_almost_eq(player.meters.world_drain_factor, 1.0, TOLERANCE)
	assert_almost_eq(player.meters.downed_bonus_s, 0.0, TOLERANCE)


func test_solo_the_profiles_level_eases_the_run() -> void:
	var shell := _shell(3)
	var player: PlayerBody = shell.session.body(1)
	assert_eq(GameState.experiencia_level, 3, "the run plays at the profile's level")
	assert_eq(shell.session.world_state.get(Experiencia.STATE_KEY), 3, "and joiners would hear it")
	assert_almost_eq(player.meters.world_drain_factor, Experiencia.drain_factor(3), TOLERANCE)
	assert_almost_eq(player.meters.downed_bonus_s, 15.0, TOLERANCE)
	var patrol := GameState.content.get_entry(&"creatures", &"patrol_boat").patrol as PatrolData
	assert_almost_eq(PatrolLoop.period_s(patrol, PatrolLoop.experiencia_level()), patrol.route_period_s + 30.0, TOLERANCE)
	# The meters drain slower by the factor.
	var context := MeterContext.new()
	var before: float = player.meters.thirst
	player.meters.tick(10.0, context)
	var eased_drop: float = before - player.meters.thirst
	player.meters.world_drain_factor = 1.0
	before = player.meters.thirst
	player.meters.tick(10.0, context)
	assert_almost_eq(eased_drop, (before - player.meters.thirst) * Experiencia.drain_factor(3), 0.001)


func test_solo_a_lost_run_raises_the_level_and_the_summary_says_so() -> void:
	var shell := _shell(2)
	var keeper := LibretaKeeper.of(shell.session)
	var summary := RunSummary.new()
	summary.islands_reached = 3
	keeper.close_run(summary)
	assert_eq(summary.experiencia_before, 2)
	assert_eq(summary.experiencia_after, 3)
	var read := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_eq(read.experiencia_level, 3)
	assert_eq(read.runs, 1)
	assert_eq(read.best_island, 3)
	assert_string_contains(SummaryScreen.experiencia_text(summary), "Ayuda del mar: 3 (antes 2)")
	shell.back_to_title()
	assert_eq(GameState.experiencia_level, 0, "no level outside a run")


func test_solo_a_landing_takes_two_levels() -> void:
	var shell := _shell(5)
	var keeper := LibretaKeeper.of(shell.session)
	keeper.book().write_landing(3)
	var summary := RunSummary.new()
	keeper.close_run(summary)
	assert_eq(summary.experiencia_after, 3)
	assert_string_contains(SummaryScreen.experiencia_text(summary), "Llegaste")
	assert_eq(Perfil.load_from(Perfil.path_beside(settings_path)).landings, 1)
