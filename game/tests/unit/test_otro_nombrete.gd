extends GutTest
## otro-nombrete (endings-progression "A nickname for each player"): the nickname on the summary is one the host has
## not read while there is one, and what a lone player does counts too: meals and falls into the sea here, the
## guards who saw them in test_capture_solo.gd. With exactly 1 player offline; the same nickname on two real screens
## is in test_ese_ya_me_lo_se_net.gd.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const D := Fechorias.Deed
## What the run bot's attentive player does in a run on its own.
const A_LONE_RUN: Dictionary[int, int] = {D.CLIMBED: 22, D.BUILT: 9, D.BITTEN: 5}

var table: Nombretes = Nombretes.standard()
var _path: String = UserTmp.path("test_otro_nombrete.cfg")


func before_each() -> void:
	_forget()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [_path, Perfil.path_beside(_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _counts(done: Dictionary[int, int]) -> PackedInt32Array:
	var row := PackedInt32Array()
	row.resize(D.size())
	for deed: int in done:
		row[deed] = done[deed]
	return row


func _deal(done: Array[Dictionary], told: PackedStringArray, run_seed: int = 0) -> Array[NombreteData]:
	var counted: Array[PackedInt32Array] = []
	for one: Dictionary in done:
		var row: Dictionary[int, int] = {}
		row.assign(one)
		counted.append(_counts(row))
	return table.deal(counted, run_seed, told)


func _session() -> CoopSession:
	NetManager.start_solo()
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.body(CoopSession.HOST_ID).player_input.enabled = false
	return session


func test_the_same_run_again_and_again_gives_another_each_time() -> void:
	var earned: int = table.rows.filter(func(row: NombreteData) -> bool: return row.earned_by(_counts(A_LONE_RUN))).size()
	assert_gte(earned, 8, "more than a sitting of runs")
	var told := PackedStringArray()
	for run: int in earned:
		var given: NombreteData = _deal([A_LONE_RUN], told)[0]
		assert_true(given.earned_by(_counts(A_LONE_RUN)), "%s is for something they did" % given.id)
		assert_false(told.has(String(given.id)), "run %d says %s again" % [run + 1, given.id])
		told.append(String(given.id))
	assert_eq(String(_deal([A_LONE_RUN], told)[0].id), told[0], "all read: the one read longest ago")


func test_a_short_run_has_something_too() -> void:
	var given: NombreteData = _deal([{D.BUILT: 4, D.CLIMBED: 6}], [])[0]
	assert_gt(given.least, 0, "thirst on the fourth island, and still called something they did")


func test_who_did_nothing_much_is_not_called_the_same_twice() -> void:
	var told := PackedStringArray()
	for run: int in 3:
		var given: Array[NombreteData] = _deal([{}, {}], told, 5)
		assert_ne(given[0], given[1])
		for one: NombreteData in given:
			assert_eq(one.least, 0)
			assert_false(told.has(String(one.id)), "run %d says %s again" % [run + 1, one.id])
			told.append(String(one.id))


## Both threw things, Papo five times as many: what nobody has read yet is his, and Yuni has another of her own.
func test_among_friends_the_new_one_goes_to_who_did_most() -> void:
	var done: Array[Dictionary] = [{D.THREW: 6, D.READ: 6}, {D.THREW: 30, D.READ: 7}]
	var first: Array[NombreteData] = _deal(done, [])
	assert_eq(first[1].deed, D.THREW)
	assert_eq(first[0].deed, D.READ)
	var second: Array[NombreteData] = _deal(done, [String(first[0].id), String(first[1].id)])
	assert_eq(second[1].deed, D.READ, "the only one left unread is for reading, and he read more")
	assert_eq(second[0].id, first[0].id, "hers then is the one read longest ago")


## Yuni went farther past the only mark Papo reached, but she has others.
func test_nobody_who_earned_one_is_left_without_it() -> void:
	var given: Array[NombreteData] = _deal([{D.FELL_IN: 3, D.BUILT: 5}, {D.FELL_IN: 2}], [])
	assert_eq([given[0].id, given[1].id], [&"nick_por_si_acaso", &"nick_bano_mar"])
	var all_same: Array[NombreteData] = _deal([{D.FELL_IN: 3}, {D.FELL_IN: 2}], [])
	assert_eq(all_same[0].id, &"nick_bano_mar", "one nickname for it: whoever went farthest")
	assert_eq(all_same[1].least, 0)


## a-las-claras: coconuts are what a run is made of, so a few of them have more than one nickname.
func test_solo_two_runs_of_a_few_coconuts_are_not_told_the_same() -> void:
	var first: NombreteData = _deal([{D.CLIMBED: 6}], [])[0]
	var second: NombreteData = _deal([{D.CLIMBED: 10}], [String(first.id)])[0]
	assert_eq([first.deed, second.deed], [D.CLIMBED, D.CLIMBED])
	assert_ne(first.id, second.id)


## Hutías and crabs out of a snare are no fish.
func test_a_snare_is_not_fishing() -> void:
	var session := _session()
	Practica.award(session.body(1), DataEnums.Skill.FISHING, PracticaTuning.TRAP_CATCH)
	assert_eq(Fechorias.of(session.body(1)).count(D.FISHED), 0)
	Practica.award(session.body(1), DataEnums.Skill.FISHING, PracticaTuning.CAST_CATCH)
	assert_eq(Fechorias.of(session.body(1)).count(D.FISHED), 1)


## Through the whole shell: what a summary called them is read, and the next run starts knowing it.
func test_two_runs_alone_call_them_two_things() -> void:
	NetManager.start_solo()
	var shell := (load("res://scenes/shell/game_shell.tscn") as PackedScene).instantiate() as GameShell
	shell.settings_path = _path
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var called: Array[StringName] = []
	for run: int in 2:
		assert_eq(shell.session.world_state[CoopSession.TOLD_KEY].has("nick_cuota_adelantada"), run == 1)
		var body := shell.session.body(1)
		body.player_input.enabled = false
		for _i: int in 5:
			Fechorias.tally(body, D.CLIMBED)
			Fechorias.tally(body, D.ATE)
		body.meters.death_cause = DeathCause.THIRST
		body.meters.dead = true
		await wait_process_frames(2)
		var screen := shell.screen as SummaryScreen
		called.append(screen.summary.entries[0]["nickname_id"])
		if run == 0:
			assert_string_starts_with(screen.summary.entries[0]["nickname"], "Cuota Adelantada: comió 5 veces.")
			screen.shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
			screen.restart_button.pressed.emit()
			await wait_process_frames(2)
	assert_eq(called, [&"nick_cuota_adelantada", &"nick_susto_coco"] as Array[StringName], "the meals went farthest past their mark, then the coconuts")
	for id: StringName in called:
		assert_true(Perfil.load_from(Perfil.path_beside(_path)).read_lines.has(String(id)), "%s is read" % id)
	shell.back_to_title()


func test_a_meal_and_a_fall_into_the_sea_count() -> void:
	var session := _session()
	var body := session.body(CoopSession.HOST_ID)
	body.meters.hunger = 20.0
	assert_eq(body.inventory.add(&"mango", 1), 1)
	var at: int = body.inventory.slots.find_custom(func(slot: InventorySlot) -> bool: return slot != null and slot.item_id == &"mango")
	assert_true(ItemUser.use(body, at, 0))
	assert_eq(Fechorias.of(body).count(D.ATE), 1)
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	crossing.throw_in(1)
	assert_eq(Fechorias.of(crossing.body_of(1)).count(D.FELL_IN), 1)
	crossing.throw_in(1)
	assert_eq(Fechorias.of(crossing.body_of(1)).count(D.FELL_IN), 1, "in the water already")


## A run kept by a version that counted fewer deeds.
func test_fewer_counts_than_deeds_are_filled_with_none() -> void:
	var kept := Fechorias.new()
	autofree(kept)
	kept.counts = PackedInt32Array([1, 2, 3])
	assert_eq(kept.counts.size(), D.size())
	assert_eq([kept.count(D.GOT_BONKED), kept.count(D.SEEN)], [3, 0])


func test_once_reads_as_once() -> void:
	for row: NombreteData in table.rows:
		if row.least == 1:
			assert_string_contains(row.text(1, "es"), "una vez")
			assert_string_contains(row.text(1, "en"), " once")
			assert_string_contains(row.text(2, "es"), "2 veces")
