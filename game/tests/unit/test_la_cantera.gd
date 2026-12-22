extends GutTest
## la-cantera: the rocky key's quarry, the pure rules (island-generation "A chain variant's own
## generation", "The quarry", "The quarry's flooded pit"; creatures-ai "The scorpion under the stone";
## ui-shell "A hidden creature is seen once it shows"). The rocky key lists the quarry; a variant
## that names a signature generates it in the colony's place on a copy of the chain, and a standard
## rocky key is the island it always was; the quarry's pit is a fitting of 20 cups that runs dry for
## good, the lighthouse well stays endless and the cave keeps its stack; the scorpion hides as a stone,
## stings 15 health and 30 energy through sandals and crouching, comes out for 15 s after a sting or a
## blow and breaks on the second fist; its posts stand round the quarry and move no other rule's; the
## album and the libreta count it only once it shows (a solo shell with no travel). The 1-player run
## through the shell is in test_la_cantera_solo.gd, the networked one in test_la_cantera_net.gd.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const T := DataEnums.Terrain
const CHAIN: StringName = &"rock_colony"
const QUARRY: StringName = &"cantera"
const COLONY: StringName = &"colonia_de_aves"
const SCORPION: StringName = &"alacran"
const RAIN: StringName = &"rain_cup"
const INDEX: int = 4
## Run seeds whose rocky key at island 4 draws the quarry, and the standard (ChainVariants.pick on the
## shipped weights; the tests below check them).
const QUARRY_SEED: int = 6
const STANDARD_SEED: int = 1
## The seeds the generation cases walk.
const SEEDS: Array[int] = [1, 2, 3, 7, 14, 40]

var catalog: ContentCatalog
var chain: ChainData
var settings_path: String = UserTmp.path("test_la_cantera_settings.cfg")
var _quarries: Dictionary[int, GeneratedIsland] = {}


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The rocky key at island 4 for `seed_value` with the quarry pinned (kept for the file's cases).
func _quarry(seed_value: int) -> GeneratedIsland:
	if not _quarries.has(seed_value):
		ChainVariants.pin(CHAIN, QUARRY)
		_quarries[seed_value] = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		ChainVariants.unpin_all()
	return _quarries[seed_value]


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


static func _clear(body: PlayerBody) -> void:
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)


# --- the variant ---------------------------------------------------------------------------------

func test_the_rocky_key_lists_the_quarry() -> void:
	assert_not_null(chain, "the chain loads")
	if chain == null:
		return
	assert_eq(chain.variant_weight, 1.0, "the standard keeps weight 1")
	assert_eq(chain.variants.size(), 1, "one variant")
	var quarry: ChainVariantData = chain.variant(QUARRY)
	assert_not_null(quarry, "the quarry is listed")
	if quarry == null:
		return
	assert_almost_eq(quarry.weight, 0.5, 0.0001)
	assert_eq(quarry.name_es, "La cantera")
	assert_eq(quarry.name_en, "The quarry")
	assert_false(quarry.description_es.is_empty() or quarry.description_en.is_empty(), "its own lore")
	assert_eq(quarry.signature_poi_id, QUARRY, "the quarry in the colony's place")
	assert_eq(quarry.poi_walk_s.get(QUARRY, Vector2.ZERO), Vector2(6, 30), "the colony's walk band")
	assert_true(quarry.changes_generation())
	assert_eq(quarry.absent_npc_ids, [] as Array[StringName], "El Loco stays")
	assert_eq(quarry.broken_poi_ids, [] as Array[StringName], "nothing is broken")
	var lighthouse := catalog.get_entry(&"chains", &"lighthouse_caridad") as ChainData
	assert_false(lighthouse.variant(&"apagado").changes_generation(), "the dark lighthouse generates its standard")
	assert_eq(ContentValidator.validate(catalog), PackedStringArray(), "every name it gives is known")


