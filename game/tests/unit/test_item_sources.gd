extends GutTest
## todo-aparece (2026-12-12): every item in game/resources/items can be found, made, traded or
## cooked in a run, or names the change it waits on. The sources are read from the resources the
## game itself reads (GameState.content and the tuning tables), never from text: the hand-drawn
## islands, the generated chains and their POIs, the shore's salt and net, buried caches, tide-cave
## chambers, heavy finds, found pages, squall coconuts, the secret cay, the puntos start items, the
## crossing's flotsam and the bottle's wreck, the nailon at a reef's landing, the identify game's
## plants (fruta-roja), creature loot (spawn rules and the creature posts),
## traders, the boatman, the domino boxes, route finds and the turtle's nest, keepsakes, what an NPC's
## spawn rule lays once his favour is asked (las-nasas), Caridad's charts at her lesson's first find
## (la-leccion), the floating cooler's contents (la-nevera-a-la-deriva: what its keeper hands over in
## the closed cooler), the patrol dinghy's route as it starts (la-chalupa: the logbook page), and
## every GIVE_ITEM effect an NPC, a dialogue or a trade carries. The set is
## then closed under what a reachable item leads to: recipes whose inputs, tags and tools are all
## reachable (their output,
## what the structure produces, what dismantling it returns), an item's remainder, the effects of
## its uses, the drying rack, the nasa, the net, the jaba and the cooler, the troll line, the
## caldero, and roasting at a lit fire (ItemData.cooks_into, a-la-brasa: the sticks over every fire,
## once a fire can be built).
## A workbench recipe is made only at a bench, and only the hand-drawn islands with a workbench glyph
## have one (the sandbar and the coast cay; reefs have none), so its inputs must be found by then:
## `_early` is what those islands, the run's start and the first crossing give, closed with every
## recipe; `_source` adds the rest of the run, closed with every recipe but the bench's.

## Items with no source yet, each with the change it waits on. An entry that has a source now, or
## names no item, fails test_waits_on_is_current, so this list only ever shrinks.
const WAITS_ON: Dictionary[StringName, String] = {
	# Worn items whose effect another system reads (equipment, 2026-12-12, runs wearing itself): a
	# worn item with nothing to do would be a promise the game does not keep.
}

## Workbench recipes whose inputs are not all found by the last bench island, with what they wait
## on. Each one's output must still have a source elsewhere (test_bench_waits_on_is_current).
## (2026-12-13, fruta-roja: the beach mushroom grows on the sandbar and the coast cay now, so the
## sleeping bait is made at their bench and left this list.)
const BENCH_WAITS_ON: Dictionary[StringName, String] = {
}

## Routes whose starter, feed or care items may wait on a change, with the change.
const ROUTE_WAITS_ON: Dictionary[StringName, String] = {
}

const ITEMS: StringName = &"items"

var _content: ContentCatalog = null
## Item id -> the first source found for it (what the failure messages and the report show).
var _source: Dictionary[StringName, String] = {}
## The same, for what is found by the time the party stands at its last workbench.
var _early: Dictionary[StringName, String] = {}
var _offered_routes: Dictionary[StringName, bool] = {}
var _placed_pois: Dictionary[StringName, bool] = {}
var _taught: Dictionary[StringName, bool] = {}
var _built: Dictionary[StringName, bool] = {}


func before_all() -> void:
	_content = GameState.content
	_early = collect(true)
	_source = collect(false)


## Every item id the run can produce, each with the first source found for it. `early`: only what
## the bench islands, the run's start and the first crossing give, closed with every recipe.
## Otherwise the whole run, closed with every recipe but the bench's (whose outputs are `_early`'s).
func collect(early: bool) -> Dictionary[StringName, String]:
	var found: Dictionary[StringName, String] = {}
	_offered_routes.clear()
	_placed_pois.clear()
	_taught.clear()
	_built.clear()
	if not early:
		for item_id: StringName in _early:
			found[item_id] = _early[item_id]
	_from_islands(found, early)
	_from_parajes(found, early)
	if not early:
		_from_chains(found)
		_from_pois(found)
		_from_people(found)
		_from_set_pieces(found)
	_from_tables(found, early)
	_from_creatures(found, early)
	_from_routes(found)
	_from_keepsakes(found)
	_close(found, early)
	return found


func test_every_item_has_a_source_or_waits_on_a_change() -> void:
	var dead: PackedStringArray = PackedStringArray()
	for item_id: StringName in _content.list_ids(ITEMS):
		if not _source.has(item_id) and not WAITS_ON.has(item_id):
			dead.append(String(item_id))
	dead.sort()
	assert_eq(dead.size(), 0, "items with no source in a run (give each one, or list it in WAITS_ON with its change): %s" % ", ".join(dead))


func test_waits_on_is_current() -> void:
	if WAITS_ON.is_empty():
		pass_test("no item waits on a change (agua-de-mar gave the last, the seawater cup, a source)")
		return
	for item_id: StringName in WAITS_ON:
		assert_true(_content.has_entry(ITEMS, item_id), "WAITS_ON names %s, which is no item" % item_id)
		assert_false(_source.has(item_id), "%s has a source now (%s): take it off WAITS_ON" % [item_id, _source.get(item_id, "")])
		assert_ne(WAITS_ON[item_id], "", "%s waits on a named change" % item_id)


