extends GutTest
## el-ciclon: the storm key and the hurricane (weather-daynight "Hurricane boss", "Storms rest the
## pressure"; island-generation "Dune key painter", "Storm key contents"; journey "The storm key at
## island 5"; player-movement "The hurricane's wind"; survival-meters "The hurricane's harm";
## crafting-inventory "Digging in by hand", "Tying the raft down"; npcs-dialogue "La familia de
## Bahamas"). Pure lookups and generation: the weather and its tuning, the surge's rings by the storm's
## time, the pressure resting, the weather boss with no body, the painter's bands over six seeds, the
## family's house beyond the surge, the shelter and exposure rules, the hand-dug pit and the tie as
## data, the wreck field's found pages, Rosita's lines and island 5's deal. The 1-player cases through
## the shell are in test_el_ciclon_solo.gd, the networked ones in test_el_ciclon_net.gd.

const T := DataEnums.Terrain
const CHAIN: StringName = &"storm_family"
const INDEX: int = 5
const POIS: Array[StringName] = [&"casa_de_la_familia", &"casuarinas", &"campo_de_restos", &"flotsam_line"]
const SEEDS: Array[int] = [1, 2, 3, 7, 14, 40]
const TEXTBOOK: Array[String] = [" para ", " nada ", " todo ", " todos ", " está ", " estoy ", " estás "]

var catalog: ContentCatalog
var chain: ChainData
var _islands: Dictionary[int, GeneratedIsland] = {}


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData


func after_each() -> void:
	Journey.use(null)


func _island(seed_value: int) -> GeneratedIsland:
	if not _islands.has(seed_value):
		_islands[seed_value] = IslandGenerator.generate(seed_value, INDEX, chain)
	return _islands[seed_value]


func _hurricane() -> WeatherData:
	return catalog.get_entry(&"weather", &"huracan") as WeatherData


# The windward beach as the painter drew it on try `attempt`.
func _windward_beach(seed_value: int, attempt: int) -> Dictionary[Vector2i, bool]:
	var grown: ChainData = IslandGrowth.at_index(chain, INDEX)
	var painted: Dictionary = DuneKeyPainter.paint(grown, IslandSeeds.rng_for(seed_value, INDEX, CHAIN, attempt, &"land"), IslandSeeds.rng_for(seed_value, INDEX, CHAIN, attempt, &"bands"))
	var found: Dictionary[Vector2i, bool] = {}
	var mask: PackedInt32Array = painted["windward_beach"]
	for i: int in mask.size():
		if mask[i] != 0:
			found[(painted["grid"] as IslandGrid).cell_of(i)] = true
	return found


# Chebyshev steps from every land cell of `built` to its nearest water cell (1 beside the water).
static func _to_water(built: IslandLayout) -> Dictionary[Vector2i, int]:
	var found: Dictionary[Vector2i, int] = {}
	var queue: Array[Vector2i] = []
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			if TerrainQuery.is_water(built.terrain.terrain_at(cell)):
				found[cell] = 0
				queue.append(cell)
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		for step: Vector2i in IslandGrid.EIGHT:
			var next: Vector2i = cell + step
			if next.x < 0 or next.y < 0 or next.x >= built.size.x or next.y >= built.size.y or found.has(next):
				continue
			found[next] = found[cell] + 1
			queue.append(next)
	return found


