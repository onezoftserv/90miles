extends GutTest
## con-que-cumplir with exactly 1 player, offline (no hosting, no port, no second peer): whoever asks can
## be answered where they ask. The motor's crew ask for four nails on an island with none: four lie about
## their camp, each a walk away, and paying them starts the motor; with some there already, or in the bag,
## only the rest is laid, and nothing for a Mecánico. Dayana's rag lies near her where the reef has none.
## The last buoy's deck lays the Gulf Stream's compass and charts, and a beached carrier's drum. A Yunior
## who joined on the last reef finds his charger and his uncle's watch in the last cay's wrack, once each,
## and calls home from there.

const MOTOR: StringName = &"los_del_motor"
const FAVOUR: StringName = &"motor_de_la_discordia"
const NAILS: StringName = &"nails"
const RAG: StringName = &"cloth"
const DAYANA: StringName = &"dayana"
const YUNIOR: StringName = &"yunior"
const CHARGER: StringName = &"cargador_solar"
const WATCH: StringName = &"reloj_del_tio"
const FINAL: StringName = &"final_sandbar"
const BUOY: StringName = &"boya"
const NEAR_TILES: float = 18.0

var rig: PeopleRig
var shell: GameShell
var body: PlayerBody


func before_each() -> void:
	rig = PeopleRig.new(self, "test_con_que_cumplir_solo")
	rig.before()


func after_each() -> void:
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	Journey.use(null)
	rig.after()


# The lone player on the coast cay with the motor's crew, no nail on the island and empty hands.
func _by_the_motor() -> void:
	SetPieceSites.pin(&"other_raft", true)
	shell = rig.shell()
	body = shell.session.body(1)
	await rig.go_to(shell, 2)
	body.set_physics_process(false)
	WeatherManager.sky.start_at(120.0)
	WeatherManager.stop()
	PeopleRig.empty_hands(body)
	_sweep(NAILS)
	await wait_process_frames(1)
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	assert_eq(_units(NAILS), 0, "no nail on this island")


func _items(id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == id:
			found.append(item)
	return found


func _units(id: StringName) -> int:
	var units: int = 0
	for item: WorldItem in _items(id):
		units += item.count
	return units


func _sweep(id: StringName) -> void:
	for item: WorldItem in _items(id):
		item.queue_free()


# Whether a player walks from the landing to `item`, on dry ground.
func _in_reach(item: WorldItem) -> bool:
	var built: IslandLayout = shell.island.built
	var cell: Vector2i = SitePlacer.cell_at(item.position)
	return built.reachable_from(built.landing_cells()[0]).has(cell) and not RouteFinds.WATER.has(built.terrain.terrain_at(cell))


# The sandbar, the coast cay and the last island: a line of three.
func _short_journey(chain_id: StringName = FINAL) -> void:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"coast_cay", &"reef_traps", &"reef_traps", chain_id] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 6, 20, 40, 70])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)


func test_solo_four_nails_lie_about_for_whoever_was_asked() -> void:
	await _by_the_motor()
	PeopleRig.talk(shell, MOTOR)
	var nails := _items(NAILS)
	assert_eq(nails.size(), 4, "four nails, one by one")
	var camp: Vector2 = NpcKeeper.of(shell.session).body_of(MOTOR).position
	var ways: Array[Vector2i] = NpcKeeper.of(shell.session).ways_take()
	for nail: WorldItem in nails:
		assert_true(_in_reach(nail), "a walk away")
		assert_lte(nail.position.distance_to(camp), NEAR_TILES * PlayerBody.TILE_SIZE, "about their camp")
		assert_false(ways.has(SitePlacer.cell_at(nail.position)), "off the raft's ground")
	PeopleRig.talk(shell, MOTOR)
	assert_eq(_units(NAILS), 4, "asked again, nothing more")
	for nail: WorldItem in nails:
		body.global_position = nail.global_position
		nail.interactable.use(body)
	assert_eq(body.inventory.count_id(NAILS), 4)
	PeopleRig.talk(shell, MOTOR)
	assert_true(shell.session.run_record.has_flag(&"otra_balsa_arreglada"), "and the motor starts")
	assert_eq(body.inventory.count_id(NAILS), 0)


func test_solo_only_what_is_short_is_laid() -> void:
	await _by_the_motor()
	body.inventory.add(NAILS, 1)
	shell.session.spawn_pickup(NAILS, 2, NpcKeeper.of(shell.session).body_of(MOTOR).position + Vector2(48.0, 0.0))
	PeopleRig.talk(shell, MOTOR)
	assert_eq(_units(NAILS), 3, "one in the bag, two on the sand: one more")


func test_solo_nothing_is_laid_for_whoever_can_already_pay() -> void:
	await _by_the_motor()
	var lays := NpcKeeper.of(shell.session).favour_lays
	assert_eq(lays.short_of(MOTOR, FAVOUR, NAILS, 4), 4, "empty hands, a bare island: all four")
	body.background_id = &"mecanico"
	assert_eq(lays.short_of(MOTOR, FAVOUR, NAILS, 4), 0, "a Mecánico needs no nail")
	PeopleRig.talk(shell, MOTOR)
	assert_eq(_units(NAILS), 0)


