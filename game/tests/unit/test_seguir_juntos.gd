extends GutTest
## seguir-juntos without a network: one player hosting alone, the sharing out of what the party brought,
## and the title's question.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TITLE: PackedScene = preload("res://scenes/shell/title_screen.tscn")

var _path: String


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_seguir_juntos.cfg")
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
	shell.settings.name_asked = true
	shell.settings.save()
	shell.show_title()
	return shell


func test_one_player_hosts_leaves_and_goes_on() -> void:
	var shell := _open()
	shell.start_host()
	assert_eq((shell.screen as LobbyScreen).start_button.text, "Empezar viaje")
	shell.session.group = Vector3i(1, 20, 0)
	assert_true(shell.session.begin_run())
	shell.session.body(1).meters.hunger = 44.0
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(3)
	shell._leave_for_later()
	assert_eq(shell.flow, GameShell.Flow.TITLE, "nobody to tell")
	assert_true((shell.screen as TitleScreen).get_node(^"%Menu/Host").has_focus())
	assert_true(shell.run_save().read().is_empty())
	assert_true(shell.go_on_group())
	assert_eq(shell.flow, GameShell.Flow.LOBBY)
	assert_false((shell.screen as LobbyScreen).oficio_button.visible, "the oficio was picked long ago")
	assert_eq((shell.screen as LobbyScreen).start_button.text, "Seguir el viaje", "and nothing starts over")
	assert_eq(shell.session.group, Vector3i(1, 20, 0), "a-las-claras: with what the group had behind it")
	shell._begin_party_run()
	assert_eq(shell.travel.history.current_index(), 2)
	assert_almost_eq(shell.session.body(1).meters.hunger, 44.0, 0.5)
	assert_true(shell.session.body(1)._meter_context().lone, "el-que-quedo: a group of one is alone")
	await wait_process_frames(4)
	# el-que-quedo: a friend whose copy could not be told apart leaves no name in the file, and was there all the same.
	shell.session.had_company = true
	shell._leave_for_later()
	assert_true(shell.go_on_group())
	shell._begin_party_run()
	assert_false(shell.session.body(1)._meter_context().lone)
	await wait_process_frames(4)
	# Leaving the lobby or giving up: the one keeps the run, the other ends it.
	shell._leave_for_later()
	assert_true(shell.go_on_group())
	shell.back_to_title()
	assert_true(shell.go_on_group())
	shell._begin_party_run()
	shell._abandon()
	assert_false(shell.go_on_group())
	shell._end_run()


func test_a_lesson_half_done_goes_on() -> void:
	var shell := _open()
	shell.start_solo()
	var key: int = shell.session.body(1).get_instance_id()
	NpcKeeper.of(shell.session).leccion._progress[key] = {"finds": 2, "next_h": 0.0, "opened": 1}
	shell.session.run_record.claims["gift@%d" % key] = 1
	RunSaveKeeper.of(shell.session).begin()
	shell._leave_for_later()
	assert_true(shell.go_on_solo())
	var now: int = shell.session.body(1).get_instance_id()
	assert_ne(now, key)
	assert_eq(NpcKeeper.of(shell.session).leccion._progress.get(now, {}).get("finds"), 2)
	assert_true(shell.session.run_record.claims.has("gift@%d" % now), "what is given once stays given")
	await wait_process_frames(4)
	shell._end_run()


func _stack(id: StringName, count: int) -> Dictionary:
	var slot := InventorySlot.new()
	slot.item_id = id
	slot.count = count
	return RunSnapshot.stacks_out([slot] as Array[InventorySlot])[0]


func _shared(brought: Dictionary, own: Dictionary, about: int) -> Dictionary:
	var rows: Dictionary = {}
	var later: Dictionary = {}
	for id: String in brought:
		rows[id] = {"bag": [_stack(&"rope", brought[id])]}
		later[id] = {"own": {&"rope": {"count": own[id], "uses": INF, "spoil": INF}}}
	PartySave._share_out(rows, later, rows.keys(), {&"rope": {"count": about, "uses": INF, "spoil": INF}})
	var out: Dictionary = {}
	for id: String in rows:
		out[id] = rows[id]["bag"][0][&"count"]
	return out


func test_what_the_party_brought_is_shared_out() -> void:
	assert_eq(_shared({"a": 3, "b": 0}, {"a": 1, "b": 2}, 3), {"a": 3, "b": 0}, "handed over is not lost")
	assert_eq(_shared({"a": 3, "b": 3}, {"a": 0, "b": 3}, 3), {"a": 0, "b": 3}, "who spent theirs is who lacks it")
	assert_eq(_shared({"a": 2, "b": 2}, {"a": 0, "b": 0}, 3), {"a": 2, "b": 1}, "laid down: as far as it goes")
	assert_eq(_shared({"a": 2, "b": 2}, {"a": 9, "b": 0}, 9), {"a": 2, "b": 2}, "never more than was brought")


func test_hosting_asks_which_run() -> void:
	var title := TITLE.instantiate() as TitleScreen
	add_child_autofree(title)
	watch_signals(title)
	title.ask_host()
	assert_signal_emit_count(title, "host_requested", 1)
	title.offer_group_run(3, 4, ["Papo", "Yeny"])
	title.ask_host()
	assert_string_contains(title._question.line.text, "Papo, Yeny")
	assert_true(title._question.confirm_button.has_focus())
	title._question.confirmed.emit()
	assert_signal_emit_count(title, "go_on_group_requested", 1)
	title.ask_host()
	title._question.other_chosen.emit()
	assert_true(title._question.cancel_button.has_focus(), "a new run is asked about again")
	title._question.confirmed.emit()
	assert_signal_emit_count(title, "host_requested", 2)
	assert_null(title._question)