func test_the_hurricane_is_a_scripted_storm_and_its_tuning_loads() -> void:
	var weather := _hurricane()
	assert_not_null(weather, "the catalog lists the hurricane")
	if weather == null:
		return
	assert_true(catalog.list_ids(&"weather").has(&"huracan"))
	assert_eq(weather.trigger, WeatherData.Trigger.SCRIPTED, "never rolled, never from the pressure")
	assert_true(weather.is_storm)
	assert_eq(weather.warning_lead_s, 150.0)
	assert_eq(weather.duration_s, 240.0)
	assert_eq(weather.followed_by_weather_id, &"brisa", "the trade wind after it")
	assert_eq(weather.wind_push, Vector2(-1, 0), "it blows west, a tile a second")
	assert_eq(weather.exposed_damage_per_s, 0.5)
	assert_eq(weather.water_rise_tiles, 3)
	assert_eq(weather.water_rise_s, 120.0)
	assert_eq(weather.fire_extinguish_s, 0.0, "fires go out at once")
	assert_true(weather.patrols_in_port)
	assert_false(weather.floods_island, "the surge takes three rings, never the whole island")
	assert_eq(weather.respawn_trigger, DataEnums.RespawnTrigger.HURRICANE)
	assert_eq(weather.name_es, "Ciclón")
	var tuning := HurricaneTuning.standard()
	assert_eq(tuning.weather_id, &"huracan")
	assert_eq(tuning.surge_fall_s, PackedFloat32Array([180.0, 210.0, 240.0]))
	assert_eq(tuning.tied_damage, 25.0)
	assert_eq(tuning.tied_floor, 5.0)
	assert_eq(tuning.smash_leftovers, {&"driftwood": 2, &"rope": 1} as Dictionary[StringName, int])
	for moment: StringName in [&"warned", &"started", &"passed"]:
		for locale: String in ["es", "en"]:
			assert_false(tuning.line(moment, locale).is_empty(), "%s line in %s" % [moment, locale])
			assert_false(tuning.hint(moment, locale).is_empty(), "%s hint in %s" % [moment, locale])
	assert_eq(tuning.window(120.0, "es"), "Ciclón 2:00")
	assert_eq(tuning.window(119.2, "en"), "Hurricane 2:00", "the countdown rounds up")
	assert_eq(tuning.bar_name("es"), "El ciclón")


func test_the_surge_climbs_three_rings_and_falls_back() -> void:
	var weather := _hurricane()
	var tuning := HurricaneTuning.standard()
	var expected: Dictionary[float, int] = {
		-1.0: 0, 0.0: 0, 39.9: 0, 40.0: 1, 79.9: 1, 80.0: 2, 120.0: 3, 179.9: 3, 180.0: 2, 209.9: 2,
		210.0: 1, 239.9: 1, 240.0: 0, 300.0: 0,
	}
	for elapsed: float in expected:
		assert_eq(tuning.surge_level(weather, elapsed), expected[elapsed], "%.1f s into the storm" % elapsed)
	var squall := catalog.get_entry(&"weather", &"squall") as WeatherData
	assert_eq(tuning.surge_level(squall, 100.0), 0, "a weather that raises no sea")
	assert_eq(tuning.surge_level(null, 100.0), 0)


func test_the_hurricane_rests_the_pressure_and_none_builds_through_it() -> void:
	var sky := WorldSky.from_catalog(catalog)
	sky.start_at(0.0, 8)
	while not sky.weather.forecast:
		sky.advance(0.5)
	assert_gt(sky.weather.pressure.value, 0.0, "the pressure built")
	sky.weather.start_weather(&"huracan")
	assert_false(sky.weather.forecast, "the forecast is off")
	assert_eq(sky.weather.pressure.value, 0.0, "the storm rests the pressure")
	var squalls: int = 0
	var elapsed: float = 0.0
	while elapsed < _hurricane().duration_s - 1.0:
		sky.advance(0.5)
		elapsed += 0.5
		if sky.weather.pending != null or sky.weather.current.id == &"squall":
			squalls += 1
	assert_eq(squalls, 0, "no squall warned or falling through the hurricane")
	assert_eq(sky.weather.pressure.value, 0.0, "and no pressure built under it")
	assert_eq(sky.weather.current.id, &"huracan")


func test_the_boss_is_the_weather_and_has_no_body() -> void:
	var boss := catalog.get_entry(&"creatures", &"el_ciclon") as CreatureData
	assert_not_null(boss)
	if boss == null:
		return
	assert_eq(boss.boss_kind, CreatureData.BossKind.WEATHER)
	assert_eq(boss.boss_weather_id, &"huracan")
	assert_true(boss.spawn_rules.is_empty(), "no spawn rule: no body on any island")
	assert_eq(chain.boss_id, &"el_ciclon")
	assert_eq(HurricaneKeeper.boss_weather(chain), _hurricane(), "the storm key's boss is the hurricane")
	var reef := catalog.get_entry(&"chains", &"reef_traps") as ChainData
	assert_null(HurricaneKeeper.boss_weather(reef), "the reef's boss is the tiger, a body")
	assert_null(HurricaneKeeper.boss_weather(null))
	var tiger := catalog.get_entry(&"creatures", &"el_tigre") as CreatureData
	for rule: CreatureSpawnRuleData in tiger.spawn_rules:
		assert_false(rule.chain_families.has(DataEnums.ChainFamily.STORM), "the tiger never comes to the storm key")
		assert_false(rule.chain_ids.has(CHAIN))


