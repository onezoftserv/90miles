extends GutTest
## a-su-hora (ui-shell "The sky's words wait for open eyes", "A place seen from the water waits for clear air", "By then
## the way is from where they stand", "The warning leaves out what is done", "A mend in hand keeps the goal";
## weather-daynight "No clouds on their way under a downpour", "The guards in the rain send nobody back"; creatures-ai
## "A first sight in the rain names no fire"; crossing "Who needs help goes before a danger already told", "Nobody hides
## from a cutter that sees nothing", "The opening waits for whoever is overboard") with exactly 1 player, offline (no
## hosting, no port, no second peer).

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const CICLON: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const K := CrossingBeat.Kind
const FOG: StringName = &"neblina"
const SQUALL: StringName = &"squall"
const MEND: StringName = &"raft_mend"
const CALM: StringName = &"calm"
const REEF: StringName = &"reef_traps"
const HOLE: StringName = &"hoyo"
const CUTTERS: Array[String] = [CutterTuning.PATH, CutterTuning.AMERICAN_PATH]

var sea: CrossingText = CrossingText.standard()
var tuning: CrossingTuning = CrossingTuning.standard()
var rig: PeopleRig = null
# Whether the lone player's eyes are closed (RunHud's `screen_covered`).
var asleep: bool = false


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	CrossingJobs.learned.clear()
	asleep = false


func after_each() -> void:
	if rig != null:
		rig.after()
		rig = null
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.set_norte(0)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	CrossingJobs.learned.clear()


func _eyes_closed() -> bool:
	return asleep


# --- the sky, and whoever sleeps ----------------------------------------------------------------------------

# A run of one player under a sky of its own.
func _session(at_s: float = 100.0) -> CoopSession:
	var sky := WorldSky.from_catalog(GameState.content)
	sky.start_at(at_s, 31)
	sky.weather.rolls_enabled = false
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.sky = sky
	session.climate = sky.climate
	session.world_state = {"run_seed": 31}
	add_child_autofree(session)
	session.start()
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	assert_true(session.multiplayer.get_peers().is_empty(), "no second peer")
	return session


func _watch(watch: Node, session: CoopSession) -> Node:
	watch.set_process(false)
	watch.set(&"covered", _eyes_closed)
	add_child_autofree(watch)
	watch.call(&"bind", session, 1, null)
	return watch


func _over_head(session: CoopSession) -> String:
	var bubble := session.body(1).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	return bubble.text if bubble != null else ""


func test_solo_the_hud_tells_the_three_watches_when_the_eyes_are_closed() -> void:
	rig = PeopleRig.new(self, "test_a_su_hora_solo")
	rig.before()
	var hud := rig.shell().hud
	for watch: Node in [hud.squall_forecast, hud.norte_watch, hud.weather_watch]:
		assert_eq(watch.get(&"covered"), hud.screen_covered, "%s" % watch.name)


func test_solo_a_squall_felt_in_ones_sleep_is_told_on_waking() -> void:
	var session := _session()
	var watch := _watch(SquallForecast.new(), session) as SquallForecast
	asleep = true
	session.sky.weather.forecast = true
	watch.step()
	assert_eq(watch.last_line, "", "nobody reads it with their eyes closed")
	asleep = false
	watch.step()
	assert_false(watch.last_line.is_empty(), "and it is still to be said")
	assert_eq(_over_head(session), watch.last_line)


func test_solo_a_squall_that_fell_meanwhile_is_not_felt_coming() -> void:
	var session := _session()
	var watch := _watch(SquallForecast.new(), session) as SquallForecast
	asleep = true
	session.sky.weather.forecast = true
	watch.step()
	session.sky.weather.forecast = false
	asleep = false
	watch.step()
	assert_eq(watch.last_line, "")


func test_solo_a_norte_that_built_in_ones_sleep_is_told_once_as_it_is_now() -> void:
	var session := _session()
	var watch := _watch(NorteWatch.new(), session) as NorteWatch
	asleep = true
	session.sky.set_norte(1)
	watch.step()
	session.sky.set_norte(2)
	watch.step()
	assert_eq(watch.last_line, "")
	asleep = false
	watch.step()
	assert_eq(watch.last_line, watch.tuning.line(2, "es"), "the level it has reached")
	var bubble := session.body(1).get_node(NodePath(CoopSession.BUBBLE_NAME))
	bubble.free()
	watch.step()
	assert_eq(_over_head(session), "", "once")


