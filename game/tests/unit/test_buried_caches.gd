extends GutTest
## tool-verbs (island-generation "Buried caches"), with exactly 1 player, offline: a rolled patch of
## disturbed sand on a free beach cell, the same for a layout wherever it is worked out; the
## shovel-oar digs it up in a moment, bare hands slowly and for energy; it opens once and lays a
## few useful things from buried_caches.tres beside the hole.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const SECRET_CAY: IslandLayoutData = preload("res://resources/islands/cayo_sin_norte.tres")
const FRAME_S: float = 1.0 / 60.0

var session: CoopSession
var me: PlayerBody
var words: HudText
var keeper: BuriedCaches
var built: IslandLayout


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	words = HudText.load_default()
	built = IslandLayout.build(SANDBAR)
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	me.meters.energy = 80.0


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# A table that always buries one cache.
func _sure() -> BuriedCacheTable:
	var table := BuriedCacheTable.standard().duplicate() as BuriedCacheTable
	table.island_chance = 1.0
	return table


# A keeper with one sure cache on the sandbar, and the player beside it.
func _bury() -> BuriedCache:
	keeper = BuriedCaches.new()
	keeper.name = "TestCaches"
	keeper.table = _sure()
	session.add_child(keeper)
	keeper.setup(session, built, 4242)
	var cache := keeper.caches[0]
	me.position = cache.position + Vector2(-8.0, 0.0)
	return cache


