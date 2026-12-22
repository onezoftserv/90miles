extends GutTest
## el-apagon (island-generation "The resort's generator", "El apagón"; crafting-inventory "A fixed
## light"; content-data "Generator data"), with exactly 1 player, offline: the generator and the apagón
## as data and the content check's reports; the generator stood at the resort's shed, the start that
## pours a whole jug in (none without one), the stop that keeps the fuel, the fuel burning by day too and
## running out; its light on the hotel's floor at night only, which keeps the dogs and the crabs off 5
## tiles and a player in it sheltered; the apagón's roll, the cut when a dog of the pack sets out or at
## midnight, the fix and never a second cut that stay. The keeper of lights and the generator are
## stepped by hand, so the times are exact. Through the game shell (the lines read, Papo's fix): in
## test_el_apagon_solo.gd; host and client: test_el_apagon_net.gd.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const CHAIN: StringName = &"storm_family"
const HOTEL: StringName = &"hotel"
const SHELL: StringName = &"hotel_a_medio_hacer"
const SHED: StringName = &"planta_electrica"
const PIECE: StringName = &"el_apagon"
const FUEL: StringName = &"bidon"
const DOG: StringName = &"perro_jibaro"
const T := DataEnums.Terrain
const NIGHT := DataEnums.DayPhase.NIGHT
const DAY := DataEnums.DayPhase.DAY
const INDEX: int = 5
const HOTEL_SEED: int = 2
const TILE: float = 16.0
const STEP_S: float = 0.1
## Seconds after dawn: early in the night (it starts at 420 s), and midnight (120 s into it).
const NIGHTFALL_S: float = 430.0
const MIDNIGHT_S: float = 540.0

var catalog: ContentCatalog
var chain: ChainData
var session: CoopSession
var me: PlayerBody
var keeper: LightKeeper
var _hotel_island: GeneratedIsland = null


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()


func _shed() -> PoiData:
	return catalog.get_entry(&"pois", SHED) as PoiData


# The storm key at island 5 of HOTEL_SEED with the hotel pinned (kept for the file's cases).
func _hotel() -> GeneratedIsland:
	if _hotel_island == null:
		ChainVariants.pin(CHAIN, HOTEL)
		_hotel_island = IslandSource.reef_island(chain, INDEX, HOTEL_SEED, catalog)
		ChainVariants.unpin_all()
	return _hotel_island


# A solo session with the resort's fittings stood in it, the lone player's bag empty and their input
# off, every fitting's frames and the keeper's off (the test steps them); the generator.
func _furnished() -> Generator:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	keeper = LightKeeper.of(session)
	keeper.set_physics_process(false)
	keeper.phase_override = NIGHT
	var found: Generator = null
	for node: Node in PoiFittings.furnish(session, _hotel().built, catalog, [], INDEX):
		node.set_physics_process(false)
		if node is Generator:
			found = node as Generator
	if found != null:
		me.global_position = found.global_position
	return found


# The generator started with a full jug poured in.
func _started(generator: Generator) -> void:
	me.inventory.add(FUEL, 1)
	generator.use(me)


func _fixed_spots() -> Array[LightSpot]:
	var found: Array[LightSpot] = []
	for spot: LightSpot in LightSpot.all(session):
		if spot.source == LightSpot.Source.FIXED:
			found.append(spot)
	return found


func _anchor() -> Vector2:
	return IslandLayout.cell_center(_hotel().built.poi_cells[SHELL])


# A feral dog in the session's world, its frames off, hunting the lone player (stalking them).
func _hunting_dog() -> Creature:
	var dog := Creature.make(catalog.get_entry(&"creatures", DOG) as CreatureData)
	dog.position = me.position + Vector2(8.0 * TILE, 0.0)
	dog.nest = dog.position
	session.entities.add_child(dog)
	dog.set_physics_process(false)
	var brain := dog.brain as PackHunt
	brain.chase_target = me
	brain.state = PackHunt.State.STALK
	return dog


# --- data ----------------------------------------------------------------------------------------

