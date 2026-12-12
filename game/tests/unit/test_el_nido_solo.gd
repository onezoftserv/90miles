extends GutTest
## el-nido (escape-routes "The turtle nest", "The ghost net is there 70% of the time"), with exactly 1
## player, offline (no hosting, no port, no second peer): Vieja's nest lies in the dry sand near her;
## a lone player digs it up by hand and gets her eggs, which are eaten raw (with a risk) or cooked in
## the pot; from then on Vieja refuses to carry anyone on that island, even freed and fed, and her
## prompt says why. On the reef her ghost net (and so her route) is there 70% of the time, seeded.
## A test copy of the sandbar offers the turtle (the real sandbar's routes are pinned elsewhere).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const COPY_ID: StringName = &"test_sandbar_nest"
const FRAME_S: float = 1.0 / 60.0
const EGGS: StringName = &"turtle_eggs"
const COOKED: StringName = &"turtle_eggs_cooked"
const T := DataEnums.Terrain

var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes
var dug: Array = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(200.0)
	dug.clear()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _turtle() -> RouteData:
	return GameState.content.get_entry(&"routes", &"turtle") as RouteData


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _copy() -> IslandLayoutData:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", &"turtle"] as Array[StringName]
	return copy


# The first nest seed whose roll gives the nest.
func _nest_seed() -> int:
	for value: int in 200:
		if IslandRoutes.nest_rolls(_turtle(), value):
			return value
	return -1


