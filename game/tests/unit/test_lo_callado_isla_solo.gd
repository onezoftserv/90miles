extends GutTest
## lo-callado (audio "The arrow post is heard", "The boatman's going is heard", "A plant that gets its name is heard",
## "The old raft is heard coming apart", "Small finds are heard", "A vision has no sound") with exactly 1 player, offline, in runs started from
## the shell as a player starts them, with the listeners the shell attaches: each thing once and from its place, and
## nothing for what was so already. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const NPC_SCENE: PackedScene = preload("res://scenes/npc/npc.tscn")
const YATES := preload("res://tests/unit/test_los_yates_solo.gd")
const HOYO := preload("res://tests/unit/test_el_hoyo_azul_solo.gd")
const HOST: int = CoopSession.HOST_ID
const NONI: StringName = &"noni"
const RUN_SEED: int = 7
const TILE: float = 16.0
const STEP_S: float = 0.1
const LAND_S: float = 20.0
const NONE: Array[StringName] = []


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	## Each one-shot: [id, db, pan, pitch].
	var shots: Array[Array] = []

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0, 1.0])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, pan, pitch])

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func stop_loops() -> void:
		pass


var settings_path: String = UserTmp.path("test_lo_callado_isla_solo.cfg")
var ear: Ear
var shell: GameShell
var body: PlayerBody
var corners: CornerSounds
var world: WorldSounds
var alarms: AlarmSounds


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ear = Ear.new()
	add_child_autofree(ear)


func after_each() -> void:
	shell = null
	Journey.use(null)
	FixtureIslands.take_out()
	ChainVariants.unpin_all()
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	_forget()
	RunSave.enabled = false


func _forget() -> void:
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo run, its player held still, and the three listeners of its HUD stepped by hand into `ear`.
func _run(run_seed: int = RUN_SEED) -> void:
	shell = _open(run_seed)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	await _follow()
	_listen(2.5)
	ear.shots.clear()


func _open(run_seed: int) -> GameShell:
	var opened := SHELL_SCENE.instantiate() as GameShell
	opened.settings_path = settings_path
	opened.seed_source = func() -> int: return run_seed
	add_child_autofree(opened)
	return opened


# The run's player held still, and its listeners in the test's hands.
func _follow() -> void:
	body = shell.session.body(HOST)
	body.player_input.enabled = false
	body.auto_advance = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	corners = shell.hud.get_node(^"CornerSounds") as CornerSounds
	world = shell.hud.get_node(^"WorldSounds") as WorldSounds
	alarms = shell.hud.get_node(^"AlarmSounds") as AlarmSounds
	for sounds: Node in [corners, world, alarms]:
		sounds.set_process(false)
	corners.out.audio = ear
	world.audio = ear
	alarms.out.audio = ear