func test_the_generator_and_the_apagon_are_data() -> void:
	var generator: GeneratorData = _shed().generator
	assert_not_null(generator, "the shed names its generator")
	if generator == null:
		return
	assert_eq(generator.fuel_item_id, FUEL)
	assert_almost_eq(generator.seconds_per_use, 75.0, 0.0001)
	assert_eq((catalog.get_entry(&"items", FUEL) as ItemData).durability, 4, "a jug holds 4 uses")
	assert_almost_eq(generator.run_s_for(4), 300.0, 0.0001, "a full jug runs one night")
	assert_almost_eq(generator.start_hold_s, 6.0, 0.0001)
	assert_almost_eq(generator.stop_hold_s, 0.5, 0.0001)
	assert_almost_eq(generator.fix_hold_s, 10.0, 0.0001)
	assert_eq(generator.light_poi_id, SHELL, "it lights the hotel")
	assert_not_null(generator.light)
	if generator.light != null:
		assert_almost_eq(generator.light.light_radius_tiles, 6.5, 0.0001)
		assert_almost_eq(generator.light.crab_radius_tiles, 5.0, 0.0001)
		assert_almost_eq(generator.light.seen_tiles, 18.0, 0.0001)
		assert_eq(generator.light.item_id, &"", "no item is this light")
		assert_almost_eq(generator.light.fuel_unit_s, 0.0, 0.0001, "it burns the generator's fuel, none of its own")
	assert_eq(generator.outage_piece_id, PIECE)
	var piece := catalog.get_entry(&"set_pieces", PIECE) as SetPieceData
	assert_not_null(piece)
	if piece == null:
		return
	assert_eq(piece.required_poi_ids.size(), 1)
	assert_eq(piece.required_poi_ids[0] if not piece.required_poi_ids.is_empty() else &"", SHED, "anchored at the shed")
	assert_almost_eq(piece.chance, 0.5, 0.0001)
	assert_false(piece.once_per_run, "every stay at a resort rolls it")
	assert_true(piece.choices.is_empty(), "nothing to choose: no panel")
	assert_eq(piece.trigger_conditions.size(), 1)
	if piece.trigger_conditions.size() == 1:
		var midnight: ConditionData = piece.trigger_conditions[0]
		assert_eq(midnight.kind, ConditionData.Kind.TIME_IN_PHASE)
		assert_eq(midnight.phase, NIGHT)
		assert_eq(midnight.window_s, Vector2(120.0, 300.0), "from midnight to dawn")
	assert_eq(piece.on_start_effects.size(), 1)
	if piece.on_start_effects.size() == 1:
		assert_eq(piece.on_start_effects[0].kind, EffectData.Kind.LIGHTS_OUT)
	for id: StringName in catalog.list_ids(&"pois"):
		# el-canal-68: the buoy's mast names its lamp (a generator with words of its own).
		# la-luz-de-caridad: the lighthouse's tower names its lamp, for the dark lighthouse only.
		# el-farol-del-carguero: the freighter's hull names the lamp in its captain's cabin.
		if id not in [SHED, &"mastil_de_la_boya", &"lighthouse_tower", &"casco_carguero"]:
			assert_null((catalog.get_entry(&"pois", id) as PoiData).generator, "%s names no generator" % id)


func test_the_content_check_reports_a_bad_generator() -> void:
	assert_eq(ContentValidator._check_generator(catalog, "pois/planta_electrica", _shed()), PackedStringArray(), "the shed's generator is sound")
	var poi := PoiData.new()
	poi.id = &"planta_mala"
	var bad := GeneratorData.new()
	bad.fuel_item_id = &"no_such_item"
	bad.seconds_per_use = 0.0
	bad.fix_hold_s = -1.0
	bad.light = null
	bad.light_poi_id = &"no_such_poi"
	bad.outage_piece_id = &"no_such_piece"
	poi.generator = bad
	var problems: PackedStringArray = ContentValidator._check_generator(catalog, "pois/planta_mala", poi)
	assert_eq(problems.size(), 6, "fuel, seconds, hold, light, light POI and piece: %s" % [problems])
	var cuts_nothing := GeneratorData.new()
	cuts_nothing.light = _shed().generator.light
	cuts_nothing.outage_piece_id = &"balsa_en_la_sala"
	poi.generator = cuts_nothing
	problems = ContentValidator._check_generator(catalog, "pois/planta_mala", poi)
	assert_eq(problems.size(), 1, "%s" % [problems])
	assert_string_contains(problems[0] if not problems.is_empty() else "", "LIGHTS_OUT")


# --- the generator -------------------------------------------------------------------------------

