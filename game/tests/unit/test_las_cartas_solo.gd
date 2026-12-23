extends GutTest
## las-cartas (crossing "Riding a current", escape-routes "Ride the Gulf Stream"), with exactly 1
## player, offline, on a copy of the sandbar that offers the Gulf Stream: the navigator and the
## route read what the compass and the charts can do (STEER, NAVIGATE_STREAM), never their ids. A
## stand-in tool that steers and is not the compass counts with the charts for the drift and for the
## route; the compass or the charts alone never count, nor do the secret pieces.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COPY_ID: StringName = &"test_sandbar_las_cartas"
## A tool that steers and is not the compass (a sextant, say): known only to this test's bags.
const STAND_IN: StringName = &"test_sextante"

var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)


func _run() -> PlayerBody:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", &"gulf_stream"] as Array[StringName]
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = copy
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
	var body := session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var sextant := ItemData.new()
	sextant.id = STAND_IN
	sextant.name_es = "Sextante"
	sextant.name_en = "Sextant"
	sextant.tags = [DataEnums.ItemTag.TOOL] as Array[DataEnums.ItemTag]
	sextant.capabilities = [DataEnums.Capability.STEER] as Array[DataEnums.Capability]
	body.inventory.register(sextant)
	return body


func _clear(body: PlayerBody) -> void:
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()


func test_the_compass_and_charts_carry_what_the_rules_read() -> void:
	var tuning := DriftTuning.standard()
	assert_eq(tuning.navigator_capabilities, [DataEnums.Capability.STEER, DataEnums.Capability.NAVIGATE_STREAM] as Array[DataEnums.Capability])
	var compass := GameState.content.get_entry(&"items", &"compass") as ItemData
	var charts := GameState.content.get_entry(&"items", &"charts") as ItemData
	assert_true(compass.capabilities.has(DataEnums.Capability.STEER), "the compass steers")
	assert_true(charts.capabilities.has(DataEnums.Capability.NAVIGATE_STREAM), "the charts read the stream")
	for secret: StringName in [&"brujula_rota", &"mapa_sin_norte"]:
		var piece := GameState.content.get_entry(&"items", secret) as ItemData
		for capability: DataEnums.Capability in tuning.navigator_capabilities:
			assert_false(piece.capabilities.has(capability), "%s carries none of the navigator's" % secret)


func test_a_tool_that_steers_counts_with_the_charts_for_the_drift() -> void:
	var body := _run()
	var drift := CrossingDrift.new()
	assert_false(drift.is_navigator(body), "nothing carried")
	body.inventory.add(&"charts", 1)
	assert_false(drift.is_navigator(body), "the charts read the stream but steer nothing")
	body.inventory.add(STAND_IN, 1)
	assert_true(drift.is_navigator(body), "a tool that steers, with the charts: a navigator")
	_clear(body)
	body.inventory.add(&"compass", 1)
	assert_false(drift.is_navigator(body), "the compass alone")
	body.inventory.add(&"mapa_sin_norte", 1)
	assert_false(drift.is_navigator(body), "the map without north is not the charts")
	_clear(body)
	body.inventory.add(&"brujula_rota", 1)
	body.inventory.add(&"charts", 1)
	assert_false(drift.is_navigator(body), "the broken compass is not a compass")
	body.inventory.add(&"compass", 1)
	assert_true(drift.is_navigator(body), "the compass and the charts, as ever")


func test_a_tool_that_steers_takes_a_maestro_into_the_stream() -> void:
	var body := _run()
	island.beach_raft(100.0)
	var raft := session.get_node("Raft") as Raft
	body.global_position = raft.global_position
	body.background_id = &"maestro"
	var raft_route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	routes.discover_check()
	assert_false(routes.is_discovered(&"gulf_stream"), "nobody reads the stream yet")
	body.inventory.add(&"charts", 1)
	routes.discover_check()
	assert_true(routes.is_discovered(&"gulf_stream"), "the charts find it")
	assert_eq(routes.launch_route(raft_route, body).id, &"raft", "nothing that steers: the raft")
	body.inventory.add(&"brujula_rota", 1)
	assert_eq(routes.launch_route(raft_route, body).id, &"raft", "the broken compass never steers")
	body.inventory.add(STAND_IN, 1)
	assert_eq(routes.launch_route(raft_route, body).id, &"gulf_stream", "a tool that steers does")


func test_a_refused_stream_says_which_tool_it_wants() -> void:
	# rutas-claras words a refused start. The stream asks for its tools by what they do now, so the
	# line names that ("Te falta con qué saber dónde queda el Norte…"), not "Ahora no se puede.".
	var words := HudText.load_default()
	var steer := ConditionData.new()
	steer.kind = ConditionData.Kind.HAS_CAPABILITY
	steer.capability = DataEnums.Capability.STEER
	var why: Dictionary = RouteRefusal.of_condition(steer)
	assert_eq(why.get("key"), RouteRefusal.TOOL)
	assert_eq(RouteRefusal.line(why.get("key"), why.get("ref"), why.get("amount"), words, "es"), "Te falta con qué saber dónde queda el Norte (con las cartas, aguantas el rumbo).")
	assert_eq(RouteRefusal.line(why.get("key"), why.get("ref"), why.get("amount"), words, "en"), "You need something to tell where north is (with the charts, you hold the course).")
	steer.negate = true
	assert_eq(RouteRefusal.of_condition(steer).get("key"), RouteRefusal.NOT_NOW, "a tool you must not carry has no line")
	var body := _run()
	island.beach_raft(100.0)
	body.global_position = (session.get_node("Raft") as Raft).global_position
	body.background_id = &"maestro"
	body.inventory.add(&"charts", 1)
	routes.discover_check()
	assert_true(routes.is_discovered(&"gulf_stream"), "the charts find it")
	var refused: Array = []
	session.route_refused.connect(func(id: StringName, key: StringName, ref: StringName, _amount: int) -> void: refused.append([id, key, ref]))
	routes.start_for(1, &"gulf_stream")
	assert_false(routes.has_left(1))
	assert_eq(refused, [[&"gulf_stream", RouteRefusal.TOOL, StringName(str(int(DataEnums.Capability.STEER)))]], "the charts, and nothing that steers")
