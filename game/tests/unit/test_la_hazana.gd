extends GutTest
## la-hazana, with exactly 1 player, offline, on island 5 of the reef: driving El Tigre off writes
## its line in the libreta once; a kill with a feat line (the tiger) writes its own; a kill with no
## line writes nothing. Every line is handwritten in both languages.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_la_hazana_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _land(index: int) -> CoopSession:
	var island: GeneratedIsland = ReefSamples.dressed(1, index)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var session := shell.session
	session.world_state["run_seed"] = 1
	session.travel_to("reef_traps", index, island.island_hash, {1: {"health": 100.0, "energy": 100.0}}, 0.0)
	await wait_process_frames(2)
	session.body(1).set_physics_process(false)
	return session


func _feats(session: CoopSession) -> Array[StringName]:
	var found: Array[StringName] = []
	for entry: Dictionary in LibretaKeeper.of(session).book().entries:
		var note: StringName = entry.get("note", &"")
		if String(note).begins_with("feat_"):
			found.append(note)
	return found


func test_every_feat_line_is_written_in_both_languages() -> void:
	var feats := FeatLines.standard()
	assert_false(feats.lines.is_empty())
	for key: StringName in feats.lines:
		var pair: PackedStringArray = feats.lines[key]
		# otra-vez-en-la-libreta (2026-12-23): several ways, in pairs.
		assert_eq(pair.size() % 2, 0, "%s: es and en" % key)
		assert_false(pair.has(""), "%s has both" % key)
	assert_true(feats.has_feat(&"kill_el_tigre"))
	assert_false(feats.has_feat(&"kill_land_crab"), "a crab is no feat")


func test_driving_the_tiger_off_writes_its_line_once() -> void:
	var session := await _land(5)
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var tigers := spawner.creatures(&"el_tigre")
	assert_eq(tigers.size(), 1)
	if tigers.is_empty():
		return
	var tiger: Creature = tigers[0]
	var brain := tiger.brain as TigerHunt
	brain.drive_off(tiger, tiger.global_position + Vector2.LEFT)
	assert_eq(_feats(session), [&"feat_drive_off_el_tigre"] as Array[StringName])
	brain.drive_off(tiger, tiger.global_position + Vector2.LEFT)
	assert_eq(_feats(session).size(), 1, "once a run")


func test_a_kill_with_a_line_writes_it_and_one_without_writes_nothing() -> void:
	var session := await _land(5)
	session.tell_feat(&"kill_land_crab")
	assert_eq(_feats(session).size(), 0)
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var tiger: Creature = spawner.creatures(&"el_tigre")[0]
	tiger.struck(tiger.health_left + 1.0, session.body(1))
	assert_true(_feats(session).has(&"feat_kill_el_tigre"))
