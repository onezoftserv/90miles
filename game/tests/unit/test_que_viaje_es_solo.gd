extends GutTest
## que-viaje-es with exactly 1 player, offline (no hosting, no port, no second peer), through the real shell: what each
## kind of run takes in and gives back. A full profile plays each kind to a landing, a death and a run given up, and
## every field of Perfil.FIELDS is compared with what RULES says of it, so a field added to the profile fails here
## until somebody writes down where it goes.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SEED: int = 7
const DATE: int = 20270314
const Kind := RunKind.Kind
const KINDS: Array[int] = [Kind.NORMAL, Kind.DAILY, Kind.REPEATED, Kind.CLAVE]

## Words: may change in every kind. Count: only in a run that counts. Cross: only in a normal run. Never: a run does
## not touch it (the shop's, or a guest's part).
enum Rule { WORDS, COUNT, CROSS, NEVER }

const RULES: Dictionary[StringName, int] = {
	&"last_line_es": Rule.COUNT, &"last_line_en": Rule.COUNT, &"read_lines": Rule.WORDS, &"heard_lines": Rule.WORDS,
	&"cruz_layout": Rule.CROSS, &"cruz_index": Rule.CROSS, &"cruz_cell": Rule.CROSS, &"cruz_line": Rule.CROSS,
	&"won": Rule.COUNT, &"album_seen": Rule.WORDS, &"album_noted": Rule.WORDS, &"album_killed": Rule.COUNT,
	&"places": Rule.WORDS, &"experiencia_level": Rule.COUNT, &"runs": Rule.COUNT, &"landings": Rule.COUNT,
	&"best_island": Rule.COUNT, &"best_mile": Rule.COUNT, &"keepsakes": Rule.COUNT, &"chosen_keepsakes": Rule.COUNT,
	&"counts": Rule.COUNT, &"carried_xp": Rule.COUNT, &"taught_recipes": Rule.COUNT, &"puntos": Rule.COUNT,
	&"boost_ranks": Rule.NEVER, &"run_log": Rule.COUNT, &"plants": Rule.COUNT, &"looks": Rule.COUNT,
	&"endings": Rule.COUNT, &"unseen": Rule.COUNT, &"run_key": Rule.COUNT, &"guest_run": Rule.NEVER,
	&"raft_wares": Rule.NEVER, &"raft_name": Rule.NEVER, &"raft_flag": Rule.NEVER, &"goal": Rule.COUNT,
	&"goal_run": Rule.COUNT,
}

var _shell: GameShell
var _path: String


func before_each() -> void:
	_path = UserTmp.path("test_que_viaje_es_solo.cfg")
	_forget()


func after_each() -> void:
	_close()
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func _close() -> void:
	if is_instance_valid(_shell):
		_shell._end_run()
		_shell.free()
	_shell = null


func _perfil() -> Perfil:
	return Perfil.load_from(Perfil.path_beside(_path))


func _plants() -> PackedStringArray:
	var found := PackedStringArray()
	for id: StringName in GameState.content.list_ids(&"items"):
		if PlantLooks.is_plant(GameState.content.get_entry(&"items", id) as ItemData):
			found.append(String(id))
	return found


# A veteran's profile: something of everything a run could take in.
func _full(more: Callable = Callable()) -> void:
	_close()
	_forget()
	var perfil := Perfil.new(Perfil.path_beside(_path))
	perfil.runs = 7
	perfil.landings = 2
	perfil.won = true
	perfil.experiencia_level = 3
	perfil.best_island = 4
	perfil.best_mile = 40
	perfil.puntos = 5
	# Not the one that gets a lone player up again: the deaths below are deaths.
	var plain: Array = Recuerdos.all().filter(func(each: KeepsakeData) -> bool: return each.free_revives_per_run == 0)
	for keepsake: KeepsakeData in plain.slice(0, 2):
		perfil.keepsakes.append(String(keepsake.id))
		perfil.chosen_keepsakes.append(String(keepsake.id))
	perfil.carried_xp = {int(DataEnums.Skill.FISHING): 30}
	perfil.boost_ranks = {String(Puntos.tuning().boosts[0]): 1}
	perfil.plants = _plants().slice(0, 9)
	perfil.album_seen = ["land_crab"]
	perfil.album_noted = ["land_crab"]
	perfil.counts = {Conocidos.COUNT_KEY % "ramon": 3}
	perfil.raft_wares = ["name_merma", "flag_jabita"]
	perfil.raft_name = "name_merma"
	perfil.log_run(3, 5, false, "sed")
	if more.is_valid():
		more.call(perfil)
	assert_true(perfil.save())


