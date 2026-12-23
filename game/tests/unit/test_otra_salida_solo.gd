extends GutTest
## la-otra-salida (ui-shell "The goal follows another way off"), with exactly 1 player, offline: whoever bails out
## the stranded launch instead of building the raft reads what the launch still takes, and is told to
## leave in it once it floats, never to go and find tubes for a raft.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COPY_ID: StringName = &"test_sandbar_otra_salida"
const ROW_PX: float = 216.0
const S := Objective.Step

var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes
var text: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)


func _run(ids: Array[StringName]) -> PlayerBody:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = ids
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
	return body


func _goal(locale: String = "es", other_ways: bool = true) -> Objective.Goal:
	return Objective.from(session, 1, island.layout, text, locale, other_ways)


func test_the_goal_follows_the_launch_from_the_first_plank_to_the_sea() -> void:
	var body := _run([&"raft", &"wreck_repair"] as Array[StringName])
	assert_eq(_goal().step, S.GATHER, "an untouched wreck changes nothing: the raft")
	assert_eq(_goal().cell, TerrainQuery.NO_CELL)

	routes.share_care(&"wreck_repair", true, 0, false)
	assert_eq(_goal().line, "La lancha: 0/4 clavos")
	assert_eq(_goal("en").line, "The launch: 0/4 nails")
	var wreck := routes.sightings[&"wreck_repair"] as RouteSighting
	assert_eq(_goal().cell, CreatureNav.cell_of(session.to_local(wreck.global_position)), "and the arrow leads to it")
	assert_eq(_goal("es", false).step, S.GATHER, "the libreta's raft line is still the raft's")

	body.inventory.add(&"nails", 3)
	routes.share_care(&"wreck_repair", true, 1, false)
	assert_eq(_goal().line, "Lleva to' pa' la lancha", "one in and three in hand are the four")

	routes.share_care(&"wreck_repair", true, 7, false)
	assert_eq(_goal().line, "Vete en la lancha")
	assert_eq(_goal("en").line, "Leave on the launch")

	routes.share_care(&"wreck_repair", true, 7, true)
	assert_eq(_goal().step, S.GATHER, "the launch gone with somebody else: the raft again")


func test_a_raft_already_begun_stays_the_goal_until_the_launch_floats() -> void:
	_run([&"raft", &"wreck_repair"] as Array[StringName])
	var site := session.get_node(Objective.RAFT_SITE_NAME) as BuildSite
	site.deposited[site.recipe.inputs.keys()[0]] = 1
	routes.share_care(&"wreck_repair", true, 2, false)
	assert_eq(_goal().step, S.GATHER, "the raft holds something: it goes on")
	routes.share_care(&"wreck_repair", true, 7, false)
	assert_eq(_goal().step, S.WAY_LEAVE, "but a launch that floats beats half a raft")


func test_a_carrier_somebody_wronged_is_no_goal() -> void:
	_run([&"raft", &"turtle"] as Array[StringName])
	routes.share_care(&"turtle", true, 0, false)
	assert_eq(_goal().line, "La Vieja: 0/3 pescado crudo")
	(routes.sightings[&"turtle"] as RouteSighting).set_spurned(true)
	assert_eq(_goal().step, S.GATHER, "she carries nobody after her nest was dug up")


func test_two_things_will_do_and_the_boat_is_a_masculine_word() -> void:
	var body := _run([&"raft", &"bote_remos"] as Array[StringName])
	routes.share_care(&"bote_remos", true, 0, false)
	assert_eq(_goal().line, "El bote: 0/2 madera dura o remo pala")
	assert_eq(_goal("en").line, "The rowboat: 0/2 hardwood or shovel oar")
	body.inventory.add(&"hardwood", 2)
	assert_eq(_goal().line, "Lleva to' pa'l bote")


func test_what_was_said_of_the_island_stays_on_the_island() -> void:
	var body := _run([&"raft", &"wreck_repair"] as Array[StringName])
	var notice := (load("res://scenes/ui/hud_notice.tscn") as PackedScene).instantiate() as HudNotice
	add_child_autofree(notice)
	var words := RouteWords.new()
	add_child_autofree(words)
	words.bind(session, notice, 1)
	body.global_position = (routes.sightings[&"wreck_repair"] as RouteSighting).global_position
	routes.discover_check()
	assert_string_contains(notice.shown_text(), "lancha varada", "the way is told where it is found")
	words.step()
	assert_ne(notice.shown_text(), "")
	body.left_island = true
	words.step()
	assert_eq(notice.shown_text(), "", "and is gone with the island")
	assert_eq(words.pages_left(), 0)

	session.show_bubble(body, "Mira esa palma.")
	session.hush(body)
	assert_false(body.has_node(NodePath(CoopSession.BUBBLE_NAME)), "so is what they were saying")


func test_the_raft_says_whether_there_is_a_breeze_for_its_sail() -> void:
	_run([&"raft", &"tarp_sail"] as Array[StringName])
	island.beach_raft(100.0)
	var raft := session.get_node(Objective.RAFT_NAME) as Raft
	assert_eq(InteractPrompt.sail_lines(raft, session, text, "es").size(), 0, "no sail, nothing to say")
	raft.refit([&"raft_vela"] as Array[StringName])
	assert_eq(InteractPrompt.sail_lines(raft, session, text, "es"), PackedStringArray(["Sin brisa, la vela no jala."]))
	session.climate.weather_id = &"brisa"
	assert_eq(InteractPrompt.sail_lines(raft, session, text, "es"), PackedStringArray(["Hay brisa: sales a vela."]))


func test_every_way_that_wants_work_fits_the_row() -> void:
	for file: String in ResourceLoader.list_directory("res://resources/routes"):
		var way := load("res://resources/routes/" + file) as RouteData
		if not way.needs_care():
			continue
		for locale: String in ["es", "en"]:
			var name: String = text.prompt_label(StringName("route_%s" % way.id), locale)
			var lines: PackedStringArray = [text.objective_line(&"way_back", locale) % name, text.objective_line(&"way_leave", locale) % name]
			for given: int in way.care_units():
				var things := PackedStringArray()
				for id: StringName in way.care_items_at(given):
					things.append((GameState.content.get_entry(&"items", id) as ItemData).count_name(locale).to_lower())
				lines.append(text.objective_line(&"way_fix", locale) % [name, 0, way.care_step_progress(given).y, " o ".join(things)])
			for line: String in lines:
				assert_lte(HudStyle.text_px(line), ROW_PX, "%s: %s" % [way.id, line])
