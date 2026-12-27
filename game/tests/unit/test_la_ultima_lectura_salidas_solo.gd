extends GutTest
## la-ultima-lectura, the ways out, the smoke, the guard, the informer and the smugglers, with exactly 1 player,
## offline (no hosting, no port, no second peer): a way off is taught once and waits its turn, the loudspeaker does not
## contradict itself, and whoever has just asked something waits for the answer.

const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const STEP_S: float = 0.1
const SQUALL: StringName = &"squall"
const PATROL_BOAT: StringName = &"patrol_boat"
const EUSEBIO: StringName = &"eusebio"
const FEFA: StringName = &"fefa"
const LANCHEROS: StringName = &"lancheros"
const RAMON_BOAT: StringName = &"esperanza_ii"
const LIGHTHOUSE: StringName = &"lighthouse_caridad"
const P := HudNotice.Priority

var rig: PeopleRig
var shell: GameShell
var body: PlayerBody
var _deal_chance: float = 0.0


func before_each() -> void:
	rig = PeopleRig.new(self, "test_la_ultima_lectura_salidas_solo")
	rig.before()
	_deal_chance = SmugglersData.of(LANCHEROS).deal_chance


func after_each() -> void:
	SmugglersData.of(LANCHEROS).deal_chance = _deal_chance
	Journey.use(null)
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	rig.after()


func _open(run_seed: int = 7) -> void:
	shell = rig.shell(run_seed)
	body = shell.session.body(1)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")


# The run's HUD with its notice row and its route words moved by hand, the row empty.
func _words() -> RouteWords:
	var hud: RunHud = shell.hud
	for node: Node in [hud.notice, hud.notice.pages, hud.route_words, hud.rumbo_words, hud.variant_watch, hud.smoke]:
		node.set_process(false)
	hud.notice.covered = func() -> bool: return false
	hud.notice.pages.busy = func() -> bool: return OwnVoice.in_talk(shell.session)
	hud.notice.pages.clear()
	hud.notice.clear()
	return hud.route_words


# `seconds` of the row: the lines it shows, in order.
func _read(seconds: float) -> PackedStringArray:
	var shown := PackedStringArray()
	for _turn: int in roundi(seconds / STEP_S):
		shell.hud.notice._process(STEP_S)
		shell.hud.route_words.step()
		shell.hud.notice.pages.step(STEP_S)
		var now: String = shell.hud.notice.shown_text()
		if not now.is_empty() and (shown.is_empty() or shown[-1] != now):
			shown.append(now)
	return shown


func _hint(id: StringName, locale: String = "es") -> String:
	return (shell.session.get_node(RouteWords.ROUTES_PATH) as IslandRoutes).hint_of(id, locale)


# As the run's end and the next run's start: what was read is the profile's, and nothing was told yet.
func _next_run(words: RouteWords) -> void:
	var keeper := RecuerdosKeeper.of(shell.session)
	keeper.keep_words()
	keeper._heard.clear()
	words._told.clear()


# --- a way off is taught once ------------------------------------------------------------------------------------

func test_solo_a_hint_read_whole_is_not_said_again_in_the_run() -> void:
	_open()
	var words := _words()
	var pages: PackedStringArray = RouteWords.pages_of(_hint(&"esquife"))
	assert_eq(pages.size(), 2)
	words._on_found(&"esquife")
	assert_eq(_read(2.0), pages.slice(0, 1))
	shell.hud.notice.pages.clear()
	words._on_found(&"esquife")
	assert_eq(_read(20.0), pages, "nobody had read it, so it is told")
	# The guard takes the party back and the cay is built again.
	words._island = 0
	words._on_found(&"esquife")
	assert_eq(_read(20.0), PackedStringArray(), "and once read it is not said again")
	# Nor after the run is kept for another day (its lines come back with it).
	words._told.clear()
	words._on_found(&"esquife")
	assert_eq(_read(20.0), PackedStringArray())


