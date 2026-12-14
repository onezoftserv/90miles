extends GutTest
## ladrones-de-pesca (creatures-ai "Pelican", "Frigatebird", "Catch thief spawning"): the two birds'
## data, their own dice and the frigatebird replacing the pelican, on a reef furnished for exactly 1
## player, offline.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")

var island: SandbarIsland
var session: CoopSession


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


func test_the_two_birds_are_data_on_one_machine() -> void:
	var pelican := _data(&"pelican")
	var frigate := _data(&"rabihorcado")
	for data: CreatureData in [pelican, frigate]:
		assert_eq(data.behavior, CreatureData.Behavior.CATCH_THIEF, "%s is a catch thief" % data.id)
		assert_true(CreatureBrain.for_behavior(data.behavior) is CatchThief)
		assert_eq(data.domains, [CreatureData.Domain.AIR] as Array[CreatureData.Domain], "%s flies" % data.id)
		assert_eq(data.steal_from, [CreatureData.StealSource.FISHING_CATCH] as Array[CreatureData.StealSource])
		assert_eq(data.health, 0, "%s cannot be caught" % data.id)
		assert_eq(data.party_rate_mult_per_extra_player, 1.0, "more fishers bring no more birds")
		assert_eq(data.spawn_rules.size(), 1)
		assert_true(data.spawn_rules[0].own_dice, "%s rolls its own dice" % data.id)
		assert_eq(data.spawn_rules[0].count, Vector2i(1, 1))
	# BESTIARY #32: any cove, 30%, "Reel fast", stays.
	assert_almost_eq(pelican.steal_chance, 0.3, 0.001)
	assert_almost_eq(pelican.windup_s, 5.0, 0.001)
	assert_false(pelican.flees_after_steal)
	assert_almost_eq(pelican.sight_radius_tiles, 10.0, 0.001)
	# Every chain but the sandbar and the coast cays: the first two islands teach the line unrobbed.
	assert_false(pelican.spawn_rules[0].chain_families.has(DataEnums.ChainFamily.SANDBAR), "not on the sandbar")
	assert_false(pelican.spawn_rules[0].chain_families.has(DataEnums.ChainFamily.COAST), "nor on the coast cays")
	for family: DataEnums.ChainFamily in [DataEnums.ChainFamily.MANGROVE, DataEnums.ChainFamily.REEF, DataEnums.ChainFamily.ROCK, DataEnums.ChainFamily.LIGHTHOUSE, DataEnums.ChainFamily.STORM, DataEnums.ChainFamily.SHIPWRECK, DataEnums.ChainFamily.FINAL]:
		assert_true(pelican.spawn_rules[0].chain_families.has(family), "on every later chain (%d)" % family)
	assert_almost_eq(pelican.spawn_rules[0].chance, 1.0, 0.001)
	# BESTIARY #39: reef and rock cays 40%, 20% then flees, replaces the pelican.
	assert_almost_eq(frigate.steal_chance, 0.2, 0.001)
	assert_almost_eq(frigate.windup_s, 3.0, 0.001)
	assert_true(frigate.flees_after_steal)
	assert_almost_eq(frigate.steal_interval_s, 60.0, 0.001)
	assert_eq(frigate.replaces_creature_ids, [&"pelican"] as Array[StringName])
	assert_eq(frigate.spawn_rules[0].chain_families, [DataEnums.ChainFamily.REEF, DataEnums.ChainFamily.ROCK] as Array[DataEnums.ChainFamily])
	assert_almost_eq(frigate.spawn_rules[0].chance, 0.4, 0.001)
	assert_lt(frigate.windup_s, pelican.windup_s, "the frigatebird watches less")


func test_an_own_stream_is_the_same_for_the_same_run_island_and_creature() -> void:
	var a := CreatureSpawner.own_stream(7, &"reef_traps", &"rabihorcado")
	var b := CreatureSpawner.own_stream(7, &"reef_traps", &"rabihorcado")
	var other := CreatureSpawner.own_stream(7, &"reef_traps", &"pelican")
	var first: float = a.randf()
	assert_eq(first, b.randf(), "a run repeats")
	assert_ne(first, other.randf(), "each creature has its own dice")


# A reef of the run seed `run_seed` furnished as island 3 of the run, for exactly 1 player.
func _furnish_reef(run_seed: int) -> CreatureSpawner:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = ReefSamples.island(1).layout
	island.journey_index = 3
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.spawn_points = island.spawn_points(true)
	session.world_state["run_seed"] = run_seed
	add_child_autofree(session)
	island.furnish(session)
	session.start()
	await get_tree().process_frame
	return session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner


# The first run seed from 1 whose frigatebird roll on the reef lands (`lands`) or misses.
func _seed_where(lands: bool) -> int:
	var layout_id: StringName = ReefSamples.island(1).layout.id
	for run_seed: int in range(1, 200):
		var roll: float = CreatureSpawner.own_stream(run_seed, layout_id, &"rabihorcado").randf()
		if (roll <= 0.4) == lands:
			return run_seed
	return -1


func test_on_a_reef_the_frigatebird_takes_the_pelicans_place() -> void:
	assert_eq(ReefSamples.island(1).layout.chain_family, DataEnums.ChainFamily.REEF)
	var run_seed: int = _seed_where(true)
	assert_gt(run_seed, 0)
	var spawner := await _furnish_reef(run_seed)
	assert_eq(session.world_state.get("run_seed", 0), run_seed)
	assert_eq(spawner.creatures(&"rabihorcado").size(), 1, "the frigatebird rolled in")
	assert_eq(spawner.creatures(&"pelican").size(), 0, "and no pelican shares its cay")
	spawner.apply_phase(DataEnums.DayPhase.DUSK)
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	spawner.apply_phase(DataEnums.DayPhase.DAY)
	assert_eq(spawner.creatures(&"pelican").size(), 0, "no later phase brings the pelican back")
	assert_eq(spawner.creatures(&"rabihorcado").size(), 1)


func test_a_reef_whose_roll_misses_keeps_its_pelican_all_day() -> void:
	var run_seed: int = _seed_where(false)
	assert_gt(run_seed, 0)
	var spawner := await _furnish_reef(run_seed)
	assert_eq(spawner.creatures(&"pelican").size(), 1, "one pelican on a beach")
	assert_eq(spawner.creatures(&"rabihorcado").size(), 0)
	spawner.apply_phase(DataEnums.DayPhase.DUSK)
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	spawner.apply_phase(DataEnums.DayPhase.DAY)
	assert_eq(spawner.creatures(&"rabihorcado").size(), 0, "the roll is once per island")
	assert_eq(spawner.creatures(&"pelican").size(), 1)


func test_the_sandbar_has_no_catch_thief() -> void:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = true
	island.furnish(session)
	session.start()
	await get_tree().process_frame
	var spawner := session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	assert_eq(spawner.creatures(&"pelican").size(), 0, "the first island teaches the line unrobbed")
	assert_eq(spawner.creatures(&"rabihorcado").size(), 0, "the sandbar is no reef or rock cay")