func test_the_landing_line_is_cuban_speech_in_both_languages() -> void:
	var quarry: ChainVariantData = chain.variant(QUARRY)
	assert_eq(quarry.landing_line("es"), "Bloques cortaos... Esto fue una cantera. Allá pa'l {rumbo} tiene que haber agua.")
	assert_eq(quarry.landing_line("en"), "Cut blocks... This was a quarry. There's got to be water, off to the {rumbo}.")
	var digits := RegEx.create_from_string("[0-9]")
	for line: String in [quarry.landing_line_es, quarry.landing_line_en, quarry.description_es, quarry.description_en]:
		assert_null(digits.search(line), "no digits: %s" % line)
	assert_string_contains(quarry.landing_line_es, "cortaos", "spoken contractions")
	assert_string_contains(quarry.description_es, "pa' ", "and in its lore")


func test_the_quarry_draws_about_one_rocky_key_in_three() -> void:
	var drawn: int = 0
	for seed_value: int in range(1, 401):
		var picked: ChainVariantData = ChainVariants.pick(chain, INDEX, seed_value)
		if picked != null:
			assert_eq(picked.id, QUARRY)
			drawn += 1
	assert_between(drawn, 100, 168, "the quarry on 25%% to 42%% of 400 runs (%d)" % drawn)
	assert_eq(ChainVariants.pick(chain, INDEX, QUARRY_SEED), chain.variant(QUARRY), "seed %d draws the quarry" % QUARRY_SEED)
	assert_null(ChainVariants.pick(chain, INDEX, STANDARD_SEED), "seed %d draws the standard" % STANDARD_SEED)
	for index: int in range(1, 7):
		assert_null(ChainVariants.pick(chain, index, 0), "seed 0, island %d: as drawn" % index)


func test_generating_reads_a_copy_with_the_variants_signature() -> void:
	var quarry: ChainVariantData = chain.variant(QUARRY)
	var made: ChainData = ChainVariants.generating(chain, quarry)
	assert_ne(made, chain, "a copy")
	assert_eq(made.id, CHAIN, "with the chain's id")
	assert_eq(made.signature_poi_id, QUARRY)
	assert_eq(made.poi_walk_s.get(QUARRY, Vector2.ZERO), Vector2(6, 30), "the variant's band")
	assert_eq(made.poi_walk_s[&"pocetas"], chain.poi_walk_s[&"pocetas"], "and the chain's others")
	assert_eq(made.guaranteed_poi_ids, chain.guaranteed_poi_ids, "the same guaranteed POIs")
	assert_eq(chain.signature_poi_id, COLONY, "the chain itself is untouched")
	assert_false(chain.poi_walk_s.has(QUARRY), "its bands too")
	assert_eq(ChainVariants.generating(chain, null), chain, "the standard: the chain itself")
	var lighthouse := catalog.get_entry(&"chains", &"lighthouse_caridad") as ChainData
	assert_eq(ChainVariants.generating(lighthouse, lighthouse.variant(&"apagado")), lighthouse, "no signature: the chain itself")
	assert_eq(ChainVariants.generating(null, quarry), null)


func test_the_quarry_stands_where_the_colony_would() -> void:
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = _quarry(seed_value)
		var layout: IslandLayoutData = island.layout
		assert_false(island.fallback, "seed %d: generated, not the fallback" % seed_value)
		assert_eq(ChainVariants.variant_id(layout), QUARRY, "seed %d: the quarry" % seed_value)
		assert_eq(IslandSource.source_id(layout), CHAIN, "seed %d: it keeps its chain id" % seed_value)
		assert_eq(layout.name_es, "La cantera")
		assert_true(layout.poi_cells.has(QUARRY), "seed %d: the quarry stands" % seed_value)
		assert_false(layout.poi_cells.has(COLONY), "seed %d: no bird colony" % seed_value)
		for id: StringName in [&"cueva_de_la_radio", &"mojon", &"pocetas"]:
			assert_true(layout.poi_cells.has(id), "seed %d: %s stays" % [seed_value, id])
		if not layout.poi_cells.has(QUARRY):
			continue
		var pit: Vector2i = layout.poi_cells[QUARRY]
		assert_eq(island.built.terrain.terrain_at(pit), T.ROCK, "seed %d: on the rock" % seed_value)
		for pickup: Dictionary in island.built.pickups:
			assert_ne(pickup["item_id"], &"bird_eggs", "seed %d: no eggs are laid" % seed_value)
			if pickup["item_id"] == RAIN:
				assert_gt(_chebyshev(pickup["cell"], pit), 1, "seed %d: no stack lies on the pit" % seed_value)