func test_every_recipe_has_reachable_inputs() -> void:
	for recipe_id: StringName in _content.list_ids(&"recipes"):
		var recipe := _content.get_entry(&"recipes", recipe_id) as RecipeData
		if recipe == null:
			continue
		if not _at_bench(recipe):
			var missing: PackedStringArray = _missing_for(_source, recipe)
			assert_eq(missing.size(), 0, "recipe %s is dimmed for good: no source for %s" % [recipe_id, ", ".join(missing)])
		elif not BENCH_WAITS_ON.has(recipe_id) and not (_poi_bench() and _missing_for(_source, recipe).is_empty()):
			var late: PackedStringArray = _missing_for(_early, recipe)
			assert_eq(late.size(), 0, "recipe %s is made only at a workbench (the sandbar and the coast cay), and nothing found by then gives %s" % [recipe_id, ", ".join(late)])


func test_bench_waits_on_is_current() -> void:
	if BENCH_WAITS_ON.is_empty():
		pass_test("no workbench recipe waits on a change")
		return
	for recipe_id: StringName in BENCH_WAITS_ON:
		var recipe := _content.get_entry(&"recipes", recipe_id) as RecipeData
		assert_not_null(recipe, "BENCH_WAITS_ON names %s, which is no recipe" % recipe_id)
		if recipe == null:
			continue
		assert_true(_at_bench(recipe), "%s is no workbench recipe" % recipe_id)
		assert_false(_missing_for(_early, recipe).is_empty(), "%s can be made at a bench now: take it off BENCH_WAITS_ON" % recipe_id)
		assert_true(_source.has(recipe.output_item_id), "%s's %s has no other source meanwhile" % [recipe_id, recipe.output_item_id])


func test_every_creature_counter_item_is_reachable() -> void:
	for creature_id: StringName in _content.list_ids(&"creatures"):
		var creature := _content.get_entry(&"creatures", creature_id) as CreatureData
		if creature == null:
			continue
		for counter: CreatureCounterData in creature.counters:
			if counter == null:
				continue
			for item_id: StringName in counter.item_ids:
				assert_true(_source.has(item_id), "%s's counter needs %s, which the run never gives" % [creature_id, item_id])
			for tag: DataEnums.ItemTag in counter.item_tags:
				assert_true(_has_tag(_source, tag), "%s's counter needs an item tagged %d, and none is reachable" % [creature_id, tag])


func test_every_route_starter_feed_and_care_item_is_reachable() -> void:
	for route_id: StringName in _content.list_ids(&"routes"):
		if ROUTE_WAITS_ON.has(route_id):
			continue
		var route := _content.get_entry(&"routes", route_id) as RouteData
		if route == null:
			continue
		if route.starter_kind == RouteData.StarterKind.ITEM_USE:
			assert_true(_source.has(route.starter_id), "route %s starts with %s, which the run never gives" % [route_id, route.starter_id])
		if not route.feed_item_id.is_empty() and route.feed_count > 0:
			assert_true(_source.has(route.feed_item_id), "route %s is fed %s, which the run never gives" % [route_id, route.feed_item_id])
		for step: CareStepData in route.care_steps:
			if step == null or step.item_ids.is_empty():
				continue
			var any: bool = false
			for item_id: StringName in step.item_ids:
				any = any or _source.has(item_id)
			assert_true(any, "route %s's care step %s needs one of %s, and none is reachable" % [route_id, step.prompt_id, step.item_ids])
		for condition: ConditionData in route.requirements + route.rider_requirements:
			assert_true(_items_ok(_source, condition), "route %s asks for an item the run never gives (%s)" % [route_id, condition.ref_id])


func test_route_waits_on_is_current() -> void:
	if ROUTE_WAITS_ON.is_empty():
		pass_test("no route waits on a change")
		return
	for route_id: StringName in ROUTE_WAITS_ON:
		assert_true(_content.has_entry(&"routes", route_id), "ROUTE_WAITS_ON names %s, which is no route" % route_id)


## The sources the closure found are named for the failure messages; the hand-drawn sandbar's first
## pick-ups are the floor every run stands on.
func test_the_sandbar_floor_is_found() -> void:
	for item_id: StringName in [&"driftwood", &"rope", &"dry_grass", &"knife"]:
		assert_true(_source.has(item_id), "%s is found on the sandbar" % item_id)


# --- Base sources ---------------------------------------------------------------------------------


func _from_islands(found: Dictionary[StringName, String], early: bool) -> void:
	for island_id: StringName in _content.list_ids(&"islands"):
		var island := _content.get_entry(&"islands", island_id) as IslandLayoutData
		if island == null:
			continue
		_from_layout(found, island, "island %s" % island_id, early)
		# el-caserio: a hand-drawn island's variant is drawn whole in its place (the coast cay's fishing
		# village), with pick-ups, drink and route rows of its own.
		for variant: ChainVariantData in island.variants:
			if variant != null and variant.weight > 0.0 and variant.layout != null:
				_from_layout(found, variant.layout, "island %s's %s" % [island_id, variant.id], early)