func test_the_chain_is_the_storm_family() -> void:
	assert_not_null(chain)
	if chain == null:
		return
	assert_eq(chain.family, DataEnums.ChainFamily.STORM)
	assert_eq(chain.layout_rule, ChainData.LayoutRule.DUNE_KEY)
	assert_true(chain.terrain_features.has(DataEnums.TerrainFeature.DUNE_RIDGE))
	assert_eq(chain.name_es, "El cayo de la tormenta")
	assert_eq(chain.signature_poi_id, &"casa_de_la_familia")
	for id: StringName in POIS:
		assert_not_null(catalog.get_entry(&"pois", id), "%s loads" % id)
	for id: StringName in [&"casuarinas", &"campo_de_restos", &"flotsam_line"]:
		assert_true(chain.guaranteed_poi_ids.has(id), "%s is on every storm key" % id)
	var routes: Array[StringName] = []
	for entry: ChainRouteEntryData in chain.routes:
		routes.append(entry.route_id)
		if entry.route_id == &"raft" or entry.route_id == &"tarp_sail":
			assert_true(entry.guaranteed, "%s always" % entry.route_id)
	assert_true(routes.has(&"raft") and routes.has(&"tarp_sail"))
	var house := catalog.get_entry(&"pois", &"casa_de_la_familia") as PoiData
	assert_true(house.stands, "the house stands at its anchor")
	assert_eq(house.shade_tiles, 1, "a roofed room of three by three")
	assert_gte(house.anchor_min_water_tiles, 5, "every roofed cell beyond the surge")
	assert_true(house.features.has(PoiData.Feature.STORM_SHELTER))
	var field := catalog.get_entry(&"pois", &"campo_de_restos") as PoiData
	for entry: SpawnEntryData in field.loot:
		assert_eq(entry.respawn, DataEnums.RespawnTrigger.HURRICANE, "%s comes back when the storm passes" % entry.ref_id)
		assert_eq(entry.respawn_multiplier, 3.0, "at three times its count")


func test_the_painter_makes_a_long_key_with_a_dune_behind_the_windward_beach() -> void:
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = _island(seed_value)
		assert_false(island.fallback, "seed %d generates without the fallback" % seed_value)
		var built: IslandLayout = island.built
		var to_water: Dictionary[Vector2i, int] = _to_water(built)
		var counts: Dictionary[int, int] = {}
		for cell: Vector2i in to_water:
			var kind: int = built.terrain.terrain_at(cell)
			counts[kind] = counts.get(kind, 0) + 1
			if kind == T.DUNE:
				assert_gte(to_water[cell], DuneKeyPainter.MIN_DUNE_WATER, "seed %d: dune %s is beyond the surge" % [seed_value, cell])
		assert_gt(counts.get(T.DUNE, 0), 0, "seed %d has a dune" % seed_value)
		assert_gt(counts.get(T.SCRUB, 0), 0, "and scrub")
		assert_gt(counts.get(T.BEACH, 0), 0, "and beach")
		assert_eq(counts.get(T.ROCK, 0), 0, "no rock on a sand key")
		# The windward (east) coast: the three land cells nearest the sea on a row are beach.
		var rows: int = 0
		var beached: int = 0
		for y: int in built.size.y:
			var east: int = -1
			for x: int in range(built.size.x - 1, -1, -1):
				if not TerrainQuery.is_water(built.terrain.terrain_at(Vector2i(x, y))):
					east = x
					break
			if east < 3 or TerrainQuery.is_water(built.terrain.terrain_at(Vector2i(east - 3, y))):
				continue
			rows += 1
			var all_beach: bool = true
			for dx: int in 3:
				all_beach = all_beach and built.terrain.terrain_at(Vector2i(east - dx, y)) == T.BEACH
			if all_beach:
				beached += 1
		assert_gt(rows, 30, "seed %d: a long key" % seed_value)
		assert_gte(float(beached) / float(maxi(rows, 1)), 0.85, "seed %d: the windward shore is a wide beach" % seed_value)
		assert_gt(built.size.y, built.size.x, "taller than wide")


