extends GutTest
## la-jefa-avisa (escape-routes "The tiger follows a launching raft"), with exactly 1 player, offline:
## a raft that leaves island 5 while el tigre hunts within her hearing radius of the launch sets out
## with the integrity it had (so the lashings floor still reads a whole raft) and carries one pass
## of hers at sea: a shark pass at `boss_pass_at_s`, warned like a fin and named as hers, the lanes
## near it cleared, shooed like a fin, and unshooed it takes her vessel damage. Out of her earshot, or
## driven off, there is no pass. The launch prompt says so first, and the boss bar sits under the
## HUD's rows.

const K := CrossingBeat.Kind
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_la_jefa_avisa_settings.cfg")


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# --- The plan -------------------------------------------------------------------------------------

func test_her_pass_comes_at_its_time_and_clears_the_lanes_near_it() -> void:
	var tuning := CrossingTuning.standard()
	var beats: Array[RefCounted] = [
		CrossingBeat.create(7.5, K.ROCK, 1),
		CrossingBeat.create(9.5, K.FLOTSAM, 2, 0),
		CrossingBeat.create(10.5, K.DEBRIS, -1),
		CrossingBeat.create(14.0, K.ROCK, 0),
	]
	var plan := TigerPass.applied(CrossingPlan.create(60.0, beats), 25.0, tuning)
	assert_not_null(plan.boss_beat, "the plan carries her pass")
	var boss := plan.boss_beat as CrossingBeat
	assert_eq(boss.kind, K.SHARK_PASS)
	assert_almost_eq(boss.time_s, tuning.boss_pass_at_s, 0.001)
	var lane_times: Array[float] = []
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		if beat.is_lane_beat():
			lane_times.append(beat.time_s)
	assert_eq(lane_times, [14.0] as Array[float], "her wake clears 2 s either side; the rock at 14 s stays")
	assert_true(plan.index_of(boss) >= 0, "her beat is one of the plan's")


func test_no_hit_leaves_the_plan_as_it_was() -> void:
	var plan := CrossingPlan.create(60.0, [CrossingBeat.create(9.0, K.ROCK, 0)] as Array[RefCounted])
	var same := TigerPass.applied(plan, 0.0, CrossingTuning.standard())
	assert_same(same, plan)
	assert_null(same.boss_beat)
	assert_eq(same.events.size(), 1)


func test_her_pass_waits_out_a_squalls_blow() -> void:
	var tuning := CrossingTuning.standard()
	var plan := TigerPass.applied(CrossingPlan.create(90.0, [CrossingBeat.create(8.0, K.SQUALL)] as Array[RefCounted]), 25.0, tuning)
	var boss := plan.boss_beat as CrossingBeat
	assert_almost_eq(boss.time_s, 8.0 + tuning.squall_blow_s + tuning.min_gap_s, 0.001, "never in the squall's blow")


func test_her_pass_waits_until_the_cutter_is_done() -> void:
	var tuning := CrossingTuning.standard()
	var cutter := CutterTuning.standard()
	for sweep_s: float in [tuning.boss_pass_at_s - 2.0, tuning.boss_pass_at_s, tuning.boss_pass_at_s + 2.0]:
		var plan := TigerPass.applied(CrossingPlan.create(120.0, [CrossingBeat.create(sweep_s, K.CUTTER, 0, CrossingBeat.Side.WEST)] as Array[RefCounted]), 25.0, tuning)
		var closed_s: float = sweep_s + cutter.sweep_s + cutter.chase_s + cutter.after_s
		assert_gte((plan.boss_beat as CrossingBeat).time_s - tuning.shark_lead_s, closed_s - 0.001, "her fin shows after the cutter's window")
	var tail: Array[RefCounted] = [CrossingBeat.create(tuning.boss_pass_at_s, K.CUTTER, 0, CrossingBeat.Side.WEST), CrossingBeat.create(35.0, K.SQUALL_WARN), CrossingBeat.create(40.0, K.SQUALL)]
	var both := CrossingPlan.create(120.0, tail)
	assert_gte(TigerPass.time_s(both, tuning), both.squall_hit_s() + tuning.squall_blow_s, "past the cutter and the squall right behind it")
	var in_port := TigerPass.applied(CrossingPlan.create(120.0, [CrossingBeat.create(tuning.boss_pass_at_s, K.CUTTER, 0, CrossingBeat.CUTTER_IN_PORT)] as Array[RefCounted]), 25.0, tuning)
	assert_almost_eq((in_port.boss_beat as CrossingBeat).time_s, tuning.boss_pass_at_s, 0.001, "a cutter that stayed in port moves nothing")


