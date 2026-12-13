extends GutTest
## todo-aparece with exactly 1 player, offline (no hosting, no port, no second peer), through the
## shell: three of the new sources played the way a run plays them. A buried cache on the sandbar
## gives the broken bottle and a rag, and the hut's bench makes the chismosa of them; the bench makes
## the spear and the snare from what the sandbar has lying on it; and Ramón sells the beach mushroom
## on the first reef, whose own use makes the sleepy bait from a raw fish in the bag, with no bench.

const RAMON: StringName = &"ramon"
const BENCH: NodePath = ^"HutWorkbench"
const BOTTLE: StringName = &"broken_bottle"
const RAG: StringName = &"cloth"
const MUSHROOM: StringName = &"hongo_playa"
const BAIT: StringName = &"carnada_dormida"

var rig: PeopleRig = PeopleRig.new(self, "test_todo_aparece_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _slot_of(body: PlayerBody, item_id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == item_id:
			return i
	return -1


func _lying(shell: GameShell, item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == item_id:
			found.append(item)
	return found


# The completed hold on the first `item_id` lying on the island, the player beside it.
func _pick_up(shell: GameShell, item_id: StringName) -> bool:
	var lying: Array[WorldItem] = _lying(shell, item_id)
	if lying.is_empty():
		return false
	var body := shell.session.body(1)
	var before: int = body.inventory.count_id(item_id)
	body.global_position = lying[0].global_position + Vector2(4.0, 0.0)
	lying[0].interactable.use(body)
	return body.inventory.count_id(item_id) > before


# The first cache seed whose dig, by `table`, gives every one of `wanted`; -1 when none of the first
# thousand does.
func _seed_with(table: BuriedCacheTable, wanted: Array[StringName]) -> int:
	var keeper := BuriedCaches.new()
	keeper.table = table
	for cache_seed: int in 1000:
		keeper._seed = cache_seed
		var ids: Array[StringName] = []
		for row: BuriedLoot in keeper.contents(0):
			ids.append(row.item_id)
		var all: bool = true
		for item_id: StringName in wanted:
			all = all and ids.has(item_id)
		if all:
			keeper.free()
			return cache_seed
	keeper.free()
	return -1


func _bench(shell: GameShell) -> Workbench:
	var bench := shell.session.get_node(BENCH) as Workbench
	shell.session.body(1).global_position = bench.global_position + Vector2(0.0, 10.0)
	return bench


func test_solo_a_cache_gives_the_bottle_and_the_rag_and_the_bench_makes_the_chismosa() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_eq(shell.travel.history.current_index(), 1, "the sandbar, which has the hut's bench")
	# The game's own table, made sure to bury one: a seed is picked whose dig holds both.
	var table := BuriedCacheTable.standard().duplicate() as BuriedCacheTable
	table.island_chance = 1.0
	var wanted: Array[StringName] = [BOTTLE, RAG]
	var cache_seed: int = _seed_with(table, wanted)
	assert_gte(cache_seed, 0, "the cache table can give a bottle and a rag in one dig")
	if cache_seed < 0:
		return
	var caches := BuriedCaches.new()
	caches.name = "TodoApareceCaches"
	caches.table = table
	shell.session.add_child(caches)
	caches.setup(shell.session, shell.island.built, cache_seed)
	assert_gt(caches.caches.size(), 0, "a cache on the sandbar")
	if caches.caches.is_empty():
		return
	var cache := caches.caches[0]
	body.global_position = cache.global_position + Vector2(-8.0, 0.0)
	cache.use(body)
	assert_true(cache.dug, "dug up with bare hands")
	assert_true(_pick_up(shell, BOTTLE), "the broken bottle came out of the sand")
	assert_true(_pick_up(shell, RAG), "and a rag")
	var bench := _bench(shell)
	assert_true(shell.session.craft_for(1, &"chismosa", shell.session.get_path_to(bench)), "the bench makes the chismosa of them")
	body.crafter.advance((GameState.content.get_entry(&"recipes", &"chismosa") as RecipeData).time_s + 0.1)
	assert_eq(body.inventory.count_id(&"chismosa_seca"), 1, "a dry chismosa, waiting for kerosene")
	assert_eq(body.inventory.count_id(BOTTLE), 0, "the bottle went into it")


func test_solo_the_bench_makes_the_spear_and_the_snare_from_the_sandbar() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	for item_id: StringName in [&"knife", &"driftwood", &"rope"]:
		assert_true(_pick_up(shell, item_id), "the sandbar has a %s lying on it" % item_id)
	assert_true(_pick_up(shell, &"driftwood"), "and a second piece of driftwood")
	var bench := _bench(shell)
	var path: NodePath = shell.session.get_path_to(bench)
	var knife_uses: int = body.inventory.slots[_slot_of(body, &"knife")].uses_left
	assert_true(shell.session.craft_for(1, &"spear", path), "a spear: driftwood, with the knife to point it")
	body.crafter.advance((GameState.content.get_entry(&"recipes", &"spear") as RecipeData).time_s + 0.1)
	assert_eq(body.inventory.count_id(&"spear"), 1, "the spear the reef shark's snout fears")
	assert_eq(body.inventory.count_id(&"knife"), 1, "the knife is a tool, not an input")
	assert_lt(body.inventory.slots[_slot_of(body, &"knife")].uses_left, knife_uses, "and it wore")
	assert_true(shell.session.craft_for(1, &"snare", path), "a snare: rope and driftwood")
	body.crafter.advance((GameState.content.get_entry(&"recipes", &"snare") as RecipeData).time_s + 0.1)
	assert_eq(body.inventory.count_id(&"snare"), 1, "the snare the hutía's catch takes")
	body.held_slot = _slot_of(body, &"snare")
	var verb: ToolVerb = ToolVerbs.verb_for(&"catch", 1.0, body)
	assert_not_null(verb, "in hand it is the tool of the hutía's catch")
	if verb != null:
		assert_eq(verb.capability, DataEnums.Capability.TRAP)


func test_solo_ramon_sells_the_mushroom_and_its_use_makes_the_bait_on_the_reef() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	var trades := keeper.trade
	var ramon := keeper.body_of(RAMON)
	assert_not_null(ramon, "Ramón on the first reef")
	if ramon == null:
		return
	assert_null(shell.session.get_node_or_null(BENCH), "no bench on a reef")
	var offer: int = -1
	var offers: Array[TradeOfferData] = TraderData.of(RAMON).offers
	for i: int in offers.size():
		if offers[i].item_id == MUSHROOM:
			offer = i
	assert_gte(offer, 0, "Ramón sells the beach mushroom")
	# Met: a talk run to its last line opens the trade panel.
	PeopleRig.hold(body, &"coco", 6)
	body.global_position = ramon.global_position + Vector2(8.0, 0.0)
	ramon.interactable.use(body)
	for press: int in 12:
		keeper.panel.press()
		keeper.panel.press()
	assert_true(trades.panel.is_open(), "the trade panel opened")
	trades.advance(1.0)
	trades.send_ask(RAMON, offer, &"coco")
	assert_eq(trades.last_answer, TradeRules.Answer.OK, "cocos buy the mushroom")
	assert_eq(body.inventory.count_id(MUSHROOM), 1, "one beach mushroom, named by the man who sold it")
	trades.panel.close()
	var mushroom := GameState.content.get_entry(&"items", MUSHROOM) as ItemData
	var slot: int = _slot_of(body, MUSHROOM)
	assert_eq(UsePlan.first_open_use(body, slot, mushroom), 1, "with no raw fish it is only something to eat")
	body.inventory.add(&"fish_raw", 1)
	assert_eq(UsePlan.first_open_use(body, slot, mushroom), 0, "with a raw fish in the bag its first use is the bait")
	assert_true(shell.session.use_for(1, slot, 0, 0), "rubbed into the fish, anywhere")
	assert_eq(body.inventory.count_id(BAIT), 1, "a sleepy bait")
	assert_eq(body.inventory.count_id(&"fish_raw"), 0, "the fish went into it")
	assert_eq(body.inventory.count_id(MUSHROOM), 0, "and the mushroom")
