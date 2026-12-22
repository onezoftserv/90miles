extends GutTest
## a-bordo with exactly 1 player, offline (no hosting, no port, no second peer), through the real shell
## on a reef that offers the wreck (island 3), with Papo joined:
## - the wreck's launch prompt says "Papo se queda" while he stands beyond its boarding radius, in the
##   HUD's own prompt too, and says nothing once he stands by it;
## - launched with him beside it, he is drawn seated on the mended launch's deck for the whole crossing,
##   his meters waiting, and nothing is drawn once the party lands with him;
## - launched from far, he stays (left behind) and the crossing draws nobody.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COPY_ID: StringName = &"test_sandbar_a_bordo"
const PAPO: StringName = &"papo"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}

var settings_path: String = UserTmp.path("test_a_bordo_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _run() -> PlayerBody:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", &"wreck_repair"] as Array[StringName]
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.travel_to(String(COPY_ID), 3, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func _keeper() -> CompanionKeeper:
	return CompanionKeeper.of(shell.session)


func _routes() -> IslandRoutes:
	return shell.session.get_node("Routes") as IslandRoutes


func _wreck() -> RouteSighting:
	return _routes().sightings.get(&"wreck_repair") as RouteSighting


func _join(body: PlayerBody) -> CompanionBody:
	var standing := NpcKeeper.of(shell.session).body_of(PAPO)
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return _keeper().body_of(PAPO)


# Bails and mends the wreck until it takes riders, with `body` beside it.
func _mend(body: PlayerBody) -> RouteSighting:
	var wreck := _wreck()
	body.inventory.add(&"nails", 4)
	body.inventory.add(&"resin", 2)
	body.inventory.add(&"bidon", 1)
	body.global_position = wreck.global_position
	_routes().discover_check()
	for i: int in 8:
		wreck.use(body)
	return wreck


func _stay_lines(wreck: RouteSighting, body: PlayerBody) -> PackedStringArray:
	return InteractPrompt.companion_lines(wreck.route, wreck.global_position, body, shell.session, HudText.load_default(), "es")


func _prompt() -> InteractPrompt:
	for node: Node in get_tree().get_nodes_in_group(InteractPrompt.GROUP):
		var prompt := node as InteractPrompt
		if prompt != null and prompt.body == shell.session.body(1):
			return prompt
	return null


func _companions_look(crossing: Crossing) -> CrossingCompanionsLook:
	return crossing.get_node_or_null(^"Companions") as CrossingCompanionsLook


func test_the_launch_warns_he_stays_then_draws_him_aboard() -> void:
	var body := await _run()
	var papo := await _join(body)
	assert_not_null(papo, "Papo joined")
	if papo == null:
		return
	var wreck := _mend(body)
	assert_eq(wreck.stage(), RouteSighting.Stage.RIDE, "the launch takes riders")
	# Beyond the boarding radius: the prompt says he stays.
	papo.global_position = wreck.global_position + Vector2((wreck.route.board_radius_tiles + 4.0) * PlayerBody.TILE_SIZE, 0.0)
	assert_eq(_stay_lines(wreck, body), PackedStringArray(["Papo se queda"]), "the warning names him")
	assert_eq(InteractPrompt.companion_lines(wreck.route, wreck.global_position, body, shell.session, HudText.load_default(), "en"), PackedStringArray(["Papo stays behind"]))
	var prompt := _prompt()
	assert_not_null(prompt, "the HUD's prompt follows the lone player")
	if prompt != null:
		prompt.target = null
		prompt.tick(0.0)
		assert_eq(prompt.target, wreck, "the prompt is over the launch")
		assert_true(prompt.lines().has("Papo se queda"), "the HUD's launch prompt carries the line")
	# Beside the launch: no warning.
	papo.global_position = wreck.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	assert_eq(_stay_lines(wreck, body), PackedStringArray(), "nobody stays")
	# He boards, and he is drawn seated on the mended launch's deck.
	var member: CompanionKeeper.Member = _keeper().members[PAPO]
	member.state.thirst = 70.0
	wreck.use(body)
	assert_true(_routes().has_left(1), "gone in the launch")
	assert_eq(member.where, CompanionKeeper.Where.ABOARD)
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(30.0)
	var look := _companions_look(crossing)
	assert_not_null(look, "the crossing draws its companions")
	if look == null:
		return
	look.step()
	assert_eq(look.shown(), [PAPO] as Array[StringName], "Papo is drawn aboard")
	assert_true(look.seated(PAPO), "seated on the deck")
	assert_true(crossing.deck_rect().has_point(look.sprites[PAPO].global_position))
	CrossingRig.run(crossing, 10.0)
	look.step()
	assert_true(look.seated(PAPO), "still aboard ten seconds on")
	assert_eq(member.state.thirst, 70.0, "his meters wait at sea")
	CrossingRig.run(crossing, 25.0)
	await wait_frames(2)
	assert_eq(member.where, CompanionKeeper.Where.ISLAND, "he lands with the lone player")
	if is_instance_valid(look):
		look.step()
		assert_eq(look.shown(), [] as Array[StringName], "and the crossing draws him no more")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_launched_from_far_he_stays_and_nobody_is_drawn() -> void:
	var body := await _run()
	var papo := await _join(body)
	assert_not_null(papo)
	if papo == null:
		return
	var wreck := _mend(body)
	papo.global_position = wreck.global_position + Vector2(30.0 * PlayerBody.TILE_SIZE, 0.0)
	assert_eq(_stay_lines(wreck, body), PackedStringArray(["Papo se queda"]))
	wreck.use(body)
	assert_true(_routes().has_left(1))
	assert_eq(_keeper().members[PAPO].where, CompanionKeeper.Where.GONE, "left behind, as the line said")
	var crossing := shell.crossings[0] as Crossing
	var look := _companions_look(crossing)
	look.step()
	assert_eq(look.shown(), [] as Array[StringName], "nobody drawn aboard")