func _start(kind: int) -> void:
	_close()
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	_shell.seed_source = func() -> int: return SEED
	add_child(_shell)
	if kind >= 0:
		_shell.next_run = {"kind": kind, "date": DATE if kind == Kind.DAILY or kind == Kind.REPEATED else 0}
	_shell.start_solo()
	_shell.island.with_creatures = false
	assert_eq(_shell.session.peer_ids().size(), 1, "one offline player")
	assert_true(_shell.session.multiplayer.get_peers().is_empty(), "no second peer")
	_body().player_input.enabled = false


func _body() -> PlayerBody:
	return _shell.session.body(1)


# Something of everything a run can give.
func _live_a_little() -> void:
	var keeper := RecuerdosKeeper.of(_shell.session)
	keeper.count(Perfil.ROUTE_COUNT % "raft")
	keeper.met(&"ramon")
	keeper.note_said([&"que_viaje_1"] as Array[StringName])
	_shell.session.run_record.kills[&"land_crab"] = 1
	LibretaKeeper.of(_shell.session).perfil.keep_place(&"que_viaje_place")


func _to_island(index: int) -> void:
	while _shell.travel.history.current_index() < index:
		_shell.travel.travel(Journey.island_id(_shell.travel.history.current_index() + 1))
		await wait_process_frames(2)


func _land() -> void:
	await _to_island(Journey.island_count())
	IslandArrival.hold(_body())
	_shell._check_run_over()
	assert_eq(_shell.flow, GameShell.Flow.SUMMARY)


func _die() -> void:
	_body().meters.solo = true
	_body().meters.thirst = 0.0
	_body().meters.health = 2.0
	_body().meters.tick(1.0, MeterContext.new())
	# Long enough for the level and the bought help of a veteran's normal run.
	_body().meters.tick(600.0, MeterContext.new())
	await wait_process_frames(2)
	assert_eq(_shell.flow, GameShell.Flow.SUMMARY)


# What the question said.
func _give_up() -> String:
	await _to_island(3)
	var menu: PauseMenu = _shell.hud.pause_menu
	assert_true(menu.open())
	menu.ask_abandon()
	var said: String = (menu.view as ConfirmBox).line.text
	(menu.view as ConfirmBox).confirm_button.pressed.emit()
	await wait_process_frames(2)
	return said


# The fields of the profile that are not what they were.
func _changed(before: Perfil) -> Array[StringName]:
	var after := _perfil()
	var found: Array[StringName] = []
	for field: StringName in Perfil.FIELDS:
		if var_to_str(after.get(field)) != var_to_str(before.get(field)):
			found.append(field)
	return found


func _check_rules(kind: int, before: Perfil, how: String) -> void:
	for field: StringName in _changed(before):
		var rule: int = RULES[field]
		var may: bool = rule == Rule.WORDS or (rule == Rule.COUNT and RunKind.kind_counts(kind)) or (rule == Rule.CROSS and RunKind.kind_brings(kind))
		assert_true(may, "%s, %s: %s changed" % [Kind.keys()[kind], how, field])


func test_the_table_names_every_field_of_the_profile() -> void:
	for field: StringName in Perfil.FIELDS:
		assert_true(RULES.has(field), "write down where %s goes in each kind of run" % field)
	assert_eq(RULES.size(), Perfil.FIELDS.size())


func test_solo_what_each_kind_takes_in() -> void:
	for kind: int in KINDS:
		_full()
		_start(kind)
		var brings: bool = kind == Kind.NORMAL
		var name: String = Kind.keys()[kind]
		var session: CoopSession = _shell.session
		assert_eq(RunKind.of(session), kind)
		assert_eq(RunKind.date(session), DATE if kind == Kind.DAILY or kind == Kind.REPEATED else 0)
		assert_ne(RunKind.run_id(session), SEED, "%s: a name apart from the number" % name)
		assert_eq(RunDice.number_of(session), SEED)
		assert_eq(GameState.experiencia_level, 3 if brings else 0, name)
		assert_eq(Practica.of(_body()).xp(DataEnums.Skill.FISHING) >= 30, brings, "%s: practice" % name)
		assert_eq(not _body().keepsake_ids.is_empty(), brings, "%s: keepsakes" % name)
		assert_eq(_body().boosts_applied, brings, "%s: boosts" % name)
		assert_eq(not IdentifyKeeper.of(session).known_list().is_empty(), brings, "%s: plants" % name)
		assert_eq(ApuntesKeeper.of(session).apuntes.known.has("land_crab"), brings, "%s: quicker notes" % name)
		assert_eq(_body().known_by.get(&"ramon", 0), 3, "%s: a friend is a friend" % name)


