extends GutTest
## con-otros-ojos (ui-shell "The same news in other words") with exactly 1 player, offline (no hosting, no port,
## no second peer), through the real shell and its HUD: on their first run a player says each thing the way it
## always was; on the next ones another way, until all were said; a thing said twice in a run is not said the
## same way twice; and what they said is kept with the run and, when it ends, with their profile.

const REEF: StringName = &"reef_traps"
const NORTE: StringName = &"norte_1"

var rig: PeopleRig
var shell: GameShell


func before_each() -> void:
	rig = PeopleRig.new(self, "test_con_otros_ojos_solo")
	rig.before()


func after_each() -> void:
	ChainVariants.unpin_all()
	rig.after()


# A run of its own for the same profile, up to the line the player says as the norte's first level comes.
func _norte_line() -> String:
	var watch: NorteWatch = shell.hud.norte_watch
	watch.set_process(false)
	AlbumRig.free_bubble_in(shell.session)
	shell.session.sky.norte = 0
	watch.step()
	shell.session.sky.norte = 1
	watch.step()
	return watch.last_line


func _ways_of(key: StringName, first: String) -> Array[String]:
	var out: Array[String] = [first]
	for line: DialogueLineData in OtrosOjos.ways().pool(key):
		out.append(line.text_es)
	return out


func _end_run() -> void:
	RecuerdosKeeper.of(shell.session).close_run(RunSummary.new())
	shell.free()
	shell = null


func test_solo_each_run_says_it_another_way_until_all_were_said() -> void:
	var said: Array[String] = []
	var ways: Array[String] = _ways_of(NORTE, NorteTuning.standard().line(1, "es"))
	for run: int in ways.size() + 1:
		shell = rig.shell()
		assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
		assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")
		said.append(_norte_line())
		_end_run()
	assert_eq(said.slice(0, ways.size()), ways, "the first run as it always was, then the others")
	assert_eq(said.back(), ways[0], "all said: the one said longest ago")


func test_solo_twice_in_a_run_is_two_ways() -> void:
	shell = rig.shell()
	var ways: Array[String] = _ways_of(NORTE, NorteTuning.standard().line(1, "es"))
	for time: int in ways.size() + 2:
		assert_eq(_norte_line(), ways[time % ways.size()], "time %d" % (time + 1))


func test_solo_reaching_the_same_kind_of_cay_on_the_next_run() -> void:
	ChainVariants.pin(REEF, &"hoyo")
	var said: Array[String] = []
	var plain: String = ""
	for run: int in 2:
		shell = rig.shell()
		await rig.go_to(shell, 3)
		plain = ChainVariants.landing_line(shell.island.layout, "es").split("{rumbo}")[0]
		assert_eq(ChainVariants.landing_key(shell.island.layout), &"llegada_reef_traps_hoyo")
		var bubble: Node = shell.session.body(1).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
		if bubble != null:
			bubble.free()
		shell.hud.variant_watch.step(0.0)
		shell.hud.variant_watch.step(VariantWatch.DELAY_S + 0.1)
		said.append(shell.hud.variant_watch.last_line)
		assert_false(said[run].contains(VariantWatch.HEADING), "the way to the hole is told: %s" % said[run])
		_end_run()
	assert_true(plain.contains("hoyo azul") and said[0].begins_with(plain), said[0])
	assert_true(said[1].begins_with("Hay un hoyo azul"), said[1])


func test_solo_no_squall_is_felt_the_same_way_as_in_the_run_before() -> void:
	var said: Array[String] = []
	for run: int in 3:
		shell = rig.shell()
		var forecast: SquallForecast = shell.hud.squall_forecast
		for squall: int in 3:
			var at: int = forecast.next_index()
			said.append(forecast.tuning.line(at, "es"))
			OtrosOjos.keep(shell.session, StringName("propia_turbonada_%d" % (at + 1)))
		_end_run()
	var different: Dictionary[String, bool] = {}
	for line: String in said:
		different[line] = true
	assert_eq(different.size(), 9, "nine squalls over three runs, nine ways")


func test_solo_what_was_said_is_kept_with_the_run() -> void:
	shell = rig.shell()
	_norte_line()
	var keeper := RecuerdosKeeper.of(shell.session)
	assert_gt(keeper.said_place(&"propia_norte_1_1"), YaDicho.MAX_LINES, "said this run")
	assert_eq(keeper.said_place(&"propia_norte_1_2"), 0, "not said yet")
	keeper.close_run(RunSummary.new())
	assert_true(keeper.perfil.heard_lines.has("propia_norte_1_1"), "and the profile keeps it")
