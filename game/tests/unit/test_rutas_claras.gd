extends GutTest
## rutas-claras (escape-routes "A refused route says why", "A tended carrier says what it lacks",
## "A found route's hint"): the pure reasons and their words, then one player, offline (no hosting,
## no port, no second peer), on a test copy of the sandbar that offers the reef's carriers: a tired
## swimmer hears why the dolphins will not take them, a found route's hint shows, the fishing boat
## that sails past says so, and Vieja's prompt says what she still wants.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const COPY_ID: StringName = &"test_sandbar_rutas_claras"
## Seconds since dawn: dawn runs 0-60; the night starts at NIGHT_START_S.
const DAWN_S: float = 10.0
const DAY_S: float = 200.0

var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes
var notice: HudNotice
var words: RouteWords
## The refusal sound goes here, not to the audio service.
class FakeAudio:
	extends Node
	var played: Array[StringName] = []

	func play_sfx(id: StringName) -> void:
		played.append(id)


var refused: Array = []
var found: Array[StringName] = []
var text: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DAWN_S)
	refused.clear()
	found.clear()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)


func _route(id: StringName) -> RouteData:
	return GameState.content.get_entry(&"routes", id) as RouteData


# --- the pure reasons ------------------------------------------------------------------------------

func test_each_requirement_names_its_reason() -> void:
	var dolphins := _route(&"dolphins")
	assert_eq(RouteRefusal.of_condition(dolphins.requirements[0])["key"], &"route_dawn")
	assert_eq(RouteRefusal.of_condition(dolphins.requirements[1])["key"], RouteRefusal.CLEAR)
	var energy: Dictionary = RouteRefusal.of_condition(dolphins.rider_requirements[0])
	assert_eq(energy["key"], RouteRefusal.METER)
	assert_eq(energy["amount"], 75)
	var boat := _route(&"fishing_boat")
	assert_eq(RouteRefusal.of_condition(boat.requirements[0])["key"], RouteRefusal.HOUR, "its two windows")
	assert_eq(RouteRefusal.of_condition(boat.requirements[1])["key"], RouteRefusal.FIRE)
	var swim := _route(&"binoculars_swim")
	var glasses: Dictionary = RouteRefusal.of_condition(swim.requirements[1])
	assert_eq(glasses["key"], RouteRefusal.ITEM)
	assert_eq(glasses["ref"], &"binoculars")
	assert_eq(RouteRefusal.of_condition(swim.rider_requirements[1])["key"], RouteRefusal.STATUS, "not bleeding")
	var sail := _route(&"tarp_sail")
	assert_eq(RouteRefusal.of_condition(sail.requirements[0])["key"], RouteRefusal.BUILD)
	assert_eq(RouteRefusal.of_condition(sail.requirements[2])["key"], RouteRefusal.WEATHER)
	var odd := ConditionData.new()
	odd.kind = ConditionData.Kind.CHAIN_IS
	assert_eq(RouteRefusal.of_condition(odd)["key"], RouteRefusal.NOT_NOW, "a kind with no words")
	assert_eq(RouteRefusal.of_condition(null)["key"], RouteRefusal.NONE)


func test_the_lines_fill_in_names_and_numbers() -> void:
	var line := func(key: StringName, ref: StringName = &"", amount: int = 0, locale: String = "es") -> String:
		return RouteRefusal.line(key, ref, amount, text, locale)
	assert_eq(line.call(RouteRefusal.ITEM, &"binoculars"), "Te falta: prismáticos.")
	assert_eq(line.call(RouteRefusal.ITEM, &"binoculars", 0, "en"), "You need: binoculars.")
	assert_eq(line.call(RouteRefusal.METER, StringName(str(int(DataEnums.Meter.ENERGY))), 75), "Te falta energía: hace falta 75.")
	assert_eq(line.call(RouteRefusal.STATUS, StringName(str(int(DataEnums.Status.BLEEDING)))), "Con sangrado, ni lo pienses.")
	assert_eq(line.call(RouteRefusal.WEATHER, &"brisa"), "Hace falta que haya brisa.")
	assert_eq(line.call(RouteRefusal.BUILD, &"raft"), "Falta: %s." % (GameState.content.get_entry(&"recipes", &"raft") as RecipeData).get_display_name("es").to_lower())
	assert_eq(line.call(RouteRefusal.PASSED), "El barco siguió de largo.")
	assert_eq(line.call(&"route_from_a_newer_host"), "Ahora no se puede.", "an unknown key still says something")
	assert_eq(line.call(RouteRefusal.NONE), "", "nothing to say")


