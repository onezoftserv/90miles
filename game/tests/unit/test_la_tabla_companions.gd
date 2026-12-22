extends GutTest
## la-tabla and the companions (npcs-dialogue "Companions"), with exactly 1 player, offline, through
## the real shell: a board carries only the player who rigged it. Marisol (on the sandbar) and Tomás
## (on his reef cay) standing by a board launch stay ashore and call out their refusal on the way;
## a companion with no vessel list stays without a word (no room on a board, not a refusal).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}

var settings_path: String = UserTmp.path("test_la_tabla_companions_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)


func after_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.weather.start_weather(&"calm")
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed whose companion lot holds `id`, and the island it stands on: [seed, island].
func _seed_of(id: StringName) -> Array[int]:
	for run_seed: int in range(1, 300):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		if plan.has(id):
			return [run_seed, plan[id]] as Array[int]
	return [0, 0] as Array[int]


func _run(id: StringName) -> PlayerBody:
	var found: Array[int] = _seed_of(id)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = found[0]
	if found[1] <= 1:
		shell.session.travel_to("sandbar", 1, "", {1: ARRIVAL}, 0.0)
	else:
		var island: GeneratedIsland = ReefSamples.dressed(found[0], found[1])
		shell.session.travel_to("reef_traps", found[1], island.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	return body


func _join(id: StringName, body: PlayerBody) -> CompanionBody:
	var standing := NpcKeeper.of(shell.session).body_of(id)
	if standing == null:
		return null
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return CompanionKeeper.of(shell.session).body_of(id)


# The island offers the board too (as a reef with the shack would); the player holds a rigged board
# in the trade wind, the companion beside them, and uses it.
func _board_away(body: PlayerBody, companion: CompanionBody) -> bool:
	var routes := shell.session.get_node("Routes") as IslandRoutes
	var board := GameState.content.get_entry(&"routes", &"tabla") as RouteData
	if not routes.offered.has(board):
		routes.offered.append(board)
	routes.discovered[&"tabla"] = true
	body.inventory.add(&"tabla_vela", 1)
	companion.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	WeatherManager.sky.weather.start_weather(&"brisa")
	var slot: int = -1
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == &"tabla_vela":
			slot = i
	var names := RouteStay.names(board, body, shell.session, "es")
	assert_eq(names.size(), 1, "the item line names the companion who stays")
	return shell.session.use_for(1, slot, 0, 0)


func test_marisol_will_not_ride_a_board_and_says_so() -> void:
	var body := await _run(&"marisol")
	var marisol := await _join(&"marisol", body)
	assert_not_null(marisol, "Marisol joins on the sandbar")
	if marisol == null:
		return
	assert_true(await _board_away(body, marisol), "the player leaves on the board")
	var keeper := CompanionKeeper.of(shell.session)
	assert_true(String(keeper.last_call).begins_with("marisol_refuse_tabla_"), "she says why, about the board")
	assert_eq(keeper.fates()[&"marisol"], EndingRoleData.NpcEndState.LEFT_BEHIND, "and the board leaves her")


func test_tomas_will_not_ride_a_board_and_says_so() -> void:
	var body := await _run(&"tomas")
	var tomas := await _join(&"tomas", body)
	assert_not_null(tomas, "Tomás joins on his reef cay")
	if tomas == null:
		return
	assert_true(await _board_away(body, tomas), "the player leaves on the board")
	var keeper := CompanionKeeper.of(shell.session)
	assert_true(String(keeper.last_call).begins_with("tomas_refuse_tabla_"), "¿en una tabla? Ni muerto.")
	assert_eq(keeper.fates()[&"tomas"], EndingRoleData.NpcEndState.LEFT_BEHIND)