func test_it_stands_at_the_shed_and_will_not_start_without_a_jug() -> void:
	var generator: Generator = _furnished()
	assert_not_null(generator, "the shed stands a generator")
	if generator == null:
		return
	assert_eq(generator.name, StringName(Generator.NAME_PREFIX + String(SHED)), "the same name on every peer")
	assert_eq(generator.position, IslandLayout.cell_center(_hotel().built.poi_cells[SHED]), "on the shed's cell")
	assert_eq(generator.state, Generator.State.OFF, "found with a dry tank")
	assert_eq(generator.prompt_id_for(me), &"generator_no_fuel")
	assert_almost_eq(generator.hold_time_for(me), 0.0, 0.0001, "no hold: a press does nothing")
	generator.use(me)
	assert_eq(generator.state, Generator.State.OFF, "nothing starts")
	assert_eq(generator.starts, 0)
	var words := HudText.load_default()
	assert_eq(words.prompt_verb(&"generator_no_fuel", "es"), "Falta combustible")
	assert_eq(words.prompt_label(&"generator_no_fuel", "es"), "para la planta")
	assert_eq(words.prompt_verb(&"start_generator", "es"), "Arrancar")
	assert_eq(words.prompt_label(&"start_generator", "en"), "the generator")


func test_a_full_jug_poured_in_runs_it_one_night() -> void:
	var generator: Generator = _furnished()
	assert_not_null(generator)
	if generator == null:
		return
	me.inventory.add(FUEL, 1)
	assert_eq(generator.prompt_id_for(me), &"start_generator")
	assert_almost_eq(generator.hold_time_for(me), 6.0, 0.0001, "pull the cord and pour: 6 s")
	generator.use(me)
	assert_eq(me.inventory.count_id(FUEL), 0, "the jug went in whole")
	assert_eq(generator.state, Generator.State.RUNNING)
	assert_almost_eq(generator.fuel_s, 300.0, 0.0001, "4 uses of 75 s")
	assert_eq(generator.prompt_id_for(me), &"stop_generator")
	assert_almost_eq(generator.hold_time_for(me), 0.5, 0.0001)
	assert_eq(generator.prompt_target(me, "es"), "la planta (combustible para 10 h)")
	assert_eq(generator.prompt_target(me, "en"), "the generator (fuel for 10 h)")


func test_a_jug_with_one_use_left_runs_75_s_and_the_one_in_hand_goes_first() -> void:
	var generator: Generator = _furnished()
	assert_not_null(generator)
	if generator == null:
		return
	me.inventory.add(FUEL, 1)
	me.inventory.add(FUEL, 1, 1)
	var worn: int = -1
	for index: int in me.inventory.slots.size():
		if me.inventory.slots[index].item_id == FUEL and me.inventory.slots[index].uses_left == 1:
			worn = index
	assert_ne(worn, -1)
	me.held_slot = worn
	generator.use(me)
	assert_almost_eq(generator.fuel_s, 75.0, 0.0001, "the worn jug in hand, one use left")
	assert_eq(me.inventory.count_id(FUEL), 1, "the full one stays in the bag")


func test_stopped_it_keeps_its_fuel_and_starts_again_with_no_jug() -> void:
	var generator: Generator = _furnished()
	assert_not_null(generator)
	if generator == null:
		return
	_started(generator)
	generator.advance(100.0)
	assert_almost_eq(generator.fuel_s, 200.0, 0.0001)
	generator.use(me)
	assert_eq(generator.state, Generator.State.OFF, "stopped")
	assert_almost_eq(generator.fuel_s, 200.0, 0.0001, "its fuel kept")
	generator.advance(50.0)
	assert_almost_eq(generator.fuel_s, 200.0, 0.0001, "off, it burns nothing")
	me.inventory.add(FUEL, 1)
	assert_eq(generator.prompt_id_for(me), &"start_generator")
	assert_almost_eq(generator.hold_time_for(me), 6.0, 0.0001)
	generator.use(me)
	assert_eq(generator.state, Generator.State.RUNNING)
	assert_almost_eq(generator.fuel_s, 200.0, 0.0001, "on the fuel it had")
	assert_eq(me.inventory.count_id(FUEL), 1, "no jug spent")
	assert_eq(generator.starts, 2)


func test_it_burns_by_day_too_and_stops_when_the_fuel_is_gone() -> void:
	var generator: Generator = _furnished()
	assert_not_null(generator)
	if generator == null:
		return
	_started(generator)
	keeper.phase_override = DAY
	generator.advance(290.0)
	assert_almost_eq(generator.fuel_s, 10.0, 0.0001, "a generator does not know the hour")
	generator.advance(11.0)
	assert_eq(generator.state, Generator.State.OFF, "out of fuel")
	assert_almost_eq(generator.fuel_s, 0.0, 0.0001)
	assert_eq(generator.prompt_id_for(me), &"generator_no_fuel", "a jug again, or nothing")
	assert_eq(generator.line_for(Generator.News.EMPTY), ["Se acabó el combustible y la planta se apagó.", "The fuel ran out and the generator died."] as Array[String])


