extends GutTest
## el-almendron (escape-routes "Almendrón route"), with exactly 1 player, offline (no hosting, no port,
## no second peer): the reef rolls the almendrón now and then (weight 0.6, never instead of the raft).
## When it does, the beached car sits behind the beach with shade under its chassis and, there, the
## pliers, the propeller, 6 nails, 2 drums and 2 rope; the other 2 drums, 2 rope, 4 driftwood and the
## fuel drum lie round the cay. The car waits at the waterline by its parts. A lone player frees its
## drive shaft (a long hold, half with the pliers in hand), lashes 4 drums, 4 rope, lays 4 sticks,
## nails 6, fits the propeller and pours in the fuel, then starts it: everyone beside it rides, the
## engine is heard 25 tiles off and the run remembers `almendron_a_bordo`. At sea it is the fastest
## way across with room for all, but a squall swamps it (×1.5) and throws the riders off.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const FRAME_S: float = 1.0 / 60.0
const K := CrossingBeat.Kind
## Under the chassis (ISLANDS.md "The almendrón (village variant)").
const AT_CAR: Dictionary[StringName, int] = {&"pliers": 1, &"propela": 1, &"nails": 6, &"tanque_55": 2, &"rope": 2}
## What the car takes, in the order it takes it.
const CARE: Array[StringName] = [&"tanque_55", &"rope", &"driftwood", &"nails", &"propela", &"bidon"]
const PROMPTS: Array[StringName] = [
	&"route_almendron", &"free_almendron", &"loosen_shaft", &"drum_almendron", &"lash_almendron",
	&"deck_almendron", &"nail_almendron", &"prop_almendron", &"fuel_almendron",
]
## Reef seeds searched for one that rolls the car.
const SEARCH: int = 120