func _from_layout(found: Dictionary[StringName, String], island: IslandLayoutData, where: String, early: bool) -> void:
	if early and island.workbench_glyph.is_empty():
		return
	for glyph: IslandGlyphData in island.pickups:
		if glyph != null and glyph.count > 0:
			_add(found, glyph.item_id, where + " pick-up")
	_add(found, island.chest_item_id, where + " chest")
	if island.coconut_total > 0:
		_add(found, Palm.COCONUT_ID, where + " palms")
	_add_effects(found, island.climb_effects, where + " palm climb")
	_add_effects(found, island.drink_effects, where + " drink")
	for route_id: StringName in island.route_ids:
		_offered_routes[route_id] = true
	# The island's own route rows (Ramón's cove, el-caserio's almendrón), each offered on some seeds.
	for entry: ChainRouteEntryData in island.route_rows:
		if entry != null and (entry.guaranteed or (entry.chance > 0.0 and entry.weight > 0.0)):
			_offered_routes[entry.route_id] = true


## las-prendas: the parajes that dress a run's islands (los-parajes, parajes-del-arrecife) lay their
## loot (the dogtooth rock's oysters). One that dresses a bench island counts early.
func _from_parajes(found: Dictionary[StringName, String], early: bool) -> void:
	for paraje_id: StringName in _content.list_ids(&"parajes"):
		var paraje := _content.get_entry(&"parajes", paraje_id) as ParajeData
		if paraje == null or paraje.weight <= 0.0 or (paraje.layout_ids.is_empty() and paraje.chain_ids.is_empty()):
			continue
		if early and not _dresses_bench_island(paraje):
			continue
		for entry: SpawnEntryData in paraje.loot:
			_add_spawn(found, entry, "paraje %s" % paraje_id)


func _dresses_bench_island(paraje: ParajeData) -> bool:
	for island_id: StringName in paraje.layout_ids:
		var island := _content.get_entry(&"islands", island_id) as IslandLayoutData
		if island != null and not island.workbench_glyph.is_empty():
			return true
	return false


func _from_chains(found: Dictionary[StringName, String]) -> void:
	for chain_id: StringName in _content.list_ids(&"chains"):
		var chain := _content.get_entry(&"chains", chain_id) as ChainData
		if chain == null:
			continue
		for entry: SpawnEntryData in chain.ambient_resources:
			_add_spawn(found, entry, "chain %s ambient" % chain_id)
		if not chain.signature_poi_id.is_empty():
			_placed_pois[chain.signature_poi_id] = true
		for poi_id: StringName in chain.guaranteed_poi_ids:
			_placed_pois[poi_id] = true
		for poi_id: StringName in chain.poi_chances:
			if chain.poi_chances[poi_id] > 0.0:
				_placed_pois[poi_id] = true
		for entry: ChainRouteEntryData in chain.routes:
			if entry != null and (entry.guaranteed or (entry.chance > 0.0 and entry.weight > 0.0)):
				_offered_routes[entry.route_id] = true
				# 2026-12-13 (la-tabla, el-almendron): an offered route's starter POI is placed with it
				# (la-red-fantasma's starter stage), loot and all.
				if not entry.starter_poi_id.is_empty():
					_placed_pois[entry.starter_poi_id] = true
		# la-cantera, el-hotel: a variant that can be drawn places its own signature POI, its own POIs
		# and its own route rows (and their starters) on its islands.
		for variant: ChainVariantData in chain.variants:
			if variant == null or variant.weight <= 0.0:
				continue
			if not variant.signature_poi_id.is_empty():
				_placed_pois[variant.signature_poi_id] = true
			for poi_id: StringName in variant.poi_ids:
				_placed_pois[poi_id] = true
			for entry: ChainRouteEntryData in variant.routes:
				if entry != null and (entry.guaranteed or (entry.chance > 0.0 and entry.weight > 0.0)):
					_offered_routes[entry.route_id] = true
					if not entry.starter_poi_id.is_empty():
						_placed_pois[entry.starter_poi_id] = true
	var growth := load("res://resources/island_growth.tres") as IslandGrowthData
	if growth == null:
		return
	for row: IslandGrowthRow in growth.rows:
		if row == null:
			continue
		for poi_id: StringName in row.guaranteed_poi_ids:
			_placed_pois[poi_id] = true
		for poi_id: StringName in row.poi_chances:
			if row.poi_chances[poi_id] > 0.0:
				_placed_pois[poi_id] = true
		for entry: SpawnEntryData in row.extra_ambient_resources:
			_add_spawn(found, entry, "island growth %s ambient" % row.chain_id)


