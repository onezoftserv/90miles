extends GutTest
## la-travesia "The journey", with exactly 1 player, offline (no hosting, no port, no second peer):
## one balsero takes the real travel path through all six islands to the landing. Each leg is a real
## launch from the raft (the host's route start), a real crossing that ends, and the island keeper's
## own travel; the test only hands the player materials and writes each crossing's plan short, as
## the other shell tests do. Every crossing ends with the integrity it started with, so the numbers
## below are the lashing wear alone: 100 → 70 → 40 → 5 (refused: one mend, 40) → 0 (the raft is lost and
## built again on the third reef) → 55 → the landing.
## Re-pinned 2026-12-10 (tuning-pass-1): a mend gives +35, so a raft refused at 5 takes one mend to
## 40, not two of 20 to 45, and 40 less the next wear of 40 loses it one reef sooner.
## el-faro (2026-12-13): island 4 is now a fork; unturned, run seed 1 sails its first offer. The raft's
## numbers are the same. la-piedra (2026-12-13): island 4's pool holds the rocky key too, and run seed 1
## now deals the reef first there.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RUN_SEED: int = 1
const MEND: StringName = &"raft_mend"

var settings_path: String = UserTmp.path("test_la_travesia_run_solo_settings.cfg")
var landings: Array[int] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	landings.clear()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	# los-parajes: the run seed dresses island 1 too, so it is chosen before the run starts.
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	assert_eq(shell.session.world_state["run_seed"], RUN_SEED)
	# No creatures: a patrol boat that sees a launch refuses it, which is another spec's rule.
	shell.island.with_creatures = false
	return shell


func _build_raft(shell: GameShell) -> Raft:
	var body := shell.session.body(1)
	var site := shell.session.get_node("RaftSite") as BuildSite
	assert_eq(site.recipe.inputs, {&"driftwood": 6, &"inner_tube": 2, &"rope": 3} as Dictionary[StringName, int], "one player builds the raft as written")
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	return shell.session.get_node_or_null("Raft") as Raft


func _mend(shell: GameShell, raft: Raft) -> void:
	var body := shell.session.body(1)
	body.inventory.add(&"driftwood", 1)
	body.inventory.add(&"rope", 1)
	body.global_position = raft.work_point.global_position
	assert_true(shell.session.craft_for(CoopSession.HOST_ID, MEND, shell.session.get_path_to(raft)), "a mend opens")
	raft.job.deposit(body)
	assert_true(body.crafter.start_work(raft.job))
	body.crafter.advance(10.0)


# The real launch and a crossing that ends with the integrity it started with. Returns the rolled
# plan's length (the host rolled it by the island's stage).
func _cross(shell: GameShell, raft: Raft) -> float:
	var body := shell.session.body(1)
	body.global_position = raft.global_position
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches from island %d" % shell.travel.history.current_index())
	if shell.crossings.is_empty():
		return 0.0
	var crossing := shell.crossings[0] as Crossing
	var rolled_s: float = crossing.plan.length_s
	crossing.plan = CrossingPlan.create(20.0, [] as Array[RefCounted])
	crossing.tie(1)
	CrossingRig.run(crossing, 20.0)
	return rolled_s


