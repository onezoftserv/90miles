extends GutTest
## el-escondite: El Chino's hideout on the mangrove key (island-generation "The mangrove's hideout",
## "Mangrove maze contents"; npcs-dialogue "El Chino hides in the mangrove's roots", "A rule that
## stands its NPC in the roots", "El Chino's greeting in the roots", "El Chino waits crouched";
## content-data "The chain family condition"). Pure: the hideout stands on island 3 of both of the
## key's looks on run seeds 1 to 10, inland in the roots with a can and a jug beside it that never
## come back, placed last so that nothing the key had moves (island-generation "A POI placed last");
## El Chino keeps his coast cay lot rule and gains the roots beside the hideout, where a rule naming
## the roots stands him and a rule naming no terrain never does; he waits crouched while his portrait
## stands; his greeting on a mangrove opens with a line of its own; and the chain family condition
## reads the island keeper, false with none.
## The 1-player cases through the shell are in test_el_escondite_solo.gd, a host and a client in
## test_el_escondite_net.gd.

const T := DataEnums.Terrain
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const CHAIN: StringName = &"mangrove_maze"
const COAST: StringName = &"coast_cay"
const HIDEOUT: StringName = &"escondite"
const CHINO: StringName = &"el_chino"
const RIO: StringName = &"rio"
const INDEX: int = 3
const SEEDS: int = 10
## The key's looks: the standard (no variant) and the river mouth.
const LOOKS: Array[StringName] = [&"", RIO]
const STASH: Array[StringName] = [&"canned_food", &"plastic_jug"]
const NET: StringName = &"red_fantasma"
const TURTLE: StringName = &"turtle"

var catalog: ContentCatalog
var chain: ChainData
# "<look>:<seed>" -> island 3 of the key in that look for that run seed.
var _islands: Dictionary[String, GeneratedIsland] = {}


## A stand-in for the island keeper: what ConditionCheck asks it by method.
class StandInKeeper extends Node:
	var family: int = -1

	func chain_family() -> int:
		return family


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData


func after_each() -> void:
	ChainVariants.unpin_all()
	NetManager.leave()


# Island 3 of the key in `look` (&"" the standard, RIO the river mouth) for run seed `seed_value`.
func _island(look: StringName, seed_value: int) -> GeneratedIsland:
	var key: String = "%s:%d" % [look, seed_value]
	if not _islands.has(key):
		_islands[key] = IslandGenerator.generate(seed_value, INDEX, chain, catalog, Callable(), _variant(look))
	return _islands[key]


func _variant(look: StringName) -> ChainVariantData:
	return chain.variant(look) if not look.is_empty() else null


static func _named(look: StringName, seed_value: int) -> String:
	return "%s seed %d" % ["standard" if look.is_empty() else String(look), seed_value]


# The placed record ({id, anchor, centre}) of POI `poi_id`, or {}.
static func _placed(island: GeneratedIsland, poi_id: StringName) -> Dictionary:
	for poi: Dictionary in island.pois:
		if poi["id"] == poi_id:
			return poi
	return {}


# Chebyshev cells from `cell` to the nearest water (the sea, a channel, a pond), or `limit` + 1.
static func _to_water(built: IslandLayout, cell: Vector2i, limit: int) -> int:
	for ring: int in range(1, limit + 1):
		for dy: int in range(-ring, ring + 1):
			for dx: int in range(-ring, ring + 1):
				if maxi(absi(dx), absi(dy)) == ring and TerrainQuery.is_water(built.terrain.terrain_at(cell + Vector2i(dx, dy))):
					return ring
	return limit + 1


# The generator's walk (half-tiles, the roots at half speed) from the first landing cell to `cell`.
static func _walk_to(built: IslandLayout, cell: Vector2i) -> int:
	var grid := IslandGrid.new(built.size.x, built.size.y)
	var walk: PackedInt32Array = grid.chamfer_walk(grid.walk_costs(ReefSamples.terrain_of(built)), built.landing_cells()[0])
	return walk[grid.index_of(cell)]


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


# --- the hideout -------------------------------------------------------------------------------