# --- the light -----------------------------------------------------------------------------------

func test_running_at_night_it_lights_the_hotel_floor_and_nothing_by_day() -> void:
	var generator: Generator = _furnished()
	assert_not_null(generator)
	if generator == null:
		return
	keeper.refresh()
	assert_eq(_fixed_spots().size(), 0, "off: no light")
	_started(generator)
	keeper.refresh()
	var spots: Array[LightSpot] = _fixed_spots()
	assert_eq(spots.size(), 1, "running at night: one light")
	if spots.size() == 1:
		assert_eq(spots[0].global_position, _anchor(), "on the middle of the hotel's floor")
		assert_almost_eq(spots[0].light_radius_tiles, 6.5, 0.0001)
		assert_almost_eq(spots[0].crab_radius_tiles, 5.0, 0.0001)
		assert_almost_eq(spots[0].seen_tiles, 18.0, 0.0001)
		assert_gt(spots[0].global_position.distance_to(generator.global_position), 9.0 * TILE, "the shed stands 10 or more tiles off")
	keeper.phase_override = DAY
	keeper.refresh()
	assert_eq(_fixed_spots().size(), 0, "by day: none")
	keeper.phase_override = NIGHT
	generator.use(me)
	keeper.refresh()
	assert_eq(_fixed_spots().size(), 0, "stopped: none")


func test_the_hotels_light_holds_the_crabs_and_dogs_off_5_tiles_and_shelters_a_player_in_it() -> void:
	var generator: Generator = _furnished()
	assert_not_null(generator)
	if generator == null:
		return
	_started(generator)
	keeper.refresh()
	var world := CreatureWorld.new()
	world.pickups = session.pickups
	world.phase = NIGHT
	assert_not_null(RaidLights.covering(world, _anchor() + Vector2(4.5 * TILE, 0.0)), "4.5 tiles: in")
	assert_null(RaidLights.covering(world, _anchor() + Vector2(5.5 * TILE, 0.0)), "5.5 tiles: out")
	assert_almost_eq(LightSpot.seen_tiles_at(session, _anchor() + Vector2(3.0 * TILE, 0.0)), 18.0, 0.0001, "a patrol makes out a player in it from 18 tiles")
	assert_almost_eq(LightSpot.seen_tiles_at(session, _anchor() + Vector2(7.0 * TILE, 0.0)), 0.0, 0.0001, "outside its pool, nothing")


func test_on_the_creature_rig_no_dog_steps_into_the_light_and_the_player_in_it_is_never_bitten() -> void:
	var rig := CreatureRig.make(self)
	rig.terrain.fill_rect(Rect2i(0, 0, 24, 50), T.BEACH)
	rig.terrain.fill_rect(Rect2i(24, 0, 2, 50), T.SHALLOWS)
	rig.world.nav = CreatureNav.build(rig.terrain, Vector2i(30, 50))
	rig.world.weather_override = catalog.get_entry(&"weather", &"calm") as WeatherData
	rig.world.phase = NIGHT
	var spot := LightSpot.new()
	spot.source = LightSpot.Source.FIXED
	spot.use_kind(_shed().generator.light)
	spot.position = CreatureRig.center(Vector2i(10, 25))
	add_child_autofree(spot)
	var dogs: Array[Creature] = []
	for cell: Vector2i in [Vector2i(19, 25), Vector2i(19, 21), Vector2i(19, 29)]:
		dogs.append(rig.creature(DOG, cell))
	var body := rig.player(Vector2i(11, 25))
	body.auto_advance = false
	var health: float = body.meters.health
	var lit: int = 0
	for i: int in 600:
		rig.world.stay_s += STEP_S
		rig.run(STEP_S)
		for dog: Creature in dogs:
			if dog.position.distance_to(spot.position) < 5.0 * TILE:
				lit += 1
	assert_true(rig.world.is_sheltered(body), "a player in its pool is sheltered")
	assert_eq(lit, 0, "never within 5 tiles of it")
	assert_almost_eq(body.meters.health, health, 0.0001, "never bitten")


# --- the apagón ----------------------------------------------------------------------------------