func test_one_balsero_crosses_all_six_islands_and_lands() -> void:
	var shell := _shell()
	var travel: IslandTravel = shell.travel
	travel.journey_landed.connect(func() -> void: landings.append(travel.history.current_index()))
	var body := shell.session.body(1)
	var tuning := CrossingTuning.standard()
	assert_eq(Journey.island_count(), 6)
	# What the raft should have on each island's beach: the wear alone, mended back to 40 when refused.
	var arrives: Array[float] = [0.0, 70.0, 40.0, 5.0, 0.0, 55.0]
	var integrity: float = 0.0
	for index: int in range(1, 7):
		assert_eq(travel.history.current_index(), index, "island %d" % index)
		# el-faro: islands 3 and 4 are forks; unturned, the party sails each seed's first offer
		# (la-piedra: whichever two of the reef, the lighthouse and the rocky key the seed deals).
		var island_id: StringName = travel.heading_for(index)
		assert_eq(travel.history.current_id(), island_id, "island %d is the journey's" % index)
		if Journey.is_fork(index, RUN_SEED):
			assert_eq(island_id, Journey.offers(index, RUN_SEED)[0], "run seed 1 sails its first offer at the fork of island %d" % index)
		assert_eq(travel.islands_reached, index)
		assert_eq(shell.island.journey_index, index, "the island knows its number")
		assert_false(travel.landed, "not landed on island %d" % index)
		assert_ne(travel.check(), IslandTravel.Outcome.OVER, "the run goes on at island %d" % index)
		if index >= 3:
			var expected: Dictionary = IslandSource.resolve(island_id, index, RUN_SEED)
			assert_true(expected["chain"], "island %d is generated" % index)
			assert_eq(shell.island.layout.id, StringName("%s_%d" % [island_id, index]))
			assert_eq(IslandSource.hash_of(shell.island.layout), expected["island_hash"], "the island of run seed 1 at %d" % index)
		else:
			# los-parajes: the handmade islands are dressed from the run seed, and carry its hash.
			var drawn: Dictionary = IslandSource.resolve(Journey.island_id(index), index, RUN_SEED)
			assert_false(drawn["chain"], "island %d is handmade" % index)
			assert_true(drawn["dressed"], "island %d is dressed for run seed 1" % index)
			assert_eq(IslandSource.hash_of(shell.island.layout), drawn["island_hash"], "island %d is dressed for run seed 1" % index)
		var raft := shell.session.get_node_or_null("Raft") as Raft
		if index == 1:
			assert_null(raft, "no raft on the sandbar yet")
		elif arrives[index - 1] > 0.0:
			assert_not_null(raft, "the raft is beached on island %d" % index)
			if raft == null:
				return
			assert_eq(raft.integrity, arrives[index - 1], "the lashings on island %d: %s less %s" % [index, integrity, tuning.wear_at(Journey.stage(index - 1))])
			assert_eq(raft.integrity, tuning.worn(integrity, Journey.stage(index - 1)))
		else:
			assert_null(raft, "the raft did not survive the arrival on island %d" % index)
			assert_eq(tuning.worn(integrity, Journey.stage(index - 1)), 0.0)
		if raft == null:
			raft = _build_raft(shell)
			assert_not_null(raft, "one player builds a raft on island %d" % index)
			if raft == null:
				return
		if IslandRoutes.too_loose(raft.integrity):
			body.global_position = raft.global_position
			assert_false(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "under 30 the launch is refused on island %d" % index)
			assert_false(body.left_island)
			while IslandRoutes.too_loose(raft.integrity):
				_mend(shell, raft)
			assert_eq(raft.integrity, 40.0, "one mend of 35")
		integrity = raft.integrity
		var rolled_s: float = _cross(shell, raft)
		if index == 6:
			# Re-pinned 2026-12-12 (el-estrecho): the final crossing is the Strait, the top (120 s) plus
			# its last stretch (30 s) before the reef line. It was 120.
			assert_eq(rolled_s, 120.0 + EstrechoTuning.standard().extra_s, "the final crossing runs the top, then the Strait's last stretch")
		else:
			var stage_s: float = tuning.stage_length_s * Journey.stage(index)
			assert_between(rolled_s, 60.0 + stage_s, minf(90.0 + stage_s, 120.0), "the crossing from island %d is %d s longer" % [index, int(stage_s)])
		await wait_process_frames(3)
	assert_true(travel.landed, "the party has landed")
	assert_eq(landings, [6] as Array[int], "journey_landed once, leaving island 6")
	assert_eq(travel.check(), IslandTravel.Outcome.OVER, "the run is over")
	assert_eq(travel.islands_reached, 6)
	assert_eq(landings.size(), 1, "checking again lands nobody twice")
	assert_false(body.meters.dead, "alive at mile 90")
	assert_eq(Journey.mile_at(travel.history.current_index() + 1), 90)
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


## A death on the way is not a landing.
func test_a_solo_death_on_the_last_island_does_not_land() -> void:
	var shell := _shell()
	# las-noventa-millas: island 6 is the final bar.
	var last: StringName = Journey.island_id(6)
	shell.session.travel_to(String(last), 6, IslandSource.resolve(last, 6, RUN_SEED)["island_hash"], {1: {"health": 100.0, "energy": 100.0}}, 0.0)
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 6)
	assert_true(shell.travel.on_last_island())
	watch_signals(shell.travel)
	shell.session.body(1).meters.harm(1000.0, DeathCause.OTHER)
	shell.session.body(1).meters.tick(60.0, MeterContext.new())
	assert_true(shell.session.body(1).meters.dead)
	assert_false(shell.travel.landed)
	assert_signal_not_emitted(shell.travel, "journey_landed")