func test_the_hideout_is_content() -> void:
	var poi := catalog.get_entry(&"pois", HIDEOUT) as PoiData
	assert_not_null(poi, "escondite.tres loads")
	assert_not_null(chain)
	if poi == null or chain == null:
		return
	assert_eq(poi.category, PoiData.Category.NPC_CAMP)
	assert_eq(poi.placement, DataEnums.Placement.INTERIOR, "inland")
	assert_eq(Array(poi.anchor_terrain), [T.MANGROVE], "anchored in the roots")
	assert_eq(poi.min_distance_tiles, 12)
	assert_true(poi.stands, "the lean-to stands")
	assert_true(poi.placed_last, "placed after the key's other POIs and its starters")
	assert_eq(poi.rows_behind, 0, "one row tall: nothing hides behind it")
	assert_true(poi.features.has(PoiData.Feature.HIDING_SPOT) and poi.features.has(PoiData.Feature.PATROL_SAFE))
	var stash: Array[StringName] = []
	for row: SpawnEntryData in poi.loot:
		stash.append(row.ref_id)
		assert_true(row.laid_last, "%s is laid last" % row.ref_id)
		assert_eq(row.count, Vector2i(1, 1), "one %s" % row.ref_id)
		assert_eq(row.within_tiles, 1, "%s within a tile" % row.ref_id)
		assert_eq(Array(row.on_terrain), [T.MANGROVE], "%s on the roots" % row.ref_id)
		assert_eq(row.respawn, DataEnums.RespawnTrigger.NEVER, "%s never comes back" % row.ref_id)
		assert_eq(row.group, HIDEOUT)
		assert_not_null(catalog.get_entry(&"items", row.ref_id), "%s loads" % row.ref_id)
	assert_eq(stash, STASH, "a can of carne rusa and a plastic jug")
	assert_eq(chain.guaranteed_poi_ids[-1], HIDEOUT, "last of the key's POIs")
	assert_eq(chain.poi_count, Vector2i(6, 6), "six POIs")
	assert_eq(chain.poi_walk_s.get(HIDEOUT, Vector2.ZERO), Vector2(10, 40), "10-40 s from the landing")
	var river := ChainVariants.generating(chain, chain.variant(RIO))
	assert_eq(river.guaranteed_poi_ids[-1], HIDEOUT, "the river mouth keeps it, last")
	assert_eq(river.poi_count, Vector2i(6, 6))
	var look: DecorLook = DecorArtData.standard().look_for(HIDEOUT, T.MANGROVE)
	assert_not_null(look, "the lean-to is drawn")
	if look != null:
		assert_true(look.upright, "it sorts with the people")
		assert_eq(look.offset, Vector2(0, 8))
		assert_eq(look.texture.get_size(), Vector2(56, 36), "a tarp a person sits under (a-la-medida)")


func test_every_mangrove_holds_the_hideout_inland_with_its_stash() -> void:
	var band: Vector2i = PoiPlacer.walk_band(chain.poi_walk_s[HIDEOUT])
	for look: StringName in LOOKS:
		for seed_value: int in range(1, SEEDS + 1):
			var named: String = _named(look, seed_value)
			var island := _island(look, seed_value)
			assert_false(island.fallback, "%s: generated, not the fallback" % named)
			assert_eq(island.pois.size(), 6, "%s: six POIs" % named)
			var placed: Dictionary = _placed(island, HIDEOUT)
			assert_false(placed.is_empty(), "%s: the hideout" % named)
			if placed.is_empty():
				continue
			var built: IslandLayout = island.built
			var anchor: Vector2i = placed["anchor"]
			assert_eq(built.terrain.terrain_at(anchor), T.MANGROVE, "%s: in the roots" % named)
			var shore: int = island.report["shore_width"]
			assert_gt(_to_water(built, anchor, shore + 1), shore, "%s: farther from water than the shore is wide" % named)
			assert_between(_walk_to(built, placed["centre"]), band.x, band.y, "%s: its centre in its band" % named)
			assert_eq(island.layout.poi_cells.get(HIDEOUT, Vector2i(-1, -1)), anchor, "%s: written in the text" % named)
			for other: Dictionary in island.pois:
				if other["id"] != HIDEOUT:
					assert_gte(((other["anchor"] as Vector2i) - anchor).length_squared(), 144, "%s: 12 tiles from %s" % [named, other["id"]])
			for route_id: StringName in island.layout.route_starts:
				assert_gte((island.layout.route_starts[route_id] - anchor).length_squared(), 144, "%s: 12 tiles from the %s starter" % [named, route_id])
			var decor: StringName = &""
			for entry: Dictionary in built.decor:
				if entry["cell"] == anchor:
					decor = entry["decor_id"]
			assert_eq(decor, HIDEOUT, "%s: the lean-to stands on its anchor" % named)
			var found: Array[StringName] = []
			for pickup: Dictionary in built.pickups:
				assert_ne(pickup["cell"], anchor, "%s: nothing lies under the tarp" % named)
				if pickup["group"] != HIDEOUT:
					continue
				found.append(pickup["item_id"])
				assert_eq(_chebyshev(pickup["cell"], anchor), 1, "%s: %s beside the tarp" % [named, pickup["item_id"]])
				assert_eq(built.terrain.terrain_at(pickup["cell"]), T.MANGROVE, "%s: on the roots" % named)
				assert_eq(pickup["count"], 1)
				assert_eq(pickup["respawn"], DataEnums.RespawnTrigger.NEVER, "%s: laid once" % named)
			found.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
			assert_eq(found, STASH, "%s: the can and the jug" % named)


