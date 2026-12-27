extends GutTest
## la-esperanza (escape-routes "Ramón's boat off the sandbar", "Carriers that may not stop"), with
## exactly 1 player, offline (no hosting, no port, no second peer): the run's own sandbar offers the
## fishing boat on about three runs in ten, and the boat is Ramón's; the sandbar as drawn never offers
## it. A lone player with a fire lit beside them hails it in its hour: when it goes past their notice
## row says so (rutas-claras' refusal, Ramón by name); when it stops it carries them to the coast cay,
## where no boat is beached. On the first reef Ramón remembers the trip: his first talk opens with it
## (the run flag `rode_with_ramon`, read by a variant of his `greet`), and a boat that went past leaves
## no such memory.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const BOAT: StringName = &"fishing_boat"
## Seconds since dawn: 20:15 (the first hour of the night) and 05:15 (the last before dawn).
const AFTER_DUSK_S: float = 427.0
const BEFORE_DAWN_S: float = 697.0
## Run seeds searched for one whose sandbar rolls the boat and one whose sandbar does not.
const SEARCH: int = 40
## Island hashes standing in for 400 runs' sandbars in the rate check.
const HASHES: int = 400

var settings_path: String = UserTmp.path("test_la_esperanza_solo_settings.cfg")


func before_each() -> void:
	WeatherManager.stop()


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _sandbar() -> IslandLayoutData:
	return GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData


# The first run seed from 1 whose own sandbar does (`with_boat`) or does not offer the boat; 0 if none.
func _seed_where(with_boat: bool) -> int:
	for run_seed: int in range(1, SEARCH + 1):
		var resolved: Dictionary = IslandSource.resolve(&"sandbar", 1, run_seed)
		if IslandRoutes.offered_ids(resolved["layout"]).has(BOAT) == with_boat:
			return run_seed
	return 0


func test_ramons_boat_is_a_row_of_the_sandbar() -> void:
	var sandbar := _sandbar()
	assert_eq(sandbar.route_ids, [&"raft", &"binoculars_swim"] as Array[StringName], "the drawn routes stay as they were")
	assert_eq(sandbar.route_rows.size(), 1)
	var row: ChainRouteEntryData = sandbar.route_rows[0] if not sandbar.route_rows.is_empty() else null
	assert_not_null(row)
	if row == null:
		return
	assert_eq(row.route_id, BOAT)
	assert_almost_eq(row.chance, 0.3, 0.0001, "docs/ISLANDS.md: signal the fishing boat (Ramón, 30%)")
	assert_eq(row.starter_npc_id, &"ramon")
	assert_false(row.guaranteed, "never the guarantee: the raft is")
	assert_false(row.hint_es.is_empty() or row.hint_en.is_empty())
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_content_check_refuses_a_row_that_is_no_roll() -> void:
	var copy := _sandbar().duplicate() as IslandLayoutData
	var always := ChainRouteEntryData.new()
	always.route_id = &"raft"
	always.chance = 0.5
	var sure := ChainRouteEntryData.new()
	sure.route_id = BOAT
	sure.chance = 1.0
	copy.route_rows = [always, sure] as Array[ChainRouteEntryData]
	var errors: PackedStringArray = ContentValidator._check_hud_words("islands/test", copy)
	assert_eq(errors.size(), 2, str(errors))
	assert_string_contains(String(errors[0]), "always offered")
	assert_string_contains(String(errors[1]), "chance between 0 and 1")


func test_about_three_runs_in_ten_roll_the_boat() -> void:
	var copy := _sandbar().duplicate() as IslandLayoutData
	var rolled: int = 0
	for i: int in HASHES:
		copy.set_meta(IslandSource.ART_KEY_META, StringName(("la-esperanza %d" % i).sha256_text()))
		var ids: Array[StringName] = IslandRoutes.offered_ids(copy)
		assert_eq(ids.slice(0, 2), copy.route_ids, "the drawn routes first, in order")
		assert_eq(IslandRoutes.offered_ids(copy), ids, "the same island rolls the same way")
		if ids.has(BOAT):
			rolled += 1
			assert_eq(ids.size(), 3, "the boat once")
	assert_between(rolled, int(HASHES * 0.2), int(HASHES * 0.4), "about 30%% of %d islands" % HASHES)