func _from_pois(found: Dictionary[StringName, String]) -> void:
	for poi_id: StringName in _placed_pois:
		var poi := _content.get_entry(&"pois", poi_id) as PoiData
		if poi == null:
			continue
		var where: String = "POI %s" % poi_id
		for entry: SpawnEntryData in poi.loot:
			_add_spawn(found, entry, where)
		# los-yates: what a diver takes out of a sunken yacht.
		if poi.sunken_vault != null:
			for entry: SpawnEntryData in poi.sunken_vault.contents:
				_add_spawn(found, entry, where + " vault")
		# el-faro: a well (capacity 0, a cup every seconds_per_cup) gives its water too; el-hotel: so does
		# any drawn water (the pool: water that stands, endless).
		if not poi.water_item_id.is_empty() and (poi.water_capacity_cups > 0 or poi.is_drawn_water()):
			_add(found, poi.water_item_id, where + " water")
		if poi.palm_count.y > 0 and poi.palm_coconuts.y > 0:
			_add(found, Palm.COCONUT_ID, where + " palms")
		_add_effects(found, poi.harvest_effects, where + " harvest")


func _from_tables(found: Dictionary[StringName, String], early: bool) -> void:
	# Every island, the bench islands too: the shore's salt and net, the buried cache, the run's
	# start items, the first crossing's flotsam and the squall's coconuts.
	var food := load(FoodTuning.PATH) as FoodTuning
	if food.salt_spots > 0 and food.salt_units > 0:
		_add(found, food.salt_item_id, "salt crust on the shore")
	if food.net_chance > 0.0:
		_add(found, food.net_item_id, "net caught on the shore")
	var caches := load(BuriedCacheTable.PATH) as BuriedCacheTable
	if caches.max_per_island > 0 and caches.rolls > 0 and caches.island_chance > 0.0:
		for row: BuriedLoot in caches.loot:
			if row != null and row.weight > 0.0 and row.count > 0:
				_add(found, row.item_id, "buried cache")
	var puntos := load(Puntos.TUNING_PATH) as PuntosTuning
	for boost: StringName in puntos.start_item:
		if puntos.boosts.has(boost):
			_add(found, puntos.start_item[boost], "puntos start item %s" % boost)
	# oficio-cierto: each background's kit, handed once at the run's start.
	for background_id: StringName in _content.list_ids(&"backgrounds"):
		var background := _content.get_entry(&"backgrounds", background_id) as BackgroundData
		if background == null:
			continue
		for item_id: StringName in background.starting_items:
			if background.starting_items[item_id] > 0:
				_add(found, item_id, "the %s's kit" % background_id)
	var crossing := load(CrossingTuning.STANDARD_PATH) as CrossingTuning
	if crossing.flotsam_weight.get(DataEnums.DistanceBand.COAST, 0.0) > 0.0 or not early:
		for k: int in crossing.flotsam_items.size():
			var piece: StringName = crossing.flotsam_items[k]
			var weight: float = crossing.flotsam_weights[k] if k < crossing.flotsam_weights.size() else 0.0
			if weight > 0.0 and piece != CrossingTuning.PLANK_ID and piece != BottleTuning.PIECE_ID:
				_add(found, piece, "crossing flotsam")
	var drops := load(CocoDropTuning.PATH) as CocoDropTuning
	if drops.max_per_squall > 0 and drops.item_count > 0:
		_add(found, drops.item_id, "squall coconut")
	# fruta-roja: the identify game's plants on every journey island, the sandbar on (Matas): the
	# manchineel on some, the others by spawn weight.
	var plants := IdentifyTuning.standard()
	if plants != null and maxi(plants.per_island.x, plants.per_island.y) > 0:
		if plants.manzanillo_chance > 0.0 and not plants.manzanillo_id.is_empty():
			_add(found, plants.manzanillo_id, "a plant of the identify game")
		for item: ItemData in PlantLooks.plants(_content):
			if item.id != plants.manzanillo_id and item.spawn_weight > 0.0:
				_add(found, item.id, "a plant of the identify game")
	if early:
		return
	var tide := load(TideTuning.STANDARD_PATH) as TideTuning
	if tide.cache_rolls > 0:
		for row: TideLoot in tide.cache_loot:
			if row != null and row.weight > 0.0 and row.count > 0:
				_add(found, row.item_id, "tide-cave chamber")
	var heavy := load(HeavyTable.PATH) as HeavyTable
	if heavy.max_per_island > 0:
		for row: HeavyRow in heavy.rows:
			if row != null and row.weight > 0.0:
				_add(found, row.item_id, "heavy find")
	var pages := load(FoundPageTable.STANDARD_PATH) as FoundPageTable
	for page: FoundPage in pages.pages:
		if page != null and page.islands_per_run > 0 and (page.poi_id.is_empty() or _placed_pois.has(page.poi_id)):
			_add(found, page.item_id, "found page at %s" % page.poi_id)
	var secret := load(SecretTuning.STANDARD_PATH) as SecretTuning
	if secret.run_chance > 0.0:
		_add(found, secret.map_item_id, "secret cay map")
		_add(found, secret.compass_item_id, "secret cay compass")
	var bottle := load(BottleTuning.PATH) as BottleTuning
	if bottle.per_run > 0 and bottle.stage_chance > 0.0:
		for item_id: StringName in bottle.wreck_loot:
			_add(found, item_id, "the bottle's wreck")
		_add(found, bottle.wreck_heavy_id, "the bottle's wreck")
	# agua-dulce: the solar still's nailon, laid by the landing from its island on (the reefs, which
	# have no bench, so never early).
	var crafting := load("res://resources/crafting_tuning.tres") as CraftingTuning
	if not crafting.nailon_item_id.is_empty() and crafting.nailon_from_island <= Journey.island_count():
		_add(found, crafting.nailon_item_id, "the nailon at the landing")


