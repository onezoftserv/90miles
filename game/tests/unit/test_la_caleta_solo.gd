extends GutTest
## la-caleta (escape-routes "Ramón's cove on the coast cay"; npcs-dialogue "A skipper talks at his
## moored boat"), with exactly 1 player, offline (no hosting, no port, no second peer): on a run
## whose own coast cay rolls the cove, La Esperanza II lies moored in the bay with Ramón beside her.
## His first talk there is about the boat, the price, the seats and the night; later ones rotate his
## boat chat, and with the three nails in hand he says to wait for the dark by day (the boat's prompt
## warns of the patrol, as the raft's) and to climb aboard at night. With two nails boarding starts
## nothing and takes nothing; with three, at night, the lone player rides alone, the nails are paid,
## the boat and Ramón leave the cove, and the run remembers who carried them. On the first reef Ramón stands by his traps and his
## first talk there is a first meeting that opens with the trip, then the trap favour.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ROUTE: StringName = &"esperanza_ii"
const RAMON: StringName = &"ramon"
## Run seeds searched for one whose coast cay rolls the cove.
const SEARCH: int = 40
## Seconds since dawn: 20:15, the first hour of the night.
const AFTER_DUSK_S: float = 427.0

var settings_path: String = UserTmp.path("test_la_caleta_solo_settings.cfg")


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


# The first run seed from 1 whose own coast cay offers the cove; 0 if none.
func _seed_with_cove() -> int:
	for run_seed: int in range(1, SEARCH + 1):
		var resolved: Dictionary = IslandSource.resolve(&"coast_cay", 2, run_seed)
		if IslandRoutes.offered_ids(resolved["layout"]).has(ROUTE):
			return run_seed
	return 0