# Alerts cover its first page twice, each time before anybody could read it: the rest of the line is shown, but
# nobody has read it, so the way off is not taken for told.
func test_solo_a_hint_nobody_could_read_is_told_again() -> void:
	_open()
	var words := _words()
	var pages: PackedStringArray = RouteWords.pages_of(_hint(&"esquife"))
	words._on_found(&"esquife")
	_read(1.0)
	shell.hud.notice.show_line("¡Uno!", 2.0, P.ALERT)
	_read(3.0)
	shell.hud.notice.show_line("¡Dos!", 2.0, P.ALERT)
	_read(12.0)
	words._on_found(&"esquife")
	assert_eq(_read(25.0), pages)
	words._on_found(&"esquife")
	assert_eq(_read(25.0), PackedStringArray(), "and then it is told")


# --- from the tower ----------------------------------------------------------------------------------------------

# The lighthouse key for a second island, at the foot of its tower.
func _at_the_lighthouse() -> Lookout:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", LIGHTHOUSE, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)
	ChainVariants.pin(LIGHTHOUSE, &"")
	_open(3)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == LIGHTHOUSE and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % LIGHTHOUSE), 20.0)
	body.player_input.enabled = false
	return shell.session.get_node("Lookout_lighthouse_tower") as Lookout


# The ways off of this cay that have a hint and are still hidden.
func _hidden_ways() -> Array[StringName]:
	var routes := shell.session.get_node(RouteWords.ROUTES_PATH) as IslandRoutes
	var ids: Array[StringName] = []
	for route: RouteData in routes.offered:
		if not routes.is_discovered(route.id) and not routes.hint_of(route.id).is_empty():
			ids.append(route.id)
	return ids


func test_solo_what_the_tower_shows_is_told_once_like_the_rest() -> void:
	var tower := await _at_the_lighthouse()
	var words := _words()
	var ways: Array[StringName] = _hidden_ways()
	assert_gt(ways.size(), 1)
	var first: PackedStringArray = RouteWords.pages_of(_hint(ways[0]))
	words._on_found(ways[0])
	assert_eq(_read(25.0), first)
	tower.use(body)
	var shown: PackedStringArray = _read(90.0)
	assert_gt(shown.size(), 1, "what lies ahead, and another way off")
	for page: String in first:
		assert_false(shown.has(page), "told already: %s" % page)
	var told_there: int = 0
	for id: StringName in ways.slice(1):
		if shown.has(RouteWords.pages_of(_hint(id))[0]):
			told_there += 1
			words._on_found(id)
			assert_eq(_read(25.0), PackedStringArray(), "%s was told from the tower" % id)
	assert_gt(told_there, 0)


func test_solo_from_the_tower_a_way_off_known_from_other_runs_is_only_named() -> void:
	var tower := await _at_the_lighthouse()
	_words()
	var routes := shell.session.get_node(RouteWords.ROUTES_PATH) as IslandRoutes
	var perfil := RecuerdosKeeper.of(shell.session).perfil
	for route: RouteData in routes.offered:
		var row := routes.hint_row(route.id)
		for run: int in RouteWords.RUNS_TO_KNOW if row != null else 0:
			perfil.heard_lines.append(RouteWords._key_of(row, run + 1))
	tower.use(body)
	var shown: PackedStringArray = _read(90.0)
	assert_gt(shown.size(), 1)
	for line: String in shown.slice(1):
		assert_string_contains(line, "Otra salida que ya conoces")