func test_every_storm_key_holds_the_house_the_grove_and_the_wreck_field() -> void:
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = _island(seed_value)
		var built: IslandLayout = island.built
		var ids: Array[StringName] = []
		var anchors: Dictionary[StringName, Vector2i] = {}
		for poi: Dictionary in island.pois:
			ids.append(poi["id"])
			anchors[poi["id"]] = poi["anchor"]
		for id: StringName in POIS:
			assert_true(ids.has(id), "seed %d holds %s" % [seed_value, id])
		assert_false(ids.has(&"balsa_vacia"), "no empty raft: it needs rock")
		if not anchors.has(&"casa_de_la_familia"):
			continue
		var to_water: Dictionary[Vector2i, int] = _to_water(built)
		var house: Vector2i = anchors[&"casa_de_la_familia"]
		assert_true(built.poi_cells.has(&"casa_de_la_familia"), "seed %d: the house stands" % seed_value)
		assert_gte(to_water.get(house, 0), 5, "seed %d: the house stands back from the water" % seed_value)
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				var cell: Vector2i = house + Vector2i(dx, dy)
				assert_true(built.terrain.is_sheltered(cell), "seed %d: %s is under the roof" % [seed_value, cell])
				assert_gt(to_water.get(cell, 0), 3, "seed %d: the surge never reaches %s" % [seed_value, cell])
		assert_eq(built.terrain.terrain_at(anchors[&"campo_de_restos"]), T.BEACH, "seed %d: the wreck field lies on the beach" % seed_value)
		# la-otra-mitad: on the one the wind blows onto, and so does the key's own driftwood.
		var windward: Dictionary[Vector2i, bool] = _windward_beach(seed_value, island.attempts - 1)
		assert_true(windward.has(anchors[&"campo_de_restos"]), "seed %d: to windward" % seed_value)
		var wood: int = 0
		for pickup: Dictionary in built.pickups:
			if pickup["item_id"] == &"driftwood" and pickup["group"] == &"beach":
				wood += 1
				assert_true(windward.has(pickup["cell"]), "seed %d: driftwood at %s" % [seed_value, pickup["cell"]])
		assert_eq(wood, 6, "seed %d" % seed_value)


func test_a_roof_or_a_dry_pit_shelters_from_the_wind_and_the_harm() -> void:
	var ground := GridTerrain.new()
	ground.fill_rect(Rect2i(0, 0, 10, 10), T.SCRUB)
	ground.set_shaded(Rect2i(1, 1, 3, 3))
	var roof := Vector2i(2, 2)
	var pit := Vector2i(6, 6)
	var open := Vector2i(8, 2)
	ground.shade_by_structure(pit, true)
	var climate := ClimateState.new()
	climate.wind_push = Vector2(-1, 0)
	climate.exposed_damage_per_s = 0.5
	assert_true(ground.is_sheltered(roof), "a roofed cell")
	assert_true(ground.is_sheltered(pit), "a dry pit")
	assert_false(ground.is_sheltered(open), "the open ground")
	assert_eq(StormExposure.push(climate, ground, open, true), Vector2(-1, 0), "the open ground is pushed west")
	assert_eq(StormExposure.harm_per_s(climate, ground, open, true), 0.5, "and harmed")
	for cell: Vector2i in [roof, pit]:
		assert_eq(StormExposure.push(climate, ground, cell, true), Vector2.ZERO, "%s: no push under shelter" % cell)
		assert_eq(StormExposure.harm_per_s(climate, ground, cell, true), 0.0, "%s: no harm under shelter" % cell)
	assert_eq(StormExposure.push(climate, ground, open, false), Vector2.ZERO, "a body not out in it (down, taken, at sea)")
	assert_eq(StormExposure.harm_per_s(climate, ground, open, false), 0.0)
	ground.set_cell(pit, T.SHALLOWS)
	assert_false(ground.is_sheltered(pit), "a pit the sea has reached shelters no one")
	assert_eq(StormExposure.harm_per_s(climate, ground, pit, true), 0.5)
	var calm := ClimateState.new()
	assert_eq(StormExposure.push(calm, ground, open, true), Vector2.ZERO, "every other weather reads zero")
	assert_eq(StormExposure.harm_per_s(calm, ground, open, true), 0.0)
	assert_eq(DeathCause.HURRICANE, &"hurricane")
	assert_eq(DeathCause.label(DeathCause.HURRICANE, catalog), "el ciclón")