func test_solo_pays_ramon_three_nails_and_rides_la_esperanza_ii_to_the_first_reef() -> void:
	var run_seed: int = _seed_with_cove()
	assert_gt(run_seed, 0, "one of the first %d runs rolls the cove" % SEARCH)
	if run_seed == 0:
		return
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return run_seed
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.stop()
	shell.travel.travel(&"coast_cay")
	await wait_process_frames(2)
	var session := shell.session
	var lone := session.body(1)
	lone.player_input.enabled = false
	assert_eq(String(shell.island.layout.get_meta(ParajeDresser.BASE_META, &"")), "coast_cay", "the run's own coast cay")
	var routes := session.get_node("Routes") as IslandRoutes
	var route: RouteData = null
	for offer: RouteData in routes.offered:
		if offer.id == ROUTE:
			route = offer
	assert_not_null(route, "this run's coast cay offers La Esperanza II")
	assert_eq(routes.carriers.get(ROUTE, &""), RAMON, "Ramón's boat")
	var boat := routes.sightings.get(ROUTE) as RouteSighting
	var keeper := NpcKeeper.of(session)
	var ramon := keeper.body_of(RAMON)
	assert_not_null(boat, "moored in the bay")
	assert_not_null(ramon, "Ramón beside her")
	if route == null or boat == null or ramon == null:
		return
	assert_true(boat.shown(), "she shows at any hour")
	assert_lte(ramon.global_position.distance_to(boat.global_position), 3.0 * PlayerBody.TILE_SIZE, "he stands by his boat")
	LibretaKeeper.of(session).card.clear()
	# His first talk at the boat: the boat, the price, the seats.
	_talk(lone, ramon)
	assert_eq(keeper.last_heard, [&"ramon_esperanza_ii_greet_1", &"ramon_esperanza_ii_greet_2", &"ramon_esperanza_ii_greet_3", &"ramon_esperanza_ii_greet_4", &"ramon_esperanza_ii_greet_5"] as Array[StringName])
	assert_true(keeper.met(RAMON), "met: the libreta's line follows")
	# trato-junto-al-bote: his panel opened here and every trade was refused without a word.
	for press: int in 12:
		keeper.panel.press()
		keeper.panel.press()
	assert_true(keeper.trade.panel.is_open(), "his talk runs out and he trades")
	PeopleRig.hold(lone, &"coco", 6)
	keeper.trade.advance(1.0)
	assert_true(keeper.trade.panel.choose(0))
	assert_eq(keeper.trade.last_answer, TradeRules.Answer.OK, "beside his boat too")
	assert_eq(lone.inventory.count_id(&"rope"), 1)
	assert_false(keeper.talk_of(RAMON).has_met(lone.get_instance_id()), "his own first talk is still to come")
	keeper.trade.panel.close()
	for slot: InventorySlot in lone.inventory.slots:
		slot.clear()
	_talk(lone, ramon)
	# gente-con-memoria: on the cay with the three houses he speaks of them and not of a guard post.
	var chat: StringName = &"ramon_esperanza_ii_chat_caserio_1" if ConditionCheck.chain_variant_of(lone) == &"caserio" else &"ramon_esperanza_ii_chat_1"
	assert_eq(keeper.last_heard, [chat] as Array[StringName], "later, his boat chat")
	keeper.panel.close()
	# Two nails: boarding starts nothing and takes nothing.
	_clear_patrols(session)
	assert_eq(lone.inventory.add(&"nails", 2), 2)
	lone.global_position = boat.global_position
	boat.use(lone)
	assert_false(routes.has_left(1), "no nails, no ride")
	assert_eq(lone.inventory.count_id(&"nails"), 2, "and he keeps them")
	# Three nails by day: Ramón says to wait for the dark, and the prompt warns that the patrol sees
	# a launch now (a launch it sees does not start, as the raft's).
	assert_eq(lone.inventory.add(&"nails", 1), 1)
	assert_ne(session.climate.phase, DataEnums.DayPhase.NIGHT, "the run starts by day")
	_talk(lone, ramon)
	assert_eq(keeper.last_heard, [&"ramon_esperanza_ii_ready_day_1"] as Array[StringName], "the price is in hand: now the dark")
	keeper.panel.close()
	lone.global_position = boat.global_position
	assert_not_null(LaunchSight.seen_in(session, lone.global_position), "by day the guard watches the whole sea")
	var warned := InteractPrompt.route_launch_lines(route, lone, session, HudText.load_default(), "es")
	assert_eq(warned, PackedStringArray(["De día te ve la lancha.", "Sal de noche o con turbonada."]), "the boat's prompt warns as the raft's")
	# At night, out of any light: he says to climb aboard, and she sails with the lone player.
	_at(AFTER_DUSK_S, 1)
	_clear_patrols(session)
	assert_eq(session.climate.phase, DataEnums.DayPhase.NIGHT)
	assert_null(LaunchSight.seen_in(session, lone.global_position), "no searchlight on the cove")
	assert_eq(InteractPrompt.route_launch_lines(route, lone, session, HudText.load_default(), "es"), PackedStringArray(), "no warning")
	_talk(lone, ramon)
	# One of his night lines (the state's rotation counted the day line too).
	assert_eq(keeper.last_heard.size(), 1)
	assert_has([&"ramon_esperanza_ii_ready_1", &"ramon_esperanza_ii_ready_2"], keeper.last_heard[0] if not keeper.last_heard.is_empty() else &"", "climb aboard")
	keeper.panel.close()
	var sailed: Array[StringName] = []
	keeper.skippers.sailed_off.connect(func(id: StringName) -> void: sailed.append(id))
	lone.global_position = boat.global_position
	boat.use(lone)
	assert_true(routes.has_left(1), "aboard La Esperanza II")
	assert_eq(routes.route_left_by(1), ROUTE)
	assert_eq(lone.inventory.count_id(&"nails"), 0, "three nails paid")
	assert_true(session.run_record.has_flag(&"rode_with_ramon"), "the run remembers who carried them")
	assert_true(boat.gone, "the boat left the cove")
	assert_false(routes.carrier_ready(route), "one boatload")
	assert_eq(sailed, [RAMON], "Ramón sailed with her")
	assert_null(keeper.body_of(RAMON), "his body left the cove")
	assert_true(keeper.skippers.is_gone(RAMON, 2), "a reload of the cove does not stand him")
	assert_eq(shell.crossings.size(), 1)
	if shell.crossings.is_empty():
		return
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, ROUTE)
	assert_eq(crossing.route.vessel, DataEnums.Vessel.BOAT)
	crossing.plan = CrossingPlan.create(60.0)
	CrossingRig.run(crossing, 60.0)
	await wait_physics_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone player lands")
	assert_eq(shell.travel.history.current_index(), 3, "the first reef")
	assert_null(shell.session.get_node_or_null("Raft"), "his boat is not beached")
	# On the first reef Ramón stands by his traps, and the talk there is a first meeting that opens
	# with the trip and asks the favour.
	LibretaKeeper.of(shell.session).card.clear()
	var reef_keeper := NpcKeeper.of(shell.session)
	var at_traps := reef_keeper.body_of(RAMON)
	assert_not_null(at_traps, "Ramón on the first reef: the cove did not use up his islands")
	if at_traps != null:
		_talk(shell.session.body(1), at_traps)
		var heard: Array[StringName] = reef_keeper.last_heard.duplicate()
		assert_eq(heard.slice(0, 4), [&"ramon_greet_rode_1", &"ramon_greet_rode_2", &"ramon_greet_4", &"ramon_greet_5"] as Array[StringName], "the trip, then the blue raft")
		assert_eq(heard.size(), 6)
		assert_string_ends_with(String(heard[-1]), "ramon_la_nasa_offer_2")
		reef_keeper.panel.close()
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_solo_on_a_coast_cay_without_the_cove_finds_no_boat_and_no_ramon() -> void:
	var run_seed: int = 0
	for candidate: int in range(1, SEARCH + 1):
		var resolved: Dictionary = IslandSource.resolve(&"coast_cay", 2, candidate)
		if not IslandRoutes.offered_ids(resolved["layout"]).has(ROUTE):
			run_seed = candidate
			break
	assert_gt(run_seed, 0, "one of the first %d runs has no cove" % SEARCH)
	if run_seed == 0:
		return
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return run_seed
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.stop()
	shell.travel.travel(&"coast_cay")
	await wait_process_frames(2)
	var routes := shell.session.get_node("Routes") as IslandRoutes
	assert_eq(routes.offered.map(func(offer: RouteData) -> StringName: return offer.id), [&"raft"], "the raft alone")
	assert_false(routes.sightings.has(ROUTE), "no boat in the bay")
	assert_null(NpcKeeper.of(shell.session).body_of(RAMON), "and no Ramón")


func _at(seconds: float, day: int) -> void:
	WeatherManager.sky.clock.set_time(seconds, day)
	WeatherManager.sky.advance(0.001)


func _talk(player: PlayerBody, npc: NpcBody) -> void:
	player.global_position = npc.global_position + Vector2(8.0, 0.0)
	npc.interactable.use(player)


# The patrol boats far off with their lights out, so no searchlight sees the launch.
func _clear_patrols(session: CoopSession) -> void:
	var spawner := session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	if spawner == null:
		return
	for patrol: Creature in spawner.creatures(&"patrol_boat"):
		patrol.position = Vector2(-4096.0, -4096.0)
		patrol.light_on = false
