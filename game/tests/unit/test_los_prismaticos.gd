extends GutTest
## los-prismaticos (escape-routes "Route finds", "Routes the last island does not offer"): the
## binoculars swim was offered while no binoculars existed. Now an island that offers it lays one pair
## to find, the swim is found with them in hand on a clear day (and its hint shows), the journey's
## last island does not offer it (100 energy cannot swim the final crossing), and the binoculars are
## used with "Irse a nado". With exactly one player, offline (no hosting, no port, no second peer).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const SWIM: StringName = &"binoculars_swim"
const GLASSES: StringName = &"binoculars"

## The refusal sound goes here, not to the audio service.
class FakeAudio:
	extends Node

	func play_sfx(_id: StringName) -> void:
		pass


var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes
var notice: HudNotice
var started: Array = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	# las-prendas: the afternoon after the calm's midday glare (10:00-16:00), so the binoculars see.
	WeatherManager.sky.start_at(320.0)
	started.clear()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# The real sandbar (raft and the binoculars swim) as island `index` of the journey.
func _run(index: int = 1) -> PlayerBody:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData
	island.journey_index = index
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
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	notice = NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	var words := RouteWords.new()
	words.audio = FakeAudio.new()
	add_child_autofree(words.audio)
	add_child_autofree(words)
	words.bind(session, notice, 1)
	var body := session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func _laid_glasses(root: Node, found: Array[WorldItem] = []) -> Array[WorldItem]:
	for child: Node in root.get_children():
		if child is WorldItem and (child as WorldItem).item_id == GLASSES:
			found.append(child as WorldItem)
		_laid_glasses(child, found)
	return found


func test_the_swim_lays_its_binoculars_and_skips_the_last_island() -> void:
	var swim := GameState.content.get_entry(&"routes", SWIM) as RouteData
	assert_eq(swim.island_finds.get(GLASSES, 0), 1, "one pair to find")
	assert_false(swim.offered_on_last_island, "a swim cannot reach Florida")
	assert_eq(swim.discover_conditions[0].kind, ConditionData.Kind.HAS_ITEM, "found with the binoculars in hand")
	for id: StringName in GameState.content.list_ids(&"routes"):
		# la-ultima-parada: nor does the car, which sinks at its last shore.
		if id != SWIM and id != &"almendron":
			assert_true((GameState.content.get_entry(&"routes", id) as RouteData).offered_on_last_island, "%s is offered there" % id)
	var row_hint: String = ""
	for row: ChainRouteEntryData in (GameState.content.get_entry(&"chains", &"reef_traps") as ChainData).routes:
		if row.route_id == SWIM:
			row_hint = row.hint_es
	assert_true(row_hint.begins_with("Con los prismáticos"), "its hint")
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_binoculars_are_for_looking_out() -> void:
	var glasses := GameState.content.get_entry(&"items", GLASSES) as ItemData
	assert_eq(glasses.uses[0].action, ItemUseData.UseAction.LOOK_OUT)
	var text := HudText.load_default()
	assert_eq(text.use_verb(ItemUseData.UseAction.LOOK_OUT, "es"), "Otear")
	assert_eq(text.use_verb(ItemUseData.UseAction.LOOK_OUT, "en"), "Scan")
	assert_eq(text.use_verb(ItemUseData.UseAction.ACTIVATE, "es"), "Prender", "switching on stays for what switches on")


func test_solo_finds_the_binoculars_on_the_sandbar_and_swims_off() -> void:
	var body := _run()
	island.place_pickups(session)
	var laid := _laid_glasses(session)
	assert_eq(laid.size(), 1, "one pair on the sandbar")
	if laid.is_empty():
		return
	var landing: Vector2i = island.built.landing_cells()[0]
	var walk: Dictionary[Vector2i, int] = island.built.walk_distances_from(landing)
	assert_gte(walk.get(CreatureNav.cell_of(laid[0].global_position), -1), RouteFinds.MIN_WALK_TILES, "a walk from the landing")
	routes.discover_check()
	assert_false(routes.is_discovered(SWIM), "not found without them")
	body.inventory.add(GLASSES, 1)
	WeatherManager.sky.weather.apply(&"squall", 100.0, &"", -1.0)
	routes.discover_check()
	assert_false(routes.is_discovered(SWIM), "nor on a grey day")
	assert_false(routes.start_for(1, SWIM))
	assert_eq(notice.shown_text(), "Eso es con el día claro.", "the binoculars on a grey day say why")
	WeatherManager.sky.weather.apply(&"calm", 100.0, &"", -1.0)
	routes.discover_check()
	assert_true(routes.is_discovered(SWIM), "found with them in hand on a clear day")
	# en-la-mala: the hint is an alert, so it waits while the refusal is read, then shows.
	assert_eq(notice.shown_text(), "Eso es con el día claro.", "its hint waits behind the refusal")
	assert_gt(notice.pages.left(RouteWords.PAGES_BY), 0)
	notice.clear()
	notice.pages.step(0.0)
	assert_true(notice.shown_text().begins_with("Con los prismáticos"), "its hint shows")
	body.meters.energy = 90.0
	assert_false(routes.start_for(1, SWIM))
	assert_eq(notice.shown_text(), "Te falta energía: hace falta 100.", "a tired swimmer stays, and reads why")
	body.meters.energy = 100.0
	assert_true(routes.start_for(1, SWIM), "rested, the lone balsero swims off")
	assert_eq(started.size(), 1)
	assert_eq(body.inventory.count_id(GLASSES), 1, "the binoculars are not used up")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_solo_the_last_island_offers_no_swim_and_lays_no_binoculars() -> void:
	var body := _run(Journey.island_count())
	island.place_pickups(session)
	var offered: Array[StringName] = []
	for route: RouteData in routes.offered:
		offered.append(route.id)
	assert_eq(offered, [&"raft"] as Array[StringName], "the raft only, on the last island")
	assert_true(_laid_glasses(session).is_empty(), "no binoculars to find there")
	body.inventory.add(GLASSES, 1)
	routes.discover_check()
	assert_false(routes.start_for(1, SWIM))
	assert_eq(notice.shown_text(), "Aquí eso no sirve de na'.", "binoculars carried there say so")
