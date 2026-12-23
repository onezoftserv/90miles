extends GutTest
## tu-parte-del-viaje with exactly 1 player, offline: a run of one's own is never a guest's, and a guest's part
## goes through the profile's file as it was. With friends: test_tu_parte_del_viaje_net.gd.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_tu_parte.cfg")
var perfil_path: String = Perfil.path_beside(settings_path)


func before_each() -> void:
	_forget()


func after_each() -> void:
	NetManager.leave()
	WeatherManager.stop()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _solo_shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	return shell


func test_solo_a_run_of_ones_own_leaves_the_guests_part_alone() -> void:
	var waiting: Dictionary = {"run": 7, "island": 2, "Recuerdos": {&"run_counts": {"route_raft": 5}, &"_people": {}}}
	var perfil := Perfil.load_from(perfil_path)
	perfil.guest_run = waiting
	perfil.save()
	var shell := _solo_shell()
	assert_eq(RecuerdosKeeper.of(shell.session).run_counts.get("route_raft", 0), 0, "not even with the same seed")
	LibretaKeeper.of(shell.session).put_aside()
	assert_eq(Perfil.load_from(perfil_path).guest_run, waiting, "a friend's run may still go on")


func test_a_part_comes_back_from_the_file_as_it_was() -> void:
	var shell := _solo_shell()
	var keeper := RecuerdosKeeper.of(shell.session)
	keeper.count("route_raft", 2)
	keeper.met(&"ramon")
	var libreta := LibretaKeeper.of(shell.session)
	libreta.book().write_arrival(2, 1)
	var pages: Array[Dictionary] = libreta.book().entries.duplicate(true)
	var counted: Dictionary[String, int] = keeper.run_counts.duplicate()
	var perfil := Perfil.load_from(perfil_path)
	perfil.guest_run = GuestBook.take(shell.travel)
	assert_true(perfil.save())
	var kept: Dictionary = Perfil.load_from(perfil_path).guest_run
	assert_true(GuestBook.fits(shell.travel, kept))
	libreta.book().entries.clear()
	keeper.run_counts.clear()
	GuestBook.put(shell.travel, kept)
	assert_eq(libreta.book().entries, pages)
	assert_eq(keeper.run_counts, counted)
	kept["island"] = 9
	GuestBook.put(shell.travel, kept)
	assert_eq(keeper.run_counts.get("route_raft"), 4, "the party moved on meanwhile: what was counted since is added")


func test_a_broken_part_is_no_part() -> void:
	var shell := _solo_shell()
	for broken: Dictionary in [{}, {"run": "7"}, {"run": 0}] as Array[Dictionary]:
		assert_false(GuestBook.fits(shell.travel, broken))
	var before: Dictionary[String, int] = RecuerdosKeeper.of(shell.session).run_counts.duplicate()
	GuestBook.put(shell.travel, {"run": 7, "island": 1, "libreta": 3, "Recuerdos": {&"run_counts": "x"}})
	assert_eq(RecuerdosKeeper.of(shell.session).run_counts, before)
