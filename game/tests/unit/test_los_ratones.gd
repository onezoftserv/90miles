extends GutTest
## los-ratones, the pure rules (creatures-ai "Rats in the freighter's hull"), with exactly 1 player
## in every case that has one: the rat's data, its posts row on the shipwreck reef (3 or 4 rats within
## 4 tiles of the hull, every older rule's posts where they were, no other chain), and its ways on the
## land-crab machine: day or night it takes food lying near its nest every 30 s, never a sealed tin,
## never food beyond its prowl; it keeps to its nest and out of a fire's light; and a player holding
## the galley's caldero claps it under the pot, taking back what it carried. cada-cual-en-su-cubierta: it
## keeps three tiles off a player while it can, leaves the food at their feet for later, and bites only
## one who walks up to it and stays. The 1-player run through
## the shell is in test_los_ratones_solo.gd.

const RAT: StringName = &"rata"
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const POT: StringName = &"caldero"
const TIN: StringName = &"canned_food"
const INDEX: int = 5
const T := DataEnums.Terrain
const PHASE := DataEnums.DayPhase

var rig: CreatureRig


func before_each() -> void:
	rig = CreatureRig.make(self)
	rig.world.phase = PHASE.DAY


func _data() -> CreatureData:
	return GameState.content.get_entry(&"creatures", RAT) as CreatureData


func _cheb(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


func _hold(body: PlayerBody, id: StringName) -> void:
	body.inventory.add(id, 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return


func _row_at(standard: CreaturePostTable) -> int:
	var at: int = -1
	for k: int in standard.rules.size():
		if standard.rules[k].creature_id == RAT:
			at = k
	return at


# The shipped table, and the same table without the rats' row.
func _tables() -> Array[CreaturePostTable]:
	var standard: CreaturePostTable = CreaturePostTable.standard()
	var before := CreaturePostTable.new()
	before.rules = standard.rules.slice(0, _row_at(standard))
	return [standard, before]


func test_the_rat_is_a_small_thief_of_the_hull() -> void:
	var data := _data()
	assert_not_null(data, "the catalog has the rat")
	if data == null:
		return
	assert_eq(data.behavior, CreatureData.Behavior.NIGHT_THIEF, "the land crab's machine")
	assert_eq(data.category, CreatureData.Category.LAND)
	assert_eq(data.codex_order, 31, "the bestiary's row")
	assert_eq(data.health, 3)
	assert_true(data.active_phases.is_empty(), "day and night")
	assert_true(data.despawn_phases.is_empty())
	assert_eq(data.steal_item_tags, [DataEnums.ItemTag.FOOD] as Array[DataEnums.ItemTag])
	assert_eq(data.steal_interval_s, 30.0)
	assert_eq(data.spared_item_ids, [TIN] as Array[StringName], "the sealed tins")
	assert_eq(data.prowl_tiles, 6.0)
	assert_eq(data.wary_tiles, 3.0, "it keeps its distance (cada-cual-en-su-cubierta)")
	assert_true(data.spawn_rules.is_empty(), "it stands only at the hull's posts")
	assert_not_null(data.sprite_frames)
	var pot := CreatureBrain.counter_for(data, CreatureCounterData.Trigger.INTERACT)
	assert_not_null(pot, "the pot catches it")
	if pot != null:
		assert_eq(pot.item_ids, [POT] as Array[StringName])
		assert_eq(pot.response, CreatureCounterData.Response.REMOVE)
	assert_not_null(CreatureBrain.counter_for(data, CreatureCounterData.Trigger.FIRE_LIGHT), "firelight scares it")
	assert_ne(HudText.load_default().prompt_verb(data.interact_prompt_id, "es"), "", "its prompt has words")
	var crab := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	assert_eq(crab.prowl_tiles, 0.0, "the land crab still roams the whole beach")
	assert_true(crab.spared_item_ids.is_empty(), "and takes tins")
	assert_eq(crab.wary_tiles, 0.0, "and minds nobody")


func test_the_row_comes_after_every_older_one_and_names_the_hull() -> void:
	var standard: CreaturePostTable = CreaturePostTable.standard()
	var at: int = _row_at(standard)
	# los-bobos-de-la-boya re-pin (2026-12-22): the buoy's boobies are appended after the rats.
	assert_eq(at, 10, "after every older rule, so no other rule's roll moves")
	var rule: CreaturePostRule = standard.rules[at]
	assert_eq(rule.chance, 1.0, "on every shipwreck reef")
	assert_eq(rule.chain_ids, [CHAIN] as Array[StringName])
	assert_eq(rule.count, Vector2i(3, 4))
	assert_eq(rule.near_poi_id, HULL)
	# el-casco-por-dentro: on the sound decks anywhere aboard, never on a plate about to give.
	assert_eq(rule.near_tiles, 18)
	assert_eq(rule.terrain, [T.WRECK_INTERIOR] as Array[DataEnums.Terrain])


func test_three_or_four_rats_stand_aboard_and_no_older_post_moves() -> void:
	var catalog: ContentCatalog = GameState.content
	var chain := catalog.get_entry(&"chains", CHAIN) as ChainData
	var tables := _tables()
	for seed_value: int in range(1, 41):
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		var built: IslandLayout = island.built
		assert_true(built.poi_cells.has(HULL), "seed %d: the hull" % seed_value)
		if not built.poi_cells.has(HULL):
			continue
		var hull: Vector2i = built.poi_cells[HULL]
		var posts: Array[Dictionary] = CreaturePosts.pick(built, tables[0], INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], CHAIN)
		var others: Array[Dictionary] = CreaturePosts.pick(built, tables[1], INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], CHAIN)
		assert_eq(posts.slice(0, others.size()), others, "seed %d: every older rule's posts stay where they were" % seed_value)
		var mine: Array[Dictionary] = posts.slice(others.size())
		assert_between(mine.size(), 3, 4, "seed %d: three or four rats" % seed_value)
		for k: int in mine.size():
			var cell: Vector2i = mine[k]["cell"]
			assert_eq(mine[k]["id"], RAT)
			assert_ne(chain.hull.glyph_at(cell - chain.hull.origin_from(hull)), HullPlanData.OUTSIDE, "seed %d: aboard" % seed_value)
			assert_eq(built.terrain.terrain_at(cell), T.WRECK_INTERIOR, "seed %d: on sound deck" % seed_value)
			for j: int in k:
				assert_gt(_cheb(cell, mine[j]["cell"]), 1, "seed %d: clear of each other" % seed_value)


