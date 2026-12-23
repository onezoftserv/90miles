extends GutTest
## cada-viaje-su-promesa (libreta "The promise"): a player's next run opens on somebody else they left behind
## until all of them were told, and lands on that one's answer. Exactly one player, offline.

const LINES_PATH: String = "res://resources/dialogue/libreta_lines.tres"
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_cada_viaje_su_promesa_settings.cfg")
var _lines: DeathLines


func before_each() -> void:
	_lines = DeathLines.from_dialogue(load(LINES_PATH) as DialogueData)
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _book(run_seed: int, read: PackedStringArray) -> Libreta:
	var made := Libreta.open(run_seed, 0, _lines)
	made.read_before = read
	return made


func test_no_promise_comes_back_before_all_were_told() -> void:
	var read: PackedStringArray = []
	for run: int in _lines.count(Libreta.PROMISE):
		# The worst dice there are: the same seed every time.
		var id := String(_book(5, read).promise().id)
		assert_false(read.has(id), id)
		read.append(id)
	assert_eq(String(_book(5, read).promise().id), read[0], "and then the one told longest ago")
	assert_ne(String(_book(int(read[-1].get_slice("_", 2)) - 1, read).promise().id), read[-1], "never the one before again")


func test_the_landing_answers_the_promise_of_this_run() -> void:
	for run_seed: int in _lines.count(Libreta.PROMISE):
		var book := _book(run_seed, ["libreta_promise_%d" % (run_seed + 1)])
		assert_eq(String(book.promise_kept().id), String(book.promise().id).replace("promise_", "promise_kept_"))


func test_a_first_run_opens_on_the_seeds() -> void:
	for run_seed: int in _lines.count(Libreta.PROMISE):
		assert_eq(_book(run_seed, []).promise().id, _lines.line_for(Libreta.PROMISE, run_seed, 0).id)


# With every promise read, the next one is the one told longest ago, for any run: another run finished in between
# takes it, and the card of the run gone back to still says its own.
func test_a_run_kept_for_later_opens_on_the_same_one() -> void:
	RunSave.enabled = true
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	for line: DialogueLineData in _lines.pool(Libreta.PROMISE):
		perfil.keep_read([String(line.id)])
	perfil.save()
	var shell := _shell()
	shell.start_solo()
	var opened: String = LibretaKeeper.of(shell.session).card.text_shown()
	assert_true(RunSaveKeeper.of(shell.session).leave())
	shell.back_to_title()
	perfil.refresh()
	perfil.keep_read(["libreta_promise_1"])
	perfil.save()
	assert_true(shell.go_on_solo())
	var keeper := LibretaKeeper.of(shell.session)
	# A run gone on with opens its libreta a frame later, once the island is up (LibretaKeeper.go_on).
	await wait_process_frames(2)
	assert_eq(keeper.card.text_shown(), opened)
	assert_eq(String(keeper.book().promise().id), "libreta_promise_1")
	await wait_process_frames(4)
	RunSaveKeeper.of(shell.session).over()
	shell.free()
	RunSave.enabled = false


# The whole shell with exactly 1 player, offline: three runs with the same dice, each lost.
func test_three_runs_in_a_row_open_on_three_people() -> void:
	var opened: PackedStringArray = []
	for run: int in 3:
		var shell := _shell()
		(shell.screen as TitleScreen).solo_requested.emit()
		var body := shell.session.body(1)
		body.player_input.enabled = false
		var text: String = LibretaKeeper.of(shell.session).card.text_shown()
		assert_false(opened.has(text), text)
		opened.append(text)
		body.meters.solo = true
		body.meters.harm(body.meters.health + 1.0, DeathCause.OTHER)
		body.meters.tick(60.0, MeterContext.new())
		await wait_process_frames(2)
		assert_eq(shell.flow, GameShell.Flow.SUMMARY)
		shell.back_to_title()
		shell.free()
	assert_eq(opened.size(), 3)


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child(shell)
	return shell
