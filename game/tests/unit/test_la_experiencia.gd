extends GutTest
## la-experiencia (endings-progression "Experiencia levels"): the world eases a little after every
## lost run and tightens after a landing. The rules, the profile, a reef's extra driftwood and
## coconuts, and through the shell with exactly 1 player, offline: the profile's level sets the
## run's, the meters and the patrol read it, and a lost run raises it and says so on the summary.
## Every profile here is a scratch file, wiped.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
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
	assert_almost_eq(Experiencia.drain_factor(3), 0.912673, TOLERANCE, "x0.97 three times")
	assert_almost_eq(Experiencia.drain_factor(8), pow(0.97, 8), TOLERANCE)
	assert_gte(Experiencia.drain_factor(99), 0.76, "never under the floor")
	assert_almost_eq(Experiencia.downed_bonus_s(4), 20.0, TOLERANCE)
	assert_almost_eq(Experiencia.patrol_bonus_s(2), 20.0, TOLERANCE)
	assert_eq(Experiencia.island_extras(0), {} as Dictionary[StringName, int], "nothing at level 0")
	assert_eq(Experiencia.island_extras(3), {&"coco": 3, &"driftwood": 3} as Dictionary[StringName, int])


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


func test_solo_a_reef_at_level_3_holds_3_more_driftwood_and_3_more_coconuts() -> void:
	var reef: GeneratedIsland = ReefSamples.island(1)
	var plain := _placed(reef.layout)
	var wood: int = _units(plain, &"driftwood")
	var nuts: int = _nuts(plain)
	GameState.experiencia_level = 3
	var eased := _placed(reef.layout)
	assert_eq(_units(eased, &"driftwood"), wood + 3)
	if not eased.palms.is_empty():
		assert_eq(_nuts(eased), nuts + 3)


# An offline one-player session with `layout` furnished and its pick-ups placed.
func _placed(layout: IslandLayoutData) -> SandbarIsland:
	var session := CrossingRig.make_session(self, 1)
	var scene := ISLAND_SCENE.instantiate() as SandbarIsland
	scene.layout = layout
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
	assert_string_contains(SummaryScreen.experiencia_text(summary), "Nivel 3 (era 2)")
	shell.back_to_title()
	assert_eq(GameState.experiencia_level, 0, "no level outside a run")


func test_solo_a_landing_takes_two_levels() -> void:
	var shell := _shell(5)
	var keeper := LibretaKeeper.of(shell.session)
	keeper.book().write_landing(3)
	var summary := RunSummary.new()
	keeper.close_run(summary)
	assert_eq(summary.experiencia_after, 3)
	assert_string_contains(SummaryScreen.experiencia_text(summary), "llegaste")
	assert_eq(Perfil.load_from(Perfil.path_beside(settings_path)).landings, 1)
