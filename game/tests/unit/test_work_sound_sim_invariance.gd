extends GutTest
## work-wobble, radio-de-faena and el-monte-suena "never change the simulation" ("Same run with and
## without them"), with exactly 1 player, offline, after test_sound_sim_invariance. A solo sandbar
## by day, a rain catcher and a bench beside the player, runs 480 physics frames of fixed intents
## twice, stepped by hand in the engine's order:
## - once with WorkFx, WorkRadio and MonteAmbience bound to the run and stepped after the simulation
##   every frame (the radio fed by the work tells and reading a DangerState, as the shell wires them);
## - once with none of them.
## Both runs hold interact on the catcher until it comes down (3 s), then walk. Every frame's player,
## meters, inventory, synced state, hold, creatures, structures, pick-ups and sky are equal. The run
## with them did land ticks, throw chips, wobble the catcher, play the radio and the surf, so the
## comparison covers them, and a layer that writes to the run is caught (the guard's own test).
## Each run is built, stepped and freed with no frame awaited.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const FRAMES: int = 480
const RUN_SEED: int = 90
const HOLD_UNTIL: int = 240
const CATCHER_OFFSET: Vector2 = Vector2(8.0, 0.0)
const BENCH_OFFSET: Vector2 = Vector2(0.0, 24.0)


## The guard's own check: a view that writes to the run (a sip of thirst each frame) must be caught.
class MeddlingFx extends WorkFx:
	func step(delta: float) -> void:
		super.step(delta)
		var own: PlayerBody = session.body(local_peer)
		if own != null:
			own.meters.thirst -= 0.01

var island: SandbarIsland
var session: CoopSession
var body: PlayerBody
var spawner: CreatureSpawner
var fx: WorkFx
var radio: WorkRadio
var monte: MonteAmbience
var recorder: Node
var dt: float = 1.0 / 60.0
var day_s: float = 0.0
var meddling: bool = false
var ticks: int = 0
var most_chips: int = 0
var most_wobbles: int = 0
var loudest_radio: float = 0.0
var loudest_surf: float = 0.0
var placed: Array[StringName] = []


func before_all() -> void:
	# The first second of the day phase, found on the sky's own clock.
	WeatherManager.stop()
	for second: int in range(0, 2000, 5):
		WeatherManager.sky.start_at(float(second))
		if WeatherManager.phase() == DataEnums.DayPhase.DAY:
			day_s = float(second) + 5.0
			break
	WeatherManager.stop()


func before_each() -> void:
	dt = 1.0 / float(Engine.physics_ticks_per_second)
	meddling = false
	ticks = 0
	most_chips = 0
	most_wobbles = 0
	loudest_radio = 0.0
	loudest_surf = 0.0
	placed.clear()
	HurtCues.reduce_flashes = false
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	_free_run()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func _build(with_them: bool) -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(day_s)
	WeatherManager.sky.weather.rolls_enabled = false
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	add_child(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.sky = WeatherManager.sky
	session.world_state = {"run_seed": RUN_SEED}
	session.spawn_points = island.spawn_points(true)
	add_child(session)
	island.furnish(session)
	session.start()
	island.place_pickups(session)
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	spawner = session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner._begin()
	spawner.apply_phase(WeatherManager.phase())
	var catcher := session.spawn_structure(GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData, body.position + CATCHER_OFFSET)
	catcher.set_physics_process(false)
	var bench := Workbench.new()
	bench.name = "TestBench"
	bench.position = body.position + BENCH_OFFSET
	session.add_child(bench)
	if with_them:
		recorder = MANAGER_SCRIPT.new()
		add_child(recorder)
		recorder.sfx_played.connect(func(id: StringName) -> void: placed.append(id))
		fx = MeddlingFx.new() if meddling else WorkFx.new()
		fx.audio = recorder
		add_child(fx)
		fx.set_process(false)
		fx.bind(session, CoopSession.HOST_ID)
		fx.ticked.connect(func(_at: Vector2, _material: StringName) -> void: ticks += 1)
		radio = WorkRadio.new()
		radio.audio = recorder
		radio.danger_state = DangerState.new()
		add_child(radio)
		radio.set_process(false)
		radio.bind(session, CoopSession.HOST_ID)
		fx.ticked.connect(radio.note_work)
		monte = MonteAmbience.new()
		monte.audio = recorder
		add_child(monte)
		monte.set_process(false)
		monte.bind(session, CoopSession.HOST_ID)


func _free_run() -> void:
	for node: Node in [fx, radio, monte, recorder, session, island]:
		if is_instance_valid(node):
			remove_child(node)
			node.free()
	fx = null
	radio = null
	monte = null
	recorder = null
	session = null
	island = null
	body = null
	spawner = null


func _intent(frame: int) -> MoveIntent:
	if frame < HOLD_UNTIL:
		return MoveIntent.create(Vector2.ZERO, false, false, frame > 2)
	var directions: Array[Vector2] = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]
	return MoveIntent.create(directions[floori(frame / 60.0) % directions.size()], false, false, false)