func test_solo_a_weather_that_began_in_ones_sleep_is_told_on_waking_and_one_that_passed_is_not() -> void:
	var session := _session()
	var watch := _watch(WeatherWatch.new(), session) as WeatherWatch
	# This watch reads the one sky of the game.
	asleep = true
	WeatherManager.sky.weather.start_weather(FOG)
	watch.step()
	assert_eq(watch.last_line, "")
	asleep = false
	watch.step()
	assert_false(watch.last_line.is_empty(), "the fog is still there")
	WeatherManager.sky.weather.start_weather(CALM)
	var other := _watch(WeatherWatch.new(), _session()) as WeatherWatch
	asleep = true
	WeatherManager.sky.weather.start_weather(SQUALL)
	other.step()
	WeatherManager.sky.weather.start_weather(CALM)
	asleep = false
	other.step()
	assert_eq(other.last_line, "", "a squall slept through is no news")


func test_solo_nobody_sees_the_clouds_coming_from_under_them() -> void:
	var session := _session()
	var watch := _watch(NorteWatch.new(), session) as NorteWatch
	session.sky.weather.start_weather(SQUALL)
	session.sky.set_norte(1)
	watch.step()
	assert_eq(watch.last_line, "", "it is pouring")
	session.sky.weather.start_weather(CALM)
	watch.step()
	assert_eq(watch.last_line, watch.tuning.line(1, "es"), "said once the rain has stopped")


func test_solo_whoever_sailed_under_the_rain_hears_no_more_of_waiting() -> void:
	var session := _session()
	var watch := _watch(NorteWatch.new(), session) as NorteWatch
	session.sky.weather.start_weather(SQUALL)
	session.sky.set_norte(1)
	watch.step()
	session.body(1).left_island = true
	assert_true(session.off_island(1))
	watch.step()
	session.sky.weather.start_weather(CALM)
	watch.step()
	assert_eq(watch.last_line, "", "\"if I wait, it gets worse\" is for the beach")


func test_the_last_level_waits_for_no_rain() -> void:
	var session := _session()
	var watch := _watch(NorteWatch.new(), session) as NorteWatch
	session.sky.weather.start_weather(SQUALL)
	session.sky.set_norte(watch.tuning.cloud_from_level + 1)
	watch.step()
	assert_eq(watch.last_line, watch.tuning.line(watch.tuning.cloud_from_level + 1, "es"))


# --- far places in the fog ----------------------------------------------------------------------------------

# The lone player just landed on the reef with the blue hole, whose line names a way.
func _by_the_hole() -> GameShell:
	ChainVariants.pin(REEF, HOLE)
	rig = PeopleRig.new(self, "test_a_su_hora_solo")
	rig.before()
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	shell.hud.variant_watch.set_process(false)
	return shell


func _free_mouth(shell: GameShell) -> void:
	var bubble := shell.session.body(1).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
	if bubble != null:
		bubble.free()


func test_solo_what_was_seen_from_the_water_waits_for_the_fog_to_lift() -> void:
	var shell := await _by_the_hole()
	var layout := ChainVariants.layout_on(shell.session)
	assert_string_contains(ChainVariants.landing_line(layout, "es"), VariantWatch.HEADING)
	var watch := VariantWatch.new()
	watch.set_process(false)
	add_child_autofree(watch)
	watch.bind(shell.session, 1, null)
	shell.session.sky.weather.rolls_enabled = false
	shell.session.sky.weather.start_weather(FOG)
	_free_mouth(shell)
	watch.step(VariantWatch.DELAY_S + 0.1)
	watch.step(VariantWatch.STALE_S + 5.0)
	assert_true(watch.told.is_empty(), "nobody saw a hole through that")
	shell.session.sky.weather.start_weather(CALM)
	_free_mouth(shell)
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told.size(), 1, "and it is not old news when the air clears")
	assert_false(watch.last_line.contains(VariantWatch.HEADING))


