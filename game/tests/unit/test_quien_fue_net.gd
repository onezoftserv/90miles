extends GutTest
## quien-fue in real shells over ENet (ShellHarness), mostly two friends: whoever stays ashore reads who left, once,
## whatever they left in; the crew list says who is at sea and who is across; a dropped friend's return and the end of
## the wait for one are read; and who joins reads whom they found, the fork ahead and a hurricane still on its way.
## The 1-player cases are in test_quien_fue_solo.gd.

const SYNC_S: float = 10.0
const LAND_S: float = 30.0
const RUN_SEED: int = 7
const LEFT: String = "Yuni se fue sin ti."
const GOING: String = "Yuni se va ya. ¡Corre o pega un grito, que te deja!"
const STORM := preload("res://tests/unit/test_el_ciclon_solo.gd")

var shells: ShellHarness
var host: GameShell
var papo: GameShell
var _text: HudText = HudText.load_default()
# What each shell's notice row and note have shown, in order.
var _read: Dictionary[GameShell, PackedStringArray] = {}


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)
	_read = {}


func after_each() -> void:
	if get_tree().process_frame.is_connected(_watch):
		get_tree().process_frame.disconnect(_watch)
	shells.teardown()
	Engine.time_scale = 1.0
	Journey.use(null)
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _watch() -> void:
	for shell: GameShell in shells.shells:
		if shell.hud == null or not is_instance_valid(shell.session):
			continue
		var read: PackedStringArray = _read.get_or_add(shell, PackedStringArray())
		var shown: PackedStringArray = [shell.hud.notice.shown_text()]
		for node: Node in get_tree().get_nodes_in_group(NoteLabel.GROUP):
			var note := node as NoteLabel
			if note.session == shell.session:
				shown.append(note.shown_text())
		for line: String in shown:
			if not line.is_empty() and not read.has(line):
				read.append(line)
		_read[shell] = read


func _has_read(shell: GameShell, line: String) -> bool:
	return Array(_read.get(shell, PackedStringArray())).has(line)


# Every line `shell` has read with `part` in it.
func _with(shell: GameShell, part: String) -> Array:
	return Array(_read.get(shell, PackedStringArray())).filter(func(line: String) -> bool: return line.contains(part))


func _soon(what: Callable, why: String, within_s: float = SYNC_S) -> bool:
	var done: bool = await shells.wait(what, within_s)
	assert_true(done, why)
	return done


func _reads(shell: GameShell, line: String, within_s: float = SYNC_S) -> void:
	var done: bool = await shells.wait(func() -> bool: return _has_read(shell, line), within_s)
	assert_true(done, "\"%s\" among %s" % [line, _read.get(shell)])


func _row_says(shell: GameShell, who: String, word: String) -> void:
	var done: bool = await shells.wait(func() -> bool: return _row(shell, who).ends_with(word), SYNC_S)
	assert_true(done, "%s: %s" % [word, _row(shell, who)])


# Yuni hosting and Papo, both in the run.
func _pair() -> bool:
	host = shells.add_host("Yuni", func() -> int: return RUN_SEED)
	papo = await shells.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null or not await shells.begin_run():
		return false
	host.island.with_creatures = false
	get_tree().process_frame.connect(_watch)
	return true


func _routes(shell: GameShell) -> IslandRoutes:
	return shell.session.get_node(^"Routes") as IslandRoutes


# A way off this island that is not its raft.
func _other_way() -> StringName:
	for route: RouteData in _routes(host).offered:
		if route.starter_kind != RouteData.StarterKind.BUILD_SITE and route.id != &"raft":
			return route.id
	return &""


func _launch(route_id: StringName, peers: Array[int]) -> void:
	var riders: Array[PlayerBody] = []
	for peer_id: int in peers:
		riders.append(host.session.body(peer_id))
	_routes(host)._send_off(_routes(host)._route(route_id), host.session.body(1).position, riders)
	(Crossing.under_way(host.session)[0]).plan = CrossingPlan.create(600.0)


func _row(shell: GameShell, player_name: String) -> String:
	for row: String in shell.hud.teammate_rows():
		if row.begins_with(player_name + " "):
			return row
	return ""