func test_the_apagon_stands_about_half_the_stays_never_at_seed_0() -> void:
	var generator: GeneratorData = _shed().generator
	SetPieceSites.unpin_all()
	assert_null(Generator.standing_outage(generator, 0, INDEX), "never at run seed 0")
	var stood: int = 0
	for seed_value: int in range(1, 401):
		if Generator.standing_outage(generator, seed_value, INDEX) != null:
			stood += 1
	assert_between(stood, 160, 240, "about half of 400 stays (%d)" % stood)
	var first: SetPieceData = Generator.standing_outage(generator, 7, INDEX)
	assert_eq(Generator.standing_outage(generator, 7, INDEX), first, "the same roll every time (a capture's revisit)")
	SetPieceSites.pin(PIECE, false)
	assert_null(Generator.standing_outage(generator, 7, INDEX), "pinned out")
	SetPieceSites.pin(PIECE, true)
	assert_not_null(Generator.standing_outage(generator, 7, INDEX), "pinned in")


func test_a_dog_setting_out_after_the_player_cuts_it() -> void:
	SetPieceSites.pin(PIECE, true)
	var generator: Generator = _furnished()
	assert_not_null(generator)
	if generator == null:
		return
	assert_not_null(generator.outage, "the apagón stands this stay")
	_started(generator)
	session.climate.phase = NIGHT
	session.climate.time_of_day_s = NIGHTFALL_S
	generator.advance(STEP_S)
	assert_eq(generator.state, Generator.State.RUNNING, "nightfall, no hunt: it runs")
	var dog := _hunting_dog()
	assert_true(Generator.pack_hunting(session), "a dog of the pack hunts the player")
	var fuel: float = generator.fuel_s
	generator.advance(STEP_S)
	assert_eq(generator.state, Generator.State.CUT, "the light goes when they set out")
	assert_eq(generator.cuts, 1)
	assert_almost_eq(generator.fuel_s, fuel - STEP_S, 0.0001)
	generator.advance(30.0)
	assert_almost_eq(generator.fuel_s, fuel - STEP_S, 0.0001, "cut, it burns nothing")
	keeper.refresh()
	assert_eq(_fixed_spots().size(), 0, "the hotel is dark")
	assert_eq(generator.prompt_id_for(me), &"fix_generator")
	assert_almost_eq(generator.hold_time_for(me), 10.0, 0.0001, "no companion near: 10 s")
	assert_eq(generator.line_for(Generator.News.CUT)[0], "¡Se fue la luz! La planta tosió y se apagó. Ni en un cayo perdío se escapa uno del apagón.")
	dog.queue_free()


func test_by_day_a_hunting_dog_cuts_nothing() -> void:
	SetPieceSites.pin(PIECE, true)
	var generator: Generator = _furnished()
	assert_not_null(generator)
	if generator == null:
		return
	_started(generator)
	keeper.phase_override = DAY
	_hunting_dog()
	generator.advance(STEP_S)
	assert_eq(generator.state, Generator.State.RUNNING, "its light is not lit by day: nothing to cut")


func test_with_no_hunt_midnight_cuts_it_and_the_fix_holds_till_dawn() -> void:
	SetPieceSites.pin(PIECE, true)
	var generator: Generator = _furnished()
	assert_not_null(generator)
	if generator == null:
		return
	_started(generator)
	session.climate.phase = NIGHT
	session.climate.time_of_day_s = MIDNIGHT_S - 1.0
	generator.advance(STEP_S)
	assert_eq(generator.state, Generator.State.RUNNING, "a second before midnight")
	session.climate.time_of_day_s = MIDNIGHT_S
	generator.advance(STEP_S)
	assert_eq(generator.state, Generator.State.CUT, "midnight")
	var fuel: float = generator.fuel_s
	generator.use(me)
	assert_eq(generator.state, Generator.State.RUNNING, "fixed")
	assert_almost_eq(generator.fuel_s, fuel, 0.0001, "on the fuel it had")
	assert_eq(generator.fixes, 1)
	keeper.refresh()
	assert_eq(_fixed_spots().size(), 1, "the hotel's light is back")
	_hunting_dog()
	for i: int in 50:
		generator.advance(STEP_S)
	assert_eq(generator.state, Generator.State.RUNNING, "once a stay")
	assert_eq(generator.cuts, 1)
	assert_eq(generator.line_for(Generator.News.FIXED)[0], "¡Llegó la luz! La planta arrancó otra vez.")


func test_a_stay_without_the_apagon_is_never_cut() -> void:
	SetPieceSites.pin(PIECE, false)
	var generator: Generator = _furnished()
	assert_not_null(generator)
	if generator == null:
		return
	assert_null(generator.outage)
	_started(generator)
	session.climate.phase = NIGHT
	session.climate.time_of_day_s = MIDNIGHT_S
	_hunting_dog()
	for i: int in 100:
		generator.advance(STEP_S)
	assert_eq(generator.state, Generator.State.RUNNING, "dogs hunting at midnight, and the light stays")
	assert_eq(generator.cuts, 0)