func test_solo_whoever_reached_the_hole_in_the_fog_is_told_nothing() -> void:
	var shell := await _by_the_hole()
	var watch := VariantWatch.new()
	watch.set_process(false)
	add_child_autofree(watch)
	watch.bind(shell.session, 1, null)
	shell.session.sky.weather.rolls_enabled = false
	shell.session.sky.weather.start_weather(FOG)
	watch.step(0.1)
	var built: IslandLayout = shell.island.built
	var hole: Vector2i = built.poi_cells[ChainVariants.landing_poi(ChainVariants.layout_on(shell.session))]
	shell.session.body(1).global_position = IslandLayout.cell_center(hole + Vector2i(3, 0))
	watch.step(0.1)
	shell.session.body(1).global_position = IslandLayout.cell_center(built.landing_cells()[0])
	shell.session.sky.weather.start_weather(CALM)
	_free_mouth(shell)
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_true(watch.told.is_empty(), "they know where it is")


# lo-que-se-dice-y-lo-que-hay: a talk or a page keeps the line back as the fog does.
func test_solo_whoever_walked_there_while_a_page_was_up_is_told_nothing() -> void:
	var shell := await _by_the_hole()
	var built: IslandLayout = shell.island.built
	var hole: Vector2i = built.poi_cells[ChainVariants.landing_poi(ChainVariants.layout_on(shell.session))]
	for waited: bool in [true, false]:
		var watch := VariantWatch.new()
		watch.set_process(false)
		add_child_autofree(watch)
		watch.bind(shell.session, 1, null)
		watch.screen_shown = waited
		_free_mouth(shell)
		shell.session.body(1).global_position = IslandLayout.cell_center(built.landing_cells()[0])
		watch.step(VariantWatch.DELAY_S + 0.1)
		shell.session.body(1).global_position = IslandLayout.cell_center(hole + Vector2i(3, 0))
		watch.screen_shown = false
		watch.step(0.1)
		assert_eq(watch.told.size(), 0 if waited else 1, "waited: %s" % waited)


func test_solo_a_way_told_late_is_from_where_they_stand() -> void:
	var shell := await _by_the_hole()
	var watch := VariantWatch.new()
	watch.set_process(false)
	add_child_autofree(watch)
	watch.bind(shell.session, 1, null)
	var built: IslandLayout = shell.island.built
	var hole: Vector2i = built.poi_cells[ChainVariants.landing_poi(ChainVariants.layout_on(shell.session))]
	shell.session.body(1).global_position = IslandLayout.cell_center(hole + Vector2i(0, 30))
	assert_eq(watch._heading_key(), VariantWatch.heading_key(hole - built.landing_cells()[0]), "at the landing, as ever")
	shell.session.sky.weather.rolls_enabled = false
	shell.session.sky.weather.start_weather(FOG)
	watch.step(0.1)
	assert_eq(watch._heading_key(), &"heading_north")


# The island whose line `layout` says, as the landing reads it.
func _named(id: StringName, meta: StringName) -> IslandLayoutData:
	var layout := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	layout.set_meta(meta, id)
	return layout


func test_solo_only_a_line_that_names_a_way_waits() -> void:
	var watch := VariantWatch.new()
	autofree(watch)
	watch.session = _session()
	watch.session.sky.weather.start_weather(FOG)
	var bar := _named(&"final_sandbar", IslandLayoutWriter.CHAIN_META)
	var line: String = ChainVariants.landing_line(bar, "es")
	assert_false(line.is_empty() or line.contains(VariantWatch.HEADING), line)
	assert_false(watch._cannot_see(bar), "no way in it: %s" % line)
	var wreck := _named(&"wreck_freighter", IslandLayoutWriter.CHAIN_META)
	assert_string_contains(ChainVariants.landing_line(wreck, "es"), "pa'l este")
	assert_true(watch._cannot_see(wreck), "the way is in its own words")
	watch.session.sky.weather.start_weather(CALM)
	assert_false(watch._cannot_see(wreck))


func test_every_line_that_names_a_way_in_words_says_so_in_its_data() -> void:
	var ways: Array[String] = ["pa'l este", "pa'l oeste", "pa'l norte", "pa'l sur"]
	for id: StringName in GameState.content.list_ids(&"chains"):
		var chain := GameState.content.get_entry(&"chains", id) as ChainData
		assert_eq(chain.landing_line_far, ways.any(func(way: String) -> bool: return chain.landing_line_es.to_lower().contains(way)), "%s" % id)
		for variant: ChainVariantData in chain.variants:
			assert_eq(variant.landing_line_far, ways.any(func(way: String) -> bool: return variant.landing_line_es.to_lower().contains(way)), "%s, %s" % [id, variant.id])
	for id: StringName in GameState.content.list_ids(&"islands"):
		for variant: ChainVariantData in (GameState.content.get_entry(&"islands", id) as IslandLayoutData).variants:
			assert_eq(variant.landing_line_far, ways.any(func(way: String) -> bool: return variant.landing_line_es.to_lower().contains(way)), "%s, %s" % [id, variant.id])