func test_solo_the_third_run_names_the_way_off_and_no_more() -> void:
	_open()
	var words := _words()
	var whole: PackedStringArray = RouteWords.pages_of(_hint(&"dolphins"))
	for run: int in 2:
		words._on_found(&"dolphins")
		assert_eq(_read(20.0), whole, "run %d teaches it" % (run + 1))
		_next_run(words)
	var route := GameState.content.get_entry(&"routes", &"dolphins") as RouteData
	for run: int in 2:
		words._on_found(&"dolphins")
		assert_eq(_read(20.0), PackedStringArray(["Otra salida que ya conoces: %s. Lo que lleva 'tá en la libreta." % route.name_es]))
		_next_run(words)
	words._on_found(&"almendron")
	assert_eq(_read(20.0), RouteWords.pages_of(_hint(&"almendron")), "another way off is taught as ever")
	for id: StringName in GameState.content.list_ids(&"routes"):
		for locale: String in ["es", "en"]:
			var line: String = HudText.load_default().line(RouteWords.KNOWN_LINE, locale) % (GameState.content.get_entry(&"routes", id) as RouteData).get_display_name(locale)
			assert_eq(RouteWords.pages_of(line).size(), 1, line)


# --- and waits its turn ------------------------------------------------------------------------------------------

func test_solo_the_pages_wait_while_somebody_talks() -> void:
	_open()
	var words := _words()
	var panel: NpcTalkPanel = NpcKeeper.of(shell.session).panel
	var papo := GameState.content.get_entry(&"npcs", &"papo") as NpcData
	var line := DialogueLineData.new()
	line.text_es = "Un momento."
	line.text_en = "One moment."
	var whole: PackedStringArray = RouteWords.pages_of(_hint(&"esquife"))
	assert_eq(whole.size(), 2)
	words._on_found(&"esquife")
	assert_eq(_read(1.0), whole.slice(0, 1))
	panel.play(papo, [line] as Array[DialogueLineData])
	assert_true(OwnVoice.in_talk(shell.session))
	assert_eq(OwnVoice.talker(shell.session), &"papo")
	assert_eq(_read(5.0), PackedStringArray(), "no page while Papo talks")
	panel.close()
	assert_eq(_read(NoticePages.page_s(whole[0]) + 1.0), whole, "and the whole of it after")
	panel.play(papo, [line] as Array[DialogueLineData])
	assert_eq(_read(5.0), PackedStringArray())
	panel.close()
	assert_eq(_read(20.0), whole, "its first page again, read long ago or not")
	panel.play(papo, [line] as Array[DialogueLineData])
	_read(1.0)
	panel.close()
	assert_eq(_read(20.0), PackedStringArray(), "and no more of what was read whole")


func test_solo_the_hint_of_whoever_is_talking_is_dropped() -> void:
	_open()
	await rig.go_to(shell, 2)
	var words := _words()
	var routes := shell.session.get_node(RouteWords.ROUTES_PATH) as IslandRoutes
	assert_eq(routes.hint_row(RAMON_BOAT).starter_npc_id, &"ramon")
	var panel: NpcTalkPanel = NpcKeeper.of(shell.session).panel
	var line := DialogueLineData.new()
	line.text_es = "Tres clavos, y te llevo."
	line.text_en = "Three nails and I'll take you."
	routes._keep_told(RAMON_BOAT)
	words._on_found(RAMON_BOAT)
	assert_eq(_read(1.0).size(), 1, "seen from afar, it is told")
	panel.play(GameState.content.get_entry(&"npcs", &"ramon") as NpcData, [line] as Array[DialogueLineData])
	_read(1.0)
	assert_eq(words.pages_left(), 0)
	panel.close()
	assert_eq(_read(20.0), PackedStringArray(), "he said it himself")
	words._on_found(RAMON_BOAT)
	assert_eq(_read(20.0), PackedStringArray(), "for the whole run")
	words._told.clear()
	words._on_found(RAMON_BOAT)
	assert_eq(_read(20.0), PackedStringArray(), "one kept for another day included")
	assert_true(WayOut.lines(shell.session, 1, routes_layout(), HudText.load_default(), "es").has(_hint(RAMON_BOAT)), "and the libreta keeps it")