func _hold(seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		me.advance(FRAME_S)
	me.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	me.advance(FRAME_S)


func _laid() -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion():
			found[item.item_id] = found.get(item.item_id, 0) + item.count
	return found


# --- the table ----------------------------------------------------------------------------------

func test_the_table_ships_with_things_worth_digging_for() -> void:
	var table := BuriedCacheTable.standard()
	assert_gt(table.island_chance, 0.0)
	assert_lt(table.island_chance, 1.0, "not every island: a find, not a chore")
	assert_gte(table.loot.size(), table.rolls + 1)
	for row: BuriedLoot in table.loot:
		var item := GameState.content.get_entry(&"items", row.item_id) as ItemData
		assert_not_null(item, String(row.item_id))
		if item != null:
			assert_false(item.tags.has(DataEnums.ItemTag.SECRET), "%s: no secret is ever buried here" % row.item_id)
			assert_lte(row.count, item.stack_size, "%s fits one pick-up" % row.item_id)
	var dig := ToolVerbTable.standard().verb_for(BuriedCache.KIND, [DataEnums.Capability.DIG] as Array[DataEnums.Capability])
	assert_not_null(dig, "something digs")
	assert_lt(dig.hold_time_s, table.hand_hold_s, "and it beats bare hands")


func test_a_roll_never_repeats_a_row_and_is_the_same_for_the_same_seed() -> void:
	var table := BuriedCacheTable.standard()
	for seed_value: int in 30:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var first := table.roll(rng)
		rng.seed = seed_value
		var again := table.roll(rng)
		assert_eq(first.size(), table.rolls)
		assert_eq(first, again)
		assert_ne(first[0], first[1])


# --- where they lie -----------------------------------------------------------------------------

func test_a_cache_lies_on_free_sand_away_from_the_landing_and_from_everything() -> void:
	var table := _sure()
	for layout: IslandLayoutData in [SANDBAR, COAST_CAY]:
		var island := IslandLayout.build(layout)
		var walk := island.walk_distances_from(island.landing_cells()[0])
		var standing := BuriedCaches._standing_cells(island)
		for seed_value: int in 25:
			var cells := BuriedCaches.pick_cells(island, table, seed_value)
			assert_eq(cells.size(), 1, "%s seed %d" % [layout.id, seed_value])
			for cell: Vector2i in cells:
				assert_eq(island.terrain.terrain_at(cell), DataEnums.Terrain.BEACH)
				assert_true(walk.has(cell), "reachable on foot")
				assert_gte(walk.get(cell, 0), table.min_walk_tiles)
				for other: Vector2i in standing:
					assert_gt(maxi(absi(cell.x - other.x), absi(cell.y - other.y)), table.clear_tiles)


func test_the_same_layout_buries_the_same_cells_and_a_failed_roll_buries_none() -> void:
	var table := _sure()
	var other := IslandLayout.build(SANDBAR)
	var seed_value: int = BuriedCaches.layout_seed(SANDBAR, 3)
	assert_eq(BuriedCaches.pick_cells(built, table, seed_value), BuriedCaches.pick_cells(other, table, seed_value))
	assert_eq(BuriedCaches.layout_seed(SANDBAR, 3), BuriedCaches.layout_seed(SANDBAR, 3))
	assert_ne(BuriedCaches.layout_seed(SANDBAR, 3), BuriedCaches.layout_seed(SANDBAR, 4), "the place in the journey counts")
	assert_ne(BuriedCaches.layout_seed(SANDBAR, 3), BuriedCaches.layout_seed(COAST_CAY, 3), "and so does the island")
	table.island_chance = 0.0
	assert_eq(BuriedCaches.pick_cells(built, table, seed_value).size(), 0)


func test_about_the_tables_share_of_islands_have_one() -> void:
	var table := BuriedCacheTable.standard()
	var with_cache: int = 0
	for index: int in 200:
		if not BuriedCaches.pick_cells(built, table, BuriedCaches.layout_seed(SANDBAR, index)).is_empty():
			with_cache += 1
	assert_between(with_cache, roundi(200.0 * (table.island_chance - 0.12)), roundi(200.0 * (table.island_chance + 0.12)))


func test_solo_the_island_brings_its_keeper_and_the_secret_cay_buries_nothing() -> void:
	for layout: IslandLayoutData in [SANDBAR, SECRET_CAY]:
		var island := ISLAND_SCENE.instantiate() as SandbarIsland
		island.layout = layout
		island.with_creatures = false
		session.get_parent().add_child(island)
		island.furnish(session)
		var placed := session.get_node_or_null(NodePath(BuriedCaches.NAME)) as BuriedCaches
		assert_not_null(placed, String(layout.id))
		if placed != null:
			var expected := BuriedCaches.pick_cells(island.built, BuriedCacheTable.standard(), BuriedCaches.layout_seed(layout, island.journey_index))
			assert_eq(placed.cells, expected if not layout.off_graph else [] as Array[Vector2i])
			session.remove_child(placed)
			placed.free()
		island.queue_free()
		await wait_process_frames(2)


# --- digging ------------------------------------------------------------------------------------

func test_solo_bare_hands_scrabble_it_open_slowly_and_pay_for_it() -> void:
	var cache := _bury()
	assert_eq(InteractPrompt.head_text(cache, me, "E", words, "es"), "[E] Escarbar la arena removida")
	assert_eq(InteractPrompt.head_text(cache, me, "E", words, "en"), "[E] Scrabble at the disturbed sand")
	assert_eq(cache.hold_time_for(me), keeper.table.hand_hold_s)
	_hold(keeper.table.hand_hold_s - 0.5)
	assert_false(cache.dug, "not before the hold")
	assert_eq(_laid().size(), 0)
	_hold(keeper.table.hand_hold_s)
	assert_true(cache.dug)
	assert_false(cache.enabled, "an open hole takes no more digging")
	assert_almost_eq(me.meters.energy, 80.0 - keeper.table.hand_energy, 0.5)
	var expected: Dictionary[StringName, int] = {}
	for row: BuriedLoot in keeper.contents(0):
		expected[row.item_id] = row.count
	assert_eq(_laid(), expected, "what the table rolled lies beside the hole")
	assert_eq(expected.size(), keeper.table.rolls)
	assert_eq(keeper.sent_count, 0, "solo: nobody to tell")


func test_solo_the_shovel_oar_digs_it_up_fast_for_no_energy_and_wears() -> void:
	var cache := _bury()
	me.inventory.add(&"shovel_oar", 1)
	me.held_slot = 0
	var uses: int = me.inventory.slots[0].uses_left
	assert_eq(InteractPrompt.head_text(cache, me, "E", words, "es"), "[E] Cavar la arena removida")
	assert_eq(InteractPrompt.head_text(cache, me, "E", words, "en"), "[E] Dig up the disturbed sand")
	assert_eq(cache.hold_time_for(me), 1.5)
	_hold(1.5)
	assert_true(cache.dug)
	assert_almost_eq(me.meters.energy, 80.0, 0.5, "the shovel does the work")
	assert_eq(me.inventory.slots[0].uses_left, uses - 1)
	assert_eq(_laid().size(), keeper.table.rolls)


func test_solo_a_cache_opens_once() -> void:
	var cache := _bury()
	_hold(keeper.table.hand_hold_s)
	var first := _laid()
	var energy: float = me.meters.energy
	cache.interacted.emit(me)
	_hold(keeper.table.hand_hold_s)
	# The same press reaches what the cache laid beside it: picked up, and nothing more laid.
	var kept: Dictionary[StringName, int] = _laid()
	for id: StringName in first:
		assert_eq(kept.get(id, 0) + me.inventory.count_id(id), first[id], "%s: nothing more" % id)
	assert_eq(me.meters.energy, energy)


func test_what_a_cache_holds_does_not_depend_on_who_digs_or_when() -> void:
	_bury()
	var first := keeper.contents(0)
	assert_eq(keeper.contents(0), first)
	assert_eq(first.size(), keeper.table.rolls)


func test_a_client_only_opens_what_the_host_says() -> void:
	var cache := _bury()
	keeper.apply_dug(7)
	keeper.apply_dug(-1)
	assert_false(cache.dug, "an index for another island is dropped")
	keeper.apply_dug(0)
	assert_true(cache.dug)
	assert_eq(_laid().size(), 0, "applying the host's word lays nothing")