# --- the goal while the mend is worked ----------------------------------------------------------------------

func test_solo_on_the_last_bar_the_goal_stays_until_the_mend_is_done() -> void:
	WeatherManager.sky.start_at(450.0)
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = COAST_CAY
	add_child_autofree(island)
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	island.beach_raft(33.0)
	var raft := session.get_node("Raft") as Raft
	var bar := COAST_CAY.duplicate() as IslandLayoutData
	bar.set_meta(IslandLayoutWriter.CHAIN_META, &"final_sandbar")
	var step := func() -> Objective.Step: return Objective.from(session, 1, bar, HudText.load_default(), "es").step
	assert_eq(step.call(), Objective.Step.LAUNCH, "nothing there to mend her with")
	session.body(1).global_position = raft.work_point.global_position
	assert_true(raft.open_job_for(session.body(1), GameState.content.get_entry(&"recipes", MEND) as RecipeData), "a mend begun")
	var job: RaftJob = raft.job
	assert_not_null(job)
	if job == null:
		return
	assert_eq(step.call(), Objective.Step.LAUNCH, "a mend that waits for its rope holds nobody there")
	job.deposited[Objective.ROPE] = job.recipe.inputs[Objective.ROPE]
	assert_false(job.inputs_complete())
	assert_eq(step.call(), Objective.Step.MEND, "the driftwood lies on the beach")
	for id: StringName in job.recipe.inputs:
		job.deposited[id] = job.recipe.inputs[id]
	for tag: DataEnums.ItemTag in job.recipe.input_tags:
		job.tags_deposited[tag] = job.recipe.input_tags[tag]
	assert_true(job.inputs_complete())
	assert_eq(step.call(), Objective.Step.MEND, "only its work is left")
	raft.finish_job(job.recipe)
	assert_eq(step.call(), Objective.Step.LAUNCH, "and with it done she goes")


# --- the first sight of an insect ---------------------------------------------------------------------------

func test_solo_in_the_rain_nobody_is_sent_to_a_fire() -> void:
	rig = PeopleRig.new(self, "test_a_su_hora_solo")
	rig.before()
	var shell := rig.shell()
	var album := AlbumKeeper.of(shell.session)
	var body := shell.session.body(1)
	for id: StringName in [&"mosquitos", &"jejenes"]:
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		shell.session.sky.weather.start_weather(CALM)
		assert_eq(album._line(data, body), data.sight_line_es, "%s, dry" % id)
		assert_string_contains(data.sight_line_es, "candela")
		shell.session.sky.weather.start_weather(SQUALL)
		assert_eq(album._line(data, body), data.rain_sight_line_es, "%s, in the rain" % id)
		assert_false(data.rain_sight_line_en.contains("by a fire"), data.rain_sight_line_en)


func test_the_rain_lines_are_in_both_languages_and_fit_a_bubble() -> void:
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		assert_eq(data.rain_sight_line_es.is_empty(), data.rain_sight_line_en.is_empty(), "%s" % id)
		assert_lt(data.rain_sight_line_es.length(), 70, "%s" % id)
		assert_lt(data.rain_sight_line_en.length(), 70, "%s" % id)


func test_a_first_sight_orders_nothing_that_is_not_there() -> void:
	var needlefish := GameState.content.get_entry(&"creatures", &"agujon") as CreatureData
	assert_string_contains(needlefish.sight_line_es, "si se prende", "there may be no stove aboard")
	var shark := GameState.content.get_entry(&"creatures", &"reef_shark") as CreatureData
	for line: String in [shark.bleeding_sight_line_es, shark.worn_sight_line_es]:
		assert_false(line.contains("Lejos del agua"), "at sea the fin's call sends them to the edge: %s" % line)


# --- the sea's row ------------------------------------------------------------------------------------------