func routes_layout() -> IslandLayoutData:
	return ChainVariants.layout_on(shell.session)


func test_solo_what_is_left_goes_with_the_island() -> void:
	_open()
	var words := _words()
	words._on_found(&"dolphins")
	assert_eq(_read(1.0).size(), 1)
	body.left_island = true
	words.step()
	assert_eq(shell.hud.notice.shown_text(), "", "at sea the row is the sea's")
	assert_eq(words.pages_left(), 0)
	body.left_island = false
	words._on_found(&"dolphins")
	words._island = 0
	assert_eq(_read(20.0), PackedStringArray(), "nor on another cay")


func test_solo_the_real_hud_holds_them_too() -> void:
	_open()
	var pages: NoticePages = shell.hud.notice.pages
	assert_false(pages.in_talk.call())
	shell.session.show_bubble(body, "¡Mira eso!")
	assert_true(pages.busy.call(), "a bubble of their own to read")
	assert_false(pages.in_talk.call())
	var line := DialogueLineData.new()
	line.text_es = "Un momento."
	line.text_en = "One moment."
	NpcKeeper.of(shell.session).panel.play(GameState.content.get_entry(&"npcs", &"papo") as NpcData, [line] as Array[DialogueLineData])
	assert_true(pages.in_talk.call())


# --- what the hints say ------------------------------------------------------------------------------------------

func test_the_hints_say_what_to_do_and_name_nobody_unknown() -> void:
	var dolphins: int = 0
	for id: StringName in GameState.content.list_ids(&"chains"):
		var chain := GameState.content.get_entry(&"chains", id) as ChainData
		for row: ChainRouteEntryData in chain.routes:
			for hint: String in [row.hint_es, row.hint_en]:
				assert_false(hint.contains("Rosita"), hint)
				assert_lte(RouteWords.pages_of(hint).size(), 2, hint)
			if row.route_id == &"dolphins":
				dolphins += 1
				assert_string_contains(row.hint_es, "te vas con ellos")
				assert_string_contains(row.hint_en, "go with them")
	assert_eq(dolphins, 4)
	var ride := GameState.content.get_entry(&"routes", &"dolphins") as RouteData
	assert_eq(ride.shark_multiplier, 0.0, "no shark, as the hint has it")
	assert_eq(ride.rider_requirements[0].meter, DataEnums.Meter.ENERGY, "and the strength to swim is what it takes")


func test_a_lone_player_reads_what_to_do_about_the_bull_shark() -> void:
	var rio: ChainVariantData = null
	for variant: ChainVariantData in (GameState.content.get_entry(&"chains", &"mangrove_maze") as ChainData).variants:
		rio = variant if variant.id == &"rio" else rio
	var ways: PackedStringArray = [rio.landing_line_es, rio.landing_line_en]
	for line: DialogueLineData in OtrosOjos.ways().pool(&"llegada_mangrove_maze_rio"):
		ways.append_array([line.text_es, line.text_en])
	assert_eq(ways.size(), 6)
	var noise := RegEx.create_from_string("ruido|bulla|nois|loud")
	for way: String in ways:
		assert_not_null(noise.search(way), "what stops it: %s" % way)
		assert_false(way.contains("Nobody goes in") or way.contains("nadie se mete") or way.contains("no se mete nadie"), way)


func test_no_text_promises_that_the_sea_is_unwatched() -> void:
	var words := HudText.load_default()
	for key: StringName in words.lines:
		for text: String in words.lines[key]:
			assert_false(text.contains("nadie mira el mar") or text.contains("nobody's watching the sea") or text.contains("nobody watches the sea"), String(key))
	for key: StringName in [Humareda.BUSY_LINE, LureWatch.NOISE_LINE, &"job_decoy"]:
		assert_string_contains(words.line(key, "es"), "nadie te ve zarpar")
		assert_string_contains(words.line(key, "en"), "nobody sees you shove off")


