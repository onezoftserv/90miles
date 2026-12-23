extends GutTest
## la-tablilla (art-pass "A companion's status drawn on its figure") with exactly 1 player, offline
## (no hosting, no port, no second peer), through the real shell on the real reef: Dayana stands on
## the reef cay the run's companion lot picked, splinting her own broken ankle, and her figure shows
## the splint; one talk and she joins, and her companion figure shows it; aloe and a rag held out to
## her cure the ankle and the splint comes off, and stays off when she turns.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const DAYANA: StringName = &"dayana"
const TOBILLO: StringName = &"tobillo"
const REEF: StringName = &"reef_traps"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
## The longest she looks to a side for once she is along.
const FRONT_S: float = 6.0

var settings_path: String = UserTmp.path("test_la_tablilla_solo_settings.cfg")
var shell: GameShell
## The island the lot stands her on in this test's run.
var her_island: int = 0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed whose lot stands Dayana somewhere.
func _seed() -> int:
	for run_seed: int in range(1, 200):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		if plan.has(DAYANA):
			her_island = plan[DAYANA]
			return run_seed
	return 0


# A solo run on the reef cay the lot picked for her.
func _run() -> PlayerBody:
	var run_seed: int = _seed()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = run_seed
	var island: GeneratedIsland = ReefSamples.dressed(shell.travel.run_seed(), her_island)
	shell.session.travel_to(String(REEF), her_island, island.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func _select(body: PlayerBody, id: StringName) -> void:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return


func test_solo_sees_her_splint_until_the_cure() -> void:
	var body := await _run()
	var talk := NpcKeeper.of(shell.session)
	var standing := talk.body_of(DAYANA)
	assert_not_null(standing, "the lot stood her on island %d" % her_island)
	if standing == null or standing.sprite == null:
		return
	assert_true(StatusOverlays.shows(standing.sprite, TOBILLO), "she stands splinting her own ankle")
	# la-gente-tambien: others turn to who comes near, and the splint is drawn on her front: she keeps to it.
	body.global_position = standing.global_position + Vector2(-2.0 * PlayerBody.TILE_SIZE, 0.0)
	for i: int in 20:
		standing.step(0.1)
	assert_true(StatusOverlays.shows(standing.sprite, TOBILLO), "from any side")
	# One talk and she joins, splinted.
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	assert_true(PeopleRig.say_yes(body, standing), "she asks, and the lone player says yes")
	await wait_process_frames(2)
	var keeper := CompanionKeeper.of(shell.session)
	var dayana := keeper.body_of(DAYANA)
	assert_not_null(dayana, "one talk and she joins")
	if dayana == null or dayana.sprite == null:
		return
	assert_eq(CompanionState.of_node(dayana).statuses, [TOBILLO] as Array[StringName])
	await wait_until(func() -> bool: return StatusOverlays.shows(dayana.sprite, TOBILLO), FRONT_S)
	assert_true(StatusOverlays.shows(dayana.sprite, TOBILLO), "her companion figure shows the splint")
	# Aloe and a rag held out to her: the ankle is cured and the splint comes off.
	dayana.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	body.inventory.add(&"aloe", 1)
	body.inventory.add(&"cloth", 1)
	_select(body, &"aloe")
	dayana.interactable.use(body)
	assert_eq(talk.last_heard, [&"dayana_cured_1"] as Array[StringName], "splinted for good")
	assert_true(CompanionState.of_node(dayana).statuses.is_empty(), "the ankle is cured")
	assert_false(StatusOverlays.shows(dayana.sprite, TOBILLO), "the splint comes off her figure")
	dayana.facing_left = not dayana.facing_left
	assert_false(StatusOverlays.shows(dayana.sprite, TOBILLO), "and stays off when she turns")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