# Creature loot. The whole run: every creature a spawn rule places, the chains' bosses and the
# trail's catch (el-rastro: the hutía at a catch trail's end). Early: only the creatures a spawn
# rule places on a bench island's chain family.
func _from_creatures(found: Dictionary[StringName, String], early: bool) -> void:
	var families: Array[DataEnums.ChainFamily] = []
	for island_id: StringName in _content.list_ids(&"islands"):
		var island := _content.get_entry(&"islands", island_id) as IslandLayoutData
		if island != null and not island.workbench_glyph.is_empty():
			families.append(island.chain_family)
	var appears: Dictionary[StringName, bool] = {}
	if not early:
		for chain_id: StringName in _content.list_ids(&"chains"):
			var chain := _content.get_entry(&"chains", chain_id) as ChainData
			if chain != null and not chain.boss_id.is_empty():
				appears[chain.boss_id] = true
		var trail := load(TrailTuning.PATH) as TrailTuning
		if trail.island_chance > 0.0 and trail.catch_weight > 0.0:
			appears[trail.catch_creature_id] = true
		# la-iguana: what the creature posts stand (the keys' iguanas) is met in a run too.
		for post: CreaturePostRule in CreaturePostTable.standard().rules:
			if post != null and post.chance > 0.0:
				appears[post.creature_id] = true
	for creature_id: StringName in _content.list_ids(&"creatures"):
		var creature := _content.get_entry(&"creatures", creature_id) as CreatureData
		if creature == null:
			continue
		for rule: CreatureSpawnRuleData in creature.spawn_rules:
			if rule == null:
				continue
			if not early:
				appears[creature_id] = true
			for family: DataEnums.ChainFamily in rule.chain_families:
				if families.has(family):
					appears[creature_id] = true
		if not appears.has(creature_id):
			continue
		for item_id: StringName in creature.loot:
			if creature.loot[item_id] > 0:
				_add(found, item_id, "%s loot" % creature_id)


func _from_people(found: Dictionary[StringName, String]) -> void:
	for npc_id: StringName in _content.list_ids(&"npcs"):
		var npc := _content.get_entry(&"npcs", npc_id) as NpcData
		_walk(found, npc, "NPC %s" % npc_id, {})
		# las-nasas: what a spawn rule lays round its NPC once a favour is asked (Ramón's traps).
		for rule: NpcSpawnRuleData in npc.spawn_rules:
			if rule != null and not rule.lays_for.is_empty():
				for entry: SpawnEntryData in rule.lays:
					_add_spawn(found, entry, "%s's favour lays it" % npc_id)
		var trader_path: String = TraderData.PATH % npc_id
		if ResourceLoader.exists(trader_path):
			var trader := load(trader_path) as TraderData
			for offer: TradeOfferData in trader.offers:
				if offer == null:
					continue
				if not offer.item_id.is_empty() and offer.count > 0:
					_add(found, offer.item_id, "%s sells it" % npc_id)
				_add_effects(found, offer.effects, "%s's favour" % npc_id)
		var boat_path: String = BoatmanData.PATH % npc_id
		if ResourceLoader.exists(boat_path):
			var boatman := load(boat_path) as BoatmanData
			for part: StringName in boatman.scatter_parts:
				_add(found, part, "%s's scattered parts" % npc_id)
			if boatman.consolation_count > 0:
				_add(found, boatman.consolation_item, "%s's consolation" % npc_id)
	for dialogue_id: StringName in _content.list_ids(&"dialogue"):
		_walk(found, _content.get_entry(&"dialogue", dialogue_id), "dialogue %s" % dialogue_id, {})
	# la-leccion: Caridad gives her charts at the run's first find of Polaris in front of her.
	var leccion := load(LeccionTuning.PATH) as LeccionTuning
	if leccion != null and _content.has_entry(&"npcs", leccion.teacher):
		_add(found, leccion.charts_item, "%s's lesson" % leccion.teacher)
		_add_effects(found, leccion.rewards, "%s's lesson" % leccion.teacher)
	var boxes := load(DominoBoxTable.PATH) as DominoBoxTable
	if not boxes.islands.is_empty() and boxes.loot_picks > 0:
		for k: int in boxes.loot_ids.size():
			var weight: float = boxes.loot_weights[k] if k < boxes.loot_weights.size() else 1.0
			if weight > 0.0:
				_add(found, boxes.loot_ids[k], "domino box")


