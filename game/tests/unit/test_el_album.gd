extends GutTest
## el-album (journey "El álbum"), with exactly 1 player, offline: the first time this install's
## player ever sees a kind, they say its line and the profile keeps it for good; a kind the apuntes
## wrote down in an earlier run takes half the watching; the run's kills are kept at its end and
## the summary counts the album.

var settings_path: String = UserTmp.path("test_el_album_settings.cfg")
var perfil_path: String = Perfil.path_beside(UserTmp.path("test_el_album_settings.cfg"))
var reef: FoodReef


func before_each() -> void:
	_remove(perfil_path)
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	_remove(settings_path)
	_remove(perfil_path)


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_every_kind_has_a_line_in_both_languages() -> void:
	var total: int = 0
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		assert_false(data.sight_line_es.is_empty(), "%s has a Spanish line" % id)
		assert_false(data.sight_line_en.is_empty(), "%s has an English line" % id)
		assert_lt(data.sight_line_es.length(), 70, "%s: short enough for a bubble" % id)
		total += 1
	assert_eq(AlbumKeeper.total_kinds(), total)


func test_the_profile_keeps_the_album_between_runs() -> void:
	var made := Perfil.load_from(perfil_path)
	assert_true(made.keep_seen(&"land_crab"))
	assert_false(made.keep_seen(&"land_crab"), "kept once")
	assert_true(made.keep_noted(&"raid_crab"))
	var killed: Array[StringName] = [&"morena", &"morena", &"hutia"]
	assert_eq(made.keep_killed(killed), 2)
	var read := Perfil.load_from(perfil_path)
	assert_true(read.has_seen(&"land_crab"))
	assert_true(read.has_noted(&"raid_crab"))
	assert_eq(read.album_killed, PackedStringArray(["morena", "hutia"]))
	assert_false(read.has_seen(&"reef_shark"))


func test_a_kind_noted_before_takes_half_the_watching() -> void:
	var notes := Apuntes.new()
	var full: float = notes.table.watch_s
	notes.known = PackedStringArray(["land_crab"])
	assert_almost_eq(notes.watch_s_for(&"land_crab"), full * Apuntes.KNOWN_WATCH_FACTOR, 0.001)
	assert_almost_eq(notes.watch_s_for(&"raid_crab"), full, 0.001)
	var seen: Array[StringName] = [&"land_crab"]
	assert_eq(notes.observe(seen, full * Apuntes.KNOWN_WATCH_FACTOR + 0.01), seen, "written in half the time")


func test_the_first_sight_is_said_once_ever() -> void:
	await reef.land(self, settings_path)
	var session := reef.session
	var album := AlbumKeeper.of(session)
	assert_not_null(album, "every run has an album keeper")
	album.said.clear()
	album.perfil.album_seen = PackedStringArray()
	for creature: Creature in (session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner).creatures():
		creature.queue_free()
	await wait_process_frames(1)
	# A kind the landing already showed (a stingray in the shallows) leaves the album its quiet gap.
	album.step(AlbumKeeper.GAP_S + AlbumKeeper.LOOK_S)
	album.said.clear()
	var data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var crab := session.spawn_creature(data, session.to_local(reef.body.global_position) + Vector2(40, 0))
	crab.set_physics_process(false)
	album.step(AlbumKeeper.LOOK_S)
	assert_eq(album.said, [data.sight_line_es] as Array[String], "the line is said")
	assert_true(album.perfil.has_seen(&"land_crab"))
	assert_not_null(reef.body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)), "over the player's head")
	album.step(AlbumKeeper.LOOK_S + AlbumKeeper.GAP_S)
	assert_eq(album.said.size(), 1, "never twice")
	assert_true(Perfil.load_from(perfil_path).has_seen(&"land_crab"), "and the next run knows it")


func test_the_run_end_keeps_the_kills_and_counts_the_album() -> void:
	await reef.land(self, settings_path)
	var album := AlbumKeeper.of(reef.session)
	reef.session.run_record.count_kill(&"morena")
	album.perfil.keep_seen(&"morena")
	var summary := RunSummary.new()
	album.close_run(summary)
	assert_true(Perfil.load_from(perfil_path).album_killed.has("morena"))
	assert_gte(summary.album_seen, 1)
	assert_eq(summary.album_total, AlbumKeeper.total_kinds())


func test_a_line_is_held_long_enough_to_read() -> void:
	assert_gt(AlbumKeeper.show_s_for("Esa aleta es muy grande pa' ser de las otras. Es la Jefa."), SpeechBubble.SHOW_S)