func test_the_sandbar_as_drawn_never_offers_it() -> void:
	assert_eq(IslandRoutes.offered_ids(_sandbar()), _sandbar().route_ids, "no island hash, no roll")
	var resolved: Dictionary = IslandSource.resolve(&"sandbar", 1, 0)
	assert_false(IslandRoutes.offered_ids(resolved["layout"]).has(BOAT), "run seed 0 is the sandbar as drawn")
	assert_eq(IslandRoutes.offered_ids(null), [] as Array[StringName])


func test_the_run_seed_decides_and_the_raft_stays() -> void:
	var with_boat: int = _seed_where(true)
	var without: int = _seed_where(false)
	assert_gt(with_boat, 0, "one of the first %d runs rolls the boat" % SEARCH)
	assert_gt(without, 0, "one of the first %d runs does not" % SEARCH)
	for run_seed: int in [with_boat, without]:
		if run_seed == 0:
			continue
		var layout: IslandLayoutData = IslandSource.resolve(&"sandbar", 1, run_seed)["layout"]
		var ids: Array[StringName] = IslandRoutes.offered_ids(layout)
		assert_true(ids.has(&"raft"), "seed %d keeps the raft" % run_seed)
		assert_eq(IslandRoutes.offered_ids(IslandSource.resolve(&"sandbar", 1, run_seed)["layout"]), ids, "seed %d rolls the same way twice" % run_seed)


func test_a_state_plays_its_highest_variant_that_holds_for_the_player() -> void:
	var talk := NpcTalk.new()
	talk.npc = NpcData.new()
	talk.dialogue = DialogueData.new()
	talk.dialogue.states = [
		_entry(&"plain", 0, &""),
		_entry(&"fisher", 2, &"pescador"),
		_entry(&"medic", 1, &"medico"),
		_entry(&"fisher_again", 2, &"pescador"),
		_entry(&"other_state", 9, &"", &"chat"),
	] as Array[DialogueStateData]
	var actor := PlayerBody.new()
	autofree(actor)
	assert_eq(talk.state_lines(&"greet", 1), [&"plain"] as Array[StringName], "no player: only the plain entry holds")
	assert_eq(talk.state_lines(&"greet", 1, actor), [&"plain"] as Array[StringName], "no variant holds for them")
	actor.background_id = &"medico"
	assert_eq(talk.state_lines(&"greet", 1, actor), [&"medic"] as Array[StringName], "a variant that holds beats the plain entry")
	actor.background_id = &"pescador"
	assert_eq(talk.state_lines(&"greet", 1, actor), [&"fisher"] as Array[StringName], "the highest priority; the first on a tie")
	var met: Dictionary = talk.talk(2, false, actor)
	assert_eq(met["lines"], [&"fisher"] as Array[StringName], "a talk's greeting picks the same way")


func test_ramon_remembers_the_boat_in_his_greeting() -> void:
	var dialogue := GameState.content.get_entry(&"dialogue", &"ramon_talk") as DialogueData
	var plain: DialogueStateData = null
	var remembers: DialogueStateData = null
	for state: DialogueStateData in dialogue.states:
		if state.state == NpcTalk.GREET:
			if state.conditions.is_empty():
				plain = state
			# la-foto: another variant greets the photo in hand; this one reads the ride's flag.
			# gente-con-memoria: and another, a talk by his boat.
			elif state.conditions[0].kind == ConditionData.Kind.FLAG_SET and state.conditions[0].ref_id == IslandRoutes.rode_flag(&"ramon"):
				remembers = state
	assert_not_null(plain)
	assert_not_null(remembers, "a greeting for the party his boat carried")
	if plain == null or remembers == null:
		return
	assert_eq(remembers.conditions.size(), 1)
	assert_eq(remembers.conditions[0].kind, ConditionData.Kind.FLAG_SET)
	assert_eq(remembers.conditions[0].ref_id, IslandRoutes.rode_flag(&"ramon"))
	assert_eq(IslandRoutes.rode_flag(&"ramon"), &"rode_with_ramon")
	assert_gt(remembers.priority, plain.priority)
	var offer: int = 2
	assert_between(remembers.lines.size() + offer, 5, 7, "the first meeting stays 5 to 7 lines")
	assert_eq(remembers.lines[-2], plain.lines[3], "he still asks about the blue raft (the same line)")
	assert_eq(remembers.lines[-1], plain.lines[4], "and expects no answer")
	assert_string_contains(remembers.lines[0].text_es, "La Esperanza")
	assert_string_contains(remembers.lines[1].text_es, "la mitad de las que hay por estos cayos son mías")