func test_solo_what_each_kind_gives_back_on_a_landing() -> void:
	for kind: int in KINDS:
		_full()
		var before := _perfil()
		_start(kind)
		_live_a_little()
		await _land()
		_check_rules(kind, before, "landed")
		var after := _perfil()
		assert_true(after.heard_lines.has("que_viaje_1"), "%s: what was heard is kept" % Kind.keys()[kind])
		assert_true(after.has_noted(&"land_crab") and after.knows_place(&"que_viaje_place"))
		var summary := (_shell.screen as SummaryScreen).summary
		assert_eq(summary.counted, RunKind.kind_counts(kind))
		if RunKind.kind_counts(kind):
			assert_eq(after.runs, 8, "%s counts" % Kind.keys()[kind])
			assert_eq(after.landings, 3)
			assert_eq(after.run_log.size(), 2)
			assert_eq(after.run_log[0]["seed"], SEED, "the log keeps the number")
			assert_ne(after.run_log[0]["run"], SEED, "and the run by its name")
			assert_true(after.album_killed.has("land_crab"))
			assert_gt(after.puntos, 5)


func test_solo_what_each_kind_gives_back_on_a_death() -> void:
	for kind: int in KINDS:
		_full()
		var before := _perfil()
		_start(kind)
		_live_a_little()
		await _die()
		_check_rules(kind, before, "died")
		var after := _perfil()
		assert_eq(after.runs, 8 if RunKind.kind_counts(kind) else 7, Kind.keys()[kind])
		assert_eq(after.has_cruz(), kind == Kind.NORMAL, "%s: the cross" % Kind.keys()[kind])


func test_solo_what_each_kind_gives_back_when_given_up() -> void:
	for kind: int in KINDS:
		_full()
		var before := _perfil()
		_start(kind)
		_live_a_little()
		var said: String = await _give_up()
		var counts: bool = RunKind.kind_counts(kind)
		assert_eq(said, (PauseMenu.COUNTED_LINES if counts else PauseMenu.ABANDON_LINES)[PauseMenu.Role.SOLO], Kind.keys()[kind])
		assert_eq(_shell.flow == GameShell.Flow.TITLE, not counts, "%s: back where a first island goes" % Kind.keys()[kind])
		_check_rules(kind, before, "given up")
		assert_true(_perfil().heard_lines.has("que_viaje_1"))


func test_solo_a_kind_this_copy_does_not_know_takes_nothing_and_counts_for_nothing() -> void:
	_full()
	var before := _perfil()
	_start(9)
	assert_eq(GameState.experiencia_level, 0)
	assert_true(_body().keepsake_ids.is_empty())
	await _die()
	for field: StringName in _changed(before):
		assert_eq(RULES[field], Rule.WORDS, "%s changed" % field)


func test_solo_the_kind_is_spent_on_one_run() -> void:
	_full()
	_start(Kind.CLAVE)
	await _die()
	assert_true(_shell.next_run.is_empty())
	_shell._restart_solo()
	assert_eq(RunKind.of(_shell.session), Kind.NORMAL, "Otra vez is a normal run")
	assert_eq(GameState.experiencia_level, 3, "and brings what the profile holds")
	var first: int = RunKind.run_id(_shell.session)
	_shell._restart_solo()
	assert_ne(RunKind.run_id(_shell.session), first, "a new name each run")
	_shell.next_run = {"seed": 0}
	_shell._restart_solo()
	assert_ne(RunDice.number_of(_shell.session), 0, "never number 0")
	_shell.next_run = {"seed": 4242, "kind": Kind.CLAVE}
	_shell._restart_solo()
	assert_eq(RunDice.number_of(_shell.session), 4242, "the number asked for")


func test_solo_the_ending_of_a_clave_goes_on_no_other_run() -> void:
	_full()
	_start(Kind.CLAVE)
	await _land()
	var after := _perfil()
	assert_eq(after.run_log.size(), 1)
	assert_false(after.run_log[0].has("ending"), "the death before it is still a death")
	assert_false((_shell.screen as SummaryScreen).summary.ending_name.is_empty(), "the scene plays")
	assert_true(after.endings.is_empty())


