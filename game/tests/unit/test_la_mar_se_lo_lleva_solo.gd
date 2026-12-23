extends GutTest
## la-mar-se-lo-lleva with exactly 1 player, offline, on the first island of a run under the king tide: what stands
## or lies on the sand the sea takes goes with it. The gulls and the small crabs leave, and the low grass, the tracks
## and a buried cache are not drawn on the water, nor followed or dug through it; and all of it is there again once
## the sand is dry.

## A run whose first island has the king tide, with a track and a buried cache on the sand it floods.
const SEED: int = 441529898
const MIDDAY_S: float = 300.0
const DUSK_S: float = 640.0

var rig: PeopleRig = PeopleRig.new(self, "test_la_mar_se_lo_lleva_solo")
var shell: GameShell
var tide: TideKeeper
var plants: GrowthView
var ground: TerrainView
var wildlife: WildlifeView
var trail: TrailKeeper
var caches: BuriedCaches


func before_each() -> void:
	rig.before()
	shell = rig.shell(SEED)
	await wait_process_frames(5)
	tide = shell.session.get_node(NodePath(TideKeeper.NAME)) as TideKeeper
	plants = shell.island.find_children("*", "GrowthView", true, false)[0] as GrowthView
	ground = plants.get_node(GrowthView.GROUND) as TerrainView
	wildlife = shell.island.find_children("*", "WildlifeView", true, false)[0] as WildlifeView
	trail = shell.session.get_node(NodePath(TrailKeeper.NAME)) as TrailKeeper
	caches = shell.session.get_node(NodePath(BuriedCaches.NAME)) as BuriedCaches


func after_each() -> void:
	rig.after()


func _at(seconds: float) -> void:
	WeatherManager.sky.clock.set_time(seconds, 1)
	await wait_physics_frames(3)
	await wait_process_frames(3)
	ground.settle()
	await wait_process_frames(2)


# The animals seen on ground the sea has taken.
func _wading() -> int:
	var count: int = 0
	for node: Node2D in wildlife.critters:
		count += int(node.visible and tide.is_flooded(Vector2i((node.position / 16.0).floor())))
	return count


# The plants drawn on ground the sea takes: (low, tall).
func _plants_on_flood() -> Vector2i:
	var count := Vector2i.ZERO
	for cell: Vector2i in plants.get_used_cells():
		if tide.flood.has(cell):
			if ground.paint.growth[cell].z > 0:
				count.y += 1
			else:
				count.x += 1
	return count


func test_solo_what_the_sea_covers_is_not_drawn_on_it_and_comes_back() -> void:
	var me: PlayerBody = shell.session.body(CoopSession.HOST_ID)
	assert_true(tide.king_flag(), "this run's first island has the king tide")
	var before: Vector2i = _plants_on_flood()
	var tiles: Array[Vector2i] = plants.get_used_cells()
	assert_gt(before.x, 0, "low grass on the sand it takes")
	assert_true(tide.flood.has(trail.plan.marks[0]), "and the first track")
	assert_true(tide.flood.has(caches.cells[0]), "and a buried cache")
	assert_true(trail.mark_nodes[0].visible)
	assert_true(caches.caches[0].visible and caches.caches[0].enabled)
	await _at(MIDDAY_S)
	assert_true(tide.king, "the sea is in")
	for step: int in 80:
		wildlife.step(0.05)
	assert_eq(_wading(), 0, "no gull or crab stands on the water")
	assert_eq(_plants_on_flood(), Vector2i(0, before.y), "no low grass on it; what is tall stands out of it")
	assert_false(trail.mark_nodes[0].visible, "no track on it")
	assert_false(caches.caches[0].visible, "no mound on it")
	assert_false(caches.caches[0].enabled, "and nothing to dig")
	me.position = IslandLayout.cell_center(trail.plan.marks[0])
	trail.step(0.1, [me] as Array[PlayerBody], WeatherManager.phase(), &"clear")
	assert_eq(trail.revealed, 1, "nobody reads a track through the water")
	await _at(DUSK_S)
	assert_false(tide.king, "the sea is out")
	assert_eq(plants.get_used_cells().size(), tiles.size(), "the same plants as before")
	assert_true(caches.caches[0].visible and caches.caches[0].enabled, "the cache is where it was")
	for step: int in 600:
		wildlife.step(0.05)
	var back: int = 0
	for node: Node2D in wildlife.critters:
		back += int(node.visible and tide.flood.has(Vector2i(((node as WildlifeCritter).home / 16.0).floor())))
	assert_gt(back, 0, "and the animals come back to the dry sand")
	trail.step(0.1, [me] as Array[PlayerBody], DataEnums.DayPhase.DAY, &"clear")
	assert_eq(trail.revealed, 2, "and the track leads on")
