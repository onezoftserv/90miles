extends GutTest
## la-corriente with exactly 1 player, offline (no hosting, no port, no second peer), through the game
## shell on a line of the sandbar, the rocky key and a reef (test_la_piedra_solo's): a raft launched
## from the sandbar (a drawn island: the coast) sails dead straight; one launched from the rocky key (a
## mid chain) rides the Gulf Stream: the HUD opens with its line and shows the drift gauge, and the lone
## rider aboard steers it to 2.5 tiles in 10 s; in the water the raft is carried at the whole push, and
## carried to the line the rider lands on the reef 30 energy down with no raft beached there. The
## crossing's plan is written bare after the launch (as the other shell crossing tests do), so only the
## Stream moves the raft.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const CHAIN: StringName = &"rock_colony"
const NEXT_CHAIN: StringName = &"reef_traps"
## Island 2 of the test's line is the rocky key on this seed, as in test_la_piedra_solo.gd.
const RUN_SEED: int = 1
const LAND_S: float = 20.0
## By day the guard watches the whole sea and refuses every launch: the tests launch at night, the
## island's boats sent away.
const NIGHT_S: float = DayClock.NIGHT_START_S + 10.0

var settings_path: String = UserTmp.path("test_la_corriente_solo_settings.cfg")
var text: CrossingText = CrossingText.standard()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(PIEDRA_SOLO._piedra_journey())
	ChainVariants.pin(CHAIN, &"")
	ChainVariants.pin(NEXT_CHAIN, &"")


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


static func _on_island_now(shell: GameShell, chain: StringName, index: int) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == chain and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_%d" % [chain, index])


# The lone player builds the island's raft and launches it at night, the island's patrol boats sent
# away and held there (a boat in sight refuses the launch); the crossing with its plan written bare
# for `length_s`, or null.
func _launch_raft(shell: GameShell, length_s: float) -> Crossing:
	WeatherManager.stop()
	var sky: WorldSky = shell.session.sky if shell.session.sky != null else WeatherManager.sky
	sky.start_at(NIGHT_S)
	for boat: Creature in LaunchSight.boats_of(shell.session):
		boat.set_physics_process(false)
		(boat.brain as PatrolRoute).enter(PatrolRoute.State.AWAY)
		boat.state_id = PatrolRoute.State.AWAY
	var body := shell.session.body(1)
	var site := shell.session.get_node_or_null("RaftSite") as BuildSite
	assert_not_null(site, "the island has a raft site")
	if site == null:
		return null
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft, "the raft is built")
	if raft == null:
		return null
	body.global_position = raft.global_position
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	if shell.crossings.is_empty():
		return null
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(length_s)
	return crossing


func test_solo_a_raft_from_the_sandbar_sails_straight() -> void:
	var shell := _shell()
	await wait_process_frames(2)
	assert_eq(shell.travel.distance_band(), DataEnums.DistanceBand.COAST, "the sandbar is the coast")
	var crossing := _launch_raft(shell, 60.0)
	if crossing == null:
		return
	assert_false(crossing.in_stream, "no Stream off the coast")
	assert_eq(crossing.route.current_tiles_per_s, 0.0)
	var hud := crossing.get_node("Hud") as CrossingHud
	assert_false(hud.shows_drift(), "no drift gauge")
	assert_ne(hud.current_line("es"), CrossingText.pick(text.stream_opening, "es"), "and no Stream line")
	CrossingRig.run(crossing, 10.0)
	assert_eq(crossing.drift.offset_tiles, 0.0, "a coast raft never drifts")


func test_solo_from_the_rocky_key_the_stream_carries_the_raft_past_the_reef() -> void:
	var shell := _shell()
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return _on_island_now(shell, CHAIN, 2), LAND_S)
	assert_true(_on_island_now(shell, CHAIN, 2), "on the rocky key")
	if not _on_island_now(shell, CHAIN, 2):
		return
	await wait_process_frames(2)
	assert_eq(shell.travel.distance_band(), DataEnums.DistanceBand.MID, "a mid chain")
	assert_false(shell.travel.is_final_crossing())
	var crossing := _launch_raft(shell, 101.0)
	if crossing == null:
		return
	var body := shell.session.body(1)
	assert_true(crossing.in_stream, "the crossing rides the Gulf Stream")
	assert_eq(crossing.route.current_tiles_per_s, 1.0, "the raft is given the push")
	var hud := crossing.get_node("Hud") as CrossingHud
	assert_true(hud.shows_drift(), "the drift gauge shows")
	assert_eq(hud.current_line("es"), CrossingText.pick(text.stream_opening, "es"), "the HUD opens with the Stream's line")
	CrossingRig.run(crossing, 10.0)
	assert_almost_eq(crossing.drift.offset_tiles, 2.5, 0.05, "steered from aboard: 2.5 tiles in 10 s")
	crossing.throw_in(1)
	CrossingRig.run(crossing, 20.0)
	assert_almost_eq(crossing.drift.offset_tiles, 22.5, 0.1, "nobody aboard: the whole push")
	crossing.bring_aboard(1)
	CrossingRig.run(crossing, 70.0)
	assert_almost_eq(crossing.drift.offset_tiles, 40.0, 0.01, "at the line by 100 s")
	CrossingRig.run(crossing, 0.9)
	assert_false(crossing.finished)
	body.meters.set_value(DataEnums.Meter.ENERGY, 100.0)
	CrossingRig.run(crossing, 0.2)
	assert_true(crossing.finished, "the crossing still ends on time")
	assert_almost_eq(body.meters.energy, 100.0 - DriftTuning.standard().overshoot_energy, 1.0, "carried past: 30 energy")
	await wait_until(func() -> bool: return _on_island_now(shell, NEXT_CHAIN, 3), LAND_S)
	assert_true(_on_island_now(shell, NEXT_CHAIN, 3), "the rider lands on the island the party chose")
	assert_null(shell.session.get_node_or_null("Raft"), "the Stream kept the raft")
	assert_not_null(shell.session.get_node_or_null("RaftSite"), "an empty site")
	assert_almost_eq(shell.session.body(1).meters.energy, 70.0, 2.0, "and lands 30 energy down")