func _sail(beats: Array[RefCounted] = [], length_s: float = 90.0) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, length_s, beats)
	_hud(crossing).local_peer = 1
	return crossing


func _hud(crossing: Crossing) -> CrossingHud:
	return crossing.get_node(^"Hud") as CrossingHud


func _met(id: StringName, at_s: float) -> CrossingBeat:
	return CrossingBeat.create(at_s, K.FLOTSAM, 3, tuning.flotsam_items.find(id))


# The crossing goes on to `at_s` with its HUD drawn each tenth of a second: every line that was up.
func _read_to(crossing: Crossing, at_s: float) -> Array[String]:
	var told: Array[String] = []
	while crossing.elapsed_s < at_s - 0.001:
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		_hud(crossing)._refresh()
		var line: String = _hud(crossing).shown_line
		if told.is_empty() or told[-1] != line:
			told.append(line)
	return told


func test_solo_only_who_is_in_trouble_goes_before_a_squall_already_called() -> void:
	# The squall's near call is up from 20 s; what is met comes into sight at 24.
	for id: StringName in [&"naufrago", &"tortuga_enredada", &"cardumen", &"otra_balsa"]:
		var met: EncounterTuning = EncounterTuning.of(tuning, id)
		var crossing := _sail([_met(id, 29.0), CrossingBeat.create(30.0, K.SQUALL)])
		var told := _read_to(crossing, 28.0)
		assert_true(told.has(sea.squall_near[0]), "tie down: %s" % [told])
		assert_eq(told.has(met.sight_line[0]), met.needs_help, "%s: %s" % [id, told])


func test_solo_the_dolphins_are_called_with_nothing_else_to_mind() -> void:
	var crossing := _sail([_met(&"cardumen", 29.0)])
	assert_true(_read_to(crossing, 28.0).has(EncounterTuning.of(tuning, &"cardumen").sight_line[0]))


func test_solo_nobody_overboard_is_told_to_stay_aboard() -> void:
	var crossing := _sail()
	crossing.in_stream = true
	var hud := _hud(crossing)
	_read_to(crossing, 1.0)
	assert_eq(hud.shown_line, sea.stream_opening[0])
	crossing.throw_in(1)
	assert_false(_read_to(crossing, 8.0).any(func(line: String) -> bool: return _spanish(sea.stream_opening).has(line)))
	crossing._set_state(1, Crossing.Rider.ABOARD)
	hud._refresh()
	var back := _read_to(crossing, 8.0 + sea.stream_line_s - 0.3)
	assert_true(back.any(func(line: String) -> bool: return _spanish(sea.stream_opening).has(line)), "back on deck it comes back whole: %s" % [back])


func test_solo_with_no_raft_left_nobody_is_told_to_stay_aboard() -> void:
	var crossing := _sail()
	crossing.in_stream = true
	_read_to(crossing, 1.0)
	crossing.throw_in(1)
	_read_to(crossing, 4.0)
	crossing.integrity.hit(crossing.integrity.value)
	assert_false(crossing.vessel_of(1).intact())
	var told := _read_to(crossing, 20.0)
	assert_false(told.any(func(line: String) -> bool: return _spanish(sea.stream_opening).has(line)), "%s" % [told])


func test_solo_a_page_read_whole_does_not_come_back_after_a_swim() -> void:
	var crossing := _sail()
	crossing.in_stream = true
	_read_to(crossing, sea.read_s + 0.4)
	crossing.throw_in(1)
	_read_to(crossing, 6.0)
	crossing._set_state(1, Crossing.Rider.ABOARD)
	var back := _read_to(crossing, 12.0)
	assert_false(back.any(func(line: String) -> bool: return _spanish(sea.stream_opening).has(line)), "%s" % [back])


func _spanish(pairs: PackedStringArray) -> Array[String]:
	var out: Array[String] = []
	for i: int in range(0, pairs.size(), 2):
		out.append(pairs[i])
	return out


# --- the cutter in the fog ----------------------------------------------------------------------------------