func test_the_boat_that_goes_past_is_said_by_name() -> void:
	# rutas-claras words a refused hail on the hailer's own notice row; a carrier with a name says it.
	var words := HudText.load_default()
	var line := func(ref: StringName, locale: String) -> String:
		return RouteRefusal.line(RouteRefusal.PASSED, ref, 0, words, locale)
	assert_eq(line.call(&"ramon", "es"), "Ramón siguió de largo. ¿No te vio, o no quiso?")
	assert_eq(line.call(&"ramon", "en"), "Ramón went by. Didn't see you, or didn't want to?")
	assert_eq(line.call(&"", "es"), "El barco siguió de largo.", "the reef's boat has no name: the plain line")
	assert_eq(line.call(&"no_such_npc", "es"), "El barco siguió de largo.", "an id that names no NPC reads the plain line")
	for locale: String in ["es", "en"]:
		assert_lte(HudStyle.text_px(String(line.call(&"ramon", locale))), HudNotice.TEXT_PX, "%s: his line fits one row" % locale)
	var routes := IslandRoutes.new()
	routes.carriers[BOAT] = &"ramon"
	var passed: Dictionary = routes.passed_reason(BOAT, false)
	assert_eq(passed.get("key"), RouteRefusal.PASSED, "his boat goes past")
	assert_eq(passed.get("ref"), &"ramon", "by name")
	assert_eq(routes.passed_reason(BOAT, true).get("key"), RouteRefusal.ASKED, "asked again within the hour")
	assert_eq(routes.passed_reason(&"dolphins", false).get("ref"), &"", "a carrier with no name")
	routes.free()


