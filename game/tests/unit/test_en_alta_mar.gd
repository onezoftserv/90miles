extends GutTest
## en-alta-mar: what a cutter's ram looks like and what may cover its warning. With exactly 1 player,
## offline, in the real game from the coast cay (as test_el_guardacostas_solo): from the cutter's call to
## its ram the libreta's page and the spoken needs keep out of the way, and the capture stands before the
## open sea, not the island left behind. And a host with one client over ENet on localhost: the client is
## told which cutter by the host.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0

var settings_path: String = UserTmp.path("test_en_alta_mar_settings.cfg")
var shell: GameShell
var net: NetHarness = null
var huds: Array[RunHud] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.rolls_enabled = false
	huds.clear()


func after_each() -> void:
	for hud: RunHud in huds:
		if is_instance_valid(hud):
			hud.queue_free()
	huds.clear()
	if net != null:
		net.teardown()
		net = null
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _setup(for_session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	for_session.get_parent().add_child(island)
	for_session.terrain = island.terrain
	for_session.climate = island.climate
	for_session.spawn_points = island.spawn_points(false)
	island.furnish(for_session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	for_session.add_child(travel)
	travel.setup(for_session, island)


func _hud(for_session: CoopSession, peer: int) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(for_session, peer, false)
	return hud


# A solo crossing out of the coast cay, its plan cut to a cutter called for `at_s`.
func _at_sea(at_s: float, extra: int) -> Crossing:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.world_state["run_seed"] = 1
	shell.island.with_creatures = false
	shell.travel.travel(&"coast_cay")
	await wait_process_frames(2)
	shell.island.with_creatures = false
	var body := shell.session.body(1)
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	body.global_position = (shell.session.get_node("Raft") as Raft).global_position
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	var crossing := shell.crossings[0] as Crossing
	var beat := CrossingBeat.create(at_s, CrossingBeat.Kind.CUTTER, 0, extra)
	crossing.plan = CrossingPlan.create(at_s + 60.0, [beat] as Array[RefCounted])
	return crossing


func _card() -> LibretaCard:
	for child: Node in shell.hud.get_children():
		if child is LibretaCard:
			return child as LibretaCard
	return null


func test_solo_nothing_covers_the_cutters_warning() -> void:
	var crossing := await _at_sea(30.0, CrossingBeat.Side.EAST)
	var hud: RunHud = shell.hud
	var card := _card()
	assert_not_null(card, "the run's libreta card")
	if card == null:
		return
	card.clear()
	CrossingRig.run(crossing, 10.0)
	card.show_page("Dia 1", "Una pagina.", 5.0)
	card._process(1.0)
	hud.meter_voices.held = false
	assert_false(hud.cutter_bears_down(), "no cutter yet")
	assert_true(card.visible)
	CrossingRig.run(crossing, 30.0 - crossing.cutter.tuning.lead_s - crossing.elapsed_s + 0.5)
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.CALLED)
	assert_true(hud.cutter_bears_down())
	card._process(3.0)
	assert_false(card.visible, "the page steps aside")
	assert_almost_eq(card.time_left(), 4.0, 0.001, "and keeps the time it had")
	card.show_page("Dia 1", "Otra.", 5.0)
	assert_false(card.visible, "a new page waits too")
	await wait_process_frames(2)
	assert_true(hud.meter_voices.held, "nobody talks of their thirst now")
	# The chase is lost: everything comes back.
	crossing.cutter.outcome = CrossingCutter.Outcome.LOST
	crossing.cutter.outcome_at_s = crossing.elapsed_s
	assert_false(hud.cutter_bears_down())
	card._process(0.1)
	assert_true(card.visible)
	await wait_process_frames(2)
	assert_false(hud.meter_voices.held)


func test_solo_a_capture_at_sea_stands_before_the_sea() -> void:
	var crossing := await _at_sea(6.0, CrossingBeat.Side.WEST)
	var keeper := CaptureScene.of(shell.session)
	CrossingRig.run(crossing, 40.0)
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.CAUGHT)
	for i: int in 6:
		await wait_process_frames(1)
		if keeper.playing:
			break
	assert_true(keeper.playing)
	assert_eq(keeper.backdrop, CaptureScene.Backdrop.CUBAN_CUTTER)
	var stage: CaptureStage = shell.hud.capture_stage
	stage.tick(1.0)
	var sea := stage.get_node(^"Sea") as CaptureSea
	assert_true(sea.visible, "the open sea")
	assert_true(sea.show_behind_parent, "behind the bars")
	assert_true(sea.hull.visible and sea.hull.texture != null, "and the cutter")
	assert_eq(stage.frame_target, Vector2.ZERO, "the camera frames nothing on the island left behind")
	for i: int in 64:
		if not keeper.playing:
			break
		keeper.skip()
		await wait_process_frames(1)
	stage.tick(1.0)
	assert_false(sea.visible, "gone with the scene")


func test_the_client_is_told_whose_cutter() -> void:
	net = NetHarness.new(self)
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	var id: int = net.peer_id(client)
	_hud(host, CoopSession.HOST_ID)
	var client_hud := _hud(client, id)
	var leader := host.body(CoopSession.HOST_ID)
	CaptureScene.of(host).play_next(&"beat_captura_us", CaptureScene.Backdrop.AMERICAN_CUTTER)
	var patrol: PatrolData = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	for caught: PlayerBody in [leader, host.body(id)]:
		CaptureRules.capture(caught, leader, patrol)
	CaptureScene.of(host).queue_check()
	assert_true(await wait_until(func() -> bool: return client_hud.staged, TIMEOUT_S), "staged on the client")
	assert_eq(CaptureScene.of(client).backdrop, CaptureScene.Backdrop.AMERICAN_CUTTER)
	client_hud.capture_stage.tick(1.0)
	var sea := client_hud.capture_stage.get_node(^"Sea") as CaptureSea
	assert_true(sea.visible)
	assert_eq(sea.cutter, CaptureScene.Backdrop.AMERICAN_CUTTER, "the white one")
	# The next capture ashore is ashore.
	var guard: int = 0
	while CaptureScene.of(host).playing and guard < 40:
		CaptureScene.of(host).skip()
		guard += 1
	assert_eq(CaptureScene.of(host)._next_backdrop, CaptureScene.Backdrop.ISLAND)


# el-aviso-primero: any danger called, not only the cutter.
func test_solo_a_page_waits_for_the_squalls_call() -> void:
	var crossing := await _at_sea(80.0, CrossingBeat.Side.EAST)
	var card := _card()
	assert_not_null(card, "the run's libreta card")
	if card == null:
		return
	card.clear()
	crossing.plan.events.append(CrossingBeat.create(40.0, CrossingBeat.Kind.SQUALL, 0))
	CrossingRig.run(crossing, 25.0 - crossing.elapsed_s)
	card.show_page("Dia 1", "Una pagina.", 5.0)
	card._process(1.0)
	assert_true(card.visible)
	CrossingRig.run(crossing, 31.0 - crossing.elapsed_s)
	assert_true(shell.hud.danger_called())
	card._process(1.0)
	assert_false(card.visible, "the page steps aside")
	crossing.tie(1)
	CrossingRig.run(crossing, 2.5)
	card._process(0.1)
	assert_true(card.visible, "tied down, it is back")
	assert_almost_eq(card.time_left(), 3.9, 0.001, "with the time it had")
