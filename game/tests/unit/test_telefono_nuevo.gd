extends GutTest
## telefono-nuevo: Android keeps the game's own folder and puts it on the player's next phone before the first
## start. So whatever is in it has to be good on another phone: one player's name, what they have lived through
## and the run they left.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const NAME: String = "Yamilé"

var _shell: GameShell = null
var _old: String = ""
var _new: String = ""


func before_each() -> void:
	RunSave.enabled = true
	_old = UserTmp.path("telefono_viejo")
	_new = UserTmp.path("telefono_nuevo")
	for folder: String in [_old, _new]:
		FsHelpers.remove_tree(folder)
		DirAccess.make_dir_recursive_absolute(folder)


func after_each() -> void:
	_shell._end_run()
	NetManager.leave()
	RunSave.enabled = false
	for folder: String in [_old, _new]:
		FsHelpers.remove_tree(folder)


func _open(folder: String) -> void:
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = folder.path_join(GameSettings.DEFAULT_PATH.get_file())
	_shell.seed_source = func() -> int: return 7
	add_child_autofree(_shell)


func test_one_player_goes_on_with_it_all_on_a_new_phone() -> void:
	_open(_old)
	_shell.settings.player_name = NAME
	_shell.settings.name_asked = true
	_shell.settings.left_handed = true
	_shell.settings.save()
	var lived := Perfil.load_from(Perfil.path_beside(_shell.settings_path))
	lived.runs = 6
	lived.save()
	_shell.start_solo()
	_shell.session.body(1).meters.health = 60.0
	assert_true(RunSaveKeeper.of(_shell.session).leave())
	_shell.back_to_title()
	_shell.free()
	NetManager.leave()

	var kept: PackedStringArray = DirAccess.get_files_at(_old)
	assert_gt(kept.size(), 2, "the settings, the profile and the run")
	for file: String in kept:
		assert_eq(DirAccess.copy_absolute(_old.path_join(file), _new.path_join(file)), OK)
		assert_false(FileAccess.get_file_as_string(_old.path_join(file)).contains(ProjectSettings.globalize_path(_old)), "%s names no place of the old phone" % file)

	_open(_new)
	assert_eq(_shell.settings.player_name, NAME)
	assert_true(_shell.settings.left_handed)
	assert_eq(Perfil.load_from(Perfil.path_beside(_shell.settings_path)).runs, 6)
	var title := _shell.screen as TitleScreen
	assert_null(title.name_prompt, "nobody asks who they are again")
	assert_true(title.go_on.visible)
	assert_true(_shell.go_on_solo())
	assert_eq(_shell.travel.run_seed(), 7)
	assert_almost_eq(_shell.session.body(1).meters.health, 60.0, 0.5)
	await wait_process_frames(4)
