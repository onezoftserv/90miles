extends GutTest
## lo-que-dice-la-tarjeta, going on with a kept run, solo and offline: what the milordo's row says after
## the game was closed and opened again is what the host gives, whether today's was drunk before the
## island was reached or on it. (What was lost on an island stays lost; its gains are not kept, and nor is
## their mark.)

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MILORDO: StringName = &"milordo"

var _shell: GameShell
var _path: String


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_lo_que_dice_la_tarjeta_sigue.cfg")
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


func _body() -> PlayerBody:
	return _shell.session.body(1)


func _drink() -> bool:
	for slot: int in _body().inventory.slots.size():
		if _body().inventory.slots[slot].item_id == MILORDO:
			return _shell.session.use_for(1, slot, 0, 0)
	return false


func _promises() -> bool:
	var milordo := GameState.content.get_entry(&"items", MILORDO) as ItemData
	return EffectLine.text(milordo.uses[0], _body(), null, HudText.load_default(), "es").contains("Ánimo")


# The game closed with no warning and opened again on `day`.
func _closed_and_opened(day: int) -> void:
	WeatherManager.sky.clock.set_time(200.0, day)
	var keeper := RunSaveKeeper.of(_shell.session)
	assert_true(keeper.save())
	keeper._done = true
	_shell.back_to_title()
	await wait_process_frames(2)
	assert_true(_shell.go_on_solo())
	assert_eq(WeatherManager.sky.clock.day, day)


# Thirsty and low, so both of its gains have room; then what it says against what it gives.
func _says_what_it_gives() -> bool:
	_body().meters.thirst = 40.0
	_body().meters.morale = 40.0
	var said: bool = _promises()
	assert_true(_drink())
	assert_eq(_body().meters.morale > 41.0, said, "promised: %s, given: %.1f" % [said, _body().meters.morale - 40.0])
	assert_false(_promises(), "and once had, it is not promised again")
	return said


func test_one_drunk_on_the_island_that_is_begun_again() -> void:
	_shell.start_solo()
	_body().inventory.add(MILORDO, 3)
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)
	var day: int = WeatherManager.sky.clock.day
	_body().meters.morale = 40.0
	assert_true(_drink())
	assert_false(_promises())
	await _closed_and_opened(day)
	assert_eq(_body().inventory.count_id(MILORDO), 2, "it stays drunk")
	_says_what_it_gives()
	await wait_process_frames(4)


func test_one_drunk_before_the_island_was_reached() -> void:
	_shell.start_solo()
	_body().inventory.add(MILORDO, 3)
	var day: int = WeatherManager.sky.clock.day
	_body().meters.morale = 40.0
	assert_true(_drink())
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)
	await _closed_and_opened(day)
	assert_false(_says_what_it_gives(), "today's was had")
	await wait_process_frames(4)