func test_the_quarry_line_and_the_poi_read_back_with_the_same_hash() -> void:
	var island: GeneratedIsland = _quarry(QUARRY_SEED)
	var text: String = IslandLayoutWriter.write(island.layout)
	assert_string_contains(text, "\nchain %s\nvariant %s\n" % [CHAIN, QUARRY], "the variant line after the chain")
	assert_eq(text.sha256_text(), island.island_hash, "the hash is the text's")
	var parsed: IslandLayoutData = IslandLayoutWriter.parse(text, catalog)
	assert_not_null(parsed, "the text reads")
	if parsed == null:
		return
	assert_eq(ChainVariants.variant_id(parsed), QUARRY)
	assert_eq(parsed.poi_cells.get(QUARRY, Vector2i(-1, -1)), island.layout.poi_cells[QUARRY], "the quarry where it stood")
	assert_eq(IslandLayoutWriter.write(parsed), text, "the same text, so the same hash")


func test_a_standard_rocky_key_is_the_island_it_was() -> void:
	ChainVariants.pin(CHAIN, &"")
	for seed_value: int in range(1, 41):
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		var plain: GeneratedIsland = ParajeDresser.generated(IslandGenerator.generate(seed_value, INDEX, chain, catalog), chain.parajes, seed_value, INDEX, catalog)
		assert_eq(island.island_hash, plain.island_hash, "seed %d: the same text as with no variant" % seed_value)
		assert_true(island.layout.poi_cells.has(COLONY), "seed %d: the colony stands" % seed_value)
	var lighthouse := catalog.get_entry(&"chains", &"lighthouse_caridad") as ChainData
	var dark: ChainVariantData = lighthouse.variant(&"apagado")
	for seed_value: int in range(1, 11):
		var as_dark: GeneratedIsland = IslandGenerator.generate(seed_value, INDEX, lighthouse, catalog, Callable(), dark)
		var as_drawn: GeneratedIsland = IslandGenerator.generate(seed_value, INDEX, lighthouse, catalog)
		assert_eq(as_dark.island_hash, as_drawn.island_hash, "seed %d: the dark lighthouse is generated as the lit one" % seed_value)


# --- the pit -------------------------------------------------------------------------------------

func test_the_water_drawn_at_a_fitting_is_the_well_and_the_quarry() -> void:
	var drawn: Array[StringName] = []
	for id: StringName in catalog.list_ids(&"pois"):
		var poi := catalog.get_entry(&"pois", id) as PoiData
		if poi.is_drawn_water():
			drawn.append(id)
	drawn.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	# el-hotel: any standing POI with water is drawn at its fitting (the resort's pool, endless).
	assert_eq(drawn, [QUARRY, &"lighthouse_well", &"piscina"] as Array[StringName], "a time per cup, or water that stands")
	var quarry := catalog.get_entry(&"pois", QUARRY) as PoiData
	assert_eq(quarry.water_item_id, RAIN, "rain gathered over the years")
	assert_eq(quarry.water_capacity_cups, 20)
	assert_eq(quarry.seconds_per_cup, 0.0, "no wait")
	assert_eq(quarry.water_refill, PoiData.WaterRefill.NONE, "no squall fills it")
	assert_true(quarry.stands)
	assert_true(PoiFittings.is_well(quarry))
	assert_true(quarry.fitting_frames.has_animation(Well.LOOK_DRY), "its own dry look")
	var cave := catalog.get_entry(&"pois", &"limestone_cave") as PoiData
	assert_false(cave.is_drawn_water(), "the cave's two cups lie as a stack")
	assert_false(PoiFittings.is_well(cave))


