extends GutTest
## que-viaje-es (core-services "A kept run keeps its kind") with exactly 1 player, offline, through the shell, and for
## the party's file with one friend: a clave put down goes on as a clave, a file from before kinds is a normal run, and
## a copy from before kinds does not offer a run that is not normal.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SEED: int = 7
const Kind := RunKind.Kind

var _shell: GameShell
var _path: String
var _parties: ShellHarness = null


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_que_viaje_es_guardado.cfg")
	_forget()


func after_each() -> void:
	_close()
	if _parties != null:
		_parties.shells[0].group_save().forget()
		_parties.teardown()
	_parties = null
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()
	RunSave.enabled = false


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


func _open() -> void:
	_close()
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	_shell.seed_source = func() -> int: return SEED
	add_child(_shell)


func _start(kind: int) -> void:
	_open()
	_shell.next_run = {"kind": kind}
	_shell.start_solo()
	_shell.island.with_creatures = false


# What a copy from before kinds takes for a run it can go on with.
static func _v1_reads(config: ConfigFile) -> bool:
	var kept: Variant = config.get_value("viaje", "run", null)
	return kept is Dictionary and kept.get("format") == 1 and kept.get("arrival") is Dictionary and kept.get("now") is Dictionary


func _v1_offers(save: RunSave) -> bool:
	RunSave.settle(save.path)
	return SafeConfig.open(save.path, _v1_reads) != null


func _put_down_on_the_third_island() -> void:
	for index: int in [2, 3]:
		_shell.travel.travel(Journey.island_id(index))
		await wait_process_frames(2)
	_shell._leave_for_later()
	assert_eq(_shell.flow, GameShell.Flow.TITLE)


func test_solo_a_clave_put_down_goes_on_as_a_clave() -> void:
	_start(Kind.CLAVE)
	var name: int = RunKind.run_id(_shell.session)
	await _put_down_on_the_third_island()
	assert_eq(_shell.run_save().read()["format"], RunSave.KIND_FORMAT)
	assert_false(_v1_offers(_shell.run_save()), "a copy from before offers nothing")
	_open()
	assert_true(_shell.go_on_solo())
	assert_eq(RunKind.of(_shell.session), Kind.CLAVE)
	assert_eq(RunKind.run_id(_shell.session), name)
	for slot: int in range(4, Journey.island_count() + 1):
		_shell.travel.travel(Journey.island_id(slot))
		await wait_process_frames(2)
	IslandArrival.hold(_shell.session.body(1))
	_shell._check_run_over()
	assert_false((_shell.screen as SummaryScreen).summary.counted)
	assert_eq(Perfil.load_from(Perfil.path_beside(_path)).runs, 0)


func test_solo_a_file_from_before_opens_as_a_normal_run() -> void:
	_start(Kind.NORMAL)
	await _put_down_on_the_third_island()
	var save := _shell.run_save()
	assert_true(_v1_offers(save), "and an older copy still takes a normal run")
	var kept: Dictionary = save.read()
	kept.erase("about")
	var config := ConfigFile.new()
	config.set_value(RunSave.SECTION, "run", kept)
	assert_eq(SafeConfig.save(config, save.path, RunSave._reads), OK)
	_open()
	assert_true(_shell.go_on_solo())
	assert_eq(RunKind.of(_shell.session), Kind.NORMAL)
	assert_eq(RunKind.run_id(_shell.session), SEED, "told apart by its number, as before")


func test_solo_a_clave_over_a_kept_run_leaves_no_older_one_to_fall_back_on() -> void:
	_start(Kind.NORMAL)
	await _put_down_on_the_third_island()
	_start(Kind.CLAVE)
	var save := _shell.run_save()
	assert_eq(save.read()["format"], RunSave.KIND_FORMAT, "the clave took the file")
	assert_false(_v1_offers(save), "nor the run that was given up, out of the backup")


func test_solo_a_clave_the_disk_refuses_leaves_the_run_kept_before() -> void:
	_start(Kind.NORMAL)
	await _put_down_on_the_third_island()
	var save := _shell.run_save()
	# A folder where the save is written first, with something in it: the disk takes nothing.
	var blocked: String = ProjectSettings.globalize_path(save.path + SafeConfig.TMP)
	DirAccess.make_dir_absolute(blocked)
	FileAccess.open(blocked.path_join("lleno"), FileAccess.WRITE).store_string("x")
	_start(Kind.CLAVE)
	await wait_process_frames(3)
	var keeper := RunSaveKeeper.of(_shell.session)
	assert_false(keeper.save(true, true), "refused")
	assert_eq(save.read().get("format"), RunSave.FORMAT, "the run kept before is still there")
	DirAccess.remove_absolute(blocked.path_join("lleno"))
	DirAccess.remove_absolute(blocked)
	assert_true(keeper.save(true, true))
	assert_eq(save.read().get("format"), RunSave.KIND_FORMAT, "once the disk takes it")
	assert_false(_v1_offers(save), "and nothing older is left to fall back on")


func test_a_partys_clave_is_kept_as_a_clave() -> void:
	NetManager.start_solo()
	_parties = ShellHarness.new(self)
	var host := _parties.add_host("Yuni", func() -> int: return SEED)
	_parties.go_home(host)
	host.next_run = {"kind": Kind.CLAVE}
	_parties.host_again()
	assert_not_null(await _parties.join_lobby("Papo"))
	assert_true(await _parties.begin_run())
	host._leave_for_later()
	assert_true(await _parties.wait(func() -> bool: return host.flow == GameShell.Flow.TITLE))
	var kept: Dictionary = host.group_save().read()
	assert_eq(kept["format"], RunSave.KIND_FORMAT)
	assert_false(_v1_offers(host.group_save()))
	_parties.go_on_group()
	assert_eq(RunKind.of(host.session), Kind.CLAVE)
