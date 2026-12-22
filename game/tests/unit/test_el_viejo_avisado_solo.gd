extends GutTest
## el-viejo-avisado with exactly 1 player, offline (escape-routes "The skiff's keeper is told"): the old
## crocodile bites for 80 whoever comes near the mangrove's skiff, and the skiff's hint sent the lone
## player to it without a word. They now read of it, and of the hour it is away, when they first see the
## skiff, with their feet still out of its reach.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const VIEJO_SOLO: GDScript = preload("res://tests/unit/test_el_viejo_solo.gd")
const CHAIN: StringName = &"mangrove_maze"
const SKIFF: StringName = &"esquife"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
## Tiles a second in the roots, walking.
const ROOTS_TILES_S: float = 2.0
## Seconds of warning they have at least: the crocodile is named on the first page.
const WARNED_S: float = 3.0

var settings_path: String = UserTmp.path("test_el_viejo_avisado_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(VIEJO_SOLO._manglar_journey())


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_the_first_page_names_it_and_the_hint_its_hour() -> void:
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	var told: bool = false
	for row: ChainRouteEntryData in chain.routes:
		if row.route_id != SKIFF:
			continue
		told = true
		assert_string_contains(RouteWords.pages_of(row.hint_es)[0], "cocodrilo")
		assert_string_contains(row.hint_es, "cae la tarde")
		assert_string_contains(RouteWords.pages_of(row.hint_en)[0], "crocodile")
		assert_string_contains(row.hint_en, "at dusk")
	assert_true(told, "the mangrove's skiff has a hint")


func test_solo_reads_of_it_out_of_its_reach_on_both_faces() -> void:
	for face: StringName in [&"", &"rio"]:
		ChainVariants.pin(CHAIN, face)
		var tag: String = String(face) if not face.is_empty() else "maze"
		var shell := SHELL_SCENE.instantiate() as GameShell
		shell.settings_path = settings_path
		shell.seed_source = func() -> int: return RUN_SEED
		add_child_autofree(shell)
		(shell.screen as TitleScreen).solo_requested.emit()
		shell.session.body(1).player_input.enabled = false
		shell.travel.travel(shell.travel.next_id())
		await wait_until(func() -> bool: return _landed(shell), LAND_S)
		assert_true(_landed(shell), "%s: landed" % tag)
		if not _landed(shell):
			return
		WeatherManager.stop()
		var lone := shell.session.body(1)
		lone.player_input.enabled = false
		lone.set_physics_process(false)
		var before: float = lone.meters.health
		var routes := shell.session.get_node(^"Routes") as IslandRoutes
		var skiff := routes.sightings[SKIFF] as RouteSighting
		var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
		var croc: Creature = spawner.creatures(&"el_viejo")[0]
		var seen_from: float = routes.sightings[SKIFF].route.reveal_radius_tiles
		var gap: float = croc.position.distance_to(skiff.position) / IslandLayout.TILE
		assert_gte((seen_from - gap - croc.data.attack_range_tiles) / ROOTS_TILES_S, WARNED_S, "%s: time to read it on the straightest way in" % tag)
		var away: Vector2 = (skiff.position - croc.position).normalized() if skiff.position != croc.position else Vector2.RIGHT
		lone.global_position = skiff.global_position + away * (seen_from - 0.5) * IslandLayout.TILE
		await wait_until(func() -> bool: return shell.hud.notice.shown_text().contains("cocodrilo"), 10.0)
		assert_string_contains(shell.hud.notice.shown_text(), "cocodrilo", "%s: the lone player reads of it" % tag)
		assert_eq(lone.meters.health, before, "%s: unhurt" % tag)
		remove_child(shell)
		shell.free()
		NetManager.leave()
		NetManager.start_solo()
		WeatherManager.sky.start_at(0.0)


static func _landed(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN) and shell.session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) != null
