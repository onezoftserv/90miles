extends GutTest
## la-musica-cuando-toca (audio "A phone holds only the music it plays") with exactly 1 player, offline: a phone reads a
## score as it is asked for and lets go of it a while after nobody plays it; what comes with no warning waits in memory; and a
## computer holds everything, as before.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const TUNE: StringName = &"tune_reef"
const DANGER: StringName = &"music_danger"
const TIMEOUT_S: float = 20.0

var settings_path: String = UserTmp.path("test_la_musica_cuando_toca.cfg")
var window_size: Vector2i = Vector2i.ZERO


class Ear:
	extends "res://scripts/autoload/audio_manager.gd"


# The game's own bank has every file in memory by now, and a file is in memory once for whoever asks: it lets go of them.
func before_each() -> void:
	window_size = get_window().size
	AudioManager.stop_loops()
	if AudioManager._warmer != null:
		AudioManager._warmer.finish()
		AudioManager._warmer = null
	for sound: SoundData in AudioManager.bank.entries:
		sound._read.clear()
	AudioManager._loop_streams.clear()


func after_each() -> void:
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	get_window().size = window_size
	get_tree().paused = false
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The service with a bank of its own, of which nothing was read, on a phone or not.
func _ear(phone: bool) -> Ear:
	TouchNames.on = phone
	var ear := Ear.new()
	ear.bank = ResourceLoader.load(SoundBank.STANDARD_PATH, "", ResourceLoader.CACHE_MODE_IGNORE_DEEP) as SoundBank
	add_child_autofree(ear)
	ear.set_process(false)
	return ear


func _all_in(ear: Ear) -> void:
	assert_true(await wait_until(func() -> bool: return not ear._warmer.step(), TIMEOUT_S), "read behind the title")


# The scores in memory now.
func _scores(bank: SoundBank) -> Array[StringName]:
	var found: Array[StringName] = []
	for sound: SoundData in bank.entries:
		if sound.loop and sound.bus == SoundData.Bus.MUSIC and sound.is_read(0):
			found.append(sound.id)
	return found


func test_a_phone_reads_the_title_and_what_comes_with_no_warning() -> void:
	var ear := _ear(true)
	await _all_in(ear)
	for sound: SoundData in ear.bank.entries:
		var waits: bool = sound.loop and sound.bus == SoundData.Bus.MUSIC and sound.turn < PhoneMusic.SUDDEN_TURN and sound.id != ear.bank.title_music
		assert_eq(sound.is_read(0), not waits, sound.id)
	for id: StringName in [DANGER, &"music_hunt", &"music_patrol", &"music_boss"]:
		assert_true(ear.bank.entry(id).is_read(0), "%s is there when it is needed" % id)
	assert_lt(_scores(ear.bank).size(), 10)


func test_a_score_is_read_as_it_is_asked_for_and_leaves_once_over() -> void:
	var ear := _ear(true)
	await _all_in(ear)
	var sound: SoundData = ear.bank.entry(TUNE)
	assert_false(sound.is_read(0))
	ear.set_loop_level(TUNE, 1.0)
	assert_true(ear.loop_playing(TUNE), "heard in the same frame")
	assert_not_null(ear.loop_player(TUNE).stream)
	var held: Array[WeakRef] = [weakref(sound.stream), weakref(ear.loop_player(TUNE).stream)]
	ear.step_loops(60.0)
	assert_true(sound.is_read(0), "for as long as it plays")
	ear.set_loop_level(TUNE, 0.0)
	ear.step_loops(sound.fade_s * 0.5)
	assert_true(sound.is_read(0), "and while it goes out")
	ear.step_loops(sound.fade_s)
	assert_false(ear.loop_playing(TUNE))
	ear.step_loops(PhoneMusic.KEPT_S * 0.5)
	assert_true(sound.is_read(0), "and a while more")
	ear.step_loops(PhoneMusic.KEPT_S)
	assert_false(sound.is_read(0))
	for one: WeakRef in held:
		assert_true(await wait_until(func() -> bool: return one.get_ref() == null, 5.0), "nobody holds it any more")
	ear.set_loop_level(TUNE, 1.0)
	assert_true(ear.loop_playing(TUNE), "asked again, it plays again")