# --- At sea ---------------------------------------------------------------------------------------

func _crossing_with_her(hit: float, integrity: float = 100.0) -> Crossing:
	var planned := TigerPass.applied(CrossingPlan.create(60.0), hit, CrossingTuning.standard())
	var crossing := CrossingRig.make(self, &"raft", 1, integrity, 60.0, planned.events)
	crossing.boss_pass = crossing.plan.index_of(planned.boss_beat as CrossingBeat)
	crossing.boss_hit = hit
	return crossing


func test_solo_unshooed_she_takes_her_damage_and_the_raft_still_set_out_whole() -> void:
	var crossing := _crossing_with_her(25.0)
	CrossingRig.run(crossing, 10.0)
	assert_almost_eq(crossing.integrity.value, 75.0, 0.01, "her pass takes her vessel damage")
	assert_almost_eq(crossing.integrity.started, 100.0, 0.01, "the raft set out whole")
	var tuning := CrossingTuning.standard()
	assert_true(tuning.held_whole(crossing.integrity.started, crossing.integrity.maximum), "so the lashings floor still holds")
	assert_almost_eq(tuning.worn(30.0, 3, crossing.integrity.started, crossing.integrity.maximum), tuning.lashing_wear_floor, 0.01, "a raft at 30 after the sea beaches at the floor, not at 0")


func test_solo_shooed_she_takes_nothing() -> void:
	var crossing := _crossing_with_her(25.0)
	CrossingRig.run(crossing, 5.0)
	assert_true(crossing.fins.has(crossing.boss_pass), "her fin is warned like any fin")
	assert_true(crossing.shoo_shark(crossing.boss_pass), "and shooed like one")
	CrossingRig.run(crossing, 6.0)
	assert_almost_eq(crossing.integrity.value, 100.0, 0.01)


func test_a_reef_sharks_pass_still_takes_a_reef_sharks_hit() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(9.0, K.SHARK_PASS, 0, 0)] as Array[RefCounted])
	assert_eq(crossing.boss_pass, -1)
	CrossingRig.run(crossing, 10.0)
	assert_almost_eq(crossing.integrity.value, 100.0 - crossing.tuning.shark_hit, 0.01)


func test_her_pass_is_named_as_hers_on_the_crossing_line() -> void:
	var crossing := _crossing_with_her(25.0)
	var hud := crossing.get_node_or_null("Hud") as CrossingHud
	assert_not_null(hud)
	hud.local_peer = 1
	CrossingRig.run(crossing, 5.0)
	assert_true(hud.current_line("es").begins_with("¡La Jefa por la"), "her line, not a plain fin's: %s" % hud.current_line("es"))
	assert_true(hud.current_line("es").length() <= int(CrossingHud.LINE_RECT.size.x / HudStyle.GLYPH_PX), "it fits the line row")


func test_every_peer_reads_her_pass_from_the_play_state() -> void:
	var crossing := _crossing_with_her(25.0)
	assert_eq(crossing.play_state()["boss"], crossing.boss_pass)
	var copies: Array[RefCounted] = []
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		copies.append(CrossingBeat.create(beat.time_s, beat.kind, beat.lane, beat.extra))
	var other := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, copies)
	other.apply_play({"boss": 99})
	assert_eq(other.boss_pass, -1, "an index past the plan is ignored")
	other.apply_play({"boss": crossing.boss_pass})
	assert_eq(other.boss_pass, crossing.boss_pass, "a client knows which fin is hers")


# --- On the reef ----------------------------------------------------------------------------------

func _land(index: int) -> GameShell:
	NetManager.start_solo()
	var island: GeneratedIsland = ReefSamples.dressed(1, index)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var session := shell.session
	session.world_state["run_seed"] = 1
	session.travel_to("reef_traps", index, island.island_hash, {1: {"health": 100.0, "energy": 100.0}}, 0.0)
	await wait_process_frames(2)
	session.body(1).set_physics_process(false)
	return shell