func _listen(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		corners.step(STEP_S)
		world.step(STEP_S)
		alarms.step(STEP_S)


# What was heard since the last look, of `only` these ids when they are named.
func _heard(only: Array[StringName] = []) -> Array[StringName]:
	var list: Array[StringName] = []
	for shot: Array in ear.shots:
		if only.is_empty() or only.has(shot[0]):
			list.append(shot[0])
	ear.shots.clear()
	return list


func test_the_island_is_whole() -> void:
	await _run()
	assert_not_null(shell.session.get_node_or_null(CornerSounds.RAFT_SITE) as BuildSite, "the raft's site opened, where the old raft is heard")
	assert_eq(StringName(CornerSounds.RAFT_SITE), SandbarIsland.RAFT_SITE_NAME)
	assert_not_null(shell.session.get_node_or_null(NodePath(CornerSounds.TRAVEL_NAME)) as IslandTravel)


# --- the arrow post -------------------------------------------------------------------------------

func test_solo_the_arrow_post_squeaks_round_and_knocks() -> void:
	FixtureIslands.put_in()
	Journey.use(ForkJourney.make([&"chain_b", &"chain_c"] as Array[StringName], &"chain_a"))
	await _run()
	var post: RumboPost = RumboKeeper.of(shell.session).post()
	assert_not_null(post)
	body.global_position = post.global_position + Vector2(-2.0 * TILE, 0.0)
	assert_eq(_heard(), NONE)
	post.use(body)
	_listen(0.3)
	assert_eq(ear.shots.size(), 1)
	assert_eq(ear.shots[0][0], &"arrow_turn")
	assert_eq(float(ear.shots[0][1]), 0.0)
	assert_gt(float(ear.shots[0][2]), 0.0, "from the post")
	_heard()
	for tiles: float in [21.0, 60.0]:
		body.global_position = post.global_position + Vector2(-tiles * TILE, 0.0)
		assert_true(shell.travel.turn_heading(HOST))
		assert_eq(ear.shots.size(), 1, "%s tiles off" % tiles)
		assert_almost_eq(float(ear.shots[0][1]), corners.tuning.arrow_far_db, 0.01, "news for everybody, however far")
		if tiles < world.tuning.hear_tiles:
			assert_gt(float(ear.shots[0][2]), 0.0, "still from the post")
		else:
			assert_eq(float(ear.shots[0][2]), 0.0, "out of its hearing, from no side")
		_heard()
	shell.travel.heading_changed.emit(2, &"chain_c", 9)
	assert_eq(_heard(), [&"arrow_turn"] as Array[StringName], "a friend's hand on it is news to everybody too")
	shell.travel.heading_changed.emit(2, &"chain_c", 0)
	assert_eq(_heard(), NONE, "whoever joins is told of an arrow that turned before")


# --- the boatman ----------------------------------------------------------------------------------

func _yoyo() -> NpcBody:
	var npc := NPC_SCENE.instantiate() as NpcBody
	npc.data = GameState.content.get_entry(&"npcs", &"yoyo") as NpcData
	npc.name = "TestNpc_yoyo"
	shell.session.add_child(npc)
	npc.global_position = body.global_position + Vector2(4.0 * TILE, 0.0)
	return npc


func test_solo_the_boatman_goes_on_his_motor_or_at_the_oars() -> void:
	await _run()
	var boatmen: BoatmanKeeper = NpcKeeper.of(shell.session).boatmen
	var yoyo: NpcBody = _yoyo()
	boatmen.set_job("yoyo", 1, true)
	_listen(0.3)
	_heard()
	yoyo.free()
	boatmen.leave("yoyo", true)
	_listen(world.tuning.away_after_s - 0.2)
	assert_eq(_heard(), NONE, "he goes at dusk, and the bell that warns of the night comes first")
	_listen(6.0)
	assert_eq(ear.shots.size(), 1)
	assert_eq(ear.shots[0][0], &"motor_away")
	assert_gt(float(ear.shots[0][2]), 0.0, "from where he was, though he is not there any more")
	_heard()
	yoyo = _yoyo()
	boatmen.set_job("yoyo", 1, false)
	_listen(0.3)
	_heard()
	yoyo.free()
	boatmen.leave("yoyo", false)
	_listen(world.tuning.away_after_s - 0.2)
	assert_eq(_heard(), NONE)
	_listen(0.4)
	assert_eq(ear.shots.size(), 1, "the first pull")
	_listen(world.tuning.row_away_every_s - 0.4)
	assert_eq(ear.shots.size(), 1, "and time to lift the oars")
	_listen(0.4)
	assert_eq(ear.shots.size(), 2, "before the next")
	_listen(8.0)
	assert_eq(ear.shots.size(), world.tuning.row_away_pulls)
	for i: int in ear.shots.size():
		assert_eq(ear.shots[i][0], &"oar_pull")
		assert_eq(i == 0 or float(ear.shots[i][1]) < float(ear.shots[i - 1][1]), true, "each pull farther off")
	_heard()
	boatmen.leave("yoyo", true)
	_listen(6.0)
	assert_eq(_heard(), NONE, "nobody was seen to go")


func test_solo_the_boatman_of_the_last_island_is_not_heard_on_the_next() -> void:
	await _run()
	var boatmen: BoatmanKeeper = NpcKeeper.of(shell.session).boatmen
	var yoyo: NpcBody = _yoyo()
	var from: Vector2 = yoyo.global_position
	_listen(0.3)
	yoyo.free()
	boatmen.leave("yoyo", false)
	_listen(world.tuning.away_after_s + 0.2)
	assert_eq(_heard([&"oar_pull"]), [&"oar_pull"] as Array[StringName], "his first pull")
	await _land_worn_out()
	body = shell.session.body(HOST)
	body.global_position = from + Vector2(-2.0 * TILE, 0.0)
	_listen(8.0)
	assert_eq(_heard([&"oar_pull"]), NONE, "the rest were left behind")


# The clock turns to dusk and he goes at that very step: the warning is over before he is heard.
func test_solo_dusk_is_heard_before_the_boatman() -> void:
	await _run()
	var boatmen: BoatmanKeeper = NpcKeeper.of(shell.session).boatmen
	var data: BoatmanData = boatmen.boatman_of(&"yoyo")
	var job := BoatmanJob.new()
	job.hurried = true
	job.stayed_s = data.min_stay_s
	assert_false(job.step(STEP_S, DayClock.DUSK_START_S - 1.0, data).has(BoatmanJob.EVENT_LEFT))
	assert_true(job.step(STEP_S, DayClock.DUSK_START_S, data).has(BoatmanJob.EVENT_LEFT), "with the first of the dusk")
	var bell: SoundData = (load(SoundBank.STANDARD_PATH) as SoundBank).entry(alarms.tuning.night_near_id)
	assert_gte(world.tuning.away_after_s, bell.stream.get_length(), "the bell rings out first")


# --- a plant ----------------------------------------------------------------------------------------

func test_solo_a_plant_that_gets_its_name_is_an_idea() -> void:
	await _run()
	var plants: IdentifyKeeper = IdentifyKeeper.of(shell.session)
	assert_true(plants.identify(NONI))
	_listen(0.3)
	assert_eq(_heard([&"recipe_new", &"fresh_page"]), [&"recipe_new"] as Array[StringName], "once, and the page it goes on is that news")
	assert_true(plants.identify(&"jaguey", false))
	_listen(0.3)
	assert_eq(_heard([&"recipe_new"]), NONE, "one they knew from before")


# --- the old raft -----------------------------------------------------------------------------------

func test_solo_the_old_raft_comes_apart_once_the_arrival_is_over() -> void:
	await _run(0)
	await _land_worn_out()
	corners.step(STEP_S)
	assert_eq(_heard([&"take_apart"]), NONE, "not under the screen of the arrival")
	var fade: ScreenFade = ScreenFade.over(corners)
	assert_not_null(fade, "the shell's own fade")
	assert_true(fade.is_busy())
	for i: int in 30:
		corners.step(STEP_S)
	assert_eq(_heard([&"take_apart"]), NONE, "however long that lasts")
	var site := shell.session.get_node(CornerSounds.RAFT_SITE) as Node2D
	body = shell.session.body(HOST)
	body.global_position = site.global_position + Vector2(-3.0 * TILE, 0.0)
	_corners_in_the_clear(corners.tuning.salvage_after_s - 0.2)
	assert_eq(_heard([&"take_apart"]), NONE, "a moment to look round first")
	_corners_in_the_clear(3.0)
	var raft: Array[Array] = ear.shots.filter(func(shot: Array) -> bool: return shot[0] == &"take_apart")
	assert_eq(raft.size(), 1, "once")
	assert_gt(float(raft[0][2]), 0.0, "from the raft's site")


# Lands the lone player on the second island with a raft that the landing takes apart.
func _land_worn_out() -> void:
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = 20.0
	result.launched = 50.0
	result.maximum = 100.0
	result.riders[HOST] = {"health": 90.0, "energy": 60.0, "aboard": true, "dead": false}
	shell.travel._results = [result] as Array[CrossingResult]
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(2)


# `seconds` for CornerSounds with no screen over the island.
func _corners_in_the_clear(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		ScreenFade.over(corners).phase = ScreenFade.Phase.IDLE
		corners.step(STEP_S)


func test_solo_going_on_with_a_kept_run_does_not_take_the_raft_apart_again() -> void:
	RunSave.enabled = true
	await _run(0)
	await _land_worn_out()
	_corners_in_the_clear(3.0)
	assert_eq(_heard([&"take_apart"]), [&"take_apart"] as Array[StringName], "as it landed")
	assert_true(RunSaveKeeper.of(shell.session).leave())
	shell.back_to_title()
	await wait_process_frames(2)
	assert_true(shell.go_on_solo())
	await _follow()
	var site := shell.session.get_node(CornerSounds.RAFT_SITE) as BuildSite
	assert_false(site.deposited.is_empty(), "the kept landing took the raft apart again")
	body.global_position = site.global_position
	_corners_in_the_clear(6.0)
	assert_eq(_heard([&"take_apart"]), NONE, "old news: they heard it when it happened")
	shell._end_run()


# --- small finds ----------------------------------------------------------------------------------

# Lands the lone player on the journey's second island, held still.
func _land(there: Callable) -> void:
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return there.call(shell), LAND_S)
	WeatherManager.stop()
	body = shell.session.body(HOST)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	_listen(0.3)
	_heard()


func test_solo_a_sunken_yacht_is_heard_as_its_hatch_gives() -> void:
	Journey.use(YATES.wreck_journey())
	ChainVariants.pin(YATES.CHAIN, YATES.YATES)
	await _run(YATES.RUN_SEED)
	await _land(YATES.among_the_yachts)
	var vaults := SunkenVaults.of(shell.session)
	assert_not_null(vaults)
	vaults.set_physics_process(false)
	YATES.dive(body, vaults, vaults.spot(0), 3.5)
	assert_eq(vaults.opened_count(), 1)
	assert_eq(_heard([&"find_box"]), [&"find_box"] as Array[StringName])
	var told: PackedInt32Array = vaults.states.duplicate()
	told[1] = SunkenVaults.State.OPENED
	vaults._apply(told, false)
	assert_eq(vaults.opened_count(), 2)
	assert_eq(_heard([&"find_box"]), NONE, "whoever joins finds them open")
	body.global_position = vaults.to_global(vaults.spot(1)) + Vector2(-4.0 * TILE, 0.0)
	vaults.vault_opened.emit(vaults.ids[1], 1)
	assert_eq(ear.shots.size(), 1)
	assert_gt(float(ear.shots[0][2]), 0.0, "from that yacht")
	_heard()
	body.global_position.x -= world.tuning.hear_tiles * TILE
	vaults.vault_opened.emit(vaults.ids[1], 0)
	assert_eq(_heard(), NONE, "and from no farther than a hatch is heard")


func test_solo_each_pull_at_the_motor_in_the_blue_hole_is_heard() -> void:
	Journey.use(HOYO.reef_journey())
	ChainVariants.pin(HOYO.CHAIN, HOYO.HOLE)
	await _run(HOYO.RUN_SEED)
	await _land(HOYO.on_the_hole)
	var dive: HoleDive = HoleDive.of(shell.session)
	assert_not_null(dive)
	assert_eq(dive.poi.id, HOYO.POI)
	dive.set_physics_process(false)
	var bodies: Array[PlayerBody] = [body]
	body.global_position = IslandLayout.cell_center(dive.middle_cell)
	body.meters.energy = 100.0
	body.intent = MoveIntent.create(Vector2.ZERO, false, true)
	for i: int in 35:
		body.advance(STEP_S)
		dive.watch(bodies, STEP_S)
	assert_eq(dive.count, 1)
	assert_eq(_heard([&"heavy_lift"]), [&"heavy_lift"] as Array[StringName], "an engine heaved up from the bottom")
	body.global_position += Vector2(-4.0 * TILE, 0.0)
	dive.dive_counted.emit(2, 3)
	assert_eq(ear.shots.size(), 1)
	assert_gt(float(ear.shots[0][2]), 0.0, "from the hole, for whoever waits on the shore")


# --- visions --------------------------------------------------------------------------------------

func test_solo_a_vision_is_seen_and_not_heard() -> void:
	await _run()
	var view: AparecidosView = shell.hud.aparecidos
	view.set_process(false)
	for creature: Node in shell.session.entities.get_children():
		creature.free()
	var listeners: Array[Node] = []
	for node: Node in shell.hud.get_children():
		if not node.has_method(&"step") or node == view:
			continue
		if node.get(&"out") is CueOut:
			(node.get(&"out") as CueOut).audio = ear
		elif &"audio" in node:
			node.set(&"audio", ear)
		else:
			continue
		node.set_process(false)
		listeners.append(node)
	assert_gt(listeners.size(), 12, "every listener of the HUD")
	body.meters.force_vision()
	var now: Array[float] = [0.0]
	view.clock = func() -> float: return now[0]
	for kind: Aparecidos.Kind in [Aparecidos.Kind.WORLD, Aparecidos.Kind.FALSE_ARROW, Aparecidos.Kind.FALSE_PATROL]:
		var phantom: Aparecidos.Phantom = null
		for slot: int in 400:
			phantom = Aparecidos.in_slot(view.run_seed(), HOST, slot, view.tuning)
			if phantom != null and phantom.kind == kind:
				break
		now[0] = phantom.start_s - 1.0
		var seen: bool = false
		while now[0] < phantom.end_s + 1.0:
			now[0] += STEP_S
			view.step(STEP_S)
			seen = seen or view.shown() != null and view.shown().kind == kind
			for node: Node in listeners:
				if node.get_method_argument_count(&"step") == 0:
					node.call(&"step")
				else:
					node.call(&"step", STEP_S)
		assert_true(seen, "it was there to be seen")
		assert_eq(_heard(), NONE, "and nothing says it was not real, nor that it was")