var settings_path: String = UserTmp.path("test_el_almendron_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)


func after_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.weather.start_weather(&"calm")
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _route(id: StringName) -> RouteData:
	return GameState.content.get_entry(&"routes", id) as RouteData


# The first reef seed (island 3) that rolls the car, or 0.
func _car_seed() -> int:
	for run_seed: int in range(1, SEARCH + 1):
		if ReefSamples.island(run_seed).layout.route_ids.has(&"almendron"):
			return run_seed
	return 0


# Every pick-up under `root`, at any depth.
func _finds(root: Node, found: Array[WorldItem] = []) -> Array[WorldItem]:
	for child: Node in root.get_children():
		if child is WorldItem:
			found.append(child as WorldItem)
		_finds(child, found)
	return found


func _hold(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(FRAME_S)


func _let_go(body: PlayerBody) -> void:
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	body.advance(FRAME_S)


func test_the_car_loads_from_data() -> void:
	var route := _route(&"almendron")
	assert_not_null(route)
	if route == null:
		return
	assert_eq(route.starter_kind, RouteData.StarterKind.SIGHTING)
	assert_eq(route.starter_id, &"almendron_varado", "it waits by the beached car")
	assert_eq(route.capacity_mode, RouteData.CapacityMode.ALL, "the whole party")
	assert_eq(route.vessel, DataEnums.Vessel.CAR)
	assert_false(route.vessel_kept_on_arrival)
	assert_eq(route.free_tool_kind, &"car_shaft")
	assert_eq(route.care_units(), 20, "4 drums, 4 rope, 4 sticks, 6 nails, the propeller and the fuel")
	var at: int = 0
	for k: int in CARE.size():
		assert_eq(route.care_items_at(at), [CARE[k]] as Array[StringName], "step %d" % k)
		at += route.care_steps[k].count
	for other: StringName in [&"raft", &"tarp_sail", &"wreck_repair", &"fishing_boat", &"gulf_stream"]:
		assert_lt(route.duration_s.y, _route(other).duration_s.x + 0.1, "faster than %s" % other)
	assert_eq(route.squall_damage_multiplier, 1.5, "a squall swamps it")
	assert_true(route.dump_triggers.has(RouteData.DumpTrigger.SQUALL))
	assert_true(route.seen_at_launch)
	var kinds: Array[EffectData.Kind] = []
	for effect: EffectData in route.on_start_effects:
		kinds.append(effect.kind)
		if effect.kind == EffectData.Kind.NOISE:
			assert_eq(effect.radius_tiles, 25.0, "heard 25 tiles off")
		if effect.kind == EffectData.Kind.SET_FLAG:
			assert_eq(effect.ref_id, &"almendron_a_bordo")
		if effect.kind == EffectData.Kind.GIVE_ITEM:
			assert_eq(effect.ref_id, &"botija", "la-botija: the emptied fuel jug, to the starter")
	# Re-pinned 2026-12-15 (la-botija): the start also hands the starter a botija.
	assert_eq(kinds, [EffectData.Kind.NOISE, EffectData.Kind.SET_FLAG, EffectData.Kind.GIVE_ITEM] as Array[EffectData.Kind])
	# Everything the car takes is on its island: under the chassis or among the route's finds.
	var car := GameState.content.get_entry(&"pois", &"almendron_varado") as PoiData
	assert_not_null(car)
	assert_true(car.features.has(PoiData.Feature.SHADE), "shade under the chassis")
	var under: Dictionary[StringName, int] = {}
	for entry: SpawnEntryData in car.loot:
		assert_eq(entry.chance, 1.0, "%s is always there" % entry.ref_id)
		assert_eq(entry.count.x, entry.count.y)
		assert_eq(entry.group, route.starter_id, "the car's parts are its group")
		under[entry.ref_id] = entry.count.x
	assert_eq(under, AT_CAR)
	for item_id: StringName in CARE:
		var units: int = under.get(item_id, 0) + route.island_finds.get(item_id, 0)
		var needed: int = 0
		for step: CareStepData in route.care_steps:
			if step.item_ids.has(item_id):
				needed += step.count
		assert_eq(units, needed, "%s: the island holds what the car takes" % item_id)
	for id: StringName in [&"tanque_55", &"propela"]:
		var item := GameState.content.get_entry(&"items", id) as ItemData
		assert_not_null(item, id)
		if item != null:
			assert_not_null(item.sprite, "%s has its icon" % id)
	var verb := ToolVerbTable.standard().verb_for(&"car_shaft", (GameState.content.get_entry(&"items", &"pliers") as ItemData).capabilities)
	assert_not_null(verb, "the pliers free the shaft faster")
	if verb != null:
		assert_eq(verb.hold_factor, 0.5)
	var words := HudText.load_default()
	for id: StringName in PROMPTS:
		assert_eq(words.prompt_verbs.get(id, PackedStringArray()).size(), 2, String(id))
		assert_eq(words.prompt_labels.get(id, PackedStringArray()).size(), 2, String(id))
	assert_true(SightingArt.standard().route_frames.has(&"almendron"), "drawn from the car's own sheet")
	var row: ChainRouteEntryData = null
	for candidate: ChainRouteEntryData in ReefSamples.chain().routes:
		if candidate.route_id == &"almendron":
			row = candidate
	assert_not_null(row, "the reef rolls the car")
	if row != null:
		assert_false(row.guaranteed, "never instead of the raft")
		assert_eq(row.weight, 0.6, "the village variant's weight (ISLANDS.md)")
		assert_eq(row.starter_poi_id, &"almendron_varado")
		assert_true(row.starter_required, "never offered without the car")
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_reef_rolls_the_car_with_its_parts_and_keeps_the_raft() -> void:
	var rolled: int = 0
	for run_seed: int in range(1, SEARCH + 1):
		var generated := ReefSamples.island(run_seed)
		var ids: Array[StringName] = generated.layout.route_ids
		assert_eq(ids[0], &"raft", "seed %d keeps the raft first" % run_seed)
		if not ids.has(&"almendron"):
			continue
		rolled += 1
		var built := IslandLayout.build(generated.layout)
		var under: Dictionary[StringName, int] = {}
		for pickup: Dictionary in built.pickups:
			if pickup["group"] == &"almendron_varado":
				under[pickup["item_id"]] = under.get(pickup["item_id"], 0) + int(pickup["count"])
		assert_eq(under, AT_CAR, "seed %d: the parts under the chassis" % run_seed)
		# la-red-fantasma's starter stage: the car is the route's start, standing on its anchor.
		var near: Dictionary[StringName, Vector2i] = built.route_starts
		assert_true(near.has(&"almendron"), "seed %d: the car's spot" % run_seed)
		if not near.has(&"almendron"):
			continue
		assert_eq(generated.layout.route_start_pois.get(&"almendron", &""), &"almendron_varado", "seed %d: the car is the start" % run_seed)
		var shaded: int = 0
		for dy: int in range(-3, 4):
			for dx: int in range(-3, 4):
				if built.terrain.shaded.has(near[&"almendron"] + Vector2i(dx, dy)):
					shaded += 1
		assert_gte(shaded, 9, "seed %d: shade under the chassis" % run_seed)
		var water: Vector2i = IslandRoutes.shore_water_cell(built.terrain, built.size, near[&"almendron"], [] as Array[Vector2i])
		assert_true(water.x >= 0, "seed %d: water by the car" % run_seed)
		assert_lte(Vector2(water).distance_to(Vector2(near[&"almendron"])), 8.0, "seed %d: the car waits by its parts" % run_seed)
	gut.p("el-almendron: %d of %d reefs roll the car" % [rolled, SEARCH])
	assert_gt(rolled, 0, "some of the first %d reefs roll the car" % SEARCH)
	assert_lt(rolled, SEARCH / 4, "and most do not: a rare find")


func test_a_squall_swamps_the_car_and_throws_everyone_off() -> void:
	var crossing := CrossingRig.make(self, &"almendron", 1, 0.0, 45.0, [CrossingRig.beat(1.0, K.SQUALL)])
	assert_eq(crossing.integrity.value, 160.0)
	CrossingRig.run(crossing, 1.1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER, "the squall throws the rider off")
	assert_lte(crossing.integrity.value, 160.0 - CrossingTuning.standard().squall_hit * 1.5 + 0.001, "half again the squall's hit")


func test_solo_finds_frees_fits_and_fuels_the_car_then_lands() -> void:
	var run_seed: int = _car_seed()
	assert_gt(run_seed, 0, "a reef with the car in the first %d" % SEARCH)
	if run_seed == 0:
		return
	var generated: GeneratedIsland = ReefSamples.dressed(run_seed)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var trip_session := shell.session
	trip_session.world_state["run_seed"] = run_seed
	trip_session.body(1).player_input.enabled = false
	# No creatures: the reef's patrol would see a daylight start (seen_at_launch), which is its own test.
	shell.island.with_creatures = false
	trip_session.travel_to("reef_traps", ReefSamples.INDEX, generated.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	assert_eq(shell.island.layout.id, generated.layout.id)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	var body := trip_session.body(1)
	body.set_physics_process(false)
	body.auto_advance = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	# Find: everything the car takes, picked up alone (only as much as it takes, so the bag holds it).
	var route := _route(&"almendron")
	var wanted: Dictionary[StringName, int] = {&"pliers": 1}
	for step: CareStepData in route.care_steps:
		wanted[step.item_ids[0]] = wanted.get(step.item_ids[0], 0) + step.count
	for find: WorldItem in _finds(trip_session):
		if find.is_queued_for_deletion() or body.inventory.count_id(find.item_id) >= wanted.get(find.item_id, 0):
			continue
		body.global_position = find.global_position
		find.interactable.interacted.emit(body)
	await wait_process_frames(1)
	for item_id: StringName in CARE:
		var needed: int = 0
		for step: CareStepData in route.care_steps:
			if step.item_ids.has(item_id):
				needed += step.count
		assert_gte(body.inventory.count_id(item_id), needed, "%s found on the cay" % item_id)
	assert_eq(body.inventory.count_id(&"pliers"), 1, "the pliers under the chassis")
	var trip := trip_session.get_node("Routes") as IslandRoutes
	var car := trip.sightings.get(&"almendron") as RouteSighting
	assert_not_null(car, "the car waits at the waterline")
	if car == null:
		return
	body.global_position = car.global_position
	trip.discover_check()
	assert_true(trip.is_discovered(&"almendron"), "seen beside it")
	assert_false(trip.start_for(1, &"almendron"), "seized and dry: it carries nobody")
	# Free: the long hold, half as long with the pliers in hand.
	assert_eq(car.stage(), RouteSighting.Stage.FREE)
	assert_eq(car.hold_time_for(body), 12.0, "bare hands")
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == &"pliers":
			body.held_slot = i
	assert_eq(car.hold_time_for(body), 6.0, "with the pliers")
	assert_eq(car.prompt_id_for(body), &"loosen_shaft")
	_hold(body, 6.2)
	_let_go(body)
	assert_eq(car.stage(), RouteSighting.Stage.FEED, "the shaft turns")
	# Fit: one part a use, in order.
	var words := HudText.load_default()
	assert_eq(" ".join(InteractPrompt.head_parts(car, body, "E", words, "es")), "[E] Meterle un tanque debajo al almendrón")
	for k: int in CARE.size():
		assert_eq(car.prompt_id_for(body), route.care_steps[k].prompt_id)
		for i: int in route.care_steps[k].count:
			car.use(body)
		if k < CARE.size() - 1:
			assert_false(trip.start_for(1, &"almendron"), "not before the fuel")
	assert_eq(car.stage(), RouteSighting.Stage.RIDE)
	assert_eq(car.prompt_id_for(body), &"route_almendron")
	assert_eq(body.inventory.count_id(&"bidon"), 0, "the fuel went in")
	# Start: heard far off, remembered by the run.
	var seen: Array = []
	trip.launch_seen.connect(func(id: StringName, peer: int) -> void: seen.append([id, peer]))
	var bus := WorldEvents.of(body)
	var heard: int = bus.noise_count
	car.use(body)
	assert_eq(seen, [], "no patrol saw the start")
	assert_true(trip.has_left(1), "gone in the almendrón")
	assert_eq(bus.noise_count, heard + 1, "the engine is heard")
	assert_eq(bus.last_noise.source, &"almendron", "its own noise, 25 tiles before the ground scales it")
	assert_true(trip_session.run_record.has_flag(&"almendron_a_bordo"), "the run remembers the car")
	assert_eq(body.inventory.count_id(&"botija"), 1, "la-botija: the starter holds the emptied jug")
	# Cross and land.
	assert_eq(shell.crossings.size(), 1)
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, &"almendron")
	assert_eq(crossing.integrity.value, 160.0)
	crossing.plan = CrossingPlan.create(40.0)
	CrossingRig.run(crossing, 40.0)
	assert_true(await wait_until(func() -> bool: return shell.island != null and shell.island.layout.id != generated.layout.id and not trip_session.body(1).left_island, 30.0), "the lone driver lands on the next island")
	assert_eq(shell.flow, GameShell.Flow.RUN)
	assert_null(trip_session.get_node_or_null("Raft"), "the car never comes back as a raft")
	assert_eq(trip_session.body(1).inventory.count_id(&"botija"), 1, "and lands with the botija")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