func test_solo_hails_ramon_hears_him_go_past_then_rides_to_the_coast_cay() -> void:
	var run_seed: int = _seed_where(true)
	if run_seed == 0:
		fail_test("no run seed rolls the boat")
		return
	var route := GameState.content.get_entry(&"routes", BOAT) as RouteData
	# An hour the boat goes past in and one it stops in, for this run (the roll itself is fishing-boat's).
	var past: Array = []
	var stop: Array = []
	for day: int in range(1, 11):
		for at: float in [AFTER_DUSK_S, BEFORE_DAWN_S]:
			var key: int = day * 24 + int(at / DayClock.HOUR_S)
			var stops: bool = IslandRoutes.carrier_stops(route, run_seed, key)
			if stops and stop.is_empty():
				stop = [at, day]
			elif not stops and past.is_empty():
				past = [at, day]
	assert_false(past.is_empty() or stop.is_empty(), "ten nights hold an hour of each")
	if past.is_empty() or stop.is_empty():
		return
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return run_seed
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	var session := shell.session
	var body := session.body(1)
	body.player_input.enabled = false
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.stop()
	assert_eq(String(shell.island.layout.get_meta(ParajeDresser.BASE_META, &"")), "sandbar", "the run's own sandbar")
	var routes := session.get_node("Routes") as IslandRoutes
	assert_true(routes.offered.any(func(offer: RouteData) -> bool: return offer.id == BOAT), "this run's sandbar offers the boat")
	assert_eq(routes.carriers.get(BOAT, &""), &"ramon", "Ramón's boat")
	var boat := routes.sightings.get(BOAT) as RouteSighting
	assert_not_null(boat, "his lamp off the beach")
	if boat == null:
		return
	var said: Array = []
	session.route_refused.connect(func(id: StringName, key: StringName, ref: StringName, _amount: int) -> void: said.append([id, key, ref]))
	_at(past[0], past[1])
	_clear_patrols(session)
	body.global_position = boat.global_position
	routes.discover_check()
	assert_true(routes.is_discovered(BOAT), "seen in its hour")
	_light_fire(session, body.global_position)
	boat.use(body)
	assert_false(routes.has_left(1), "it went past")
	assert_false(session.run_record.has_flag(IslandRoutes.rode_flag(&"ramon")), "a boat that goes past carries no memory")
	assert_eq(said, [[BOAT, RouteRefusal.PASSED, &"ramon"]], "said once, by name")
	assert_eq(shell.hud.notice.shown_text(), "Ramón siguió de largo. ¿No te vio, o no quiso?", "on the lone player's notice row")
	_at(stop[0], stop[1])
	_clear_patrols(session)
	boat._process(0.0)
	boat.use(body)
	assert_true(routes.has_left(1), "aboard Ramón's boat")
	assert_true(session.run_record.has_flag(&"rode_with_ramon"), "the run remembers who carried them")
	assert_eq(shell.crossings.size(), 1)
	if shell.crossings.is_empty():
		return
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, BOAT)
	crossing.plan = CrossingPlan.create(60.0)
	CrossingRig.run(crossing, 60.0)
	await wait_physics_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone player lands")
	assert_eq(String(shell.island.layout.get_meta(ParajeDresser.BASE_META, shell.island.layout.id)), "coast_cay")
	assert_null(shell.session.get_node_or_null("Raft"), "the borrowed boat is not beached")
	# On the first reef Ramón stands by his traps, and his first talk remembers the trip.
	shell.travel.travel(&"reef_traps")
	await wait_process_frames(2)
	LibretaKeeper.of(shell.session).card.clear()
	var keeper := NpcKeeper.of(shell.session)
	var ramon := keeper.body_of(&"ramon")
	assert_not_null(ramon, "Ramón on the first reef")
	if ramon != null:
		var lone := shell.session.body(1)
		lone.global_position = ramon.global_position + Vector2(8.0, 0.0)
		ramon.interactable.use(lone)
		var heard: Array[StringName] = keeper.last_heard.duplicate()
		assert_eq(heard.slice(0, 4), [&"ramon_greet_rode_1", &"ramon_greet_rode_2", &"ramon_greet_4", &"ramon_greet_5"] as Array[StringName], "the trip, then the blue raft")
		# Then his favour: in his own words, or watched ones when the inspector stands on this reef.
		assert_eq(heard.size(), 6)
		assert_string_ends_with(String(heard[-1]), "ramon_la_nasa_offer_2")
		keeper.panel.close()
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


# An entry of state `named` saying one line `line_id`, held by players of `background` ("" holds always).
func _entry(line_id: StringName, priority: int, background: StringName, named: StringName = &"greet") -> DialogueStateData:
	var entry := DialogueStateData.new()
	entry.state = named
	entry.priority = priority
	var line := DialogueLineData.new()
	line.id = line_id
	entry.lines = [line] as Array[DialogueLineData]
	if not background.is_empty():
		var gate := ConditionData.new()
		gate.kind = ConditionData.Kind.BACKGROUND_PRESENT
		gate.ref_id = background
		entry.conditions = [gate] as Array[ConditionData]
	return entry


func _at(seconds: float, day: int) -> void:
	WeatherManager.sky.clock.set_time(seconds, day)
	WeatherManager.sky.advance(0.001)


# The patrol boats far off with their lights out, so no searchlight sees the hail.
func _clear_patrols(session: CoopSession) -> void:
	var spawner := session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	if spawner == null:
		return
	for patrol: Creature in spawner.creatures(&"patrol_boat"):
		patrol.position = Vector2(-4096.0, -4096.0)
		patrol.light_on = false


# A real camp fire, lit, one tile beside `at`, in `in_session`.
func _light_fire(in_session: CoopSession, at: Vector2) -> Node2D:
	var fire := FIRE_SCENE.instantiate() as Node2D
	fire.position = at + Vector2(PlayerBody.TILE_SIZE, 0.0)
	in_session.add_child(fire)
	fire.call(&"light")
	return fire