func test_who_stays_reads_who_left_by_another_way_and_where_they_are() -> void:
	if not await _pair():
		return
	var way: StringName = _other_way()
	assert_ne(way, &"", "the island has another way off")
	assert_false(_row(papo, "Yuni").ends_with("En la mar"))
	_routes(host)._warn_of([host.session.body(shells.peer_id(papo))] as Array[PlayerBody], 1, way)
	assert_true(await _soon(func() -> bool: return papo.hud.notice.shown_text() == GOING, "warned while there is time"))
	_launch(way, [1])
	await _reads(papo, LEFT)
	assert_false(papo.hud.notice.has_line(GOING), "and no more that there is time to run")
	await _row_says(papo, "Yuni", "En la mar")
	var blocks := papo.hud.find_child("Teammates", true, false).get_children()
	var word: Label = (blocks[0] as TeammateBlock).state_label
	assert_eq(word.get_theme_color(&"font_color"), TeammateBlock.DROPPED_COLOR, "in grey")
	assert_false(_row(host, "Papo").contains("mar"), "Yuni, at sea, reads nothing of the kind: he is where she left him")
	assert_false(_row(host, "Papo").contains("cruz"))
	assert_false(_has_read(host, LEFT))
	# Across, and he is still on the island.
	Crossing.ridden_by(host.session, 1)._finish()
	await _row_says(papo, "Yuni", "Ya cruzó")
	await wait_seconds(1.0)
	assert_eq(_with(papo, "Yuni se fue").size(), 1, "once")


func test_the_rafts_note_names_her_already() -> void:
	if not await _pair():
		return
	for shell: GameShell in [host, papo]:
		shell.island.beach_raft(100.0)
	_launch(&"raft", [1])
	var note: String = _text.line(SandbarIsland.LEFT_BEHIND, "es") % "Yuni"
	await _reads(papo, note)
	await wait_seconds(1.5)
	assert_false(_has_read(papo, LEFT), "and nothing says it again: %s" % [_read[papo]])
	assert_eq(_with(papo, "Yuni").size(), 1, "%s" % [_read[papo]])


## Nobody else is up once she has gone, so his eyes close and the note's time runs out in the dark.
func test_who_sleeps_as_the_raft_goes_reads_who_left_on_getting_up() -> void:
	if not await _pair():
		return
	shells.silence_input()
	for shell: GameShell in [host, papo]:
		shell.island.beach_raft(100.0)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S)
	var night := func(shell: GameShell) -> bool: return shell.session.climate.phase == DataEnums.DayPhase.NIGHT
	assert_true(await _soon(func() -> bool: return night.call(host) and night.call(papo), "night"))
	var peer: int = shells.peer_id(papo)
	var fire := Node2D.new()
	add_child_autofree(fire)
	fire.global_position = host.session.body(peer).global_position
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	var beds := host.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	var own := papo.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	assert_eq(beds.rest_for(peer), RestKeeper.Note.NONE, "Papo lies down by the fire")
	assert_true(await _soon(func() -> bool: return own.waits_for_friends(), "one eye open: Yuni is up"))
	assert_false(own.sleeps_on(), "with somebody up he sees the note")
	_launch(&"raft", [1])
	assert_true(await _soon(func() -> bool: return papo.hud.screen_covered() and own.sleeps_on(), "nobody is up: his eyes close"))
	var note: NoteLabel = papo.hud.note_label
	assert_eq(note.shown_text(), _text.line(SandbarIsland.LEFT_BEHIND, "es") % "Yuni")
	note.step(100.0)
	await wait_seconds(1.0)
	assert_true(papo.hud.screen_covered(), "still asleep")
	beds.wake_for(peer, RestKeeper.Note.NONE)
	var reads := func() -> bool: return not papo.hud.screen_covered() and papo.hud.notice.shown_text() == LEFT
	assert_true(await _soon(reads, "up, he reads who left: %s" % papo.hud.notice.shown_text()))
	assert_eq(note.shown_text(), "", "from one line alone")


func test_where_the_raft_leaves_no_note_the_line_says_it() -> void:
	var journey := STORM.storm_journey()
	journey.islands = [&"sandbar", &"final_sandbar"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 20])
	Journey.use(journey)
	if not await _pair():
		return
	host.travel.travel(host.travel.next_id())
	var on_the_bar := func(shell: GameShell) -> bool:
		return shell.travel.history.current_id() == &"final_sandbar" and is_instance_valid(shell.island) and shell.island.journey_index == shell.travel.journey_index() and shell.session.body(shells.peer_id(shell)) != null
	assert_true(await _soon(func() -> bool: return on_the_bar.call(host) and on_the_bar.call(papo), "on the last bar", LAND_S))
	for shell: GameShell in [host, papo]:
		shell.island.beach_raft(100.0)
	_launch(&"raft", [1])
	await _reads(papo, LEFT, LAND_S)
	assert_false(_has_read(papo, _text.line(SandbarIsland.LEFT_BEHIND, "es") % "Yuni"), "the sea brings no wood here")


