extends GutTest
## lo-guardado: what the player earned outlives a save cut short, a broken file and an older build.
## One install, one player, offline.

var _path: String


func before_each() -> void:
	_path = UserTmp.path("test_lo_guardado.cfg")
	_forget()


func after_each() -> void:
	_forget()


func _forget() -> void:
	for end: String in ["", SafeConfig.TMP, SafeConfig.BACKUP, SafeConfig.ASIDE]:
		if FileAccess.file_exists(_path + end):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(_path + end))


func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _profile(points: int) -> void:
	var perfil := Perfil.load_from(_path)
	perfil.puntos = points
	assert_true(perfil.save())


func test_a_save_leaves_the_one_before_it_and_no_scratch_file() -> void:
	_profile(3)
	_profile(5)
	assert_eq(Perfil.load_from(_path).puntos, 5)
	assert_eq(Perfil.load_from(_path + SafeConfig.BACKUP).puntos, 3)
	assert_false(FileAccess.file_exists(_path + SafeConfig.TMP))
	assert_false(FileAccess.file_exists(_path + SafeConfig.ASIDE))


func test_an_emptied_profile_reads_as_the_save_before_it() -> void:
	_profile(3)
	_profile(5)
	_write(_path, "")
	assert_eq(Perfil.load_from(_path).puntos, 3)
	_profile(4)
	assert_eq(Perfil.load_from(_path).puntos, 4, "and goes on from there")
	assert_eq(Perfil.load_from(_path + SafeConfig.BACKUP).puntos, 3, "the good copy was not replaced by the broken file")


func test_a_save_cut_short_costs_nothing() -> void:
	_profile(3)
	_write(_path + SafeConfig.TMP, "[perfil]\n\nversi")
	assert_eq(Perfil.load_from(_path).puntos, 3, "the file was never touched")
	_profile(5)
	DirAccess.rename_absolute(ProjectSettings.globalize_path(_path), ProjectSettings.globalize_path(_path + SafeConfig.TMP))
	assert_eq(Perfil.load_from(_path).puntos, 5, "written whole, not yet in its place")


func test_a_newer_builds_profile_is_set_aside_and_never_lost() -> void:
	var newer := "[perfil]\n\nversion=%d\n\n[puntos]\n\nbanked=90\n" % (Perfil.VERSION + 1)
	_write(_path, newer)
	assert_eq(Perfil.load_from(_path).puntos, 0)
	_profile(1)
	_profile(2)
	assert_eq(Perfil.load_from(_path).puntos, 2)
	assert_eq(FileAccess.get_file_as_string(_path + SafeConfig.ASIDE), newer)


func test_a_deleted_profile_starts_afresh() -> void:
	_profile(3)
	_profile(5)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_path))
	assert_eq(Perfil.load_from(_path).puntos, 0)


func test_broken_settings_keep_the_players_name_and_identity() -> void:
	var settings := GameSettings.load_from(_path)
	settings.player_name = "Yuni"
	assert_eq(settings.save(), OK)
	assert_eq(settings.save(), OK)
	_write(_path, "")
	var again := GameSettings.load_from(_path)
	assert_eq(again.player_name, "Yuni")
	assert_eq(again.identity.id, settings.identity.id, "a co-op game knows them still")
	assert_true(again.identity_stored)