func test_the_hand_dug_pit_is_offered_only_while_the_hurricane_is_warned_or_blowing() -> void:
	var recipe := catalog.get_entry(&"recipes", &"hueco_a_mano") as RecipeData
	assert_not_null(recipe)
	if recipe == null:
		return
	assert_true(recipe.ground_craft)
	assert_true(recipe.ground_bare_hands, "with nothing in hand")
	assert_true(recipe.tools.is_empty() and recipe.inputs.is_empty(), "no tool, nothing spent but energy")
	assert_eq(recipe.time_s, 12.0)
	assert_eq(recipe.ground_energy, 10.0)
	assert_eq(recipe.placement_terrain, [T.BEACH, T.DUNE] as Array[DataEnums.Terrain])
	assert_eq(recipe.only_in_weather, [&"huracan"] as Array[StringName])
	assert_eq(recipe.output_kind, RecipeData.OutputKind.STRUCTURE)
	var scene := load(BuildSite.STRUCTURE_PATH % recipe.id) as PackedScene
	assert_not_null(scene, "it makes a pit")
	if scene != null:
		var pit := scene.instantiate()
		assert_true(pit is Hueco, "the shovel's pit: its shade, its hiding and its stash")
		pit.free()
	var climate := ClimateState.new()
	climate.weather_id = &"calm"
	assert_false(recipe.offered_in(climate), "not on a calm day")
	climate.pending_weather_id = &"huracan"
	assert_true(recipe.offered_in(climate), "while it is warned")
	climate.pending_weather_id = &""
	climate.weather_id = &"huracan"
	assert_true(recipe.offered_in(climate), "while it blows")
	climate.weather_id = &"brisa"
	assert_false(recipe.offered_in(climate), "not once it has passed")
	assert_false(recipe.offered_in(null))
	var shovel := catalog.get_entry(&"recipes", &"hueco") as RecipeData
	assert_true(shovel.offered_in(climate), "a recipe that names no weather is offered in any")


func test_the_tie_is_a_raft_job_of_two_ropes() -> void:
	var recipe := catalog.get_entry(&"recipes", &"raft_amarrar") as RecipeData
	assert_not_null(recipe)
	if recipe == null:
		return
	assert_eq(recipe.output_kind, RecipeData.OutputKind.VESSEL_TIE)
	assert_eq(RecipeData.OutputKind.VESSEL_TIE, 5, "appended: every saved kind keeps its number")
	assert_eq(recipe.inputs, {&"rope": 2} as Dictionary[StringName, int])
	assert_eq(recipe.time_s, 3.0)
	assert_true(Raft.is_job_recipe(recipe), "worked at the raft like a mend")
	assert_true(CraftList.offers_on_raft(recipe))
	assert_eq(recipe.name_es, "Amarrar la balsa")


func test_the_wreck_field_lays_the_empty_rafts_pages() -> void:
	var table := load("res://resources/found_pages.tres") as FoundPageTable
	var on_field: Dictionary[StringName, FoundPage] = {}
	var elsewhere: Dictionary[StringName, int] = {}
	for page: FoundPage in table.pages:
		if page.poi_id == &"campo_de_restos":
			on_field[page.item_id] = page
		else:
			elsewhere[page.item_id] = elsewhere.get(page.item_id, 0) + 1
	assert_eq(on_field.keys().size(), 3, "three pages lie on the wreck field")
	for item_id: StringName in [&"receta_calafateo", &"foto_del_hijo", &"reloj_del_tio"]:
		assert_true(on_field.has(item_id), "%s on the wreck field" % item_id)
		assert_gte(elsewhere.get(item_id, 0), 1, "%s keeps its reef row" % item_id)
	assert_eq(on_field[&"foto_del_hijo"].from_island, 4)
	assert_eq(on_field[&"reloj_del_tio"].while_flag, &"companion_yunior_alive", "the watch only while Yunior travels")