# Two friends at work in two camps: the radio comes and goes twice a second, and goes on to its next programme each time.
func test_what_comes_and_goes_is_read_once() -> void:
	var ear := _ear(true)
	await _all_in(ear)
	var radios: Array[StringName] = [&"radio_faena", &"radio_novela", &"radio_pelota"]
	var first: Dictionary[StringName, int] = {}
	for turn: int in 240:
		var id: StringName = radios[turn % radios.size()]
		ear.set_loop_level(id, 0.4)
		var read: int = ear.bank.entry(id).stream.get_instance_id()
		assert_eq(read, first.get_or_add(id, read), id)
		ear.step_loops(0.25)
		ear.set_loop_level(id, 0.0)
		ear.step_loops(0.25)
	for step: int in 40:
		ear.step_loops(1.0)
	for id: StringName in radios:
		assert_false(ear.bank.entry(id).is_read(0), id)


# A tune whose turn a danger takes waits where it was, and so it stays in memory.
func test_a_tune_under_a_danger_stays() -> void:
	var ear := _ear(true)
	await _all_in(ear)
	ear.set_loop_level(TUNE, 1.0)
	ear.step_loops(60.0)
	ear.set_loop_level(DANGER, 1.0)
	ear.step_loops(60.0)
	assert_true(ear.turn_taken(TUNE))
	assert_true(ear.bank.entry(TUNE).is_read(0))
	ear.set_loop_level(DANGER, 0.0)
	ear.step_loops(ear.bank.entry(DANGER).fade_s)
	ear.step_loops(ear.bank.entry(DANGER).keeps_place_s + 1.0)
	assert_false(ear.loop_playing(DANGER))
	assert_true(ear.bank.entry(DANGER).is_read(0), "the next danger comes with no warning either")


# a-tono: what a run leaves behind goes out by itself; whoever asks for it meanwhile gets one of their own.
func test_a_run_that_ends_takes_its_tune_along() -> void:
	var ear := _ear(true)
	await _all_in(ear)
	ear.set_loop_level(TUNE, 1.0)
	ear.step_loops(60.0)
	ear.stop_run_loops()
	assert_true(ear.bank.entry(TUNE).is_read(0), "it is still going out")
	assert_true(await wait_until(func() -> bool: return ear._leaving.is_empty(), TIMEOUT_S))
	ear.step_loops(PhoneMusic.KEPT_S)
	assert_false(ear.bank.entry(TUNE).is_read(0))
	ear.set_loop_level(TUNE, 1.0)
	ear.step_loops(60.0)
	ear.stop_run_loops()
	ear.set_loop_level(TUNE, 1.0)
	assert_true(await wait_until(func() -> bool: return ear._leaving.is_empty(), TIMEOUT_S))
	ear.step_loops(PhoneMusic.KEPT_S)
	assert_true(ear.bank.entry(TUNE).is_read(0), "the new one plays")
	assert_not_null(ear.loop_player(TUNE).stream)


func test_a_computer_holds_them_all() -> void:
	var ear := _ear(false)
	assert_true(ear._warmer.paths().has(ear.bank.entry(TUNE).file))
	ear.set_loop_level(TUNE, 1.0)
	ear.set_loop_level(TUNE, 0.0)
	ear.step_loops(60.0)
	ear.step_loops(60.0)
	assert_false(ear.loop_playing(TUNE))
	assert_true(ear.bank.entry(TUNE).is_read(0))


func test_solo_from_the_title_ashore_and_back() -> void:
	get_window().size = Vector2i(2400, 1080)
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	await wait_process_frames(2)
	var title: StringName = AudioManager.bank.title_music
	assert_eq(_scores(AudioManager.bank), [title] as Array[StringName])
	(frame.shell.screen as TitleScreen).solo_requested.emit()
	await FingerChecks.loaded(frame)
	assert_eq(frame.shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(await wait_until(func() -> bool: return not AudioManager.loop_playing(title), TIMEOUT_S), "ashore the title's tune goes out")
	AudioManager.step_loops(PhoneMusic.KEPT_S)
	assert_false(AudioManager.bank.entry(title).is_read(0), "and leaves the memory")
	assert_lte(_scores(AudioManager.bank).size(), 2, "%s" % [_scores(AudioManager.bank)])
	frame.shell.back_to_title()
	await wait_process_frames(2)
	assert_true(AudioManager.loop_playing(title), "and on the title it plays again")
	FingerChecks.clear_glass(get_tree(), false)
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	RunSave.new(Perfil.path_beside(settings_path)).forget()