func test_nothing_the_key_had_moves() -> void:
	# The key without the hideout, as it was before this change. The hideout is placed last, after the
	# starters, so on an island accepted on the same attempt every POI, starter, route and pick-up
	# the key had stays where it was (the first build placed it with the other POIs, and a starter's
	# own distance from it moved the skiff on most seeds).
	var bare := chain.duplicate() as ChainData
	var kept: Array[StringName] = []
	for id: StringName in chain.guaranteed_poi_ids:
		if id != HIDEOUT:
			kept.append(id)
	bare.guaranteed_poi_ids = kept
	bare.poi_count = Vector2i(5, 5)
	var compared: int = 0
	for look: StringName in LOOKS:
		for seed_value: int in range(1, SEEDS + 1):
			var named: String = _named(look, seed_value)
			var island := _island(look, seed_value)
			var without := IslandGenerator.generate(seed_value, INDEX, bare, catalog, Callable(), _variant(look))
			assert_false(without.fallback, named)
			assert_eq(without.pois.size(), 5, "%s: five POIs without it" % named)
			if island.attempts != without.attempts:
				continue
			compared += 1
			for poi: Dictionary in without.pois:
				assert_eq(_placed(island, poi["id"]).get("anchor"), poi["anchor"], "%s: %s where it was" % [named, poi["id"]])
			assert_eq(island.layout.route_starts, without.layout.route_starts, "%s: the skiff and every starter where they were" % named)
			assert_eq(island.layout.route_ids, without.layout.route_ids, "%s: the same routes" % named)
			assert_eq(_others(island), _others(without), "%s: every other pick-up where it was" % named)
	assert_gt(compared, SEEDS, "most islands are accepted on the same attempt (%d of %d)" % [compared, SEEDS * LOOKS.size()])


# island-generation "A POI placed last": on a painted island, the hideout draws nothing with the
# other POIs and is counted among them; it stands after the starters, at least its 12 tiles from
# Vieja's net (a starter laid first).
func test_placed_last_it_waits_for_the_starters() -> void:
	var placer := _hand_placer(T.MANGROVE)
	var pois_rng := RandomNumberGenerator.new()
	pois_rng.seed = 7
	var state: int = pois_rng.state
	placer._place_pois(pois_rng, false)
	assert_eq(pois_rng.state, state, "no draw for it with the other POIs")
	assert_true(placer.pois.is_empty(), "not placed with them")
	assert_eq(placer.failures, PackedStringArray(), "but counted: one POI of one")
	var starters_rng := RandomNumberGenerator.new()
	starters_rng.seed = 7
	placer.place_starters(starters_rng)
	assert_true(placer.starters.has(TURTLE), "Vieja's net stands first")
	placer.place_last_pois(pois_rng)
	assert_eq(placer.failures, PackedStringArray())
	var placed: Dictionary = placer.placed_poi(HIDEOUT)
	assert_false(placed.is_empty(), "then the hideout")
	if placed.is_empty() or not placer.starters.has(TURTLE):
		return
	var net: Vector2i = placer.starters[TURTLE]["anchor"]
	assert_gte(((placed["anchor"] as Vector2i) - net).length_squared(), 144, "12 tiles from the net")