func test_the_cave_still_lays_its_stack() -> void:
	var cave := catalog.get_entry(&"pois", &"limestone_cave") as PoiData
	var reef := catalog.get_entry(&"chains", &"reef_traps") as ChainData
	var caves: int = 0
	for seed_value: int in range(1, 7):
		var island: GeneratedIsland = IslandGenerator.generate(seed_value, 2, reef, catalog)
		var anchor := Vector2i(-1, -1)
		for placed: Dictionary in island.pois:
			if placed["id"] == &"limestone_cave":
				anchor = placed["anchor"]
		if anchor.x < 0:
			continue
		caves += 1
		var cups: int = 0
		for pickup: Dictionary in island.built.pickups:
			if pickup["item_id"] == cave.water_item_id and pickup["cell"] == anchor:
				cups += int(pickup["count"])
		assert_eq(cups, cave.water_capacity_cups, "seed %d: the cave's stack at its anchor" % seed_value)
	assert_gt(caves, 0, "a reef with the cave")


# A pit of `poi_id` set up with no session, as the host keeps it.
func _pit(poi_id: StringName) -> Well:
	var well: Well = autofree(Well.new())
	well.setup(null, catalog.get_entry(&"pois", poi_id) as PoiData)
	return well


func test_the_pit_gives_twenty_cups_then_is_dry_for_good() -> void:
	var rig := CreatureRig.make(self)
	var body := rig.player(Vector2i(3, 10))
	_clear(body)
	var pit := _pit(QUARRY)
	assert_eq(pit.capacity, 20)
	assert_eq(pit.cups_left, 20)
	assert_eq(pit.look(), Well.LOOK_UP)
	assert_eq(pit.prompt_id_for(body), Well.PROMPT_DRAW)
	assert_eq(pit.hold_time_for(body), Well.HOLD_S, "a 1 s hold a cup")
	assert_eq(pit.prompt_target(body, "es"), "de la cantera")
	for cup: int in 20:
		pit.interacted.emit(body)
		assert_eq(body.inventory.count_id(RAIN), 1, "cup %d taken" % (cup + 1))
		_clear(body)
		if cup < 19:
			assert_true(pit.bucket_up, "no wait between cups")
	assert_eq(pit.drawn, 20)
	assert_eq(pit.cups_left, 0)
	assert_true(pit.is_dry(), "dry after the 20th")
	assert_eq(pit.look(), Well.LOOK_DRY)
	assert_eq(pit.prompt_id_for(body), Well.PROMPT_DRY)
	assert_eq(pit.hold_time_for(body), 0.0, "a press does nothing")
	assert_eq(pit.prompt_target(body, "es"), "en la cantera")
	var verb: String = HudText.load_default().prompt_verb(Well.PROMPT_DRY, "es")
	assert_eq(verb, "Ya no queda agua")
	pit.interacted.emit(body)
	pit.advance(600.0)
	assert_eq(body.inventory.count_id(RAIN), 0, "nothing more, ever")
	assert_true(pit.is_dry(), "nothing fills it again")


func test_a_full_inventory_takes_nothing_and_the_cup_stays() -> void:
	var rig := CreatureRig.make(self)
	var body := rig.player(Vector2i(3, 10))
	_clear(body)
	while body.inventory.add(&"driftwood", 1) > 0:
		pass
	assert_ne(body.inventory.room_for(RAIN), Inventory.Room.ROOM_OK, "no room for a cup")
	var pit := _pit(QUARRY)
	pit.interacted.emit(body)
	assert_eq(body.inventory.count_id(RAIN), 0)
	assert_eq(pit.cups_left, 20, "the cup stays in the pit")
	assert_eq(pit.drawn, 0)


func test_the_lighthouse_well_is_unchanged() -> void:
	var rig := CreatureRig.make(self)
	var body := rig.player(Vector2i(3, 10))
	_clear(body)
	var well := _pit(&"lighthouse_well")
	assert_eq(well.capacity, 0, "endless")
	assert_eq(well.frames(), Well.ART, "its own frames")
	assert_eq(well.prompt_target(body, "es"), "", "the prompt's own label")
	for cup: int in 30:
		well.interacted.emit(body)
		_clear(body)
		assert_false(well.bucket_up, "the bucket goes down")
		assert_almost_eq(well.wait_s, 20.0, 0.001, "20 s a cup")
		well.advance(20.0)
		assert_true(well.bucket_up, "and comes up")
	assert_eq(well.drawn, 30)
	assert_false(well.is_dry(), "never dry")


# --- the scorpion --------------------------------------------------------------------------------

