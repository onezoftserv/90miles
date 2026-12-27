extends GutTest
## atencion-atencion with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell: the patrol boat, its soldiers and the cutter say the plain line first, then a way this player has not
## read, over several runs of one profile; and a call nobody could read is not used up.

const PATROL_BOAT: CreatureData = preload("res://resources/creatures/patrol_boat.tres")
const COAST: StringName = &"coast_cay"
const NIGHT_S: float = 430.0
const SMOKE: StringName = &"smoke"

var rig: PeopleRig
var shell: GameShell


func before_each() -> void:
	rig = PeopleRig.new(self, "test_atencion_atencion_solo")
	rig.before()
	WeatherManager.sky.weather.rolls_enabled = false


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	rig.after()


func _end_run() -> void:
	RecuerdosKeeper.of(shell.session).close_run(RunSummary.new())
	shell.free()
	shell = null


# The look of the sandbar's boat in sight on its lap at night, in a new run of the same profile.
func _boat_look() -> PatrolLook:
	shell = PeopleRig.SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = rig.settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	await wait_physics_frames(3)
	WeatherManager.stop()
	WeatherManager.sky.start_at(NIGHT_S)
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.apply_phase(WeatherManager.phase())
	spawner.set_physics_process(false)
	var boat: Creature = spawner.creatures(&"patrol_boat")[0]
	boat.set_physics_process(false)
	(boat.brain as PatrolRoute).set_clock(boat.data.patrol.horizon_warning_s + 5.0)
	boat.advance(0.0)
	var look := boat.get_node(^"PatrolLook") as PatrolLook
	look.step(0.0)
	(boat.brain as PatrolRoute).call(&"_raise", SMOKE, shell.session.body(1).global_position, null)
	return look


# What the boat calls about the smoke, `times` times.
func _calls(look: PatrolLook, times: int) -> Array[String]:
	var boat := look.get_parent() as Creature
	var out: Array[String] = []
	for n: int in times:
		if n > 0:
			# la-ultima-lectura: smoke is called out once a minute.
			look.step(PatrolLook.AGAIN_S)
			boat.alert_serial += 1
		look.step(0.0)
		out.append(look.last_line)
	return out


func test_solo_the_boat_has_another_way_each_time_and_in_the_next_run() -> void:
	var ways: PackedStringArray = PATROL_BOAT.patrol.cause_ways(PatrolData.ALERT_CAUSES.find(SMOKE), "es")
	assert_eq(ways.size(), 5)
	var look: PatrolLook = await _boat_look()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")
	assert_eq(_calls(look, 2), Array([ways[0], ways[1]], TYPE_STRING, &"", null), "the plain one first")
	_end_run()
	look = await _boat_look()
	assert_eq(_calls(look, 4), Array([ways[2], ways[3], ways[4], ways[0]], TYPE_STRING, &"", null), "the next run goes on, and round to the oldest")
	_end_run()


func test_solo_a_call_nobody_reads_is_kept_for_later() -> void:
	shell = rig.shell()
	var session: CoopSession = shell.session
	var ways := PackedStringArray(["one", "two"])
	session.body(1).left_island = true
	assert_eq(session.called("boat", ways), "one")
	assert_eq(session.called("boat", ways), "one", "away from the island there is no window to read")
	session.body(1).left_island = false
	assert_eq(session.called("boat", ways), "one")
	assert_eq(session.called("boat", ways), "two")
	assert_eq(session.called("boat", PackedStringArray()), "", "nothing to say")


# What the riders read of the cutter's pass, launched from the coast by the real shell: its hails and, once
# the light is past, how it ended.
func _cutter_pass() -> Array[String]:
	shell = rig.shell()
	await rig.go_to(shell, 2)
	shell.island.with_creatures = false
	var body := shell.session.body(1)
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	var crossing := shell.crossings[0] as Crossing
	crossing.set_physics_process(false)
	var beat := CutterPass.beat_of(crossing.plan)
	assert_not_null(beat, "the crossing out of the coast meets the cutter")
	var tuning: CutterTuning = CutterTuning.standard()
	var out: Array[String] = []
	for n: int in 3:
		crossing.elapsed_s = beat.time_s - tuning.lead_s + tuning.line_s * (n + 1.0) + 0.1
		out.append(crossing.cutter.line_for(crossing, "es"))
		crossing.elapsed_s += tuning.line_s * 0.5
		assert_eq(crossing.cutter.line_for(crossing, "es"), out.back(), "the same words while it shows")
	crossing.cutter.outcome = CrossingCutter.Outcome.PASSED
	crossing.cutter.outcome_at_s = beat.time_s + tuning.sweep_s
	crossing.elapsed_s = crossing.cutter.outcome_at_s + 0.1
	out.append(crossing.cutter.line_for(crossing, "es"))
	return out


# la-ultima-lectura: the hails number `hails`, quoted, and how the light went by, in the riders' own words.
func _pass_of(tuning: CutterTuning, hails: Array[int], how: int) -> Array[String]:
	var out: Array[String] = []
	for at: int in hails:
		out.append("«%s»" % tuning.loudhailer[at])
	out.append(tuning.passed[how])
	return out


func test_solo_the_cutter_has_other_words_on_the_next_run() -> void:
	var tuning: CutterTuning = CutterTuning.standard()
	var first: Array[String] = await _cutter_pass()
	assert_eq(first, _pass_of(tuning, [0, 2, 4], 0), "as it always was")
	_end_run()
	var second: Array[String] = await _cutter_pass()
	assert_eq(second, _pass_of(tuning, [0, 6, 8], 2), "who it is first, then other words (habla-claro)")
	_end_run()
