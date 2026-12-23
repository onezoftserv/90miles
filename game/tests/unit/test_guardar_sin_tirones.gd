extends GutTest
## guardar-sin-tirones: the run is saved while it is played without the game waiting for the disk, and the heads to
## win are read a few at a time at the title. What is kept and what is won stay as they were.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var _path: String
var _save: RunSave


func before_each() -> void:
	_path = UserTmp.path("test_guardar_sin_tirones.cfg")
	_save = RunSave.new(Perfil.path_beside(_path))
	_save.forget()


func after_each() -> void:
	RunSave.enabled = false
	_save.forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func test_a_save_behind_is_read_whole() -> void:
	_save.write_behind({"island": 2}, {"played_s": 5.0})
	var kept: Dictionary = _save.read()
	assert_eq(kept["arrival"], {"island": 2})
	assert_eq(kept["now"], {"played_s": 5.0})
	assert_true(kept["open"], "a run saved behind goes on being played")
	assert_false(_save.is_busy(), "whoever reads has waited for it")


func test_what_changes_after_the_save_is_not_in_it() -> void:
	var now: Dictionary = {"items": {&"coco": 3}}
	_save.write_behind({"island": 2}, now)
	now["items"][&"coco"] = 9
	assert_eq(_save.read()["now"], {"items": {&"coco": 3}})


func test_leaving_right_after_a_save_behind_has_the_last_word() -> void:
	for i: int in 5:
		_save.write_behind({"island": 1}, {"beat": i})
	assert_true(_save.write({"island": 1}, {"beat": 99}, false))
	var kept: Dictionary = _save.read()
	assert_eq(kept["now"]["beat"], 99)
	assert_false(kept["open"])


func test_a_run_that_ends_during_a_save_leaves_no_file() -> void:
	_save.write_behind({"island": 1}, {"beat": 1})
	_save.forget()
	for end: String in SafeConfig.ALL_ENDS + ([SafeConfig.LOCK] as Array[String]):
		assert_false(FileAccess.file_exists(_save.path + end), "nothing left at %s" % end)
	assert_eq(_save.read(), {})


func test_a_solo_run_saves_itself_behind_as_it_is_played() -> void:
	RunSave.enabled = true
	var shell := SHELL.instantiate() as GameShell
	shell.settings_path = _path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	shell.start_solo()
	await wait_process_frames(2)
	var keeper := RunSaveKeeper.of(shell.session)
	keeper.set_process(false)
	RunSave.settle(keeper.file.path)
	shell.session.body(1).meters.thirst = 41.0
	keeper._wait_s = 0.0
	keeper._process(0.0)
	assert_true(RunSave._on_the_way.has(keeper.file.path), "the beat's save goes on a thread")
	assert_almost_eq(float(_save.read()["now"]["meters"][&"thirst"]), 41.0, 0.01)
	keeper._wait_s = 0.0
	keeper._process(0.0)
	shell.back_to_title()
	await wait_process_frames(3)
	assert_false(RunSave._on_the_way.has(_save.path), "a run that goes waits for its save")


func test_the_heads_to_win_are_the_same_read_one_at_a_time() -> void:
	var expected: Array[StringName] = []
	var catalog := ContentCatalog.new(LookComposer.DEFAULT_ROOT, {LookComposer.PARTS: LookPart})
	for id: StringName in catalog.list_ids(LookComposer.PARTS):
		if (catalog.get_entry(LookComposer.PARTS, id) as LookPart).is_won():
			expected.append(id)
	expected.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	Pinta._won_parts.clear()
	Pinta._reading = null
	Pinta._all_read = false
	var steps: int = 1
	while Pinta.read_one():
		steps += 1
	assert_eq(steps, catalog.list_ids(LookComposer.PARTS).size(), "one part a step")
	assert_eq(Pinta.won_parts().map(func(part: LookPart) -> StringName: return part.id), expected)
	assert_gt(expected.size(), 0)


func test_asking_halfway_reads_the_rest() -> void:
	var whole: Array[LookPart] = Pinta.won_parts().duplicate()
	Pinta._won_parts.clear()
	Pinta._reading = null
	Pinta._all_read = false
	Pinta.read_one()
	assert_eq(Pinta.won_parts(), whole)