func _from_routes(found: Dictionary[StringName, String]) -> void:
	for route_id: StringName in _offered_routes:
		var route := _content.get_entry(&"routes", route_id) as RouteData
		if route == null:
			continue
		for item_id: StringName in route.island_finds:
			if route.island_finds[item_id] > 0:
				_add(found, item_id, "route %s find" % route_id)
		if not route.nest_item_id.is_empty() and route.nest_count > 0:
			_add(found, route.nest_item_id, "route %s nest" % route_id)


# la-nevera-a-la-deriva: the floating cooler's keeper hands its set piece's `contents` over sealed in
# the closed cooler; it floats on islands 3 to 5, past the bench islands. el-chapuzon's keeper reads its
# piece's `contents` too (below).
func _from_set_pieces(found: Dictionary[StringName, String]) -> void:
	# el-ahogado: what a chain's ship lays on her shore gives by its choices (the drowned man's letters).
	for chain_id: StringName in _content.list_ids(&"chains"):
		var ship: HullPlanData = (_content.get_entry(&"chains", chain_id) as ChainData).hull
		if ship == null:
			continue
		for piece_id: StringName in ship.shore_pieces:
			for choice: ChoiceData in (_content.get_entry(SetPieceSites.SET_PIECES, piece_id) as SetPieceData).choices:
				_add_effects(found, choice.effects, "set piece %s" % piece_id)
	var cooler: SetPieceData = NeveraDeriva.piece_of(_content)
	if cooler == null:
		return
	for entry: SpawnEntryData in cooler.contents:
		_add_spawn(found, entry, "set piece %s" % cooler.id)
	# la-chalupa: the patrol dinghy's keeper grants its route mid-stay (no island offers it); starting
	# it gives the thief what its start effects give (the patrol's logbook page).
	var dinghy_tuning: ChalupaTuning = ChalupaTuning.standard()
	if dinghy_tuning != null and Chalupa.piece_of(dinghy_tuning, _content) != null and _content.has_entry(&"routes", dinghy_tuning.route_id):
		var dinghy := _content.get_entry(&"routes", dinghy_tuning.route_id) as RouteData
		_add_effects(found, dinghy.on_start_effects, "set piece %s's route" % dinghy_tuning.piece_id)
	# el-domino: the dominoes night's keeper lays its box (the tuning's item) at camp, islands 2 to 5.
	var domino_tuning: DominoTuning = DominoTuning.standard()
	if domino_tuning != null and _content.has_entry(SetPieceSites.SET_PIECES, domino_tuning.piece_id):
		_add(found, domino_tuning.item_id, "set piece %s" % domino_tuning.piece_id)
	# el-chapuzon: the anchored boat's stern holds its piece's contents (a flare, a life vest), the
	# swimmer's theft, islands 2 to 5.
	var stops_tuning: ChapuzonTuning = ChapuzonTuning.standard()
	var stops: SetPieceData = Chapuzon.piece_of(stops_tuning, _content) if stops_tuning != null else null
	if stops != null:
		for entry: SpawnEntryData in stops.contents:
			_add_spawn(found, entry, "set piece %s" % stops.id)
	# la-avioneta: the patrol plane drops its tuning's supplies.
	var plane_tuning: AvionetaTuning = AvionetaTuning.standard()
	if plane_tuning != null and _content.has_entry(SetPieceSites.SET_PIECES, plane_tuning.piece_id):
		for supply: StringName in plane_tuning.supplies:
			_add(found, supply, "set piece %s" % plane_tuning.piece_id)
	# el-fardo: the bale floats past on its piece's crossings (weight 0 in the flotsam table, so only
	# the set piece's own dice put it in a plan), any crossing but the last.
	var bale_tuning: FardoTuning = FardoTuning.standard()
	if bale_tuning != null and CrossingFardo.set_piece_of(bale_tuning, _content) != null and CrossingFardo.piece(CrossingTuning.standard(), bale_tuning) >= 0:
		_add(found, bale_tuning.item_id, "set piece %s" % bale_tuning.piece_id)


func _from_keepsakes(found: Dictionary[StringName, String]) -> void:
	for item_id: StringName in _content.list_ids(ITEMS):
		if _content.get_entry(ITEMS, item_id) is KeepsakeData:
			_add(found, item_id, "keepsake (recuerdos)")


# --- Closure --------------------------------------------------------------------------------------