func test_every_reason_has_both_languages_and_fits_the_row() -> void:
	var keys: Array[StringName] = [RouteRefusal.CLEAR, RouteRefusal.WEATHER, RouteRefusal.HOUR, RouteRefusal.ITEM,
		RouteRefusal.FIRE, RouteRefusal.METER, RouteRefusal.STATUS, RouteRefusal.BUILD, RouteRefusal.PASSED,
		RouteRefusal.ASKED, RouteRefusal.SEEN, RouteRefusal.SEEN_DAY, RouteRefusal.SEEN_LIGHT, RouteRefusal.NOT_HERE,
		RouteRefusal.NOT_NOW, RouteRefusal.TOOL]
	keys.append_array(RouteRefusal.PHASES)
	for key: StringName in keys:
		var pair: PackedStringArray = text.refusals.get(key, PackedStringArray())
		assert_eq(pair.size(), 2, "%s: Spanish and English" % key)
		for each: String in pair:
			# A name or a number takes the place of its %s or %d: allow 14 letters for it.
			var room: float = HudStyle.text_px("n".repeat(14)) if each.contains("%") else 0.0
			assert_lte(HudStyle.text_px(each) + room, HudNotice.TEXT_PX, "%s fits one row" % key)
	for key: StringName in [&"care_need", &"care_need_none", &"care_or"]:
		assert_eq((text.lines.get(key, PackedStringArray()) as PackedStringArray).size(), 2, String(key))


func test_the_care_step_under_way_and_how_far_it_is() -> void:
	var turtle := _route(&"turtle")
	assert_eq(turtle.care_step_progress(0), Vector2i(0, 3))
	assert_eq(turtle.care_step_progress(2), Vector2i(2, 3))
	assert_eq(turtle.care_step_progress(3), Vector2i.ZERO, "fed")
	var wreck := _route(&"wreck_repair")
	assert_eq(wreck.care_step_progress(0), Vector2i(0, 4), "the nails")
	assert_eq(wreck.care_step_progress(5), Vector2i(1, 2), "the resin")
	assert_eq(wreck.care_step_progress(6), Vector2i(0, 1), "an oar or a drum")
	assert_eq(wreck.care_step_progress(7), Vector2i.ZERO, "mended")


func test_a_long_hint_pages_two_rows_at_a_time() -> void:
	var hint: String = "La brújula y las cartas andan por el cayo. Con un maestro o con mar en el cuerpo, la corriente te lleva rápido; no te caigas. Y si te caes, nada de lao, que el agua no espera por nadie y el cayo tampoco."
	var pages: PackedStringArray = RouteWords.pages_of(hint)
	assert_eq(pages.size(), 2)
	for page: String in pages:
		assert_lte(HudNotice.rows_of(page).size(), HudNotice.ROWS_MAX)
	assert_eq(" ".join(pages), hint, "nothing lost between pages")
	for row: ChainRouteEntryData in (GameState.content.get_entry(&"chains", &"reef_traps") as ChainData).routes:
		for each: String in [row.hint_es, row.hint_en]:
			assert_lte(RouteWords.pages_of(each).size(), 2, "%s's hint takes at most two pages" % row.route_id)


func test_the_hint_is_the_island_chains_and_a_handmade_island_borrows_one() -> void:
	var reef := IslandRoutes.new()
	reef.chain_id = &"reef_traps"
	assert_true(reef.hint_of(&"dolphins").begins_with("Al amanecer"))
	assert_true(reef.hint_of(&"dolphins", "en").begins_with("At dawn"))
	var handmade := IslandRoutes.new()
	assert_eq(handmade.hint_of(&"dolphins"), reef.hint_of(&"dolphins"), "no chain: the first row with a hint")
	assert_eq(reef.hint_of(&"raft"), "", "the raft needs no hint")
	reef.free()
	handmade.free()


# --- one player, offline ---------------------------------------------------------------------------

func _copy(route_ids: Array[StringName]) -> IslandLayoutData:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = route_ids
	# la-esperanza: none of the sandbar's rolled rows, so a boat listed here has no carrier by name
	# and goes past with the plain line.
	copy.route_rows = [] as Array[ChainRouteEntryData]
	return copy


func _run(route_ids: Array[StringName]) -> PlayerBody:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = _copy(route_ids)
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
	session.route_refused.connect(func(id: StringName, key: StringName, ref: StringName, amount: int) -> void: refused.append([id, key, ref, amount]))
	session.route_found.connect(func(id: StringName) -> void: found.append(id))
	notice = NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	words = RouteWords.new()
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


func _at(seconds: float, day: int = 1) -> void:
	WeatherManager.sky.clock.set_time(seconds, day)
	WeatherManager.sky.advance(0.001)