# One physics frame in the engine's order, the three layers (if any) after the simulation, then the
# clock.
func _frame(frame: int) -> void:
	body.intent = _intent(frame)
	session._physics_process(dt)
	for creature: Creature in spawner.creatures():
		creature._physics_process(dt)
	body._physics_process(dt)
	body.net._physics_process(dt)
	spawner._physics_process(dt)
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Fire
		if fire != null and session.is_ancestor_of(fire):
			fire._physics_process(dt)
	if fx != null:
		fx.step(dt)
		radio.step(dt)
		monte.step()
		recorder.step_loops(dt)
		most_chips = maxi(most_chips, fx.chip_count())
		most_wobbles = maxi(most_wobbles, fx.wobble_count())
		loudest_radio = maxf(loudest_radio, recorder.loop_target(radio.programme()))
		loudest_surf = maxf(loudest_surf, recorder.loop_target(&"surf"))
	WeatherManager.sky.advance(dt)


func _snapshot() -> Dictionary:
	var sync := body.get_node(^"StateSync") as MultiplayerSynchronizer
	var synced: Dictionary = {}
	for path: NodePath in sync.replication_config.get_properties():
		synced[String(path)] = body.get_node(NodePath(path.get_concatenated_names())).get(path.get_concatenated_subnames())
	var creatures: Array = []
	var structures: Array = []
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature != null:
			creatures.append([String(creature.name), creature.data.id, creature.position, creature.facing, creature.state_id,
				creature.carried.duplicate(), creature.route_t, creature.beam, creature.alert_serial, creature.light_on])
		elif node is Node2D and not node.is_queued_for_deletion():
			structures.append([String(node.name), (node as Node2D).position])
	var pickups: PackedStringArray = []
	for node: Node in session.pickups.get_children():
		if not node.is_queued_for_deletion():
			pickups.append(String(node.name))
	var sites: Array = []
	for node: Node in get_tree().get_nodes_in_group(BuildSite.GROUP):
		var site := node as BuildSite
		if site != null and session.is_ancestor_of(site):
			sites.append([String(site.name), site.progress(), site.built])
	return {
		"position": body.position,
		"synced": synced,
		"meters": [body.meters.health, body.meters.thirst, body.meters.hunger, body.meters.energy, body.meters.heat],
		"inventory": body.inventory.to_net(),
		"hold": [body.interaction_hold.progress_s, body.interaction_hold.completed, is_instance_valid(body.interaction_hold.target)],
		"creatures": creatures,
		"structures": structures,
		"sites": sites,
		"pickups": pickups,
		"sky": [WeatherManager.sky.clock.time_of_day_s, WeatherManager.weather_id()],
	}


func _run(with_them: bool) -> Array[Dictionary]:
	_build(with_them)
	var snapshots: Array[Dictionary] = []
	for frame: int in FRAMES:
		_frame(frame)
		snapshots.append(_snapshot())
	_free_run()
	return snapshots


func test_the_same_run_with_and_without_them_is_the_same() -> void:
	var shown: Array[Dictionary] = _run(true)
	var bare: Array[Dictionary] = _run(false)
	assert_eq(shown.size(), FRAMES)
	assert_eq(bare.size(), FRAMES)
	var first_difference: int = -1
	for i: int in FRAMES:
		if shown[i] != bare[i]:
			first_difference = i
			break
	assert_eq(first_difference, -1, "every frame equal (first difference at frame %d)" % first_difference)
	if first_difference >= 0:
		assert_eq(shown[first_difference], bare[first_difference])
	assert_eq(bare[FRAMES - 1]["inventory"], shown[FRAMES - 1]["inventory"])
	assert_ne(bare[0]["structures"], bare[FRAMES - 1]["structures"], "the catcher came down in the run")


func test_a_layer_that_writes_to_the_run_is_caught() -> void:
	meddling = true
	var shown: Array[Dictionary] = _run(true)
	meddling = false
	var bare: Array[Dictionary] = _run(false)
	assert_ne(shown[1], bare[1], "a view that changes thirst differs by the second frame")


func test_the_run_with_them_showed_and_played_them() -> void:
	_run(true)
	assert_eq(WeatherManager.phase(), DataEnums.DayPhase.DAY, "the run is by day")
	assert_gt(ticks, 3, "the take-down ticked: %d" % ticks)
	assert_gt(most_chips, 1, "chips flew")
	assert_gt(most_wobbles, 0, "the catcher wobbled")
	assert_true(placed.has(&"work_wood"), "the wood tick was heard: %s" % [placed])
	assert_gt(loudest_radio, 0.0, "the radio played")
	assert_gt(loudest_surf, 0.0, "the surf was heard")
