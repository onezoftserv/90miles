extends GutTest
## sin-esperar-la-orquesta (audio "The first screen does not wait for the sounds"): the bank names its files and reads none as it
## opens, SoundWarmer reads them behind the title on a thread of its own, and whatever is asked for before its turn is
## heard at once. Without a session, and once in a solo run started from the shell, offline.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
## No check waits longer than this for the reading to end. It takes about half a second.
const TIMEOUT_S: float = 20.0

var settings_path: String = UserTmp.path("test_sin_esperar_la_orquesta.cfg")


class Ear:
	extends "res://scripts/autoload/audio_manager.gd"


# The game's own bank has every file in memory by now, and what is in memory is read in no time: it lets go of them, so
# that these files are read from the disk. It reads again whatever it is asked for.
func before_each() -> void:
	AudioManager.stop_loops()
	if AudioManager._warmer != null:
		AudioManager._warmer.finish()
		AudioManager._warmer = null
	for sound: SoundData in AudioManager.bank.entries:
		sound._read.clear()
	for voice: AudioStreamPlayer in AudioManager._voices + AudioManager._ui_voices:
		voice.stream = null


func after_each() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A bank nobody has asked for anything, whatever this process played before.
func _fresh() -> SoundBank:
	return ResourceLoader.load(SoundBank.STANDARD_PATH, "", ResourceLoader.CACHE_MODE_IGNORE_DEEP) as SoundBank


func _left_unread(bank: SoundBank) -> PackedStringArray:
	var found: PackedStringArray = []
	for sound: SoundData in bank.entries:
		for number: int in sound.take_count() + 1:
			if not sound.is_read(number):
				found.append("%s %d" % [sound.id, number])
	return found


func _files(bank: SoundBank) -> int:
	var count: int = 0
	for sound: SoundData in bank.entries:
		count += sound.take_count() + 1
	return count


func test_the_bank_names_its_files_and_holds_none() -> void:
	var text: String = FileAccess.get_file_as_string(SoundBank.STANDARD_PATH)
	assert_false(text.contains("AudioStream"), "every entry says file = \"res://...\" and take_files = PackedStringArray(...), not stream = ExtResource(...): a held file is read before the first screen")
	assert_false(text.contains("\nstream = "), "no entry sets a stream")
	assert_false(text.contains("\ntakes = "), "nor takes")
	for sound: SoundData in _fresh().entries:
		for number: int in sound.take_count() + 1:
			assert_true(sound.path_of(number).begins_with("res://"), "%s by its path: tools/audio/mix.py reads no uid" % sound.id)


func test_opening_the_bank_reads_no_sound() -> void:
	var bank: SoundBank = _fresh()
	assert_gt(_files(bank), 500, "a whole orchestra")
	assert_eq(_left_unread(bank).size(), _files(bank), "and nobody has come in yet")
	assert_true(bank.entry(&"footstep").has_file(), "what it can play is known without reading it")
	assert_false(bank.entry(&"footstep").is_read(0))


# 2026-12-27, change con-otra-melodia: the lobby has a loop of its own, one press from the title: it is read right after the
# title's, and it was among the endings here only because it is the shell's.
func test_the_title_comes_first_then_the_menus_and_the_endings_last() -> void:
	var bank: SoundBank = _fresh()
	var order: PackedStringArray = SoundWarmer.new(bank).paths()
	assert_eq(order.size(), _files(bank), "every file has its turn")
	assert_eq(order[0], bank.entry(bank.title_music).file)
	assert_eq(order[1], bank.entry(bank.lobby_music).file)
	var menus: PackedStringArray = []
	var endings: PackedStringArray = []
	for sound: SoundData in bank.entries:
		if String(sound.id).begins_with(SoundWarmer.MENUS):
			menus.append(sound.file)
			menus.append_array(sound.take_files)
		elif sound.id != bank.title_music and sound.id != bank.lobby_music and bank.shell_music().has(sound.id):
			endings.append(sound.file)
	assert_gt(menus.size(), 3)
	assert_eq(order.slice(2, menus.size() + 2), menus)
	assert_gt(endings.size(), 3)
	assert_eq(order.slice(-endings.size()), endings)


func test_the_files_are_read_while_the_game_does_something_else() -> void:
	var bank: SoundBank = _fresh()
	var warmer := SoundWarmer.new(bank)
	warmer.start()
	# The game's own thread stands still, as in a long frame. How long it takes is the machine's business.
	var until_ms: int = Time.get_ticks_msec() + int(TIMEOUT_S * 1000.0)
	while warmer._shelf.size() <= 20 and Time.get_ticks_msec() < until_ms:
		OS.delay_msec(5)
	assert_eq(warmer.left(), _files(bank), "nobody has taken one yet")
	assert_true(warmer.step())
	assert_gt(_files(bank) - warmer.left(), 20, "and many were read meanwhile")
	assert_eq(_left_unread(bank).size(), warmer.left(), "which their sounds now have")
	warmer.finish()