# --- the loudspeaker ---------------------------------------------------------------------------------------------

func _boat() -> Creature:
	var boat := shell.session.spawn_creature(GameState.content.get_entry(&"creatures", PATROL_BOAT) as CreatureData, Vector2(8.0, 8.0))
	boat.set_physics_process(false)
	boat.state_id = PatrolRoute.State.LAP
	_look(boat).set_process(false)
	_look(boat).step(0.0)
	return boat


func _look(boat: Creature) -> PatrolLook:
	return boat.get_node(^"PatrolLook") as PatrolLook


func _alert(boat: Creature, cause: StringName) -> void:
	boat.alert_cause = PatrolData.ALERT_CAUSES.find(cause)
	boat.state_id = PatrolRoute.State.ALERT_SEARCH
	boat.alert_serial += 1


func _calm_down(boat: Creature) -> void:
	boat.state_id = PatrolRoute.State.LAP
	boat.alert_serial += 1


func test_solo_two_boats_call_one_swimmer_once() -> void:
	_open()
	var calls: Array[String] = []
	shell.session.call_shown.connect(func(_who: Node2D, text: String) -> void: calls.append(text))
	var boats: Array[Creature] = [_boat(), _boat()]
	var step := func(seconds: float) -> void:
		for boat: Creature in boats:
			_look(boat).step(seconds)
	for cause: StringName in [&"water", &"smoke", &"noise"]:
		calls.clear()
		for boat: Creature in boats:
			_alert(boat, cause)
		step.call(0.0)
		assert_eq(calls.size(), 1, "%s: one voice for the island" % cause)
		for boat: Creature in boats:
			_calm_down(boat)
		step.call(0.0)
		assert_eq(calls.size(), 1, "%s: nor its end, over a call still up" % cause)
		step.call(30.0)
		_alert(boats[1], cause)
		step.call(0.0)
		assert_eq(calls.size(), 1, "%s: half a minute later it is the same news" % cause)
		_calm_down(boats[1])
		step.call(PatrolLook.AGAIN_S)
		assert_eq(calls.size(), 1, "%s: and an alert nobody heard of ends unsaid" % cause)
		_alert(boats[1], cause)
		step.call(0.0)
		assert_eq(calls.size(), 2, "%s: a minute later it is news" % cause)
		step.call(10.0)
		_calm_down(boats[1])
		step.call(0.0)
		assert_eq(calls.size(), 3, "%s: whose end is said" % cause)
		step.call(PatrolLook.AGAIN_S)


func test_solo_the_watch_is_announced_on_a_quiet_pass() -> void:
	_open()
	var boat := _boat()
	var look := _look(boat)
	_alert(boat, &"water")
	look.step(0.0)
	assert_eq(look.lines_shown, 1)
	boat.vigilance = 1
	look.step(30.0)
	assert_eq(look.lines_shown, 1, "not while it searches")
	_calm_down(boat)
	boat.squad_state = PatrolRoute.Squad.ASHORE
	look.step(0.0)
	look.step(30.0)
	assert_eq(look.lines_shown, 2, "nor with its people ashore")
	boat.squad_state = PatrolRoute.Squad.NONE
	look._quiet_ago_s = 0.0
	look.step(PatrolLook.QUIET_S - 1.0)
	assert_eq(look.lines_shown, 2, "nor right after all was quiet")
	look.step(1.0)
	assert_eq(look.last_line, boat.data.patrol.vigil_line(1, CoopSession.locale_of(shell.session)), "and the level was not spent")


