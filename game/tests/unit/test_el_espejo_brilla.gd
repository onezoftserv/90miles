extends GutTest
## el-espejo-brilla (art-pass "The mirror's light", "A carrier keeps off the beach"), with exactly 1
## player, offline: at noon the glass a hailing player holds up catches the sun and throws it on the
## fishing boat, on and off; a fire's hail, the night, a grey sky or bare hands show none; a client reads
## it from the row the host sends. The boat and the pod are drawn on the water, and what they do is the same.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COPY_ID: StringName = &"test_sandbar_espejo"
const BOAT: StringName = &"fishing_boat"
const MIRROR: StringName = &"mirror"
## 12:10 and 20:15, in seconds since dawn.
const NOON_S: float = 185.0
const AFTER_DUSK_S: float = 427.0
const T := DataEnums.Terrain

var island: SandbarIsland
var session: CoopSession
var body: PlayerBody
var boat: RouteSighting
var look: MirrorHailLook


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(NOON_S)


func after_each() -> void:
	HurtCues.reduce_flashes = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)


# The sandbar at noon, its fishing boat off the beach and the player beside it with `items`.
func _by_the_boat(items: Array[StringName]) -> void:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", BOAT] as Array[StringName]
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
	body = session.body(1)
	body.player_input.enabled = false
	boat = (session.get_node("Routes") as IslandRoutes).sightings.get(BOAT) as RouteSighting
	assert_not_null(boat, "the island offers the boat")
	look = boat.get_node(NodePath(MirrorHailLook.NODE_NAME)) as MirrorHailLook
	body.global_position = boat.global_position
	for item: StringName in items:
		body.inventory.add(item)
	WeatherManager.sky.clock.set_time(NOON_S, 1)
	WeatherManager.sky.advance(0.001)
	boat._refresh()


# Half the hail held, as the body's own step holds it.
func _hold() -> void:
	body.interaction_hold.update(true, 0.0, body, boat)
	body.interaction_hold.update(true, 0.5, body, null)


func test_the_glass_flashes_at_the_boat_while_the_hail_is_held() -> void:
	_by_the_boat([MIRROR])
	look.step(0.1)
	assert_false(look.visible, "nothing before the hail")
	_hold()
	var seen: Array[StringName] = []
	look.step(0.0)
	for i: int in 40:
		if not seen.has(look.glass()):
			seen.append(look.glass())
		look.step(0.02)
	assert_true(look.visible)
	assert_eq(look.hailer, body)
	assert_eq(seen, [MirrorHailLook.SMALL, MirrorHailLook.FULL, MirrorHailLook.AWAY] as Array[StringName], "it catches the sun, fills and turns away")
	assert_lt(1.0 / look.data.mirror_turn_s, 3.0, "under three flashes a second")
	for name: StringName in seen:
		assert_not_null(PropLook.frame_of(look.data.mirror, name), "%s is drawn" % name)
	assert_lt(look.hand().y, look.to_local(body.global_position).y - 20.0, "held over the head")
	body.interaction_hold.update(false, 0.1, body, null)
	look.step(0.02)
	assert_false(look.visible, "gone with the hold")


func test_reduced_flashes_keep_it_lit_and_still() -> void:
	HurtCues.reduce_flashes = true
	_by_the_boat([MIRROR])
	_hold()
	for i: int in 30:
		look.step(0.05)
		assert_eq(look.glass(), MirrorHailLook.SMALL)


func test_no_light_without_the_glass_or_the_sun() -> void:
	_by_the_boat([])
	_hold()
	look.step(0.1)
	assert_false(look.visible, "bare hands")
	body.inventory.add(MIRROR)
	look.step(0.1)
	assert_true(look.visible)
	boat.climate.weather_id = &"norte"
	look.step(0.1)
	assert_false(look.visible, "a grey sky")
	boat.climate.weather_id = &"clear"
	WeatherManager.sky.clock.set_time(AFTER_DUSK_S, 1)
	WeatherManager.sky.advance(0.001)
	look.step(0.1)
	assert_true(boat.shown(), "the boat passes by night too")
	assert_false(look.visible, "by night it is the fire it sees")


func test_a_client_reads_it_from_the_hosts_row() -> void:
	_by_the_boat([MIRROR])
	body.work_shown.take([boat.prompt_id, boat.global_position, 0.2, 1.0])
	look.step(0.1)
	assert_true(look.visible, "the teammate's row names this boat")
	body.work_shown.take([&"dismantle", boat.global_position, 0.2, 1.0])
	look.step(0.1)
	assert_false(look.visible, "other work at the same place is no hail")
	body.work_shown.take([])


func test_only_a_route_that_asks_for_the_mirror_shows_it() -> void:
	var art := SightingArt.standard()
	for id: StringName in GameState.content.list_ids(&"routes"):
		assert_eq(art.hails_by_mirror(GameState.content.get_entry(&"routes", id) as RouteData), id == BOAT, "%s" % id)


func test_the_boat_floats_off_the_beach_it_is_called_from() -> void:
	_by_the_boat([])
	var art := SightingArt.standard()
	var drawn := boat.get_node(NodePath(RouteSightingLook.NODE_NAME)) as RouteSightingLook
	drawn.visible = false
	drawn.step()
	assert_eq(drawn.offset, art.offset_for_route(boat.route))
	assert_eq(drawn.position, drawn.shift, "it sorts by where it lies")
	assert_lte(drawn.shift.length(), art.keeps_off[BOAT] + 1.0)
	assert_eq(boat.position, IslandLayout.cell_center(CreatureNav.cell_of(boat.position)), "it is still called from its cell")
	var hull: Rect2 = art.afloat_rect(boat.route)
	hull.position += boat.position + drawn.shift
	assert_eq(SightingArt._ashore(hull, session.terrain), 0, "all of its hull on water")
	look.step(0.0)
	assert_eq(look.patch().position, art.mirror_patch.position + drawn.shift, "the sun falls on it where it is drawn")


func test_the_step_out_is_the_shortest_and_only_a_named_route_takes_one() -> void:
	# Sand from x 5 on, the sea west of it; the boat's cell is the last of the water.
	var ground := GridTerrain.new()
	for y: int in 12:
		for x: int in range(-8, 12):
			ground.set_cell(Vector2i(x, y), T.SHALLOWS if x < 5 else T.BEACH)
	var art := SightingArt.standard()
	var at: Vector2 = IslandLayout.cell_center(Vector2i(4, 6))
	var route := GameState.content.get_entry(&"routes", BOAT) as RouteData
	var step: Vector2 = art.shift_for(route, at, ground)
	assert_eq(step, Vector2(-40.0, 0.0), "straight out, and no further than its hull takes")
	assert_eq(art.shift_for(route, IslandLayout.cell_center(Vector2i(1, 6)), ground), Vector2.ZERO, "already afloat")
	# barcos-de-verdad: the launch that ran aground is as long, and lies in the water like the rest.
	var wreck := GameState.content.get_entry(&"routes", &"wreck_repair") as RouteData
	assert_eq(art.shift_for(wreck, at, ground), step, "a hull is never drawn over the sand")
	var car := GameState.content.get_entry(&"routes", &"almendron") as RouteData
	assert_eq(art.shift_for(car, at, ground), Vector2.ZERO, "the car on its drums stays where it is")
