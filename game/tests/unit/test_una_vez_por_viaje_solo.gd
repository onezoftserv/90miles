extends GutTest
## una-vez-por-viaje and cada-cayo-su-nombre with exactly 1 player, offline: the reefs of a run, as that
## player finds them. No scene with words or a landmark of its own stands on two of them, each reef has
## at least one, no two have the same name, and on landing on each plain reef the player says its own
## line, once, with the way its empty raft lies.

const REEF: StringName = &"reef_traps"
const RAFT: StringName = &"balsa_vacia"
const STOPS: Array[int] = [3, 4, 5]
const RUNS: Array[int] = [1, 2, 3, 4]

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_una_vez_por_viaje_solo")
	rig.before()


func after_each() -> void:
	ChainVariants.unpin_all()
	rig.after()


func test_solo_no_scene_and_no_name_comes_twice_in_a_run() -> void:
	ChainVariants.unpin(REEF)
	var chain := GameState.content.get_entry(&"chains", REEF) as ChainData
	for run_seed: int in RUNS:
		var scenes: Dictionary[StringName, int] = {}
		var names: Dictionary[String, int] = {}
		for index: int in STOPS:
			var layout: IslandLayoutData = IslandSource.reef_island(chain, index, run_seed, GameState.content).layout
			var here: int = 0
			for laid: Dictionary in layout.get_meta(ParajeDresser.PLACED_META, []):
				var scene := GameState.content.get_entry(ParajeDresser.CATALOG_TYPE, laid["id"]) as ParajeData
				if scene.once_per_run:
					here += 1
					assert_false(scenes.has(scene.id), "run %d: %s stands on islands %d and %d" % [run_seed, scene.id, scenes.get(scene.id, 0), index])
					scenes[scene.id] = index
			assert_gt(here, 0, "run %d island %d has a scene of its own" % [run_seed, index])
			assert_false(names.has(layout.get_display_name("es")), "run %d: %s twice" % [run_seed, layout.get_display_name("es")])
			names[layout.get_display_name("es")] = index


func test_solo_lands_on_two_reefs_and_says_what_each_is() -> void:
	ChainVariants.pin(REEF, &"")
	var shell := rig.shell()
	var said: Array[String] = []
	var called: Array[String] = []
	for index: int in [3, 5]:
		await rig.go_to(shell, index)
		assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
		var layout: IslandLayoutData = shell.island.layout
		var family: IslandShapeRow = IslandShapes.family_of(layout)
		assert_not_null(family, "island %d has a shape" % index)
		assert_eq(layout.get_display_name("es"), family.name_es, "and its shape's name")
		called.append(layout.get_display_name("es"))
		var bubble: Node = shell.session.body(1).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
		if bubble != null:
			bubble.free()
		var watch: VariantWatch = shell.hud.variant_watch
		watch.step(0.0)
		watch.step(VariantWatch.DELAY_S + 0.1)
		var built: IslandLayout = shell.island.built
		var key: StringName = VariantWatch.heading_key(built.poi_cells[RAFT] - built.landing_cells()[0])
		assert_eq(watch.last_line, family.landing_line_es.replace(VariantWatch.HEADING, HudText.load_default().line(key, "es")), "island %d: its own line, with the way to the raft" % index)
		said.append(watch.last_line)
	assert_ne(said[0], said[1], "two reefs, two lines")
	assert_ne(called[0], called[1], "and two names")


# A roof is no cave: the shade a stranded car casts on rock opened a chamber the tide drowned.
func test_solo_a_roof_on_the_rock_opens_no_chamber() -> void:
	var tuning := load("res://resources/tide_tuning.tres") as TideTuning
	var chain := GameState.content.get_entry(&"chains", REEF) as ChainData
	var roofs: int = 0
	for run_seed: int in range(1, 9):
		ChainVariants.pin(REEF, &"hoyo")
		var hole: IslandLayout = IslandSource.reef_island(chain, STOPS[0], run_seed, GameState.content).built
		roofs += hole.hut_cells.size()
		for cell: Vector2i in hole.hut_cells:
			hole.terrain.set_cell(cell, DataEnums.Terrain.ROCK)
		assert_eq(TideBand.cave_cells(hole), [] as Array[Vector2i], "run %d: every roof of the blue hole's reef on rock, and still no cave" % run_seed)
		assert_eq(TideBand.chamber(hole, tuning, run_seed), [] as Array[Vector2i], "and no chamber")
		var plain: Array[Vector2i] = TideBand.cave_cells(ReefSamples.island(run_seed).built)
		assert_eq(TideBand.cave_cells(ReefSamples.dressed(run_seed).built), plain, "run %d: a dressed reef has the cave it was made with" % run_seed)
	assert_gt(roofs, 0, "some roof stands on these reefs")
