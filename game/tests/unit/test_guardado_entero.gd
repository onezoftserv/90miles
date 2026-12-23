extends GutTest
## guardado-entero: a file cut anywhere never reads as a shorter whole one, the session before is always
## at hand, and what another build wrote is kept. One install, one player, offline.

var _path: String


func before_each() -> void:
	_path = UserTmp.path("test_guardado_entero.cfg")
	_forget()
	SafeConfig._saved.clear()


func after_each() -> void:
	_forget()


func _forget() -> void:
	for end: String in SafeConfig.ALL_ENDS:
		if FileAccess.file_exists(_path + end):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(_path + end))


func _write(path: String, bytes: PackedByteArray) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer(bytes)
	file.close()


# A profile with something in every section.
func _full(points: int) -> Perfil:
	var perfil := Perfil.new(_path)
	perfil.last_line_es = "Llegamos \"tarde\"\npero llegamos, ñámpiti gorrión"
	perfil.last_line_en = "Late, but we made it"
	perfil.cruz_layout = &"sandbar"
	perfil.cruz_index = 1
	perfil.cruz_cell = Vector2i(4, 5)
	perfil.won = true
	perfil.album_seen = ["cangrejo", "tiburon"]
	perfil.runs = 7
	perfil.experiencia_level = 2
	perfil.keepsakes = ["medalla"]
	perfil.counts = {"route_raft": 3}
	perfil.carried_xp = {0: 12}
	perfil.taught_recipes = ["trampa"]
	perfil.plants = ["uva_caleta"]
	perfil.looks = ["pelo_afro"]
	perfil.log_run(3, 5, false, "sed")
	perfil.endings = ["llegada"]
	perfil.guest_run = {"run": 7, "island": 2}
	perfil.puntos = points
	perfil.boost_ranks = {"agua": 1}
	perfil.raft_wares = ["name_merma", "flag_jabita"]
	perfil.raft_name = "name_merma"
	return perfil


func test_a_profile_cut_at_any_byte_reads_as_the_save_before_it() -> void:
	assert_true(_full(3).save())
	assert_true(_full(5).save())
	var whole: PackedByteArray = FileAccess.get_file_as_bytes(_path)
	var wrong: PackedStringArray = []
	for cut: int in range(0, whole.size() - 1, 3):
		for zeros: bool in [false, true]:
			var torn: PackedByteArray = whole.slice(0, cut)
			if zeros:
				torn.resize(whole.size())
			_write(_path, torn)
			var read := Perfil.load_from(_path)
			# A cut within the closing mark has lost nothing.
			if not read.puntos in [3, 5] or read.endings.is_empty() or read.boost_ranks.is_empty():
				wrong.append("%d%s: %d" % [cut, " zeros" if zeros else "", read.puntos])
	# Godot says each unreadable file in the log; that is what this test makes.
	for error: Variant in get_errors():
		if error.contains_text("ConfigFile parse error"):
			error.handled = true
	assert_eq(wrong.size(), 0, ", ".join(wrong.slice(0, 5)))


func test_the_session_before_outlives_both_of_this_sessions_saves() -> void:
	assert_true(_full(3).save())
	SafeConfig._saved.clear()
	assert_true(_full(5).save())
	assert_true(_full(8).save())
	_write(_path, PackedByteArray())
	assert_eq(Perfil.load_from(_path).puntos, 5, "the newest whole copy")
	_write(_path + SafeConfig.BACKUP, PackedByteArray())
	assert_eq(Perfil.load_from(_path).puntos, 3, "the power cut took the last seconds of both")
	assert_true(_full(4).save())
	assert_eq(Perfil.load_from(_path).puntos, 4)


func test_a_save_stopped_between_its_two_moves_is_whole() -> void:
	assert_true(_full(3).save())
	assert_true(_full(5).save())
	DirAccess.rename_absolute(ProjectSettings.globalize_path(_path), ProjectSettings.globalize_path(_path + SafeConfig.TMP))
	assert_eq(Perfil.load_from(_path).puntos, 5)
	_write(_path + SafeConfig.TMP, "[archivo]\n\nnumber=9\n".to_utf8_buffer())
	assert_eq(Perfil.load_from(_path).puntos, 3, "and one cut before it was whole gives the last good one")


