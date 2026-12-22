extends GutTest
## la-balsa-encalla, 1 player's islands, offline: the reef's empty raft and Ramón's son's blue one are
## drawn where they ran aground, flat under their finds; about half the empty ones wear the rescue's
## orange cross, the same on every peer; and the empty raft may still hold a tube and a jug, which moves
## nothing else on the island.

const EMPTY: StringName = &"balsa_vacia"
const MARKED: StringName = &"balsa_marcada"
const BLUE: StringName = &"balsa_del_hijo"
const WRECK: String = "res://resources/chains/wreck_freighter.tres"
const SEEDS: int = 16


func _stood(built: IslandLayout, ids: Array[StringName]) -> Array[Dictionary]:
	return built.decor.filter(func(entry: Dictionary) -> bool: return ids.has(entry["decor_id"]))


func _poi(id: StringName) -> PoiData:
	return GameState.content.get_entry(&"pois", id) as PoiData


func test_the_three_rafts_have_looks_that_lie_under_their_finds() -> void:
	var data := DecorArtData.standard()
	for id: StringName in [EMPTY, MARKED, BLUE]:
		var look := data.look_for(id, DataEnums.Terrain.ROCK)
		assert_not_null(look, id)
		assert_true(look.draws(), id)
		assert_false(look.upright, "%s: flat, so no find and no player is ever behind it" % id)


func test_a_poi_with_no_other_look_draws_its_own() -> void:
	for x: int in 20:
		assert_eq(PoiLooks.decor_id(BLUE, Vector2i(x, 3)), BLUE)
	assert_eq(PoiLooks.decor_id(&"no_such_poi", Vector2i.ZERO), &"no_such_poi")


func test_solo_every_reef_draws_its_raft_once_and_some_are_marked() -> void:
	var marked: int = 0
	for run_seed: int in range(1, SEEDS + 1):
		var made := ReefSamples.island(run_seed)
		var built := IslandLayout.build(made.layout)
		var stood: Array[Dictionary] = _stood(built, [EMPTY, MARKED])
		assert_eq(stood.size(), 1, "seed %d: one raft" % run_seed)
		if stood.size() != 1:
			continue
		assert_eq(stood[0]["cell"], NpcPlacement.anchor_of(made.pois, EMPTY), "seed %d: where it ran aground" % run_seed)
		if stood[0]["decor_id"] == MARKED:
			marked += 1
		# A peer builds the island from its text alone, and draws the same raft.
		var peer := IslandLayout.build(IslandLayoutWriter.parse(IslandLayoutWriter.write(made.layout), GameState.content))
		assert_eq(_stood(peer, [EMPTY, MARKED]), stood, "seed %d: the same on every peer" % run_seed)
	gut.p("marked: %d of %d" % [marked, SEEDS])
	assert_between(marked, 3, SEEDS - 3)


func test_solo_the_shipwreck_draws_the_blue_raft() -> void:
	var made := IslandGenerator.generate(1, 5, load(WRECK) as ChainData)
	var stood: Array[Dictionary] = _stood(IslandLayout.build(made.layout), [BLUE])
	assert_eq(stood.size(), 1)
	assert_eq(stood[0]["cell"], NpcPlacement.anchor_of(made.pois, BLUE))


func test_solo_the_tube_and_the_jug_move_no_other_find() -> void:
	var raft := _poi(EMPTY)
	var late: Array[SpawnEntryData] = raft.loot.filter(func(row: SpawnEntryData) -> bool: return [&"inner_tube", &"plastic_jug"].has(row.ref_id))
	assert_eq(late.size(), 2)
	for row: SpawnEntryData in late:
		assert_true(row.laid_last and row.own_dice, row.ref_id)
	var kept: Array[SpawnEntryData] = raft.loot
	var more: int = 0
	for run_seed: int in range(1, 5):
		var full: Array[Dictionary] = IslandLayout.build(IslandGenerator.generate(run_seed, 3, ReefSamples.chain()).layout).pickups
		raft.loot = kept.filter(func(row: SpawnEntryData) -> bool: return not late.has(row))
		var bare: Array[Dictionary] = IslandLayout.build(IslandGenerator.generate(run_seed, 3, ReefSamples.chain()).layout).pickups
		raft.loot = kept
		for pickup: Dictionary in bare:
			assert_true(full.has(pickup), "seed %d: the %s lies where it lay" % [run_seed, pickup["item_id"]])
		more += full.size() - bare.size()
	assert_between(more, 1, 8)