func test_the_scorpions_numbers_are_data() -> void:
	var data := catalog.get_entry(&"creatures", SCORPION) as CreatureData
	assert_not_null(data)
	if data == null:
		return
	assert_eq(data.behavior, CreatureData.Behavior.STATIC_HAZARD)
	assert_eq(data.visibility, CreatureData.Visibility.HIDDEN, "it hides")
	assert_eq(data.disposition, CreatureData.Disposition.DEFENSIVE, "no companion warns of a stone")
	assert_eq(data.speed_tiles_s, 0.0, "it never moves")
	assert_eq(data.health, 10, "a sneak fist's 9 brings it out, the second breaks it")
	assert_eq(data.damage, 15.0)
	assert_almost_eq(data.attack_range_tiles, 0.55, 0.0001)
	assert_eq(data.retreat_time_s, 15.0, "out 15 s")
	assert_eq(data.counters.size(), 0, "no counter: sandals and crouching do not help")
	assert_eq(data.spawn_rules.size(), 0, "it stands only at its posts")
	assert_eq(data.contact_effects.size(), 1)
	if data.contact_effects.size() == 1:
		var sting: EffectData = data.contact_effects[0]
		assert_eq(sting.kind, EffectData.Kind.METER_ADD)
		assert_eq(sting.meter, DataEnums.Meter.ENERGY)
		assert_eq(sting.amount, -30.0)
	assert_eq(CreatureArt.frames_problems(data), PackedStringArray())
	assert_true(data.sprite_frames.has_animation(&"idle"), "a loose stone")
	assert_true(data.sprite_frames.has_animation(&"bristle"), "out with its tail up")
	assert_lt(data.sight_line_es.length(), 70)
	var row: Apunte = ApuntesTable.standard().row_for(SCORPION)
	assert_not_null(row, "its note")
	if row != null:
		assert_eq(row.away_states, [&"SET"] as Array[StringName], "not there to watch while it hides")
		assert_eq(row.aware_states, [] as Array[StringName])


func test_hidden_until_it_stings_then_out_fifteen_seconds() -> void:
	var rig := CreatureRig.make(self)
	var scorpion := rig.creature(SCORPION, Vector2i(3, 10))
	var brain := scorpion.brain as StaticHazard
	var body := rig.player(Vector2i(3, 14))
	rig.run(1.0)
	assert_eq(brain.state_name(), &"SET")
	assert_false(brain.shows(scorpion), "a stone")
	var health: float = body.meters.health
	var energy: float = body.meters.energy
	body.global_position = scorpion.position
	rig.run(0.1)
	assert_eq(brain.pricks, 1, "stung")
	assert_almost_eq(body.meters.health, health - 15.0, 0.001, "15 damage")
	assert_almost_eq(body.meters.energy, energy - 30.0, 0.001, "and 30 energy")
	assert_false(body.meters.has_status(DataEnums.Status.BLEEDING), "a sting, not spines")
	assert_eq(brain.state_name(), &"BRISTLE")
	assert_true(brain.shows(scorpion), "out")
	rig.run(14.5)
	assert_eq(brain.pricks, 1, "not the same player again while it is out")
	body.global_position = CreatureRig.center(Vector2i(3, 14))
	rig.run(1.0)
	assert_eq(brain.state_name(), &"SET", "back under its stone after 15 s")
	assert_false(brain.shows(scorpion))
	body.global_position = scorpion.position
	rig.run(0.1)
	assert_eq(brain.pricks, 2, "and it stings again whoever steps on it")


func test_sandals_and_crouching_do_not_stop_the_sting() -> void:
	var rig := CreatureRig.make(self)
	var scorpion := rig.creature(SCORPION, Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 14))
	_clear(body)
	body.inventory.add(&"sandals", 1)
	var slot: int = -1
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"sandals":
			slot = index
	assert_true(Equipo.toggle(body.inventory, slot), "sandals on")
	body.movement_state = MovementStep.Move.CROUCH
	body.global_position = scorpion.position
	rig.run(0.1)
	var brain := scorpion.brain as StaticHazard
	assert_eq(brain.pricks, 1, "the ankle and the hand")
	assert_eq(brain.negated, 0)