func test_no_other_chain_gets_them() -> void:
	var catalog: ContentCatalog = GameState.content
	var tables := _tables()
	for pair: Array in [[&"reef_traps", 4], [&"rock_colony", 4], [&"mangrove_maze", 3], [&"storm_family", 5], [&"lighthouse_caridad", 4], [&"final_sandbar", 6]]:
		var chain := catalog.get_entry(&"chains", pair[0]) as ChainData
		for seed_value: int in [1, 2, 3, 7, 14]:
			var island: GeneratedIsland = IslandSource.reef_island(chain, pair[1], seed_value, catalog)
			var posts: Array[Dictionary] = CreaturePosts.pick(island.built, tables[0], pair[1], CreaturePosts.stream(seed_value, island.layout.id), [], pair[0])
			var others: Array[Dictionary] = CreaturePosts.pick(island.built, tables[1], pair[1], CreaturePosts.stream(seed_value, island.layout.id), [], pair[0])
			assert_eq(posts, others, "%s seed %d: the same posts as before the row" % [pair[0], seed_value])


func test_solo_by_day_a_rat_takes_food_by_its_nest_every_30_s() -> void:
	var stash := rig.pickup(&"coco", 3, Vector2i(4, 15))
	var rat := rig.creature(RAT, Vector2i(4, 14))
	rig.run(29.0)
	assert_eq(stash.count, 3)
	rig.run(1.1)
	assert_eq(stash.count, 2, "one at a time, by day")
	assert_eq(rat.carried.get(&"coco", 0), 1)
	assert_eq(rat.state_name(), &"FLEE")


func test_solo_by_night_too() -> void:
	rig.world.phase = PHASE.NIGHT
	var stash := rig.pickup(&"coco", 3, Vector2i(4, 15))
	rig.creature(RAT, Vector2i(4, 14))
	rig.run(31.0)
	assert_eq(stash.count, 2)


func test_a_sealed_tin_is_never_taken() -> void:
	var tins := rig.pickup(TIN, 3, Vector2i(4, 15))
	var rat := rig.creature(RAT, Vector2i(4, 14))
	rig.run(120.0)
	assert_eq(tins.count, 3, "it cannot open a tin")
	assert_false(rat.carried.has(TIN))


func test_food_beyond_its_prowl_is_left_and_it_keeps_by_its_nest() -> void:
	var far := rig.pickup(&"coco", 3, Vector2i(4, 25))
	var rat := rig.creature(RAT, Vector2i(4, 14))
	var nest := rat.nest
	for step: int in 1800:
		rig.run(CreatureRig.STEP_S)
		assert_lte(rat.position.distance_to(nest), 7.5 * 16.0, "within its prowl")
	assert_eq(far.count, 3, "11 tiles off: not its food")