# island-generation "A POI placed last": with no roots inland the hideout fits nowhere once the
# starters stand, and the attempt fails, so the island is drawn again.
func test_placed_last_it_fails_the_attempt_where_it_fits_nowhere() -> void:
	var placer := _hand_placer(T.SCRUB)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	placer._place_pois(rng, false)
	assert_eq(placer.failures, PackedStringArray(), "counted, not tried yet")
	placer.place_starters(rng)
	placer.place_last_pois(rng)
	assert_eq(placer.failures, PackedStringArray(["poi escondite: fits nowhere"]))
	assert_true(placer.pois.is_empty())


# A placer over a painted 40x24 island (beach in the west, rock in the east, `inland` within) for a
# chain of the hideout alone (one POI, any walk) offering the raft and the turtle with Vieja's net,
# landed on the west beach, every step before the POIs done.
func _hand_placer(inland: int) -> PoiPlacer:
	var grid := IslandGrid.new(40, 24)
	var land: PackedInt32Array = grid.filled(0)
	for y: int in range(5, 19):
		for x: int in range(5, 35):
			land[grid.index_of(Vector2i(x, y))] = 1
	var water: PackedInt32Array = grid.filled(0)
	for i: int in land.size():
		water[i] = 1 - land[i]
	var to_water: PackedInt32Array = grid.chebyshev_from(water)
	var to_land: PackedInt32Array = grid.chebyshev_from(land)
	var terrain: PackedInt32Array = grid.filled(T.DEEP)
	for i: int in terrain.size():
		if land[i] == 0:
			terrain[i] = T.SHALLOWS if to_land[i] <= 2 else T.DEEP
		elif to_water[i] <= 2:
			terrain[i] = T.ROCK if grid.cell_of(i).x >= 20 else T.BEACH
		else:
			terrain[i] = inland
	var painted: Dictionary = {"grid": grid, "terrain": terrain, "to_water": to_water, "lee_coast": grid.filled(0), "shore_width": 2}
	var hand := ChainData.new()
	hand.id = &"hand_key"
	hand.guaranteed_poi_ids = [HIDEOUT] as Array[StringName]
	hand.poi_count = Vector2i(1, 1)
	hand.poi_walk_s = {HIDEOUT: Vector2(0.0, 100.0)} as Dictionary[StringName, Vector2]
	var raft := ChainRouteEntryData.new()
	raft.route_id = &"raft"
	raft.guaranteed = true
	var turtle := ChainRouteEntryData.new()
	turtle.route_id = TURTLE
	turtle.starter_poi_id = NET
	hand.routes = [raft, turtle] as Array[ChainRouteEntryData]
	var placer := PoiPlacer.new(hand, catalog, painted)
	var landing: Array[Vector2i] = [Vector2i(5, 12)]
	placer.landing = landing
	placer.walk = placer.grid.chamfer_walk(placer.walkable, landing[0])
	placer.routes = [&"raft", TURTLE] as Array[StringName]
	return placer


# Each pick-up of `island` but the stash: [cell, item, count], in laying order.
static func _others(island: GeneratedIsland) -> Array:
	var kept: Array = []
	for spec: Dictionary in island.built.pickups:
		if spec["group"] != HIDEOUT:
			kept.append([spec["cell"], spec["item_id"], spec["count"]])
	return kept


# --- El Chino in the roots ---------------------------------------------------------------------