func test_a_blow_that_leaves_it_alive_brings_it_out_and_the_second_breaks_it() -> void:
	var rig := CreatureRig.make(self)
	var scorpion := rig.creature(SCORPION, Vector2i(3, 10))
	var brain := scorpion.brain as StaticHazard
	var body := rig.player(Vector2i(3, 12))
	_clear(body)
	assert_false(brain.shows(scorpion))
	var pelea := Pelea.new()
	var fist: float = pelea.damage_for(body, null, scorpion)
	assert_eq(fist, pelea.tuning.fist_damage * pelea.tuning.sneak_mult, "it chases nobody: a sneak blow")
	assert_lt(fist, float(scorpion.data.health), "a fist leaves it alive")
	var knife := GameState.content.get_entry(&"items", &"knife") as ItemData
	assert_gte(pelea.damage_for(body, knife, scorpion), float(scorpion.data.health), "a blade breaks it at once")
	assert_false(scorpion.struck(fist, body), "a fist leaves it alive")
	assert_eq(brain.state_name(), &"BRISTLE", "out from under its stone")
	assert_eq(scorpion.state_id, brain.state, "the synced state follows")
	assert_true(brain.shows(scorpion))
	assert_almost_eq(brain.bristle_left_s(), 15.0, 0.001)
	assert_eq(brain.pricks, 0, "the blow stings nobody")
	rig.run(15.1)
	assert_eq(brain.state_name(), &"SET", "hidden again")
	assert_true(scorpion.struck(pelea.damage_for(body, null, scorpion), body), "the second fist breaks it")


func test_the_other_creatures_still_show_and_the_urchins_shrug_off_a_blow() -> void:
	var rig := CreatureRig.make(self)
	var urchins := rig.creature(&"erizos", Vector2i(7, 10))
	var body := rig.player(Vector2i(3, 12))
	assert_false(urchins.struck(1.0, body))
	assert_eq(urchins.brain.state_name(), &"SET", "struck, the urchins do nothing")
	assert_true(urchins.brain.shows(urchins))
	for id: StringName in catalog.list_ids(&"creatures"):
		var data := catalog.get_entry(&"creatures", id) as CreatureData
		var brain := CreatureBrain.for_behavior(data.behavior)
		if brain == null or id == SCORPION:
			continue
		var made: Creature = autofree(Creature.make(data))
		assert_true(made.brain == null or made.brain.shows(made), "%s shows" % id)