func test_solo_nobody_hides_from_a_cutter_that_sees_nothing() -> void:
	for side: int in [CrossingBeat.Side.EAST, CrossingBeat.Side.WEST]:
		var cutter: CutterTuning = CutterTuning.standard()
		WeatherManager.sky.weather.start_weather(FOG)
		var crossing := _sail([CrossingBeat.create(30.0, K.CUTTER, 0, side)])
		_read_to(crossing, 1.0)
		assert_eq(_hud(crossing).shown_line, cutter.warn_fog[0])
		_read_to(crossing, 30.0 - cutter.lead_s + 0.5)
		assert_eq(_hud(crossing).shown_line, (cutter.called_fog_east if side == CrossingBeat.Side.EAST else cutter.called_fog_west)[0])
		WeatherManager.sky.weather.start_weather(CALM)
		assert_eq(CrossingCalls.cutter_warning(crossing, 1, cutter), cutter.warn_start, "with the air clear they are told how to hide")
		assert_eq(CrossingCalls.cutter_called(crossing, 1, cutter, true), cutter.called_east)


func test_solo_the_cutter_is_called_again_as_the_fog_lifts_over_it() -> void:
	var cutter: CutterTuning = CutterTuning.standard()
	WeatherManager.sky.weather.start_weather(FOG)
	var crossing := _sail([CrossingBeat.create(30.0, K.CUTTER, 0, CrossingBeat.Side.EAST)])
	watch_signals(_hud(crossing))
	_read_to(crossing, 30.0 - cutter.lead_s + cutter.line_s + 1.0)
	assert_ne(_hud(crossing).shown_line, cutter.called_east[0])
	# 2026-12-27, la-orilla-del-cangrejo: a cutter that sees nothing asks nothing, so its call is news.
	assert_signal_not_emitted(_hud(crossing), "danger_told", "no red edge in the fog")
	WeatherManager.sky.weather.start_weather(CALM)
	var told := _read_to(crossing, crossing.elapsed_s + 1.0)
	assert_true(told.has(cutter.called_east[0]), "its light shines again: %s" % [told])
	assert_signal_emitted_with_parameters(_hud(crossing), "danger_told", [cutter.called_east[0]])


func test_solo_with_no_fog_the_cutter_is_called_once() -> void:
	var cutter: CutterTuning = CutterTuning.standard()
	var crossing := _sail([CrossingBeat.create(30.0, K.CUTTER, 0, CrossingBeat.Side.EAST)])
	crossing._set_state(1, Crossing.Rider.TIED)
	var told := _read_to(crossing, 30.0)
	assert_eq(told.count(cutter.called_east[0]), 1, "%s" % [told])


func test_both_cutters_have_words_for_the_fog_that_order_no_hiding() -> void:
	for path: String in CUTTERS:
		var cutter := load(path) as CutterTuning
		for pair: PackedStringArray in [cutter.warn_fog, cutter.called_fog_west, cutter.called_fog_east]:
			assert_eq(pair.size(), 2, "%s: Spanish and English" % path)
			for order: String in ["márrate", "luz", "Tie", "light"]:
				assert_false(pair[0].contains(order) or pair[1].contains(order), "%s: %s" % [order, pair])


# --- words that hold where they are read --------------------------------------------------------------------

func test_the_guards_in_the_rain_give_no_order_against_the_goal() -> void:
	var pool := DeathLines.from_catalog(GameState.content, &"voz_propia")
	var squall := GameState.content.get_entry(&"weather", SQUALL) as WeatherData
	var lines: Array[String] = [squall.guard_ashore_line[0]]
	for line: DialogueLineData in pool.pool(&"clima_squall_guard_ashore_line"):
		lines.append(line.text_es)
	assert_gte(lines.size(), 4)
	for line: String in lines:
		for wait: String in ["ellos primero", "Que se vayan", "Yo espero"]:
			assert_false(line.contains(wait), "the goal says to set off: %s" % line)


func test_the_sails_hint_holds_while_the_wind_blows() -> void:
	for id: StringName in [&"lighthouse_caridad", &"wreck_freighter", &"reef_traps"]:
		for row: ChainRouteEntryData in (GameState.content.get_entry(&"chains", id) as ChainData).routes:
			if row.route_id == &"tarp_sail":
				assert_string_contains(row.hint_es, "zarpa mientras sople")
				assert_string_contains(row.hint_en, "leave while it blows")
				assert_false(row.hint_es.contains("espera"), "it is told as the wind begins: %s" % row.hint_es)