func test_solo_a_clave_says_so_in_one_line() -> void:
	_full()
	_start(Kind.CLAVE)
	await _to_island(4)
	await _die()
	var screen := _shell.screen as SummaryScreen
	assert_eq(screen.experiencia_lines(), [SummaryScreen.NOT_COUNTED] as Array[String])
	assert_true(screen.prize_lines().is_empty())
	assert_false(screen.goal_plate.visible)
	assert_eq(screen.summary.best_mile_before, 0)
	assert_eq(screen.summary.points_earned, 0)
	var words: String = screen.strip.words.text
	assert_false(words.contains(JourneyStrip.FIRST), "a veteran is not told of a first mark: %s" % words)
	assert_false(words.ends_with(" "))
	assert_eq(screen.strip.flag_mile(), 0.0, "and no flag")
	assert_false(screen.strip.is_cheer_due())
	assert_eq(screen.recuerdos_button.visible, true)


func test_solo_a_veterans_practice_in_a_daily_is_added() -> void:
	_full(func(perfil: Perfil) -> void: perfil.carried_xp = {int(DataEnums.Skill.FISHING): 10})
	_start(Kind.DAILY)
	var practica := Practica.of(_body())
	var start: int = practica.xp(DataEnums.Skill.FISHING)
	practica._xp[DataEnums.Skill.FISHING] = start + 15
	await _land()
	assert_eq(_perfil().carried_xp[int(DataEnums.Skill.FISHING)], 25)


func test_solo_no_cross_stands_in_a_clave_and_a_friends_line_is_written() -> void:
	_full()
	_start(Kind.NORMAL)
	var places := AnimoPlaces.of(_shell.session)
	var layout: StringName = places.layout_id
	_close()
	var lay := func(perfil: Perfil) -> void:
		perfil.cruz_layout = layout
		perfil.cruz_index = 1
		perfil.cruz_line = &"que_viaje"
	_full(lay)
	_start(Kind.CLAVE)
	assert_null(AnimoPlaces.of(_shell.session)._own_cross, "no cross in a clave")
	assert_true(_perfil().has_cruz(), "and it waits")
	var keeper := LibretaKeeper.of(_shell.session)
	var cross: AnimoPlace = AnimoPlaces.of(_shell.session).raise_cross(_body().position, &"", AnimoPlaces.CrossKind.FALLEN)
	assert_false(AnimoPlaces.visited(keeper, cross).is_empty(), "a friend who fell in this run has their line")
	assert_true(_perfil().has_cruz())
	_close()
	_full(lay)
	_start(Kind.NORMAL)
	assert_not_null(AnimoPlaces.of(_shell.session)._own_cross, "and the normal run finds it")


func test_solo_a_start_that_never_begins_leaves_no_trip_for_the_next() -> void:
	_start(Kind.NORMAL)
	_shell.back_to_title()
	var fake := FakeNetBackend.make()
	NetManager.use_backend(fake)
	var asked: Dictionary = {"kind": Kind.CLAVE, "seed": SEED + 1}
	var starts: Array[Callable] = [
		# Hosting that fails after a wait, one that is refused at once, and Salir while it still opens.
		func() -> void:
			fake.refuse_host = NetFailure.Reason.NOT_SIGNED_IN
			fake.defer_frames = 2
			_shell.start_host()
			assert_true(await wait_until(func() -> bool: return _shell.flow == GameShell.Flow.TITLE, 3.0)),
		func() -> void:
			fake.refuse_host = NetFailure.Reason.NOT_SIGNED_IN
			fake.defer_frames = 0
			_shell.start_host(),
		func() -> void:
			fake.refuse_host = NetFailure.Reason.NONE
			fake.answer = false
			_shell.start_host()
			_shell.back_to_title(),
		# Nothing kept to go on with.
		func() -> void: assert_false(_shell.go_on_solo()),
	]
	for start: Callable in starts:
		_shell.next_run = asked.duplicate()
		await start.call()
		assert_eq(_shell.next_run, {}, "emptied")
		_shell.start_solo()
		assert_eq(RunKind.of(_shell.session), Kind.NORMAL)
		assert_eq(RunDice.number_of(_shell.session), SEED)
		_shell.back_to_title()
	NetManager.leave()
	NetManager.use_backend(null)
	FakeNetBackend.reset()