func test_a_save_that_cannot_be_written_says_so_and_changes_nothing() -> void:
	assert_true(_full(3).save())
	var scratch: String = ProjectSettings.globalize_path(_path + SafeConfig.TMP)
	DirAccess.make_dir_absolute(scratch)
	var full := _full(5)
	assert_false(full.save())
	assert_true(full.unsaved)
	assert_eq(Perfil.load_from(_path).puntos, 3)
	DirAccess.remove_absolute(scratch)
	assert_true(_full(5).save())
	assert_eq(Perfil.load_from(_path).puntos, 5)


func test_an_unmarked_file_of_an_older_build_reads_and_is_kept() -> void:
	_write(_path, "[perfil]\n\nversion=1\n\n[libreta]\n\nlast_line_es=\"Hola\"\nlast_line_en=\"Hi\"\n\n[puntos]\n\nbanked=9\nagua=2\n".to_utf8_buffer())
	var perfil := Perfil.load_from(_path)
	assert_eq(perfil.puntos, 9)
	assert_eq(perfil.boost_ranks, {"agua": 2} as Dictionary[String, int])
	assert_eq(perfil.last_line_es, "Hola")
	perfil.puntos = 10
	assert_true(perfil.save())
	assert_eq(Perfil.load_from(_path).puntos, 10)
	assert_eq(Perfil.load_from(_path + SafeConfig.SESSION).puntos, 9)


func test_what_a_newer_build_added_is_saved_back() -> void:
	assert_true(_full(3).save())
	var config := ConfigFile.new()
	config.load(_path)
	config.set_value("barcos", "ganados", 4)
	config.save(_path)
	var perfil := Perfil.load_from(_path)
	perfil.puntos = 6
	perfil.clear_cruz()
	config = ConfigFile.new()
	config.load(_path)
	assert_eq(config.get_value("barcos", "ganados", 0), 4)
	assert_false(Perfil.load_from(_path).has_cruz(), "what this build took out stays out")


func test_every_section_of_the_profile_is_named_as_its_own() -> void:
	assert_true(_full(3).save())
	var config := ConfigFile.new()
	config.load(_path)
	for section: String in config.get_sections():
		if not section in [SafeConfig.HEAD_SECTION, SafeConfig.TAIL_SECTION]:
			assert_has(Perfil.SECTIONS, section)
	assert_eq(config.get_sections().size(), Perfil.SECTIONS.size() + 2, "the test fills every section")


func test_settings_keep_a_newer_builds_option_and_let_go_of_a_key() -> void:
	var settings := GameSettings.load_from(_path)
	settings.keys = {&"interact": "k70"}
	assert_eq(settings.save(), OK)
	var config := ConfigFile.new()
	config.load(_path)
	config.set_value("audio", "viento", 3)
	config.save(_path)
	settings = GameSettings.load_from(_path)
	settings.keys = {}
	assert_eq(settings.save(), OK)
	config = ConfigFile.new()
	config.load(_path)
	assert_eq(config.get_value("audio", "viento", 0), 3)
	assert_false(config.has_section("keys"))


func test_a_save_is_quick() -> void:
	var perfil := _full(3)
	perfil.save()
	var began: int = Time.get_ticks_usec()
	for i: int in 20:
		perfil.save()
	gut.p("a save takes %.2f ms" % ((Time.get_ticks_usec() - began) / 20000.0))
	pass_test("told, not judged: the machine's disk decides")


func test_the_summary_says_when_the_run_was_not_saved() -> void:
	var shown := RunSummary.new()
	assert_does_not_have(SummaryScreen.won_lines(shown), SummaryScreen.UNSAVED)
	shown.unsaved = true
	assert_eq(SummaryScreen.won_lines(shown)[0], Habla.t(SummaryScreen.UNSAVED), "first of all")