func test_no_norte_line_speaks_of_a_still_that_may_not_be_there() -> void:
	var pool := DeathLines.from_catalog(GameState.content, &"voz_propia")
	for level: int in [1, 2, 3]:
		for line: DialogueLineData in pool.pool(StringName("norte_%d" % level)):
			assert_false(line.text_es.to_lower().contains("el destilador quedó"), line.text_es)


# --- the hurricane's warning --------------------------------------------------------------------------------

# The lone player on the storm cay, the watch stepped by hand, nothing over their head.
func _on_the_storm_cay() -> GameShell:
	Journey.use(CICLON.storm_journey())
	ChainVariants.pin(&"storm_family", &"")
	rig = PeopleRig.new(self, "test_a_su_hora_solo")
	rig.before()
	Journey.use(CICLON.storm_journey())
	var shell := rig.shell()
	shell.hud.hurricane_watch.set_process(false)
	shell.hud.variant_watch.set_process(false)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON.on_the_key(shell), 20.0)
	WeatherManager.stop()
	_free_mouth(shell)
	return shell


func _tied_ways() -> Array[String]:
	var ways: Array[String] = [HurricaneTuning.standard().warned_tied_es]
	for line: DialogueLineData in OtrosOjos.ways().pool(&"ciclon_warned_tied"):
		ways.append(line.text_es)
	return ways


func test_solo_with_the_raft_tied_the_warning_sends_nobody_to_it() -> void:
	var shell := await _on_the_storm_cay()
	assert_true(CICLON.on_the_key(shell))
	assert_true(CICLON._tie(shell, CICLON._build_raft(shell)))
	_free_mouth(shell)
	shell.hud.hurricane_watch.step()
	assert_has(_tied_ways(), shell.hud.hurricane_watch.last_line)
	assert_eq(shell.hud.hurricane_watch.told, [HurricaneWatch.WARNED] as Array[StringName], "one moment, once")


func test_solo_tied_while_the_warning_waits_its_turn() -> void:
	var shell := await _on_the_storm_cay()
	var watch := shell.hud.hurricane_watch
	var body := shell.session.body(1)
	var raft: Raft = CICLON._build_raft(shell)
	_free_mouth(shell)
	shell.session.show_bubble(body, "Ya voy.")
	watch.step()
	assert_eq(watch.last_line, HurricaneTuning.standard().warned_es, "tie her, it says, and waits")
	var up := body.get_node(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_eq(up.after.size(), 1)
	raft.tied = true
	watch.step()
	assert_has(_tied_ways(), up.after[0].text, "by its turn she is tied")
	var changed: String = up.after[0].text
	watch.step()
	assert_eq(up.after[0].text, changed, "once")


func test_solo_tied_and_under_a_roof_there_is_nothing_left_to_say() -> void:
	var shell := await _on_the_storm_cay()
	var watch := shell.hud.hurricane_watch
	var body := shell.session.body(1)
	var raft: Raft = CICLON._build_raft(shell)
	_free_mouth(shell)
	shell.session.show_bubble(body, "Ya voy.")
	watch.step()
	raft.tied = true
	body.global_position = IslandLayout.cell_center(CICLON._roofed_cell(shell))
	watch.step()
	assert_true((body.get_node(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble).after.is_empty())


# cada-loco-con-su-tema: the raft came apart on the way, or a boat brought them: there is nothing to tie.
func test_solo_with_no_raft_the_warning_names_none_to_tie() -> void:
	var shell := await _on_the_storm_cay()
	assert_null(shell.session.get_node_or_null(RaftChip.RAFT_NAME))
	shell.hud.hurricane_watch.step()
	var ways: Array[String] = [HurricaneTuning.standard().warned_no_raft_es]
	for line: DialogueLineData in OtrosOjos.ways().pool(&"ciclon_warned_no_raft"):
		ways.append(line.text_es)
	assert_eq(ways.size(), 3)
	assert_has(ways, shell.hud.hurricane_watch.last_line)
	for line: String in ways:
		assert_false(line.contains("Amarra") or line.contains("amarra la"), line)
		assert_string_contains(line, "techo")


func test_the_tied_ways_never_order_the_raft_tied() -> void:
	assert_eq(_tied_ways().size(), 3)
	for line: String in _tied_ways():
		assert_false(line.contains("Amarra") or line.contains("amarra la"), line)
		assert_string_contains(line, "techo")