## Whatever threatens now is said first, whole and once; who left can wait for it.
func test_an_alert_on_the_row_is_read_before_who_left() -> void:
	const RAID: String = "¡Ahí vienen!"
	if not await _pair():
		return
	assert_true(await _soon(func() -> bool: return not papo.hud.screen_covered(), "his screen is clear"))
	papo.hud.notice.show_line(RAID, 3.0, HudNotice.Priority.ALERT)
	_launch(_other_way(), [1])
	assert_true(await _soon(func() -> bool: return papo.hud._return_lines.has(LEFT), "it waits its turn"))
	await wait_seconds(0.5)
	assert_eq(papo.hud.notice.shown_text(), RAID)
	await _reads(papo, LEFT)
	assert_false(papo.hud._return_lines.has(RAID), "and the alert does not come back late")


func test_the_raft_with_a_fork_ahead_has_its_note_and_the_heading_and_no_more() -> void:
	FixtureIslands.put_in()
	Journey.use(ForkJourney.make([&"chain_b", &"chain_c"] as Array[StringName], &"chain_a"))
	if await _pair():
		assert_true(await _soon(func() -> bool: return papo.travel.next_offers().size() == 2, "Papo knows the fork"))
		for shell: GameShell in [host, papo]:
			shell.island.beach_raft(100.0)
		_launch(&"raft", [1])
		await _reads(papo, _text.line(SandbarIsland.LEFT_BEHIND, "es") % "Yuni")
		assert_string_starts_with(papo.hud.rumbo_words.last_line, "Yuni ya salió pa'")
		await _reads(papo, papo.hud.rumbo_words.last_line)
		await wait_seconds(1.5)
		assert_eq(_with(papo, "Yuni").size(), 2, "the wood and the arrow, each its own news: %s" % [_read[papo]])
		assert_false(papo.hud._return_lines.has(LEFT), "and none to come")
	Journey.use(null)
	FixtureIslands.take_out()


func test_with_a_fork_ahead_the_heading_says_it_by_name_and_once() -> void:
	FixtureIslands.put_in()
	Journey.use(ForkJourney.make([&"chain_b", &"chain_c"] as Array[StringName], &"chain_a"))
	if await _pair():
		assert_true(await _soon(func() -> bool: return papo.travel.next_offers().size() == 2, "Papo knows the fork"))
		for shell: GameShell in [host, papo]:
			_routes(shell).departed[1] = &"dolphins"
			shell.island._on_route_started(&"dolphins", [1] as Array[int])
			shell._on_route_started(&"dolphins", [1] as Array[int])
		assert_null(Crossing.ridden_by(papo.session, 1), "her crossing's plan has not reached him")
		assert_eq(RunHud.away_word(papo.session, 1, shells.peer_id(papo)), "En la mar", "and she is not across for that")
		var line: String = papo.hud.rumbo_words.last_line
		assert_string_starts_with(line, "Yuni ya salió pa'")
		assert_string_ends_with(line, "El rumbo no se cambia.")
		await _reads(papo, line)
		await wait_seconds(1.5)
		assert_false(_has_read(papo, LEFT), "which already said who: %s" % [_read[papo]])
		assert_eq(host.hud.rumbo_words.named_left, 0, "she reads nothing of it")
	Journey.use(null)
	FixtureIslands.take_out()


func test_two_who_leave_together_are_both_named() -> void:
	host = shells.add_host("Yuni", func() -> int: return RUN_SEED)
	papo = await shells.join_lobby("Papo")
	var chela := await shells.join_lobby("chela")
	assert_not_null(chela)
	if papo == null or chela == null or not await shells.begin_run():
		return
	get_tree().process_frame.connect(_watch)
	_launch(_other_way(), [1, shells.peer_id(chela)])
	await _reads(papo, "Yuni y chela se fueron sin ti.")
	await _row_says(papo, "chela", "En la mar")
	assert_false(_row(chela, "Yuni").ends_with("En la mar"), "they ride together")
	assert_false(_has_read(chela, "Yuni y chela se fueron sin ti."))
	var resting := papo.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	assert_eq(resting.waiting_text(), "Hay gente en la mar: el tiempo va a su paso", "two at sea: as it was")


func test_a_dropped_friend_is_said_to_be_back() -> void:
	if not await _pair():
		return
	var old_id: int = shells.peer_id(papo)
	shells.drop(papo)
	await _row_says(host, "Papo", "Sin conexión")
	assert_false(_has_read(host, "Volvió la señal de Papo."), "nobody says he is back")
	assert_eq(_with(host, "señal").size(), 0, "his row says he is gone, and no line")
	shells.rejoin(papo)
	await _reads(host, "Volvió la señal de Papo.")
	assert_null(host.session.body(old_id))
	assert_eq(_with(host, "Llegó").size(), 0, "he is no newcomer")
	assert_eq(_with(host, "espera").size(), 0)