func test_solo_dayanas_rag_lies_near_her_where_the_reef_has_none() -> void:
	var run_seed: int = 0
	var her_island: int = 0
	for candidate: int in range(1, 200):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(candidate, GameState.content)
		if plan.has(DAYANA):
			run_seed = candidate
			her_island = plan[DAYANA]
			break
	assert_gt(her_island, 2, "a reef")
	shell = rig.shell(run_seed)
	body = shell.session.body(1)
	shell.session.world_state["run_seed"] = run_seed
	var island: GeneratedIsland = ReefSamples.dressed(shell.travel.run_seed(), her_island)
	shell.session.travel_to("reef_traps", her_island, island.island_hash, {1: {"health": 100.0, "energy": 100.0}}, 0.0)
	await wait_process_frames(2)
	PeopleRig.empty_hands(body)
	_sweep(RAG)
	await wait_process_frames(1)
	var standing := NpcKeeper.of(shell.session).body_of(DAYANA)
	assert_not_null(standing)
	if standing == null:
		return
	var at: Vector2 = standing.position
	PeopleRig.talk(shell, DAYANA)
	var rags := _items(RAG)
	assert_eq(rags.size(), 1, "one rag, as she says what she needs")
	assert_eq(_items(&"aloe").filter(func(item: WorldItem) -> bool: return item.position.distance_to(at) <= 15.0 * PlayerBody.TILE_SIZE).size(), 1, "beside the aloe")
	if rags.size() == 1:
		assert_true(_in_reach(rags[0]))
		assert_lte(rags[0].position.distance_to(at), 15.0 * PlayerBody.TILE_SIZE, "a short walk from her")


func test_solo_the_buoys_deck_lays_the_streams_instruments() -> void:
	var stream := GameState.content.get_entry(&"routes", &"gulf_stream") as RouteData
	for run_seed: int in [3, 5, 8]:
		_short_journey()
		ChainVariants.pin(FINAL, BUOY)
		shell = rig.shell(run_seed)
		await rig.go_to(shell, 5)
		assert_eq(shell.island.layout.id, StringName("%s_5" % FINAL))
		assert_true(RouteFinds.cells(shell.island.built).is_empty(), "no cell of the deck is a long walk away")
		for id: StringName in [&"compass", &"charts"]:
			_sweep(id)
		await wait_process_frames(1)
		var laid := RouteFinds.furnish(shell.session, shell.island.built, shell.island.layout, 5, [stream] as Array[RouteData])
		assert_eq(laid.map(func(item: WorldItem) -> StringName: return item.item_id), [&"charts", &"compass"], "seed %d: both" % run_seed)
		var again: Array[Vector2] = []
		for item: WorldItem in laid:
			assert_true(_in_reach(item), "seed %d: on the deck" % run_seed)
			again.append(item.position)
		assert_eq(again.size(), 2)
		if again.size() == 2:
			assert_gte(again[0].distance_to(again[1]), RouteFinds.TIGHT_APART_TILES * PlayerBody.TILE_SIZE, "apart")
		var under: Array[Vector2i] = RouteFinds.lying_cells(shell.session)
		assert_eq(under.size(), Dictionary(under.reduce(func(seen: Dictionary, cell: Vector2i) -> Dictionary: return seen.merged({cell: true}), {})).size(), "seed %d: nothing on top of anything" % run_seed)
		for item: WorldItem in laid:
			item.queue_free()
		var same := RouteFinds.furnish(shell.session, shell.island.built, shell.island.layout, 5, [stream] as Array[RouteData])
		assert_eq(same.map(func(item: WorldItem) -> Vector2: return item.position), again, "the same cells for the same run")
		assert_not_null(RouteFinds.lay_one(shell.session, shell.island.built, shell.island.layout, 5, &"bidon", 1), "and a beached carrier's drum")
		shell.queue_free()
		await wait_process_frames(2)


# Yunior joined and aboard on island 4, the party landed on the last island, of `variant`.
func _last_cay_with_yunior(variant: StringName, joins: bool) -> void:
	_short_journey()
	ChainVariants.pin(FINAL, variant)
	shell = rig.shell(7)
	body = shell.session.body(1)
	await rig.go_to(shell, 4)
	if joins:
		var keeper := CompanionKeeper.of(shell.session)
		keeper._join(YUNIOR, body.global_position)
		await wait_process_frames(2)
		var yunior := keeper.body_of(YUNIOR)
		assert_not_null(yunior, "he came along on the last reef")
		if yunior != null:
			yunior.global_position = body.global_position + Vector2(8.0, 0.0)
		keeper.board(GameState.content.get_entry(&"routes", &"raft") as RouteData, body.global_position, [body] as Array[PlayerBody])
	await rig.go_to(shell, 5)
	assert_eq(shell.island.layout.id, StringName("%s_5" % FINAL))


func test_solo_yuniors_errands_lie_in_the_last_cays_wrack() -> void:
	for variant: StringName in [&"", BUOY]:
		await _last_cay_with_yunior(variant, true)
		var under: Array[Vector2i] = RouteFinds.lying_cells(shell.session)
		for id: StringName in [CHARGER, WATCH]:
			var found := _items(id)
			for item: WorldItem in found:
				assert_eq(under.count(SitePlacer.cell_at(item.position)), 1, "%s on nothing else (%s)" % [id, variant])
			assert_eq(found.size(), 1, "%s on the last cay (%s)" % [id, variant])
			for item: WorldItem in found:
				assert_true(_in_reach(item), "%s a walk away (%s)" % [id, variant])
		shell.queue_free()
		await wait_process_frames(2)


func test_solo_without_yunior_the_last_wrack_holds_neither() -> void:
	await _last_cay_with_yunior(&"", false)
	assert_eq(_items(CHARGER).size() + _items(WATCH).size(), 0)