func test_solo_the_same_as_the_other_boat_only_in_the_same_breath() -> void:
	_open()
	for late: bool in [false, true]:
		var first := _boat()
		var second := _boat()
		first.vigilance = 1
		_look(first).step(0.0)
		assert_eq(_look(first).lines_shown, 1)
		var gone_s: float = PatrolLook.ECHO_S + 1.0 if late else CallWindows.show_s(_look(first).last_line) + 0.1
		_look(first).step(gone_s)
		_look(second).step(gone_s)
		second.vigilance = 1
		_look(second).step(0.0)
		assert_eq(_look(second).lines_shown, 0 if late else 1, "late: %s" % late)
		_look(second).step(30.0)
		assert_eq(_look(second).lines_shown, 0 if late else 1, "and the level counts as called")
		for boat: Creature in [first, second]:
			boat.get_parent().remove_child(boat)
			boat.queue_free()


# --- Eusebio -----------------------------------------------------------------------------------------------------

func test_solo_eusebio_knows_who_he_has_seen_and_that_it_rains() -> void:
	_open()
	await rig.go_to(shell, 5)
	var keeper := NpcKeeper.of(shell.session)
	var informers := keeper.informers
	informers.set_physics_process(false)
	var him := keeper.body_of(EUSEBIO)
	assert_not_null(him, "he stands on the third reef")
	var data := InformerData.of(EUSEBIO)
	var watch := informers.watch_of(EUSEBIO)
	var clock: DayClock = WeatherManager.sky.clock
	body.stealth_state = MovementStep.Stealth.VISIBLE
	body.global_position = him.global_position + Vector2(2.0 * IslandLayout.TILE, 0.0)
	informers.step(0.1)
	assert_true(String(keeper.last_call).begins_with("eusebio_call_notice"), "a stranger")
	# A squall that ties the launch up: his grace stands still, and he says why once.
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.weather.start_weather(SQUALL)
	assert_true(LaunchSight.tied_up(shell.session))
	informers.step(1.0)
	assert_true(String(keeper.last_call).begins_with("eusebio_call_notice"))
	informers.step(InformerWatch.RAIN_AFTER_S)
	assert_eq(keeper.last_call, &"eusebio_call_rain_1")
	keeper.last_call = &""
	informers.step(data.grace_s * 2.0)
	assert_eq(keeper.last_call, &"", "once")
	assert_eq(watch.state, InformerWatch.State.SEEN, "nobody to tell")
	assert_eq(watch.due_s, data.grace_s)
	WeatherManager.sky.weather.start_weather(&"calm")
	informers.step(data.grace_s * 0.4)
	assert_true(String(keeper.last_call).begins_with("eusebio_call_tell"), "and in the calm it runs again")
	# The next morning.
	clock.set_time(5.0, clock.day + 1)
	informers.step(0.1)
	assert_eq(keeper.last_call, &"eusebio_call_morning_1", "he knows them")
	assert_eq(keeper.talk_of(EUSEBIO).ways(InformerKeeper.CALL_MORNING).size(), 2)
	var kept: Dictionary = RunSnapshot.fields_out(watch, RunSnapshot.WATCH)
	assert_true(kept.has(&"known") or kept.has("known"), "a run kept for another day remembers it")


func test_solo_eusebio_has_no_one_to_signal_to_in_a_squall() -> void:
	var data := InformerData.of(EUSEBIO)
	var watch := InformerWatch.new()
	watch.step(STEP_S, 1, true, data)
	watch.step(data.grace_s + 1.0, 1, true, data)
	assert_eq(watch.state, InformerWatch.State.INFORMED)
	var wet: Array[StringName] = []
	for _second: int in 120:
		wet.append_array(watch.step(1.0, 1, true, data, true))
	assert_eq(wet, [InformerWatch.EVENT_RAIN] as Array[StringName], "he says so once, and signals to nobody")
	assert_eq(watch.step(1.0, 1, true, data), [InformerWatch.EVENT_SIGNAL] as Array[StringName], "and goes on after it")


