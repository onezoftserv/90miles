extends GutTest
## la-pausa-larga: a solo run left halfway goes on from the shore of its island, with what it lost still
## lost and nothing gained; a death leaves nothing to go on with.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var _shell: GameShell
var _path: String


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_la_pausa_larga.cfg")
	_forget()
	_shell = _open()


func after_each() -> void:
	_shell._end_run()
	NetManager.leave()
	_forget()
	RunSave.enabled = false
	RunSave._writer = ""


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func _open() -> GameShell:
	var shell := SHELL.instantiate() as GameShell
	shell.settings_path = _path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	return shell


func _body() -> PlayerBody:
	return _shell.session.body(1)


func _bag(id: StringName) -> int:
	return _body().inventory.count_id(id)


# As the game closed with no warning and opened again: nothing is written on the way out.
func _cut() -> void:
	RunSaveKeeper.of(_shell.session)._done = true
	_shell.back_to_title()
	await wait_process_frames(2)


func _kept() -> RunSaveKeeper:
	return RunSaveKeeper.of(_shell.session)


func test_a_run_left_on_the_first_island_goes_on() -> void:
	_shell.start_solo()
	_body().meters.health = 60.0
	_body().meters.thirst = 40.0
	WeatherManager.sky.clock.set_time(300.0, 2)
	assert_true(_kept().leave())
	_shell.back_to_title()
	assert_true((_shell.screen as TitleScreen).go_on.visible)
	assert_true(_shell.go_on_solo())
	assert_eq(_shell.travel.run_seed(), 7)
	assert_almost_eq(_body().meters.health, 60.0, 0.5)
	assert_almost_eq(_body().meters.thirst, 100.0 * RunSaveTuning.standard().work_back_share, 0.5, "la-obra-perdida: the raft half built is lost, and most of what it cost comes back")
	assert_eq(WeatherManager.sky.clock.day, 2)
	await wait_process_frames(4)


func test_the_party_stands_on_the_same_island_again() -> void:
	_shell.start_solo()
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)
	var island: StringName = _shell.travel.history.current_id()
	var layout: String = IslandSource.hash_of(_shell.island.layout)
	assert_eq(_shell.travel.history.current_index(), 2)
	assert_true(_kept().save())
	await _cut()
	assert_true(_shell.go_on_solo())
	assert_eq(_shell.travel.history.current_id(), island)
	assert_eq(_shell.travel.history.entries.size(), 2)
	assert_eq(IslandSource.hash_of(_shell.island.layout), layout)
	await wait_process_frames(4)


func _to_island_two() -> void:
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)


# cada-cayo-su-linea: with nothing new to say about the cay, the hour and the raft choose the line. What was
# written on arriving by day stays when the run is left there at night.
func test_an_island_gone_back_to_keeps_its_line() -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(_path))
	for state: DialogueStateData in (load("res://resources/dialogue/libreta_lines.tres") as DialogueData).states:
		if state.state.begins_with("isle_"):
			for line: DialogueLineData in state.lines:
				perfil.keep_read([String(line.id)])
	perfil.save()
	_shell.start_solo()
	await _to_island_two()
	var before: Array[Dictionary] = LibretaKeeper.of(_shell.session).book().entries.duplicate(true)
	assert_eq(before.size(), 1)
	WeatherManager.sky.clock.set_time(DayClock.NIGHT_START_S + 60.0, 2)
	assert_true(_kept().leave())
	_shell.back_to_title()
	assert_true(_shell.go_on_solo())
	await wait_process_frames(4)
	assert_eq(LibretaKeeper.of(_shell.session).book().entries, before)


# What is lost on an island stays lost, and what is gained on it is not kept.
func test_closing_the_game_undoes_nothing() -> void:
	_shell.start_solo()
	_body().inventory.add(&"rope", 3)
	_body().inventory.add(&"coco", 2)
	_body().meters.health = 80.0
	_body().meters.hunger = 50.0
	_body().meters.energy = 20.0
	await _to_island_two()
	var ropes: int = _bag(&"rope")
	var nuts: int = _bag(&"coco")
	assert_gt(ropes, 0)
	assert_gt(nuts, 1)
	_body().inventory.remove_id(&"coco", 1)
	_body().inventory.add(&"rope", 1)
	_body().meters.health = 30.0
	_body().meters.hunger = 90.0
	_body().meters.rest(50.0, 1.3, 0.0)
	_body().meters.add(DataEnums.Meter.ENERGY, 10.0)
	_body().meters.set_status(DataEnums.Status.BLEEDING, true)
	for mark: StringName in [&"inspector_fined", RunRecord.CAUGHT_FLAG, RunRecord.HUNTED_FLAG]:
		_shell.session.run_record.set_flag(mark)
	_shell.session.run_record.set_flag(&"pescador_radio")
	var day: int = WeatherManager.sky.clock.day + 1
	WeatherManager.sky.clock.set_time(100.0, day)
	_kept().save()
	await _cut()
	assert_true(_shell.go_on_solo())
	assert_eq(_bag(&"rope"), ropes)
	assert_eq(_bag(&"coco"), nuts - 1)
	assert_almost_eq(_body().meters.health, 30.0, 0.5)
	assert_almost_eq(_body().meters.hunger, 50.0, 0.5)
	assert_almost_eq(_body().meters.energy, 85.0, 0.5, "el-sueno-cunde: the hours slept are spent, so what they gave stays; the meal is on the island again, so what it gave does not")
	assert_true(_body().meters.has_status(DataEnums.Status.BLEEDING))
	for mark: StringName in [&"inspector_fined", RunRecord.CAUGHT_FLAG, RunRecord.HUNTED_FLAG]:
		assert_true(_shell.session.run_record.has_flag(mark), mark)
	assert_false(_shell.session.run_record.has_flag(&"pescador_radio"))
	assert_eq(WeatherManager.sky.clock.day, day)
	await wait_process_frames(4)


