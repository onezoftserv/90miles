extends GutTest
## la-mano-del-mar (endings-progression "Experiencia levels"): what a level does for the raft, so a
## player who keeps losing can land again. Rope beside the wrack line of the run's last bar, less off
## the shared raft with every hit and less with every landing; at level 0 nothing changes. Offline,
## with exactly 1 player unless a case says otherwise.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const CHAIN: StringName = &"final_sandbar"
const LAST: int = 6
const TOLERANCE: float = 0.0001


func before_each() -> void:
	NetManager.start_solo()
	GameState.experiencia_level = 0
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	GameState.experiencia_level = 0
	WeatherManager.stop()
	NetManager.leave()


func test_level_0_changes_nothing() -> void:
	assert_eq(Experiencia.last_bar_units(0, 4), {} as Dictionary[StringName, int])
	assert_eq(Experiencia.raft_hit_factor(0), 1.0)
	assert_eq(Experiencia.raft_wear_factor(0), 1.0)


func test_what_each_level_does_for_the_raft() -> void:
	assert_eq(Experiencia.last_bar_units(1, 1), {} as Dictionary[StringName, int], "a quarter of a rope rounds to none")
	assert_eq(Experiencia.last_bar_units(2, 1), {&"rope": 1} as Dictionary[StringName, int])
	assert_eq(Experiencia.last_bar_units(8, 1), {&"rope": 2} as Dictionary[StringName, int])
	assert_eq(Experiencia.last_bar_units(8, 4), {&"rope": 8} as Dictionary[StringName, int], "as many for each player")
	assert_almost_eq(Experiencia.raft_hit_factor(3), 0.85, TOLERANCE)
	assert_almost_eq(Experiencia.raft_hit_factor(99), 0.6, TOLERANCE, "held to the cap")
	assert_almost_eq(Experiencia.raft_wear_factor(3), 0.7, TOLERANCE)
	assert_almost_eq(Experiencia.raft_wear_factor(8), 0.2, TOLERANCE)


# --- the last bar -----------------------------------------------------------------------------

func test_solo_the_last_bar_holds_rope_only_for_a_player_the_sea_knows() -> void:
	for run_seed: int in [1, 2, 6]:
		var bar: IslandLayoutData = IslandGenerator.generate(run_seed, LAST, GameState.content.get_entry(&"chains", CHAIN) as ChainData).layout
		GameState.experiencia_level = 0
		assert_eq(_units(_placed(bar, 1), &"rope"), 0, "seed %d: none at level 0" % run_seed)
		GameState.experiencia_level = 8
		var eased := _placed(bar, 1)
		assert_eq(_units(eased, &"rope"), 2, "seed %d: two mends' rope at the top" % run_seed)
		for node: Node in eased._session.pickups.get_children():
			var item := node as WorldItem
			if item != null and item.item_id == &"rope":
				assert_false(TerrainQuery.is_water(eased.built.terrain.terrain_at(CreatureNav.cell_of(item.global_position))), "seed %d: on the sand" % run_seed)


func test_a_party_of_four_finds_rope_for_each() -> void:
	var bar: IslandLayoutData = IslandGenerator.generate(1, LAST, GameState.content.get_entry(&"chains", CHAIN) as ChainData).layout
	GameState.experiencia_level = 8
	assert_eq(_units(_placed(bar, 4), &"rope"), 8)


func test_solo_an_earlier_island_gets_no_more_rope() -> void:
	var sandbar: IslandLayoutData = load("res://resources/islands/sandbar.tres")
	var plain: int = _units(_placed(sandbar, 1, 1), &"rope")
	GameState.experiencia_level = 8
	assert_eq(_units(_placed(sandbar, 1, 1), &"rope"), plain)


# --- at sea and on landing --------------------------------------------------------------------

func test_solo_a_rock_takes_less_off_the_raft_at_a_level() -> void:
	var usual: float = 100.0 - _after(CrossingBeat.Kind.ROCK, 0)
	assert_gt(usual, 0.0, "the rock hits")
	assert_almost_eq(100.0 - _after(CrossingBeat.Kind.ROCK, 8), usual * 0.6, 0.01)


func test_solo_a_squall_takes_less_off_the_raft_at_a_level() -> void:
	var usual: float = 100.0 - _after(CrossingBeat.Kind.SQUALL, 0)
	assert_gt(usual, 0.0, "the squall hits")
	assert_almost_eq(100.0 - _after(CrossingBeat.Kind.SQUALL, 8), usual * 0.6, 0.01)


func test_a_landing_wears_less_at_a_level() -> void:
	var tuning := CrossingTuning.standard()
	var usual: float = tuning.wear_at(3)
	assert_almost_eq(tuning.worn(90.0, 3), 90.0 - usual, 0.01, "as ever with no easing")
	assert_almost_eq(tuning.worn(90.0, 3, 0.0, 0.0, Experiencia.raft_wear_factor(8)), 90.0 - usual * 0.2, 0.01)
	assert_eq(tuning.worn(5.0, 3, 0.0, 0.0, Experiencia.raft_wear_factor(8)), 0.0, "a raft at 5 is still lost")


# What a raft that set out at 100 has left after one beat of `kind` at Experiencia `level`.
func _after(kind: CrossingBeat.Kind, level: int) -> float:
	GameState.experiencia_level = level
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(1.0, kind)] as Array[RefCounted])
	CrossingRig.run(crossing, 1.1)
	return crossing.integrity.value


# An offline session of `players` with `layout` furnished as island `index` and its pick-ups placed.
func _placed(layout: IslandLayoutData, players: int, index: int = LAST) -> SandbarIsland:
	var session := CrossingRig.make_session(self, players)
	var scene := ISLAND_SCENE.instantiate() as SandbarIsland
	scene.layout = layout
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