func test_solo_the_committees_watch_has_nobody_to_tell_in_a_squall() -> void:
	_open()
	await rig.go_to(shell, 5)
	var comite := NpcKeeper.of(shell.session).comite
	comite.set_physics_process(false)
	var data := ComiteData.of(FEFA)
	var watch := comite.watch_of(FEFA)
	var clock: DayClock = comite.sky().clock
	clock.set_time(DayClock.NIGHT_START_S + 10.0, clock.day)
	body.stealth_state = MovementStep.Stealth.VISIBLE
	body.global_position = comite.lamp_at(FEFA)
	comite.step(0.1)
	assert_eq(watch.state, InformerWatch.State.SEEN)
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.weather.start_weather(SQUALL)
	comite.step(data.watch.grace_s * 2.0)
	assert_eq(watch.state, InformerWatch.State.SEEN, "the launch is in port")
	WeatherManager.sky.weather.start_weather(&"calm")
	comite.step(data.watch.grace_s * 2.0)
	assert_eq(watch.state, InformerWatch.State.INFORMED)


# --- the smugglers -----------------------------------------------------------------------------------------------

func test_solo_the_smugglers_wait_for_the_answer_they_asked_for() -> void:
	var data := SmugglersData.of(LANCHEROS)
	data.deal_chance = 1.0
	var run_seed: int = 0
	for _try: int in 8:
		run_seed += 1
		while not data.turns_up(run_seed, LANCHEROS):
			run_seed += 1
		_open(run_seed)
		for index: int in range(3, 7):
			await rig.go_to(shell, index)
			if NpcKeeper.of(shell.session).body_of(LANCHEROS) != null:
				break
		if NpcKeeper.of(shell.session).body_of(LANCHEROS) != null:
			break
	var keeper := NpcKeeper.of(shell.session)
	assert_not_null(keeper.body_of(LANCHEROS), "they stand on a far beach on some seed")
	if keeper.body_of(LANCHEROS) == null:
		return
	var smugglers := keeper.smugglers
	smugglers.set_physics_process(false)
	smugglers.landed_for_s = 60.0
	var clock: DayClock = WeatherManager.sky.clock
	clock.set_time(DayClock.NIGHT_START_S + 10.0, clock.day)
	smugglers.step(0.1)
	PeopleRig.empty_hands(body)
	body.inventory.add(&"coco", 3)
	PeopleRig.talk(shell, LANCHEROS)
	assert_eq(smugglers.mood_of(LANCHEROS), SmugglersKeeper.Mood.DEAL)
	clock.set_time(1.0, clock.day + 1)
	assert_false(data.ashore(clock.phase()), "it is dawn")
	smugglers.step(0.1)
	assert_true(smugglers.is_ashore(LANCHEROS), "they asked, and wait for the answer")
	smugglers.step(data.offer_wait_s - 1.0)
	assert_true(smugglers.is_ashore(LANCHEROS))
	# Somebody else who asks in the morning does not keep them longer.
	smugglers.book_of(LANCHEROS).offered_ago_s = 0.0
	smugglers.step(2.0)
	smugglers.step(0.1)
	assert_false(smugglers.is_ashore(LANCHEROS), "and never into the day")


# --- the smoke ---------------------------------------------------------------------------------------------------

func test_solo_whoever_was_met_stays_met_when_the_cay_is_built_again() -> void:
	_open()
	await rig.go_to(shell, 5)
	var smoke: SmokeSigns = shell.hud.smoke
	smoke.set_process(false)
	smoke.tick(0.0)
	var people: Array[NpcBody] = smoke.unmet()
	assert_gt(people.size(), 0, "somebody keeps a fire on the third reef")
	var standing := PackedStringArray(people.map(func(npc: NpcBody) -> String: return npc.data.id))
	smoke._meet(people[0], people)
	var left := PackedStringArray(smoke.unmet().map(func(npc: NpcBody) -> String: return npc.data.id))
	assert_lt(left.size(), standing.size())
	var third: String = smoke._here
	smoke._known[third] = true
	# The guard catches the party on the next cay and takes it back to this one.
	await rig.go_to(shell, 6)
	smoke.tick(0.0)
	assert_false(smoke._known.has(smoke._here), "a new cay's smoke is news")
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 5)
	smoke.tick(0.0)
	var now := PackedStringArray(smoke.unmet().map(func(npc: NpcBody) -> String: return npc.data.id))
	for id: String in standing:
		assert_true(left.has(id) or not now.has(id), "%s was met already" % id)
	assert_true(smoke._known.has(third), "and their smoke is no news")