func test_he_keeps_his_lot_rule_and_gains_the_hideout() -> void:
	var npc := catalog.get_entry(&"npcs", CHINO) as NpcData
	assert_not_null(npc)
	if npc == null:
		return
	assert_eq(npc.spawn_rules.size(), 2)
	var coast: NpcSpawnRuleData = npc.spawn_rules[0]
	var hideout: NpcSpawnRuleData = npc.spawn_rules[1]
	assert_same(CompanionLot.lot_rule(npc), coast, "the lot still places him by the coast cay's rule")
	assert_true(CompanionLot.counts(npc), "he counts toward the run's three")
	assert_eq(Array(hideout.chain_ids), [CHAIN], "the mangrove key, either look")
	assert_eq(hideout.poi_id, HIDEOUT, "beside the hideout")
	assert_eq(Array(hideout.stand_terrains), [T.MANGROVE], "in the roots")
	assert_eq(hideout.min_island, 1)
	assert_eq(hideout.max_island, 0, "wherever the key comes")
	assert_eq(npc.max_per_run, 1, "he stands once a run")
	assert_same(NpcPlacement.rule_for(npc, COAST, 2), coast, "the coast cay at island 2")
	for index: int in [3, 4]:
		assert_same(NpcPlacement.rule_for(npc, CHAIN, index), hideout, "the mangrove key at island %d" % index)
	assert_null(NpcPlacement.rule_for(npc, &"reef_traps", 3), "not on a reef")
	assert_true(npc.description_es.contains("manigua del cayo de la costa") and npc.description_es.contains("raíces del manglar"), "found in either place")
	assert_true(npc.description_en.contains("brush of the coast cay") and npc.description_en.contains("mangrove's roots"))


func test_only_a_rule_naming_the_roots_stands_its_npc_in_them() -> void:
	assert_false(NpcPlacement.stands_on(T.MANGROVE), "no terrain named: never the roots")
	assert_true(NpcPlacement.stands_on(T.HAMMOCK), "dry ground")
	assert_true(NpcPlacement.stands_on(T.MANGROVE, [T.MANGROVE] as Array[DataEnums.Terrain]), "the roots, named")
	assert_false(NpcPlacement.stands_on(T.HAMMOCK, [T.MANGROVE] as Array[DataEnums.Terrain]), "only what is named")
	assert_true(NpcPlacement.stands_on(T.SCRUB, [T.SCRUB] as Array[DataEnums.Terrain]), "the scrub, as before")
	assert_false(NpcPlacement.stands_on(T.SHALLOWS, [T.SHALLOWS] as Array[DataEnums.Terrain]), "never the water")
	for look: StringName in LOOKS:
		for seed_value: int in range(1, SEEDS + 1):
			var named: String = _named(look, seed_value)
			var island := _island(look, seed_value)
			var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, HIDEOUT)
			if anchor == NpcPlacement.NO_CELL:
				continue
			var built: IslandLayout = island.built
			var hiding: Vector2i = NpcPlacement.cell_for(built, anchor, [] as Array[Vector2i], [T.MANGROVE] as Array[DataEnums.Terrain])
			assert_eq(built.terrain.terrain_at(hiding), T.MANGROVE, "%s: the roots, named" % named)
			assert_eq(_chebyshev(hiding, anchor), 1, "%s: one cell from the tarp" % named)
			var dry: Vector2i = NpcPlacement.cell_for(built, anchor, [] as Array[Vector2i], [] as Array[DataEnums.Terrain])
			assert_ne(dry, NpcPlacement.NO_CELL, named)
			assert_true(NpcPlacement.DRY.has(built.terrain.terrain_at(dry)), "%s: no terrain named, dry ground" % named)
			assert_eq(NpcPlacement.cell_for(built, anchor, [] as Array[Vector2i], [T.SCRUB] as Array[DataEnums.Terrain]), NpcPlacement.NO_CELL, "%s: no scrub on the key" % named)


func test_he_waits_crouched_and_his_portrait_stands() -> void:
	var look := NpcLookData.of(CHINO)
	assert_not_null(look)
	if look == null:
		return
	assert_eq(look.waits_in, &"crouch_down")
	var still: Texture2D = NpcLookData.waiting_frame_of(CHINO)
	var standing: Texture2D = NpcLookData.frame_of(CHINO)
	assert_not_null(still)
	assert_not_null(standing)
	if still == null or standing == null:
		return
	assert_same(still, NpcLookData.pose_frame_of(CHINO, &"crouch_down"), "his crouch frame, recoloured")
	assert_ne(still.get_image().get_data(), standing.get_image().get_data(), "crouched, not standing")
	var npc := catalog.get_entry(&"npcs", CHINO) as NpcData
	assert_same(NpcBody.portrait_of(npc), standing, "the talk panel shows him standing")
	for other: StringName in [&"papo", &"dayana", &"ramon"]:
		assert_same(NpcLookData.waiting_frame_of(other), NpcLookData.frame_of(other), "%s waits standing" % other)
	assert_null(NpcLookData.waiting_frame_of(&"nobody_here"), "no look, no frame")


