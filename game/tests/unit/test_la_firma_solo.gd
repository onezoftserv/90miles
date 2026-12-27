extends GutTest
## la-firma with exactly 1 player: alone they are asked nothing, a copy from before keeps who they were, and a
## party's trip kept before opens for its host with nobody else there. With friends: test_la_firma_net.gd.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var _path: String


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_la_firma.cfg")
	_forget()


func after_each() -> void:
	NetManager.leave()
	_forget()
	RunSave.enabled = false


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	PartySave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func _open() -> GameShell:
	var shell := SHELL.instantiate() as GameShell
	shell.settings_path = _path
	shell.port = 0
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	return shell


func _in_file(key: String) -> Variant:
	var config := ConfigFile.new()
	assert_eq(config.load(_path), OK)
	return config.get_value("player", key, "")


func test_alone_nothing_is_asked() -> void:
	var shell := _open()
	assert_true(PlayerIdentity.from(_in_file("id"), _in_file("key")).is_valid(), "kept from the first launch")
	shell.start_solo()
	assert_not_null(shell.session.body(1), "and there at once")
	shell.session.request_join("Papo", PlayerIdentity.create().id, PlayerIdentity.create().public_key())
	assert_true(shell.session._asked.is_empty())
	assert_eq(shell.session.roster.size(), 1)
	shell._end_run()


func test_a_copy_from_before_keeps_who_they_were() -> void:
	var before := ConfigFile.new()
	var id: String = PlayerIdentity.create().id
	before.set_value("player", "name", "Yuni")
	before.set_value("player", "id", id)
	before.set_value("player", "secret", "ab".repeat(32))
	assert_eq(before.save(_path), OK)
	var shell := _open()
	var key: String = shell.settings.identity.key
	assert_eq([shell.settings.identity.id, _in_file("id"), _in_file("key")], [id, id, key], "kept as the game opens")
	assert_eq(_in_file("secret"), "ab".repeat(32), "what was there is left alone")
	assert_eq(_open().settings.identity.key, key, "the same one the next day")
	shell.start_solo()
	assert_not_null(shell.session.body(1))
	shell._end_run()


func test_a_party_trip_from_before_with_only_its_host() -> void:
	var shell := _open()
	shell.start_host()
	assert_true(shell.session.begin_run())
	shell.session.body(1).meters.hunger = 44.0
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(3)
	shell._leave_for_later()
	# As the game before wrote it, with a friend who is not coming tonight.
	var friend: String = PlayerIdentity.create().id
	var kept: Dictionary = shell.group_save().read()
	var players: Dictionary = kept["arrival"]["players"]
	players[friend] = players.values()[0].duplicate(true)
	players[friend]["name"] = "Papo"
	for row: Dictionary in players.values():
		row.erase("proof")
		row["hash"] = "ab".repeat(32).sha256_buffer()
	assert_true(shell.group_save().write(kept["arrival"], kept["now"], false))
	for evening: int in 2:
		assert_true(shell.go_on_group())
		shell._begin_party_run()
		assert_eq(shell.travel.history.current_index(), 2)
		assert_almost_eq(shell.session.body(1).meters.hunger, 44.0, 0.5, "hers")
		await wait_process_frames(4)
		shell._leave_for_later()
		var rows: Dictionary = shell.group_save().read()["arrival"]["players"]
		assert_eq(rows[shell.settings.identity.id]["proof"], shell.settings.identity.proof())
		assert_true((rows[friend].get("proof", PackedByteArray()) as PackedByteArray).is_empty(), "his waits for whoever he is")
