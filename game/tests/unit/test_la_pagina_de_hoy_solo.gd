extends GutTest
## la-pagina-de-hoy: a run gone on with opens its libreta card on the last page written, not on the promise
## of day 1; a run left on the first island still opens on the promise, the only page there is.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var _shell: GameShell
var _path: String


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_la_pagina_de_hoy_solo.cfg")
	_forget()
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	_shell.seed_source = func() -> int: return 7
	add_child_autofree(_shell)


func after_each() -> void:
	_shell._end_run()
	NetManager.leave()
	_forget()
	RunSave.enabled = false


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func _keeper() -> LibretaKeeper:
	return LibretaKeeper.of(_shell.session)


# The run left for later and gone on with, as from the title.
func _pick_up_again() -> void:
	assert_true(RunSaveKeeper.of(_shell.session).leave())
	_shell.back_to_title()
	await wait_process_frames(2)
	assert_true(_shell.go_on_solo())
	await wait_process_frames(4)


func test_a_run_gone_on_with_opens_on_todays_page() -> void:
	_shell.start_solo()
	var promise: String = _keeper().card.header_shown()
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)
	var page: Dictionary = _keeper().book().last_entry().duplicate()
	assert_eq(page["index"], 2)
	await _pick_up_again()
	var card := _keeper().card
	assert_eq(_shell.travel.history.current_index(), 2)
	assert_ne(card.header_shown(), promise, "not day 1, mile 0 again")
	assert_eq(card.header_shown(), Libreta.header(page))
	assert_eq(card.text_shown(), Libreta.text(page))
	# primera-vez: a new player still gets the keys, once, behind it.
	assert_eq(card.waiting(), 1)
	card.dismiss()
	assert_eq(card.header_shown(), HudText.load_default().line(&"controls_header", Habla.locale))


func test_a_run_left_on_the_first_island_opens_on_the_promise() -> void:
	_shell.start_solo()
	var header: String = _keeper().card.header_shown()
	var text: String = _keeper().card.text_shown()
	await _pick_up_again()
	assert_eq(_keeper().card.header_shown(), header)
	assert_eq(_keeper().card.text_shown(), text)
	assert_eq(_keeper().card.waiting(), 1, "and the keys, once")