func test_solo_the_pod_found_shows_its_hint_and_a_tired_swimmer_hears_why() -> void:
	var body := _run([&"raft", &"dolphins"] as Array[StringName])
	var pod := routes.sightings.get(&"dolphins") as RouteSighting
	assert_not_null(pod)
	if pod == null:
		return
	body.global_position = pod.global_position
	routes.discover_check()
	assert_eq(found, [&"dolphins"] as Array[StringName], "found once")
	assert_eq(notice.shown_text(), routes.hint_of(&"dolphins"), "its hint on the row")
	routes.discover_check()
	assert_eq(found.size(), 1, "and never again")
	body.meters.energy = 70.0
	pod.interacted.emit(body)
	assert_false(routes.has_left(1), "under 75 nobody swims with them")
	assert_eq(refused.size(), 1)
	assert_eq(refused[0][1], RouteRefusal.METER)
	assert_eq(notice.shown_text(), "Te falta energía: hace falta 75.", "the lone swimmer reads why")
	assert_eq((words.audio as FakeAudio).played, [RouteWords.REFUSE_SOUND] as Array[StringName], "with the refusal sound")
	_at(DAY_S)
	routes.start_for(1, &"dolphins")
	assert_eq(refused[-1][1], &"route_dawn", "by day: the dawn")
	assert_eq(notice.shown_text(), "Eso es al amanecer.")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_solo_the_boat_wants_a_fire_and_says_when_it_sails_past() -> void:
	var boat := _route(&"fishing_boat")
	_at(DayClock.NIGHT_START_S + 5.0)
	var body := _run([&"raft", &"fishing_boat"] as Array[StringName])
	var lamp := routes.sightings.get(&"fishing_boat") as RouteSighting
	assert_not_null(lamp)
	if lamp == null:
		return
	body.global_position = lamp.global_position
	routes.discover_check()
	assert_true(routes.is_discovered(&"fishing_boat"))
	lamp.interacted.emit(body)
	assert_eq(notice.shown_text(), "Sin candela al lado no te ven.", "no fire: they cannot see you")
	var fire := Node2D.new()
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	add_child_autofree(fire)
	fire.global_position = body.global_position
	# A run whose boat does not stop this hour.
	var key: int = IslandRoutes.ask_key(session.climate)
	for run_seed: int in range(1, 400):
		if not IslandRoutes.carrier_stops(boat, run_seed, key):
			session.world_state["run_seed"] = run_seed
			break
	lamp.interacted.emit(body)
	assert_false(routes.has_left(1))
	assert_eq(notice.shown_text(), "El barco siguió de largo.")
	lamp.interacted.emit(body)
	assert_eq(notice.shown_text(), "Ya siguió de largo. Prueba en otra hora.", "asked again within the hour")


func test_solo_vieja_says_what_she_wants_until_she_is_fed() -> void:
	WeatherManager.sky.start_at(DAY_S)
	var body := _run([&"raft", &"turtle"] as Array[StringName])
	var vieja := routes.sightings.get(&"turtle") as RouteSighting
	assert_not_null(vieja)
	if vieja == null:
		return
	body.global_position = vieja.global_position
	routes.discover_check()
	routes.share_care(&"turtle", true, 0, false)
	assert_eq(vieja.stage(), RouteSighting.Stage.FEED)
	assert_true(vieja.usable_by(body), "her prompt shows to a player with nothing to give")
	assert_eq(InteractPrompt.care_lines(vieja, body, text, "es"), PackedStringArray(["Te falta pescado crudo: 0/3"]))
	vieja.interacted.emit(body)
	assert_eq(vieja.fed, 0, "nothing given")
	assert_eq(notice.shown_text(), "Te falta: pescado crudo.", "a hold with empty hands says what she wants")
	body.inventory.add(&"fish_raw", 2)
	assert_eq(InteractPrompt.care_lines(vieja, body, text, "es"), PackedStringArray(["Pescado crudo: 0/3"]))
	vieja.interacted.emit(body)
	assert_eq(InteractPrompt.care_lines(vieja, body, text, "en"), PackedStringArray(["Raw fish: 1/3"]))
	vieja.interacted.emit(body)
	vieja.interacted.emit(body)
	assert_eq(vieja.fed, 2)
	assert_eq(InteractPrompt.care_lines(vieja, body, text, "es"), PackedStringArray(["Te falta pescado crudo: 2/3"]), "out of fish again")
	body.inventory.add(&"fish_raw", 1)
	vieja.interacted.emit(body)
	assert_eq(vieja.stage(), RouteSighting.Stage.RIDE)
	assert_eq(InteractPrompt.care_lines(vieja, body, text, "es"), PackedStringArray(), "fed: nothing more to ask")


func test_solo_an_item_whose_route_is_not_here_says_so() -> void:
	var body := _run([&"raft"] as Array[StringName])
	assert_false(routes.start_for(1, &"binoculars_swim"))
	assert_eq(notice.shown_text(), "Aquí eso no sirve de na'.")
	assert_false(routes.start_for(1, &"dolphins"), "a carrier not offered here")
	assert_eq(refused.size(), 1, "is no item: nothing to say")
	assert_not_null(body)