func test_his_greeting_in_the_roots_and_place_neutral_words() -> void:
	var talk := catalog.get_entry(&"dialogue", &"el_chino_talk") as DialogueData
	assert_not_null(talk)
	if talk == null:
		return
	var plain: DialogueStateData = null
	var roots: DialogueStateData = null
	for state: DialogueStateData in talk.states:
		if state.state != &"greet":
			continue
		if state.conditions.is_empty():
			plain = state
		elif state.conditions.size() == 1 and state.conditions[0].kind == ConditionData.Kind.CHAIN_FAMILY_IS:
			roots = state
	assert_not_null(plain, "his plain greeting")
	assert_not_null(roots, "his greeting in the roots")
	if plain == null or roots == null:
		return
	assert_eq(roots.priority, 1, "it wins where it holds")
	assert_eq(roots.conditions.size(), 1)
	var where: ConditionData = roots.conditions[0]
	assert_eq(where.kind, ConditionData.Kind.CHAIN_FAMILY_IS)
	assert_eq(where.chain_family, DataEnums.ChainFamily.MANGROVE)
	assert_false(where.negate)
	assert_eq(roots.lines[0].id, &"el_chino_greet_roots_1")
	assert_eq(roots.lines[0].speaker_id, CHINO)
	assert_true(roots.lines[0].text_es.contains("raíces") and roots.lines[0].text_en.contains("roots"), "it speaks of the roots")
	assert_eq(plain.lines[0].id, &"el_chino_greet_1", "elsewhere his greeting opens as before")
	assert_eq(roots.lines.slice(1), plain.lines.slice(1), "the rest of his greeting unchanged")
	var libreta := catalog.get_entry(&"dialogue", &"el_chino_libreta") as DialogueData
	for state: DialogueStateData in libreta.states:
		for line: DialogueLineData in state.lines:
			assert_false(line.text_es.contains("manigua") or line.text_es.contains("cayo"), "%s names no place" % line.id)
			assert_false(line.text_en.contains("brush") or line.text_en.contains("cay"), "%s names no place" % line.id)


# --- the chain family condition ------------------------------------------------------------------

func test_the_chain_family_condition_reads_the_island_keeper() -> void:
	NetManager.start_solo()
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	var mangrove := ConditionData.new()
	mangrove.kind = ConditionData.Kind.CHAIN_FAMILY_IS
	mangrove.chain_family = DataEnums.ChainFamily.MANGROVE
	var coast := mangrove.duplicate() as ConditionData
	coast.chain_family = DataEnums.ChainFamily.COAST
	var bare := Node.new()
	assert_eq(ConditionCheck.chain_family_of(bare), -1, "outside any session: no island")
	bare.free()
	assert_eq(ConditionCheck.chain_family_of(null), -1)
	assert_eq(ConditionCheck.chain_family_of(me), -1, "no keeper: no island known")
	assert_false(ConditionCheck.holds(mangrove, me), "so no family holds")
	var stand_in := StandInKeeper.new()
	stand_in.family = DataEnums.ChainFamily.MANGROVE
	session.add_child(stand_in)
	assert_eq(ConditionCheck.chain_family_of(me), DataEnums.ChainFamily.MANGROVE)
	assert_true(ConditionCheck.holds(mangrove, me), "on the mangrove key")
	assert_false(ConditionCheck.holds(coast, me), "not the coast")
	stand_in.family = DataEnums.ChainFamily.COAST
	assert_true(ConditionCheck.holds(coast, me), "on the coast cay")
	coast.negate = true
	assert_false(ConditionCheck.holds(coast, me), "negate inverts it")