func _tiger(session: CoopSession) -> Creature:
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var found := spawner.creatures(&"el_tigre")
	return found[0] if not found.is_empty() else null


func test_solo_she_hears_a_launch_within_her_earshot_and_not_beyond() -> void:
	var shell := await _land(5)
	var tiger := _tiger(shell.session)
	assert_not_null(tiger, "island 5 has her")
	if tiger == null:
		return
	var reach: float = tiger.data.hearing_radius_tiles * CreatureNav.TILE
	assert_almost_eq(TigerHunt.ram_for(shell.session, tiger.global_position + Vector2(reach - 8.0, 0.0)), tiger.data.vessel_damage, 0.001, "within earshot")
	assert_almost_eq(TigerHunt.ram_for(shell.session, tiger.global_position + Vector2(reach + 8.0, 0.0)), 0.0, 0.001, "beyond it the launch slips past")
	assert_eq(TigerHunt.rammer(shell.session, tiger.global_position), tiger)
	(tiger.brain as TigerHunt).drive_off(tiger, tiger.global_position + Vector2.LEFT)
	tiger.state_id = tiger.brain.state
	assert_null(TigerHunt.rammer(shell.session, tiger.global_position), "driven off, the way out is clear")


# A raft beached at 100 on island 5, the player at it, no patrol boat to see the launch.
func _ready_to_launch(shell: GameShell) -> Raft:
	for node: Node in get_tree().get_nodes_in_group(Creature.GROUP):
		var creature := node as Creature
		if creature != null and creature.is_patrol():
			creature.get_parent().remove_child(creature)
			creature.queue_free()
	shell.island.beach_raft(100.0)
	var raft := shell.session.get_node_or_null("Raft") as Raft
	if raft != null:
		shell.session.body(1).global_position = raft.global_position
	return raft


func test_solo_a_launch_she_hears_sets_out_whole_and_carries_her_pass() -> void:
	var shell := await _land(5)
	var tiger := _tiger(shell.session)
	var raft := _ready_to_launch(shell)
	assert_not_null(raft)
	if tiger == null or raft == null:
		return
	tiger.global_position = raft.global_position + Vector2(5.0 * CreatureNav.TILE, 0.0)
	var words := HudText.load_default()
	assert_true(InteractPrompt.tiger_lines(raft, shell.session, words, "es").has(words.line(&"tiger_near", "es")), "the launch prompt warns first")
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	var routes := shell.session.get_node("Routes") as IslandRoutes
	assert_almost_eq(routes.departure_integrity[&"raft"], 100.0, 0.01, "it sets out with what it had")
	assert_almost_eq(routes.departure_ram.get(&"raft", 0.0), tiger.data.vessel_damage, 0.01, "she heard it")
	assert_false(shell.crossings.is_empty())
	var crossing := shell.crossings[-1] as Crossing
	assert_true(crossing.boss_pass >= 0, "her pass is in the crossing")
	assert_almost_eq(crossing.integrity.started, 100.0, 0.01)
	assert_almost_eq(crossing.boss_hit, tiger.data.vessel_damage, 0.01)


func test_solo_a_launch_out_of_her_earshot_carries_no_pass() -> void:
	var shell := await _land(5)
	var tiger := _tiger(shell.session)
	var raft := _ready_to_launch(shell)
	if tiger == null or raft == null:
		fail_test("island 5 with a raft and her")
		return
	tiger.global_position = raft.global_position + Vector2((tiger.data.hearing_radius_tiles + 4.0) * CreatureNav.TILE, 0.0)
	assert_true(InteractPrompt.tiger_lines(raft, shell.session, HudText.load_default(), "es").is_empty(), "no warning")
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"))
	var routes := shell.session.get_node("Routes") as IslandRoutes
	assert_false(routes.departure_ram.has(&"raft"))
	var crossing := shell.crossings[-1] as Crossing
	assert_eq(crossing.boss_pass, -1, "no pass of hers")


func test_the_boss_bar_sits_under_the_rows_and_the_libreta_card() -> void:
	var rows_end: float = maxf(ObjectiveRow.BAND.end.y, LibretaCard.UNDER_ROWS.y + 38.0)
	assert_true(BossBar.TOP_PX - BossBar.FONT_PX - 2.0 >= rows_end, "its title starts below the objective row and the libreta card")