func test_the_scorpions_stand_round_the_quarry_and_move_no_other_post() -> void:
	var table: CreaturePostTable = CreaturePostTable.standard()
	var at: int = -1
	for k: int in table.rules.size():
		if table.rules[k].creature_id == SCORPION:
			at = k
	assert_gt(at, -1, "the scorpions' rule")
	# la-jauria re-pin (2026-12-14): the resort's feral dogs are appended after the iguanas.
	var later_ids: Array[StringName] = []
	for later: CreaturePostRule in table.rules.slice(at + 1):
		later_ids.append(later.creature_id)
	# la-desembocadura re-pin (2026-12-14): the river mouth's bull sharks are appended after the dogs,
	# and el-hoyo-azul's lionfish (2026-12-15) after them, and las-gaviotas' garden gulls (2026-12-15)
	# after those.
	# los-bobos-de-la-boya re-pin (2026-12-22): then the buoy's boobies.
	assert_eq(later_ids, [&"iguana", &"perro_jibaro", &"tiburon_toro", &"pez_leon", &"seagull", &"rata", &"pajaro_bobo"] as Array[StringName], "only rules appended after it (la-iguana, la-jauria, la-desembocadura, el-hoyo-azul, las-gaviotas, los-ratones), so no older rule's roll moves")
	var before := CreaturePostTable.new()
	before.rules = table.rules.slice(0, at)
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = _quarry(seed_value)
		var built: IslandLayout = island.built
		var pit: Vector2i = island.layout.poi_cells[QUARRY]
		var posts: Array[Dictionary] = CreaturePosts.pick(built, table, INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], CHAIN)
		var others: Array[Dictionary] = CreaturePosts.pick(built, before, INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], CHAIN)
		var stings: Array[Dictionary] = []
		for post: Dictionary in posts:
			if post["id"] == SCORPION:
				stings.append(post)
			elif post["id"] == &"gull_colony":
				var ground: int = built.terrain.terrain_at(post["cell"])
				assert_false([T.ROCK, T.CLIFF].has(ground), "seed %d: no gulls roost on the rock without the colony (a beach colony may nest)" % seed_value)
		assert_eq(posts.slice(0, others.size()), others, "seed %d: the other rules roll the same" % seed_value)
		assert_between(stings.size(), 4, 6, "seed %d: four to six scorpions" % seed_value)
		var origin: Vector2i = built.solo_spawn if built.solo_spawn.x >= 0 else built.landing_cells()[0]
		var walked: Dictionary[Vector2i, int] = built.walk_distances_from(origin)
		for k: int in stings.size():
			var cell: Vector2i = stings[k]["cell"]
			assert_eq(built.terrain.terrain_at(cell), T.ROCK, "seed %d: on the rock" % seed_value)
			assert_lte(_chebyshev(cell, pit), 5, "seed %d: round the quarry" % seed_value)
			assert_gte(walked.get(cell, 0), 4, "seed %d: 4 tiles walked from the landing" % seed_value)
			for j: int in k:
				assert_gt(_chebyshev(cell, stings[j]["cell"]), 1, "seed %d: clear of one another" % seed_value)
	for seed_value: int in range(1, 21):
		var reef := IslandGenerator.generate(seed_value, 3, catalog.get_entry(&"chains", &"reef_traps") as ChainData, catalog)
		var all: Array[Dictionary] = CreaturePosts.pick(reef.built, table, 3, CreaturePosts.stream(seed_value, reef.layout.id), [], &"reef_traps")
		var older: Array[Dictionary] = CreaturePosts.pick(reef.built, before, 3, CreaturePosts.stream(seed_value, reef.layout.id), [], &"reef_traps")
		assert_eq(all, older, "seed %d: a reef's posts are the same" % seed_value)


# --- seen once it shows (solo, no travel) --------------------------------------------------------

func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.body(1).auto_advance = false
	shell.island.with_creatures = false
	return shell


func test_solo_a_stone_is_not_a_scorpion_until_it_comes_out() -> void:
	WeatherManager.stop()
	var shell := _shell()
	var player: PlayerBody = shell.session.body(1)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var album := AlbumKeeper.of(shell.session)
	var notes := ApuntesKeeper.of(shell.session)
	album.set_process(false)
	notes.set_process(false)
	album.perfil.album_seen = PackedStringArray()
	album.step(AlbumKeeper.GAP_S + AlbumKeeper.LOOK_S)
	album.said.clear()
	var data := catalog.get_entry(&"creatures", SCORPION) as CreatureData
	var scorpion := shell.session.spawn_creature(data, shell.session.to_local(player.global_position) + Vector2(48.0, 0.0))
	scorpion.set_physics_process(false)
	player.velocity = Vector2.ZERO
	for look: int in 80:
		album.step(AlbumKeeper.LOOK_S)
	notes.step(20.0)
	assert_eq(album.said, [] as Array[String], "a stone says nothing")
	assert_false(album.perfil.has_seen(SCORPION), "and is not kept")
	assert_false(notes.apuntes.has(SCORPION), "nor written")
	# It comes out (a blow or a sting on the host; every peer reads its synced state).
	scorpion.state_id = scorpion.brain.names().find(&"BRISTLE")
	assert_true(scorpion.brain.shows(scorpion), "out")
	album.step(AlbumKeeper.LOOK_S)
	assert_eq(album.said, [data.sight_line_es] as Array[String], "its line, once it shows")
	assert_true(album.perfil.has_seen(SCORPION))
	notes.step(9.0)
	assert_false(notes.apuntes.has(SCORPION), "nine seconds")
	notes.step(1.0)
	assert_true(notes.apuntes.has(SCORPION), "ten seconds watched while it is out")
	album.step(AlbumKeeper.LOOK_S + AlbumKeeper.GAP_S)
	assert_eq(album.said.size(), 1, "said once")
