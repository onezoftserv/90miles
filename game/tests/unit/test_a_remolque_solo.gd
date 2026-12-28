extends GutTest
## a-remolque with exactly 1 player, offline, through the game shell (escape-routes "A boat tows the raft",
## crossing "Beaching by vessel"): the lone player leaves a finished raft on the beach and sails in the
## mended launch. The prompt says the raft comes, the crossing draws it astern, and it lies on the next
## island with the landing's own wear, its fittings and its cajón's load. A boat that breaks loses it; La
## Vieja pulls nothing and her prompt says so; with no raft nobody is told anything.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COPY_ID: StringName = &"test_sandbar_remolque"
const WRECK: StringName = &"wreck_repair"

var settings_path: String = UserTmp.path("test_a_remolque_solo_settings.cfg")
var shell: GameShell
var body: PlayerBody
var routes: IslandRoutes


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", WRECK, &"turtle"] as Array[StringName]
	GameState.content._cache["islands/%s" % COPY_ID] = copy


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The lone player on the first island, a raft at `integrity` on its site (0: none), the launch mended.
func _ashore(integrity: float) -> RouteSighting:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.travel_to(String(COPY_ID), 1, "", {1: {"health": 100.0, "energy": 100.0}}, integrity)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	body = shell.session.body(1)
	body.player_input.enabled = false
	routes = shell.session.get_node("Routes") as IslandRoutes
	routes.share_care(WRECK, true, 7, false)
	var wreck := routes.sightings.get(WRECK) as RouteSighting
	body.global_position = wreck.global_position
	routes.discover_check()
	return wreck


func _raft() -> Raft:
	return shell.session.get_node_or_null("Raft") as Raft


func _set_off(wreck: RouteSighting) -> Crossing:
	wreck.use(body)
	assert_eq(shell.crossings.size(), 1, "gone in the launch")
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(60.0)
	return crossing


func test_solo_the_launch_brings_the_raft_with_all_it_has() -> void:
	var wreck := await _ashore(90.0)
	assert_not_null(_raft())
	_raft().refit([&"raft_cajon"] as Array[StringName])
	var stack := InventorySlot.new()
	stack.item_id = &"nails"
	stack.count = 3
	assert_eq(_raft().restock([stack] as Array[InventorySlot]), 1)
	assert_eq(RaftTow.line_key(wreck.route, wreck.global_position, body, shell.session), &"raft_in_tow")
	var crossing := _set_off(wreck)
	var look := crossing.get_node("Tow") as CrossingTowLook
	look._process(0.1)
	assert_true(look.visible, "the raft is drawn astern")
	CrossingRig.run(crossing, 60.0)
	await wait_frames(2)
	assert_eq(shell.island.layout.id, &"coast_cay")
	assert_not_null(_raft(), "it lies on the next island's site")
	if _raft() == null:
		return
	assert_eq(_raft().integrity, 60.0, "with the landing's own wear and none of the sea's")
	assert_eq(_raft().fittings, [&"raft_cajon"] as Array[StringName])
	assert_eq(_raft().unload_for_crossing().map(func(each: InventorySlot) -> int: return each.count), [3], "and its load")


func test_solo_a_boat_that_breaks_loses_it() -> void:
	var wreck := await _ashore(90.0)
	var crossing := _set_off(wreck)
	crossing.integrity.hit(500.0)
	assert_false(crossing.integrity.intact())
	CrossingRig.run(crossing, 1.0)
	var look := crossing.get_node("Tow") as CrossingTowLook
	look._process(0.1)
	assert_false(look.visible, "gone with the boat")
	for i: int in 30:
		if is_instance_valid(crossing) and not crossing.finished:
			body.meters.energy = 100.0
			CrossingRig.run(crossing, 10.0)
	await wait_frames(3)
	assert_eq(shell.island.layout.id, &"coast_cay", "washed up on the next island")
	assert_null(_raft(), "nothing beached")