# los-recuerdos-hablan: what it said on the island the run was left on counts too.
func test_a_keepsake_that_spoke_does_not_say_it_again() -> void:
	_shell.start_solo()
	_body().hear_keepsake(&"pluma_galleguito")
	_kept().save()
	await _cut()
	assert_true(_shell.go_on_solo())
	assert_eq(_body().keepsakes_heard, [&"pluma_galleguito"] as Array[StringName])
	await wait_process_frames(4)


# What was put down or put away is still the player's; the island's own things never stand in for it.
func test_what_was_put_down_is_not_lost() -> void:
	_shell.start_solo()
	_body().inventory.add(&"rope", 2)
	await _to_island_two()
	var ropes: int = _bag(&"rope")
	_body().inventory.remove_id(&"rope", ropes)
	_shell.session.spawn_pickup(&"rope", ropes, _body().position)
	_kept().save()
	await _cut()
	assert_true(_shell.go_on_solo())
	assert_eq(_bag(&"rope"), ropes)
	await wait_process_frames(4)


func test_a_capture_goes_on() -> void:
	_shell.start_solo()
	await _to_island_two()
	_body().set_captive(true)
	assert_ne(_kept().why_not(), "")
	_kept().save()
	await _cut()
	assert_true(_shell.go_on_solo())
	await wait_process_frames(4)
	assert_true(CaptureScene.of(_shell.session).playing)


# con-la-patrulla-encima: rowed away, the player has left the island too, and it is the patrol that won't let go.
func test_whoever_is_rowed_away_reads_about_the_patrol_and_not_about_the_sea() -> void:
	_shell.start_solo()
	await _to_island_two()
	var body := _body()
	CaptureRules.capture(body, body, (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol)
	CaptureScene.of(_shell.session).on_rowed_out([body] as Array[PlayerBody], body.global_position)
	assert_true(body.left_island or body.taken or body.captive)
	assert_eq(_kept().why_not(), RunSaveKeeper.CAUGHT)
	await wait_process_frames(4)


func test_another_copy_of_the_game_has_the_run() -> void:
	_shell.start_solo()
	_kept().save()
	await _cut()
	RunSave._writer = "another copy"
	assert_false(_shell.go_on_solo())
	assert_eq(_shell.flow, GameShell.Flow.TITLE)
	var played: Dictionary = _shell.run_save().read()
	_shell.start_solo()
	assert_false(_kept().save())
	assert_eq(_shell.run_save().read(), played, "a new run never takes the place of one being played")


## lo-que-acaba-de-pasar: the window that still plays it counts them as its run ends, so they are not met twice.
func test_another_copy_counts_whom_it_met() -> void:
	const RAMON := &"ramon"
	_shell.start_solo()
	RecuerdosKeeper.of(_shell.session).met(RAMON)
	_kept().save()
	await _cut()
	RunSave._writer = "another copy"
	_shell.start_solo()
	assert_eq(_body().known_by.get(RAMON, 0), 0)
	assert_eq(Perfil.load_from(Perfil.path_beside(_path)).count_of(Conocidos.COUNT_KEY % RAMON), 0)


func test_a_shell_in_a_test_keeps_nothing() -> void:
	RunSave.enabled = false
	_shell.start_solo()
	assert_null(_kept())
	assert_true(_shell.run_save().read().is_empty())


func test_a_death_leaves_nothing() -> void:
	_shell.start_solo()
	assert_false(_shell.run_save().read().is_empty())
	_body().meters.dead = true
	assert_eq(_shell.flow, GameShell.Flow.SUMMARY)
	assert_false(_kept().save(), "nothing more is written")
	# aunque-se-vaya-la-luz: the file waits for the profile to be on the disk, and goes with the summary.
	_shell._end_run()
	assert_true(_shell.run_save().read().is_empty())
	_shell.back_to_title()
	assert_false((_shell.screen as TitleScreen).go_on.visible)


func test_every_variable_of_a_run_is_kept_or_left_on_purpose() -> void:
	_shell.start_solo()
	for part: StringName in RunSnapshot.KEPT:
		var thing := RunSnapshot.part_of(_shell.travel, part)
		assert_not_null(thing, String(part))
		if thing == null or part == RunSnapshot.PLAYER:
			continue
		var decided: Array = RunSnapshot.KEPT[part] + RunSnapshot.LEFT[part]
		for property: Dictionary in thing.get_property_list():
			if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and not decided.has(StringName(property["name"])):
				if part.begins_with("Npcs/") and property["name"] == "keeper":
					continue
				fail_test("%s: %s is in neither KEPT nor LEFT of RunSnapshot" % [part, property["name"]])
		for named: StringName in RunSnapshot.KEPT[part]:
			assert_true(named in thing, "%s: %s is gone" % [part, named])
	for node: Node in _shell.travel.get_children():
		assert_true(RunSnapshot.KEPT.has(node.name) or node.name == RunSaveKeeper.NODE_NAME, "%s has no row in RunSnapshot" % node.name)
	for node: Node in _shell.travel.get_node(^"Npcs").get_children():
		assert_true(RunSnapshot.KEPT.has(StringName("Npcs/%s" % node.name)), "%s has no row in RunSnapshot" % node.name)