# The engine's few threads for slow work make the next islands, for seconds.
func test_islands_being_made_hold_nothing_up() -> void:
	var made: Array[bool] = [false]
	var tasks: PackedInt64Array = []
	for index: int in OS.get_processor_count():
		tasks.append(WorkerThreadPool.add_task(func() -> void:
			while not made[0]:
				OS.delay_msec(5), false, "an island"))
	var bank: SoundBank = _fresh()
	var warmer := SoundWarmer.new(bank)
	warmer.start()
	assert_true(await wait_until(func() -> bool: return not warmer.step(), TIMEOUT_S), "every file came in beside them")
	assert_eq(_left_unread(bank), PackedStringArray())
	made[0] = true
	for task: int in tasks:
		WorkerThreadPool.wait_for_task_completion(task)
	warmer.finish()


func test_what_is_read_before_its_turn_is_read_once() -> void:
	var bank: SoundBank = _fresh()
	var warmer := SoundWarmer.new(bank)
	var step: SoundData = bank.entry(&"footstep")
	var asked: AudioStream = step.take(2)
	assert_not_null(asked)
	warmer.start()
	assert_true(await wait_until(func() -> bool: return not warmer.step(), TIMEOUT_S))
	assert_eq(_left_unread(bank), PackedStringArray(), "every file is in memory")
	assert_eq(warmer.left(), 0)
	assert_same(step.take(2), asked, "the one that was heard is the one that is kept")
	assert_same(step.takes[1], asked)


func test_solo_a_press_in_the_first_moment_is_heard_at_once() -> void:
	var ear := Ear.new()
	ear.bank = _fresh()
	add_child_autofree(ear)
	assert_false(ear.bank.entry(&"ui_press").is_read(0), "the title has just come up")
	ear.play_ui(&"ui_press")
	assert_eq(ear.last_voice().stream.resource_path, ear.bank.entry(&"ui_press").file, "and the first press sounds")
	assert_true(ear.last_voice().playing)
	ear.set_loop_level(ear.bank.title_music, 1.0)
	assert_true(ear.loop_playing(ear.bank.title_music), "and so does the title's tune")
	assert_not_null(ear.loop_player(ear.bank.title_music).stream, "with its file read")


func test_a_step_reads_only_the_take_it_plays() -> void:
	var ear := Ear.new()
	ear.bank = _fresh()
	add_child_autofree(ear)
	ear.set_process(false)
	var step: SoundData = ear.bank.entry(&"footstep")
	ear.play_sfx(&"footstep")
	var read: int = 0
	for number: int in step.take_count() + 1:
		read += 1 if step.is_read(number) else 0
	assert_eq(read, 1, "one of %d" % (step.take_count() + 1))


func test_asking_a_loop_for_silence_reads_nothing() -> void:
	var ear := Ear.new()
	ear.bank = _fresh()
	add_child_autofree(ear)
	ear.set_process(false)
	ear.set_loop_level(&"cyclone_howl", 0.0)
	ear.set_loop_pan(&"cyclone_howl", 0.5)
	assert_true(ear.has_loop(&"cyclone_howl"))
	assert_false(ear.bank.entry(&"cyclone_howl").is_read(0), "the storm that has not come is not read for it")


func test_solo_the_game_may_close_while_files_are_being_read() -> void:
	var ear := Ear.new()
	ear.bank = _fresh()
	add_child(ear)
	# At once: on a busy machine a frame is long enough to read them all.
	var warmer: SoundWarmer = ear._warmer
	assert_gt(warmer.left(), 0, "it is at it")
	var thread: Thread = warmer._thread
	remove_child(ear)
	assert_false(thread.is_started(), "the game waits for the file under way")
	assert_eq(warmer.left(), 0)
	assert_gt(_left_unread(ear.bank).size(), _files(ear.bank) / 4, "and not for all the others")
	ear.free()


func test_solo_a_run_that_goes_ashore_has_every_sound_in_memory() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var bank: SoundBank = AudioManager.bank
	assert_eq(_left_unread(bank).size(), _files(bank), "nothing was read yet")
	AudioManager._warmer = SoundWarmer.new(bank)
	AudioManager._warmer.start()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	assert_true(await wait_until(func() -> bool: return AudioManager._warmer == null, TIMEOUT_S), "the game's own frames did it")
	assert_eq(_left_unread(bank), PackedStringArray(), "so nothing is read from here on")
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()


func test_a_sound_with_no_file_plays_nothing() -> void:
	var none := SoundData.new()
	none.id = &"none"
	assert_false(none.has_file())
	assert_null(none.stream)
	assert_eq(none.takes.size(), 0)
	none.file = "res://assets/audio/sfx/there_is_no_such.wav"
	assert_null(none.take(0), "a name with no file is no error, only silence")
	assert_null(none.take(3))