# del-agua-a-la-balsa: seen at sea, it is not gone in a frame.
func test_solo_a_boat_that_breaks_drags_it_under() -> void:
	var wreck := await _ashore(90.0)
	var crossing := _set_off(wreck)
	var look := crossing.get_node("Tow") as CrossingTowLook
	var down := crossing.get_node("Wreck") as CrossingWreck
	for each: Node in [look, down]:
		each.set_process(false)
	down.step(0.1)
	look._process(0.1)
	var lay: Vector2 = look.position + look.hull.position
	crossing.integrity.hit(500.0)
	down.step(0.1)
	look._process(0.1)
	assert_false(look.hull.visible)
	assert_eq(down.losses.size(), 2, "the boat, and the raft behind it")
	assert_eq(down.losses[1].center, lay, "it goes where it lay")
	assert_true(look.visible, "its ropes still hold it")
	var frames: int = 0
	while down.losses.any(func(loss: CrossingWreck.Loss) -> bool: return not loss.under) and frames < 100:
		down.step(0.05)
		look._process(0.05)
		frames += 1
	assert_between(frames * 0.05, 2.0, 3.0, "both under in under three seconds")
	assert_false(look.visible)
	look._process(0.1)
	assert_eq(down.losses.filter(func(loss: CrossingWreck.Loss) -> bool: return loss.center == lay).size(), 1, "and only once")


func test_solo_with_no_raft_nothing_is_said_or_beached() -> void:
	var wreck := await _ashore(0.0)
	assert_eq(RaftTow.line_key(wreck.route, wreck.global_position, body, shell.session), &"")
	var crossing := _set_off(wreck)
	var look := crossing.get_node("Tow") as CrossingTowLook
	look._process(0.1)
	assert_false(look.visible)
	CrossingRig.run(crossing, 60.0)
	await wait_frames(2)
	assert_eq(shell.island.layout.id, &"coast_cay")
	assert_null(_raft())


func test_solo_la_vieja_pulls_nothing_and_her_prompt_says_so() -> void:
	await _ashore(90.0)
	var vieja := routes.sightings.get(&"turtle") as RouteSighting
	body.global_position = vieja.global_position
	assert_eq(RaftTow.line_key(vieja.route, vieja.global_position, body, shell.session), &"raft_stays")
	var words := HudText.load_default()
	for key: StringName in [&"raft_in_tow", &"raft_stays"]:
		for locale: String in ["es", "en"]:
			assert_lte(Letra.width_px(words.line(key, locale)), InteractPrompt.STAY_LINE_PX, "%s fits the prompt" % key)


func test_every_boat_tows_and_nothing_else_does() -> void:
	for id: StringName in GameState.content.list_ids(&"routes"):
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		assert_eq(route.tows_raft, route.vessel == DataEnums.Vessel.BOAT, String(route.id))


# mientras-duerme: what was on her and beside her comes along too.
func test_solo_the_raft_in_tow_keeps_her_fire_and_the_heavy_find_beside_her() -> void:
	var wreck := await _ashore(90.0)
	_raft().refit([&"raft_fogon"] as Array[StringName])
	_raft().stove.lit = true
	_raft().stove.burn_left_s = 100.0
	var heavy := HeavyLoads.of(shell.session)
	var motor := heavy.lay(&"wreck_motor", heavy.to_local(_raft().work_point.global_position))
	assert_not_null(motor)
	assert_true(heavy.cargo_for(_raft()).has(motor), "near enough to sail with her")
	var crossing := _set_off(wreck)
	CrossingRig.run(crossing, 60.0)
	await wait_frames(2)
	assert_eq(shell.island.layout.id, &"coast_cay")
	assert_not_null(_raft())
	if _raft() == null:
		return
	assert_true(_raft().stove.lit, "still burning")
	assert_between(_raft().stove.burn_left_s, 1.0, 100.0)
	var brought: Array = HeavyLoads.of(shell.session).loads.filter(func(find: HeavyLoad) -> bool: return find.brought and not find.consumed)
	assert_eq(brought.map(func(find: HeavyLoad) -> StringName: return find.item_id), [&"wreck_motor"], "and the motor lies by her")