func _run() -> PlayerBody:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = _copy()
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	routes = session.get_node("Routes") as IslandRoutes
	# Whatever the copy's own roll gave, lay the nest as an island whose roll gives it does.
	routes.place_nests(island.built, _nest_seed())
	routes.nest_dug.connect(func(id: StringName, peer: int) -> void: dug.append([id, peer]))
	var body := session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func _hold(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(FRAME_S)


func _let_go(body: PlayerBody) -> void:
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	body.advance(FRAME_S)


func _eggs_lying() -> int:
	var total: int = 0
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == EGGS and not item.is_queued_for_deletion():
			total += item.count
	return total


func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


# --- data ----------------------------------------------------------------------------------------

func test_the_nest_and_the_eggs_are_data() -> void:
	var route := _turtle()
	assert_true(route.has_nest())
	assert_eq(route.nest_item_id, EGGS)
	assert_eq(route.nest_count, 4)
	assert_eq(route.nest_hold_s, 4.0)
	assert_eq(route.nest_chance, 0.6)
	var raw := _item(EGGS)
	var cooked := _item(COOKED)
	assert_not_null(raw)
	assert_not_null(cooked)
	assert_eq(raw.cooks_into, COOKED, "raw eggs name their cooked form")
	assert_true(raw.tags.has(DataEnums.ItemTag.FOOD))
	assert_true(cooked.tags.has(DataEnums.ItemTag.FOOD))
	assert_not_null(raw.sprite, "an icon")
	assert_not_null(cooked.sprite, "an icon")
	assert_true(raw.description_es.contains("'tá") or raw.description_es.contains("candela"), "Cuban speech")
	var table := CalderoTable.standard()
	assert_eq(table.dish_for([EGGS, EGGS] as Array[StringName], false, _item), &"sancocho", "eggs make a stew in the pot")
	var words := HudText.load_default()
	for id: StringName in [&"nest_turtle", &"spurned_turtle"]:
		assert_eq(words.prompt_verbs.get(id, PackedStringArray()).size(), 2, String(id))
		assert_eq(words.prompt_labels.get(id, PackedStringArray()).size(), 2, String(id))
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_reef_row_reads_seventy_percent() -> void:
	var row: ChainRouteEntryData = null
	for entry: ChainRouteEntryData in ReefSamples.chain().routes:
		if entry.route_id == &"turtle":
			row = entry
	assert_not_null(row)
	if row == null:
		return
	assert_eq(row.chance, 0.7, "ISLANDS.md: the ghost net, 70%")
	var here: int = 0
	for value: int in 1000:
		if PoiPlacer.carrier_here(row, value):
			here += 1
		assert_eq(PoiPlacer.carrier_here(row, value), PoiPlacer.carrier_here(row, value), "seeded")
	assert_between(here, 650, 750, "about 7 in 10")
	var always := ChainRouteEntryData.new()
	always.route_id = &"raft"
	assert_true(PoiPlacer.carrier_here(always, 5), "a chance of 1 is always there")


# A chain of the raft (guaranteed) and the turtle and the swim, rolling exactly two routes: the turtle
# is offered only when its draw and its net's roll agree, and a failed net hands the slot on.
func test_a_rolled_turtle_with_no_net_is_not_offered_and_the_slot_goes_on() -> void:
	var chain := ChainData.new()
	var raft := ChainRouteEntryData.new()
	raft.route_id = &"raft"
	raft.guaranteed = true
	var turtle := ChainRouteEntryData.new()
	turtle.route_id = &"turtle"
	turtle.weight = 1000.0
	turtle.chance = 0.7
	var swim := ChainRouteEntryData.new()
	swim.route_id = &"binoculars_swim"
	swim.weight = 0.001
	chain.routes = [raft, turtle, swim] as Array[ChainRouteEntryData]
	chain.route_count = Vector2i(2, 2)
	var grid := IslandGrid.new(2, 2)
	var painted: Dictionary = {
		"grid": grid, "terrain": grid.filled(T.DEEP), "to_water": PackedInt32Array([0, 0, 0, 0]),
		"lee_coast": PackedInt32Array([0, 0, 0, 0]), "shore_width": 0,
	}
	var offered: int = 0
	for value: int in range(1, 401):
		var placer := PoiPlacer.new(chain, GameState.content, painted)
		var rng := RandomNumberGenerator.new()
		rng.seed = value
		placer._roll_routes(rng)
		assert_eq(placer.routes.size(), 2, "seed %d: two routes, the raft and one more" % value)
		assert_eq(placer.routes[0], &"raft")
		var has_net: bool = PoiPlacer.carrier_here(turtle, value)
		assert_eq(placer.routes.has(&"turtle"), has_net, "seed %d: the turtle is offered only with her net" % value)
		if not has_net:
			assert_true(placer.routes.has(&"binoculars_swim"), "seed %d: the slot went on to the swim" % value)
		if has_net:
			offered += 1
	assert_between(offered, 250, 310, "about 70% of 400")


func test_the_real_reef_still_rolls_the_turtle_and_keeps_the_raft() -> void:
	var rolled: int = 0
	for run_seed: int in range(1, 31):
		var ids: Array[StringName] = ReefSamples.island(run_seed).layout.route_ids
		assert_true(ids.has(&"raft"), "seed %d keeps the raft" % run_seed)
		var count: Vector2i = ReefSamples.chain().route_count
		assert_between(ids.size(), count.x, count.y, "seed %d offers its rolled count" % run_seed)
		if ids.has(&"turtle"):
			rolled += 1
	assert_gt(rolled, 0, "some of the first 30 reefs still have Vieja")


# --- the nest on the island ----------------------------------------------------------------------

func test_the_nest_lies_in_dry_sand_near_vieja_and_only_where_her_roll_says() -> void:
	_run()
	var nest := routes.nests.get(&"turtle") as TurtleNest
	assert_not_null(nest, "laid on an island whose roll gives it")
	if nest == null:
		return
	assert_eq(nest.name, "Nest_turtle", "the same path on every peer")
	var cell := CreatureNav.cell_of(nest.global_position)
	assert_eq(island.built.terrain.terrain_at(cell), T.BEACH, "in the sand")
	for dy: int in range(-2, 3):
		for dx: int in range(-2, 3):
			var ground: DataEnums.Terrain = island.built.terrain.terrain_at(cell + Vector2i(dx, dy))
			assert_false(ground == T.DEEP or ground == T.SHALLOWS, "above the wet sand")
	var vieja := routes.sightings.get(&"turtle") as RouteSighting
	assert_lt(nest.global_position.distance_to(vieja.global_position), 24.0 * PlayerBody.TILE_SIZE, "near her")
	for pickup: Dictionary in island.built.pickups:
		assert_ne(pickup["cell"], cell, "not on a pick-up")
	assert_true(island.built.walk_distances_from(island.built.landing_cells()[0]).has(cell), "walkable from the landing")
	# Placing again changes nothing; a seed whose roll fails lays none.
	routes.place_nests(island.built, _nest_seed())
	assert_eq(session.get_children().filter(func(n: Node) -> bool: return n is TurtleNest).size(), 1)
	var fails: int = -1
	for value: int in 200:
		if not IslandRoutes.nest_rolls(_turtle(), value):
			fails = value
			break
	var rolls_seen: int = 0
	for value: int in 1000:
		if IslandRoutes.nest_rolls(_turtle(), value):
			rolls_seen += 1
	assert_gte(fails, 0, "some islands have no nest")
	assert_between(rolls_seen, 540, 660, "about 6 in 10 of Vieja's islands")
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	assert_false(IslandRoutes.nest_rolls(raft, 1), "a route with no nest never has one")


func test_solo_digs_the_nest_by_hand_and_vieja_refuses_for_good() -> void:
	var body := _run()
	var nest := routes.nests.get(&"turtle") as TurtleNest
	var vieja := routes.sightings.get(&"turtle") as RouteSighting
	assert_not_null(nest)
	if nest == null:
		return
	body.global_position = nest.global_position
	var words := HudText.load_default()
	assert_eq(nest.prompt_id_for(body), &"nest_turtle")
	assert_eq(" ".join(InteractPrompt.head_parts(nest, body, "E", words, "es")), "[E] Sacarle los huevos a su nido (y la Vieja no te carga)", "the prompt warns of the price")
	assert_eq(nest.hold_time_for(body), 4.0)
	_hold(body, 2.0)
	_let_go(body)
	assert_false(nest.dug, "half a hold digs nothing")
	_hold(body, 4.2)
	_let_go(body)
	assert_true(nest.dug, "dug up by one player alone")
	assert_false(nest.enabled)
	assert_eq(_eggs_lying(), 4, "four eggs beside the hole")
	assert_eq(dug, [[&"turtle", 1]])
	assert_true(routes.is_spurned(&"turtle"))
	assert_true(vieja.spurned)
	# She refuses at every stage: still tangled, freed and fed.
	body.global_position = vieja.global_position
	routes.discover_check()
	assert_eq(vieja.prompt_id_for(body), &"spurned_turtle")
	assert_eq(" ".join(InteractPrompt.head_parts(vieja, body, "E", words, "es")), "[E] No te carga la Vieja: le sacaste los huevos")
	assert_true(vieja.usable_by(body), "her refusal shows")
	vieja.interacted.emit(body)
	assert_false(vieja.freed, "using her does nothing")
	routes.share_care(&"turtle", true, 3, false)
	assert_eq(vieja.stage(), RouteSighting.Stage.RIDE)
	assert_false(vieja.ready_to_ride(), "fed, and still she will not")
	assert_eq(vieja.prompt_id_for(body), &"spurned_turtle")
	assert_false(routes.start_for(1, &"turtle"), "she carries nobody")
	vieja.interacted.emit(body)
	assert_false(routes.has_left(1))
	# Another hold on the open nest gives nothing more.
	nest.interacted.emit(body)
	assert_eq(_eggs_lying(), 4)
	assert_eq(dug.size(), 1)
	# The raft is still there for her.
	assert_true(routes.offered.any(func(r: RouteData) -> bool: return r.id == &"raft"))


func test_solo_eats_the_eggs_raw() -> void:
	var body := _run()
	var nest := routes.nests.get(&"turtle") as TurtleNest
	nest.interacted.emit(body)
	assert_eq(_eggs_lying(), 4)
	body.inventory.add(EGGS, 4)
	body.meters.hunger = 40.0
	assert_true(session.use_for(1, _slot_of(body, EGGS), 0, 0))
	assert_eq(body.inventory.count_id(EGGS), 3)
	assert_gt(body.meters.hunger, 40.0, "a raw egg feeds a little")


func test_solo_cooks_the_eggs_in_the_pot_on_a_fire() -> void:
	session = CrossingRig.make_session(self, 1)
	var body := session.body(1)
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = body.global_position
	fire.light()
	var pot: Caldero = fire.pot
	for id: StringName in [&"caldero", EGGS, EGGS]:
		body.inventory.add(id, 1)
		body.held_slot = _slot_of(body, id)
		pot.interactable.interacted.emit(body)
	body.held_slot = -1
	assert_eq(pot.ids(), [EGGS, EGGS] as Array[StringName])
	assert_eq(pot.point_prompt(body), Caldero.PROMPT_COOK)
	pot.interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"sancocho"), 2, "two eggs, two servings of stew")
	body.meters.hunger = 10.0
	assert_true(session.use_for(1, _slot_of(body, &"sancocho"), 0, 0))
	assert_gt(body.meters.hunger, 10.0)
	# The roasted eggs feed more than the raw ones, with no risk.
	var raw_gain: float = 0.0
	var cooked_gain: float = 0.0
	for effect: EffectData in _item(EGGS).uses[0].effects:
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter == DataEnums.Meter.HUNGER:
			raw_gain = effect.amount
	for effect: EffectData in _item(COOKED).uses[0].effects:
		assert_eq(effect.kind, EffectData.Kind.METER_ADD, "roasted: nothing to roll")
		if effect.meter == DataEnums.Meter.HUNGER:
			cooked_gain = effect.amount
	assert_gt(cooked_gain, raw_gain)
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
