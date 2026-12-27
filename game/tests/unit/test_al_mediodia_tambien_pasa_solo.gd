extends GutTest
## al-mediodia-tambien-pasa (escape-routes "Ramón's boat off the sandbar") with exactly 1 player, offline: the boat
## that comes up to the first sandbar at noon is found then, and the hint it gives speaks of noon and of the mirror,
## as on every other island that offers it.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COPY_ID: StringName = &"test_sandbar_mediodia"
const BOAT: StringName = &"fishing_boat"
## 12:10, in seconds since dawn.
const NOON_S: float = 185.0


## What the island's hint is read through (ChainVariants.layout_on).
class Travel extends Node:
	var island: SandbarIsland


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(NOON_S)


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)


func test_solo_ramon_seen_at_noon_is_told_of_at_noon() -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", BOAT] as Array[StringName]
	island.layout = copy
	add_child_autofree(island)
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	var travel := Travel.new()
	travel.name = "Travel"
	travel.island = island
	session.add_child(travel)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	var body: PlayerBody = session.body(1)
	body.player_input.enabled = false
	var routes := session.get_node("Routes") as IslandRoutes
	var boat := routes.sightings.get(BOAT) as RouteSighting
	body.global_position = boat.global_position
	WeatherManager.sky.clock.set_time(NOON_S, 1)
	WeatherManager.sky.advance(0.001)
	boat._refresh()
	assert_true(boat.visible, "Ramón is off the beach at noon")
	await wait_physics_frames(30)
	assert_true(routes.told.has(BOAT), "and is found then")
	assert_string_contains(routes.hint_of(BOAT, "es"), "Un pescador", "un-texto-a-la-vez: whom the player has not met has no name")
	assert_string_contains(routes.hint_of(BOAT, "es"), "Al mediodía, sin un espejo")
	assert_string_contains(routes.hint_of(BOAT, "en"), "At noon, without a mirror")


func test_every_island_that_offers_the_boat_speaks_of_noon() -> void:
	var rows: Array[ChainRouteEntryData] = []
	for id: StringName in GameState.content.list_ids(&"islands"):
		var layout := GameState.content.get_entry(&"islands", id) as IslandLayoutData
		rows.append_array(layout.route_rows)
		for variant: ChainVariantData in layout.variants:
			if variant.layout != null:
				rows.append_array(variant.layout.route_rows)
	for id: StringName in GameState.content.list_ids(&"chains"):
		rows.append_array((GameState.content.get_entry(&"chains", id) as ChainData).routes)
	var found: int = 0
	for row: ChainRouteEntryData in rows:
		if row.route_id != BOAT or row.hint_es.is_empty():
			continue
		found += 1
		assert_string_contains(row.hint_es.to_lower(), "al mediodía")
		assert_string_contains(row.hint_es, "espejo")
		assert_string_contains(row.hint_en.to_lower(), "at noon")
		assert_string_contains(row.hint_en, "mirror")
		for hint: String in [row.hint_es, row.hint_en]:
			assert_lte(RouteWords.pages_of(hint).size(), 2, hint)
	assert_gte(found, 7, "both sandbars and five more")