# --- the last sixteen runs ---------------------------------------------------------------------------------------

# The squad comes back aboard in a squall and the boat goes to port: the player says there is no launch, and it does
# not say on the same frame that it goes on with its round.
func test_solo_a_boat_off_to_port_does_not_go_on_with_its_round() -> void:
	_open()
	var boat := _boat()
	var look := _look(boat)
	for rain: bool in [true, false]:
		WeatherManager.sky.weather.start_weather(&"calm")
		_alert(boat, &"water")
		look.step(PatrolLook.AGAIN_S)
		var before: int = look.lines_shown
		look.step(30.0)
		WeatherManager.sky.weather.start_weather(SQUALL if rain else &"calm")
		assert_eq(LaunchSight.in_port(shell.session), rain)
		_calm_down(boat)
		look.step(0.0)
		assert_eq(look.lines_shown, before if rain else before + 1, "rain: %s, %s" % [rain, look.last_line])


# Whoever lies on the ground with seconds left has no use for a sailing tip, and it would be spent.
func test_solo_the_pages_wait_for_whoever_is_down() -> void:
	_open()
	shell.hud.notice.covered = func() -> bool: return false
	shell.hud.notice.pages.clear()
	shell.hud.notice.clear()
	CoopSession.fall_silent(body)
	body.downed = true
	assert_true(shell.hud.viewer_in_trouble())
	shell.hud.notice.pages.add("Después del ciclón viene un alisio.", &"test")
	shell.hud.notice.pages.step(1.0)
	assert_eq(shell.hud.notice.shown_text(), "")
	body.downed = false
	shell.hud.notice.pages.step(1.0)
	assert_eq(shell.hud.notice.shown_text(), "Después del ciclón viene un alisio.")


# On the way to a second island with the same cay offered: what was said of it on landing is not said again.
func test_solo_a_cay_with_more_to_see_is_told_of_once_a_run() -> void:
	_open()
	_words()
	var rumbo: RumboWords = shell.hud.rumbo_words
	var keeper := FacesKeeper.new()
	var travel := FakeTravel.new()
	add_child_autofree(travel)
	keeper.name = "Recuerdos"
	travel.add_child(keeper)
	rumbo._travel = travel
	var faces: String = rumbo.faces_line(travel.departure_choices(), "es")
	for landing: int in 2:
		rumbo._tell_fork()
		var shown: String = " ".join(_read(40.0))
		assert_eq(shown.contains(RouteWords.pages_of(faces)[0]), landing == 0, "landing %d: %s" % [landing + 1, shown])
	assert_eq(keeper.asked.slice(1), [[&"rock_colony", &"reef_traps"], []], "both, and then neither")
	rumbo._add_faces([&"rock_colony"] as Array[StringName], "es")
	assert_eq(" ".join(_read(20.0)), rumbo.faces_line([&"rock_colony"] as Array[StringName], "es"), "turning the arrow to it still answers")


# The journey's keeper with one fork ahead, as RumboWords asks it.
class FakeTravel:
	extends Node

	func choice_ahead() -> bool:
		return true

	func departure_choices() -> Array[StringName]:
		return [&"rock_colony", &"reef_traps"] as Array[StringName]


# A profile that has not seen every face of any cay.
class FacesKeeper:
	extends Node
	var asked: Array = []

	func with_other_faces(offered: Array[StringName]) -> Array[StringName]:
		asked.append(Array(offered))
		return offered