func test_a_rat_keeps_out_of_the_light() -> void:
	var stash := rig.pickup(&"coco", 3, Vector2i(4, 19))
	var lit := rig.fire(Vector2i(4, 17))
	var rat := rig.creature(RAT, Vector2i(4, 23))
	for step: int in 600:
		rig.run(CreatureRig.STEP_S)
		assert_gte(rat.position.distance_to(lit.position), 5.0 * 16.0 - 0.5, "outside the light")
	assert_eq(stash.count, 3)


func test_only_a_player_holding_the_caldero_may_trap_it() -> void:
	var data := _data()
	var body := rig.player(Vector2i(4, 15))
	var rat := rig.creature(RAT, Vector2i(4, 14))
	assert_false(CreatureHandle.holds_for(data, body), "bare hands")
	assert_false(rat.interactable.usable_by(body), "no prompt with nothing in hand")
	assert_false(rat.shoo(body), "and nothing happens")
	_hold(body, &"coco")
	assert_false(rat.interactable.usable_by(body), "nor with a coconut")
	_hold(body, POT)
	assert_true(CreatureHandle.holds_for(data, body))
	assert_true(rat.interactable.usable_by(body), "with the pot in hand")
	assert_eq(rat.interactable.prompt_id_for(body), &"trap_rat")
	var gull := GameState.content.get_entry(&"creatures", &"seagull") as CreatureData
	assert_true(CreatureHandle.holds_for(gull, rig.player(Vector2i(2, 2))), "a shoo that names no item needs none")


func test_solo_the_pot_catches_a_rat_and_its_loot_comes_back() -> void:
	var stash := rig.pickup(&"coco", 3, Vector2i(4, 15))
	var rat := rig.creature(RAT, Vector2i(4, 14))
	rig.run(30.5)
	assert_eq(rat.carried.get(&"coco", 0), 1, "it got one")
	var body := rig.player(CreatureNav.cell_of(rat.position))
	_hold(body, POT)
	var before: int = body.inventory.count_id(&"coco")
	assert_true(rat.shoo(body), "clapped under the pot")
	assert_eq(body.inventory.count_id(&"coco"), before + 1, "the coconut it carried")
	assert_true(rat.carried.is_empty())
	assert_false(rat.has_own_interaction(), "no second catch")
	await wait_process_frames(1)
	assert_false(is_instance_valid(rat), "gone")
	rig.run(60.0)
	assert_eq(stash.count, 2, "no rat left to steal")


func test_out_of_reach_the_pot_does_nothing() -> void:
	var rat := rig.creature(RAT, Vector2i(4, 14))
	var body := rig.player(Vector2i(4, 18))
	_hold(body, POT)
	assert_false(rat.shoo(body), "4 tiles off")
	await wait_process_frames(1)
	assert_true(is_instance_valid(rat))


# cada-cual-en-su-cubierta.
func test_solo_a_rat_keeps_its_distance_and_comes_back_for_the_food() -> void:
	var stash := rig.pickup(&"coco", 3, Vector2i(4, 15))
	var rat := rig.creature(RAT, Vector2i(4, 14))
	var body := rig.player(Vector2i(3, 16))
	for step: int in 900:
		rig.run(CreatureRig.STEP_S)
		if step > 20:
			assert_gt(rat.position.distance_to(body.global_position), NightThief.ADJACENT_TILES * 16.0, "never next to them")
	assert_eq(body.meters.health, 100.0, "a minute and a half in its way, and not one bite")
	assert_eq(stash.count, 3, "nor does it take what lies at their feet")
	body.global_position = CreatureRig.center(Vector2i(4, 28))
	rig.run(40.0)
	assert_lt(stash.count, 3, "it comes back for it when they are gone")


func test_solo_walking_up_to_a_rat_and_staying_gets_a_bite() -> void:
	var rat := rig.creature(RAT, Vector2i(0, 0))
	var body := rig.player(Vector2i(2, 2))
	rig.run(5.0)
	assert_eq(CreatureNav.cell_of(rat.position), Vector2i(0, 0), "in a corner it sits where it is")
	assert_eq(body.meters.health, 100.0, "and two tiles off it leaves them alone")
	body.global_position = CreatureRig.center(Vector2i(1, 0))
	rig.run(1.1)
	assert_eq(body.meters.health, 97.0, "crowded for a second, it bites")