func test_the_end_of_the_wait_is_said() -> void:
	host = shells.add_host("Yuni", func() -> int: return RUN_SEED)
	papo = await shells.join_lobby("Papo")
	var chela := await shells.join_lobby("chela")
	if papo == null or chela == null or not await shells.begin_run():
		assert_true(false, "three in the run")
		return
	get_tree().process_frame.connect(_watch)
	var peer: int = shells.peer_id(papo)
	shells.drop(papo)
	assert_true(await _soon(func() -> bool: return host.session.is_dropped(peer), "he dropped"))
	await wait_seconds(0.5)
	for shell: GameShell in [host, chela]:
		assert_eq(_with(shell, "espera").size(), 0, "not while they wait")
	host.session._dropped[peer] = 0.01
	for shell: GameShell in [host, chela]:
		await _reads(shell, "Se acabó la espera: Papo no volvió.")


func test_a_friend_who_died_while_away_is_told_as_a_death_and_not_as_a_wait() -> void:
	if not await _pair():
		return
	var peer: int = shells.peer_id(papo)
	shells.drop(papo)
	assert_true(await _soon(func() -> bool: return host.session.is_dropped(peer), "he dropped"))
	host.session.body(peer).meters._die(&"thirst")
	host.session._dropped[peer] = 0.01
	assert_true(await _soon(func() -> bool: return host.session.body(peer) == null, "gone"))
	await wait_seconds(0.5)
	assert_eq(_with(host, "Se acabó la espera").size(), 0)


func test_who_joins_one_friend_reads_their_name() -> void:
	host = shells.add_host("Yuni", func() -> int: return RUN_SEED)
	assert_true(await shells.begin_run())
	get_tree().process_frame.connect(_watch)
	papo = shells.add_client("Papo")
	await _reads(papo, "Llegaste. Yuni anda por esta isla.", LAND_S)
	var chela := shells.add_client("chela")
	await _reads(chela, "Llegaste. Los tuyos andan por esta isla.", LAND_S)


func test_who_joins_with_the_one_friend_at_sea_reads_whom_they_wait_for() -> void:
	host = shells.add_host("Yuni", func() -> int: return RUN_SEED)
	assert_true(await shells.begin_run())
	_launch(&"raft", [1])
	Crossing.ridden_by(host.session, 1).integrity.hit(1000.0)
	get_tree().process_frame.connect(_watch)
	papo = shells.add_client("Papo")
	await _reads(papo, "Yuni va por el mar. Te toca esperar en la otra orilla.", LAND_S)
	await _row_says(papo, "Yuni", "En la mar")
	assert_false(_has_read(papo, LEFT), "nobody left without him: he had not come yet")


func test_who_joins_hears_the_fork_while_it_can_be_turned() -> void:
	FixtureIslands.put_in()
	Journey.use(ForkJourney.make([&"chain_b", &"chain_c"] as Array[StringName], &"chain_a"))
	if await _pair():
		var tito := shells.add_client("Tito")
		assert_true(await _soon(func() -> bool: return tito.flow == GameShell.Flow.RUN and tito.hud != null, "Tito is in the run", LAND_S))
		var told := func() -> bool: return tito.hud.rumbo_words.last_line.begins_with("Más pa'lante el rumbo se parte: ")
		assert_true(await _soon(told, "the way splits up ahead: %s" % tito.hud.rumbo_words.last_line))
	Journey.use(null)
	FixtureIslands.take_out()


func test_who_joins_before_the_hurricane_is_warned_of_it() -> void:
	Journey.use(STORM.storm_journey())
	ChainVariants.pin(&"storm_family", &"")
	if not await _pair():
		return
	host.travel.travel(host.travel.next_id())
	var on_the_key := func(shell: GameShell) -> bool:
		return shell.flow == GameShell.Flow.RUN and STORM.on_the_key(shell) and HurricaneKeeper.of(shell.session) != null
	assert_true(await _soon(func() -> bool: return on_the_key.call(host) and on_the_key.call(papo), "on the storm key", LAND_S))
	WeatherManager.stop()
	var old_id: int = shells.peer_id(papo)
	shells.go_home(papo)
	assert_true(await _soon(func() -> bool: return host.session.is_dropped(old_id), "Papo dropped"))
	shells.rejoin(papo)
	assert_true(await _soon(func() -> bool: return shells.peer_id(papo) != old_id and on_the_key.call(papo) and papo.hud != null, "and is back", LAND_S))
	assert_true(HurricaneKeeper.of(papo.session).is_warned(), "it is still on its way")
	assert_true(await _soon(func() -> bool: return papo.hud.hurricane_watch.told.has(HurricaneWatch.WARNED), "and he says so", LAND_S))
	assert_eq(papo.hud.hurricane_watch.told, [HurricaneWatch.WARNED] as Array[StringName], "once")