func _close(found: Dictionary[StringName, String], early: bool) -> void:
	var recipes: Array[RecipeData] = []
	for recipe_id: StringName in _content.list_ids(&"recipes"):
		var recipe := _content.get_entry(&"recipes", recipe_id) as RecipeData
		if recipe != null:
			recipes.append(recipe)
	var food := load(FoodTuning.PATH) as FoodTuning
	# la-nevera: every kind of sealed bundle, the jaba's and each one an item names (the cooler's).
	var kinds: Array[JabaTuning] = [load(JabaTuning.PATH) as JabaTuning]
	for item_id: StringName in _content.list_ids(ITEMS):
		var bundle := _content.get_entry(ITEMS, item_id) as ItemData
		if bundle != null and bundle.bundle_kind != null and not kinds.has(bundle.bundle_kind):
			kinds.append(bundle.bundle_kind)
	var troll := load(TrollTuning.PATH) as TrollTuning
	var pot: CalderoTable = CalderoTable.standard()
	var size: int = -1
	while found.size() != size:
		size = found.size()
		for item_id: StringName in found.keys():
			var item := _content.get_entry(ITEMS, item_id) as ItemData
			if item == null:
				continue
			_add(found, item.remainder_item_id, "%s's remainder" % item_id)
			for use: ItemUseData in item.uses:
				if use != null and _all_items_ok(found, use.conditions):
					_add_effects(found, use.effects, "using %s" % item_id)
			if _built.has(&"tendedero"):
				_add(found, item.dries_into, "%s dried on the rack" % item_id)
			if _built.has(&"fire") or _built.has(&"small_fire"):
				_add(found, item.cooks_into, "%s roasted at a fire" % item_id)
			if item.capabilities.has(DataEnums.Capability.NET_FISH):
				_add(found, food.cast_item_id, "a cast of the %s" % item_id)
				_add(found, food.tangled_id, "the %s thrown" % item_id)
			if item.capabilities.has(DataEnums.Capability.LINE_FISH):
				_add(found, troll.landed_item, "trolled with the %s" % item_id)
			# agua-de-mar: a container in hand in the wading water fills a seawater cup.
			if food.scoop_container_ids.has(item_id):
				_add(found, food.scoop_item_id, "the sea, into the %s" % item_id)
			if item_id == food.tangled_id:
				_add(found, food.untangled_id, "untangled")
			for kind: JabaTuning in kinds:
				if item_id == kind.bundle_item_id:
					_add(found, kind.leaves_item_id, "the %s opened" % item_id)
		for recipe: RecipeData in recipes:
			if (_at_bench(recipe) and not early and not _poi_bench()) or not _missing_for(found, recipe).is_empty() or not _available(recipe):
				continue
			var made: String = "recipe %s" % recipe.id
			if recipe.output_kind == RecipeData.OutputKind.ITEM:
				_add(found, recipe.output_item_id, made)
			elif recipe.output_kind == RecipeData.OutputKind.STRUCTURE:
				_built[recipe.id] = true
			_add(found, recipe.produces_item_id, made + " (it produces)")
			for item_id: StringName in recipe.dismantle_returns:
				_add(found, item_id, made + " (dismantled)")
		if _built.has(&"nasa"):
			for row: NasaRow in food.nasa_rows:
				if row != null and row.count_max > 0 and row.chance > 0.0 and (row.bait_id == &"none" or row.bait_id.is_empty() or found.has(row.bait_id)):
					_add(found, row.catch_id, "the nasa (bait %s)" % row.bait_id)
		for kind: JabaTuning in kinds:
			if _built.has(kind.open_recipe_id):
				_add(found, kind.bundle_item_id, "the %s tied" % kind.open_recipe_id)
		if found.has(pot.pot_item_id):
			_cook(found, pot)


# Every dish a mix of reachable ingredients makes (with repeats, min to max ingredients).
func _cook(found: Dictionary[StringName, String], pot: CalderoTable) -> void:
	var ingredients: Array[StringName] = []
	for item_id: StringName in found:
		if pot.is_ingredient(_content.get_entry(ITEMS, item_id) as ItemData):
			ingredients.append(item_id)
	ingredients.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	var items := func(id: StringName) -> ItemData: return _content.get_entry(ITEMS, id) as ItemData
	var mixes: Array[Array] = [[]]
	for _k: int in pot.max_ingredients:
		var longer: Array[Array] = []
		for mix: Array in mixes:
			var from: int = ingredients.find(mix.back()) if not mix.is_empty() else 0
			for k: int in range(from, ingredients.size()):
				var next: Array = mix.duplicate()
				next.append(ingredients[k])
				longer.append(next)
		mixes = longer
		for mix: Array in mixes:
			if mix.size() >= pot.min_ingredients:
				var ids: Array[StringName] = []
				ids.assign(mix)
				_add(found, pot.dish_for(ids, false, items), "the caldero")


# --- Helpers --------------------------------------------------------------------------------------


func _add(found: Dictionary[StringName, String], item_id: StringName, where: String) -> void:
	if item_id.is_empty() or found.has(item_id) or not _content.has_entry(ITEMS, item_id):
		return
	found[item_id] = where


func _add_spawn(found: Dictionary[StringName, String], entry: SpawnEntryData, where: String) -> void:
	if entry != null and entry.kind == SpawnEntryData.Kind.ITEM and entry.count.y > 0 and entry.chance > 0.0:
		_add(found, entry.ref_id, where)


func _add_effects(found: Dictionary[StringName, String], effects: Array[EffectData], where: String) -> void:
	for effect: EffectData in effects:
		if effect == null:
			continue
		if effect.kind == EffectData.Kind.GIVE_ITEM and effect.count > 0:
			_add(found, effect.ref_id, where)
		elif effect.kind == EffectData.Kind.TEACH_RECIPE:
			_taught[effect.ref_id] = true