func test_rosita_stands_at_the_house_and_her_lines_read_right() -> void:
	var rosita := catalog.get_entry(&"npcs", &"rosita") as NpcData
	assert_not_null(rosita, "Rosita loads")
	if rosita == null:
		return
	assert_eq(rosita.spawn_rules.size(), 1)
	assert_eq(rosita.spawn_rules[0].chain_ids, [CHAIN] as Array[StringName], "on the storm key only")
	assert_eq(rosita.spawn_rules[0].poi_id, &"casa_de_la_familia", "at the family's house")
	assert_not_null(NpcLookData.of(&"rosita"), "a look of her own")
	var talk := catalog.get_entry(&"dialogue", rosita.dialogue_id) as DialogueData
	assert_not_null(talk, "with her talk")
	if talk == null:
		return
	var digits := RegEx.create_from_string("[0-9]")
	# el-bote-amarrado (2026-12-15): her talk's variants by the family's boat (loose, tied, lost) share
	# her other lines, as Ramón's and Yunior's variants share theirs; a line id still has one text.
	var seen: Dictionary[StringName, DialogueLineData] = {}
	var gated: Dictionary[StringName, int] = {}
	for state: DialogueStateData in talk.states:
		if not state.conditions.is_empty():
			gated[state.state] = gated.get(state.state, 0) + 1
		for line: DialogueLineData in state.lines:
			if seen.has(line.id):
				assert_eq(seen[line.id], line, "%s is one line, wherever it stands" % line.id)
				continue
			seen[line.id] = line
			assert_false(line.text_es.strip_edges().is_empty(), "%s has Spanish" % line.id)
			assert_false(line.text_en.strip_edges().is_empty(), "%s has English" % line.id)
			for text: String in [line.text_es, line.text_en]:
				assert_null(digits.search(text), "%s holds no digits" % line.id)
				assert_lte(ScenePanel.wrap_count(text), NpcTalkPanel.MAX_LINES, "%s fits the panel: %s" % [line.id, text])
			var spoken: String = " %s " % line.text_es.to_lower()
			for word: String in TEXTBOOK:
				assert_false(spoken.contains(word), "%s speaks Cuban, not textbook: '%s'" % [line.id, word.strip_edges()])
	# el-bote-amarrado: and with the family's boat tied (greet), loose, tied or lost (chat).
	# Re-pinned 2026-12-15 (la-cama): six chat states, the sixth her invitation to stay once anyone of
	# the run has slept a whole day in her bed.
	# Re-pinned 2026-12-22 (te-conozco): a fourth greeting, for a player she met in another run.
	# Re-pinned 2026-12-22 (otra-vez-tu): a second way to greet them, and one with the family's boat already tied.
	assert_eq(gated.get(&"greet", 0), 6, "her greeting during and after the storm, once the boat is tied, and for a known face")
	assert_eq(gated.get(&"chat", 0), 6, "and her talk, by the storm, the boat and the bed")
	var warned: String = ""
	for state: DialogueStateData in talk.states:
		if state.state == &"greet" and state.conditions.is_empty():
			for line: DialogueLineData in state.lines:
				warned += line.text_es.to_lower() + " "
	assert_true(warned.contains("ciclón"), "before it: the storm is coming")
	assert_true(warned.contains("casa") and warned.contains("duna"), "where to shelter: her house or the dune")
	assert_true(warned.contains("amarra"), "and to tie the raft down")


func test_island_5_deals_the_reef_and_the_storm_key() -> void:
	assert_true(Journey.holds(INDEX, &"reef_traps"))
	assert_true(Journey.holds(INDEX, CHAIN))
	assert_eq(Journey.offers(INDEX, 0)[0], &"reef_traps", "seed 0 deals the reef first")
	var offered: int = 0
	var first: int = 0
	for seed_value: int in range(0, 301):
		var offers: Array[StringName] = Journey.offers(INDEX, seed_value)
		if offers.has(CHAIN):
			offered += 1
		if offers[0] == CHAIN:
			first += 1
	assert_gte(offered, 151, "the storm key is dealt in at least half")
	assert_gte(first, 75, "and first in at least a quarter")
	assert_eq(Journey.island_id(6), &"final_sandbar", "island 6 stays the final bar")
	for index: int in [1, 2, 3, 4, 6]:
		assert_false(Journey.holds(index, CHAIN), "island %d never deals the storm key" % index)