# Every GIVE_ITEM and TEACH_RECIPE effect anywhere under a data resource (an NPC's favours, a
# dialogue's choices): the walk follows the stored properties of scripted resources only.
func _walk(found: Dictionary[StringName, String], value: Variant, where: String, seen: Dictionary) -> void:
	if value is EffectData:
		_add_effects(found, [value as EffectData] as Array[EffectData], where)
	if value is Resource:
		var resource := value as Resource
		if resource.get_script() == null or seen.has(resource.get_instance_id()):
			return
		seen[resource.get_instance_id()] = true
		for property: Dictionary in resource.get_property_list():
			if int(property["usage"]) & PROPERTY_USAGE_STORAGE and property["name"] != "script":
				_walk(found, resource.get(property["name"]), where, seen)
	elif value is Array:
		for part: Variant in value:
			_walk(found, part, where, seen)
	elif value is Dictionary:
		for key: Variant in value:
			_walk(found, (value as Dictionary)[key], where, seen)


# The inputs, tags and tools of `recipe` that nothing reachable gives.
func _missing_for(found: Dictionary[StringName, String], recipe: RecipeData) -> PackedStringArray:
	var missing: PackedStringArray = PackedStringArray()
	for item_id: StringName in recipe.inputs:
		if not found.has(item_id):
			missing.append(String(item_id))
	for tag: DataEnums.ItemTag in recipe.input_tags:
		if not _has_tag(found, tag):
			missing.append("an item tagged %d" % tag)
	for capability: DataEnums.Capability in recipe.tools:
		if not _has_capability(found, capability):
			missing.append("a tool with capability %d" % capability)
	if not recipe.ground_in_hand_ids.is_empty():
		var any: bool = false
		for item_id: StringName in recipe.ground_in_hand_ids:
			any = any or found.has(item_id)
		if not any:
			missing.append("one of %s in hand" % [recipe.ground_in_hand_ids])
	if recipe.station == RecipeData.Station.FIRE and not _fire_built():
		missing.append("a lit fire")
	return missing


# Whether anyone can make `recipe` at all: its teacher or maker exists, and a taught-only recipe has
# a teacher somewhere.
func _available(recipe: RecipeData) -> bool:
	if recipe.availability != RecipeData.Availability.KNOWN and not _content.has_entry(&"npcs", recipe.npc_id):
		return false
	for background_id: StringName in recipe.backgrounds:
		if not _content.has_entry(&"backgrounds", background_id):
			return false
	return not recipe.taught_only or _taught.has(recipe.id)


# Whether `recipe` is made at a workbench (Crafter.start: an item, at the WORKBENCH station).
## 2026-12-13 (la-tabla): whether a POI placed in the run brings its own workbench (the rental
## shack on the reef), so bench recipes are made later in the run too, from what is found by then.
func _poi_bench() -> bool:
	for poi_id: StringName in _placed_pois:
		var poi := _content.get_entry(&"pois", poi_id) as PoiData
		if poi != null and poi.features.has(PoiData.Feature.WORKBENCH):
			return true
	return false


func _at_bench(recipe: RecipeData) -> bool:
	return recipe.station == RecipeData.Station.WORKBENCH and recipe.output_kind == RecipeData.OutputKind.ITEM


func _fire_built() -> bool:
	for recipe_id: StringName in _built:
		var recipe := _content.get_entry(&"recipes", recipe_id) as RecipeData
		if recipe != null and recipe.burn_s > 0.0:
			return true
	return false


func _has_tag(found: Dictionary[StringName, String], tag: DataEnums.ItemTag) -> bool:
	for item_id: StringName in found:
		var item := _content.get_entry(ITEMS, item_id) as ItemData
		if item != null and item.tags.has(tag):
			return true
	return false


func _has_capability(found: Dictionary[StringName, String], capability: DataEnums.Capability) -> bool:
	for item_id: StringName in found:
		var item := _content.get_entry(ITEMS, item_id) as ItemData
		if item != null and item.capabilities.has(capability):
			return true
	return false


func _all_items_ok(found: Dictionary[StringName, String], conditions: Array[ConditionData]) -> bool:
	for condition: ConditionData in conditions:
		if not _items_ok(found, condition):
			return false
	return true


# Whether the item side of `condition` can hold: an item asked for is reachable, a tag or a
# capability asked for is on something reachable; ALL_OF and ANY_OF follow their parts. Every other
# kind of condition is not about items and counts as holding.
func _items_ok(found: Dictionary[StringName, String], condition: ConditionData) -> bool:
	if condition == null or condition.negate:
		return true
	match condition.kind:
		ConditionData.Kind.HAS_ITEM:
			return found.has(condition.ref_id)
		ConditionData.Kind.HAS_ITEM_TAG:
			return _has_tag(found, condition.item_tag)
		ConditionData.Kind.HAS_CAPABILITY:
			return _has_capability(found, condition.capability)
		ConditionData.Kind.ALL_OF:
			for part: DataPart in condition.children:
				if part is ConditionData and not _items_ok(found, part as ConditionData):
					return false
			return true
		ConditionData.Kind.ANY_OF:
			for part: DataPart in condition.children:
				if part is ConditionData and _items_ok(found, part as ConditionData):
					return true
			return condition.children.is_empty()
	return true
