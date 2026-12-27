extends GutTest
## las-tomas (specs/audio "Sounds heard all the time have takes"): a one-shot with takes is never heard twice
## running in the same one, a signal is always itself, and what asks for a sound does not change. With one
## AudioManager of the test's own: no session, no audio device.

const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")

var out: Node
var bank: SoundBank


func before_each() -> void:
	out = MANAGER_SCRIPT.new()
	add_child_autofree(out)
	bank = out.bank


func _heard(id: StringName, times: int) -> Array[AudioStream]:
	var found: Array[AudioStream] = []
	var now: Array[float] = [0.0]
	out.clock = func() -> float: return now[0]
	for i: int in times:
		now[0] += 10.0
		out.play_sfx(id)
		found.append((out._last_voice as AudioStreamPlayer).stream)
	return found


func test_no_two_steps_running_are_the_same_take() -> void:
	for id: StringName in [&"footstep", &"step_rock", &"work_wood", &"big_splash"]:
		var sound: SoundData = bank.entry(id)
		var heard: Array[AudioStream] = _heard(id, 60)
		var seen: Dictionary[AudioStream, int] = {}
		for i: int in heard.size():
			assert_true(heard[i] == sound.stream or sound.takes.has(heard[i]), "%s plays one of its own" % id)
			if i > 0:
				assert_ne(heard[i], heard[i - 1], "%s: not the one just heard" % id)
			seen[heard[i]] = seen.get(heard[i], 0) + 1
		assert_eq(seen.size(), sound.takes.size() + 1, "%s: every take is heard" % id)


func test_a_signal_is_always_itself() -> void:
	# 2026-12-23, change que-la-musica-respire: the loudhailer left this list: it talks, up to five times a pass of the
	# cutter, and the same three syllables each time were a duck.
	for id: StringName in [&"thirst_low", &"patrol_alert", &"arrival", &"pickup"]:
		assert_eq(bank.entry(id).takes.size(), 0, "%s has one take" % id)
		for stream: AudioStream in _heard(id, 5):
			assert_eq(stream, bank.entry(id).stream)


func test_the_takes_are_tracked_files_named_by_their_sound() -> void:
	var with_takes: int = 0
	for entry: SoundData in bank.entries:
		# A voice's takes are its vowels (test_la_habladera).
		if entry.takes.is_empty() or entry.bus == SoundData.Bus.TALK:
			continue
		with_takes += 1
		assert_false(entry.loop, "%s plays once" % entry.id)
		for i: int in entry.takes.size():
			var path: String = entry.takes[i].resource_path
			assert_eq(path.get_file(), "%s_%d.wav" % [entry.id, i + 2])
			assert_eq(path.get_base_dir(), entry.stream.resource_path.get_base_dir())
			assert_almost_eq(entry.takes[i].get_length(), entry.stream.get_length(), 0.01, "%s is as long" % path.get_file())
			assert_eq((entry.takes[i] as AudioStreamWAV).loop_mode, AudioStreamWAV.LOOP_DISABLED)
	assert_gt(with_takes, 20)


func test_a_bank_with_bad_takes_is_named() -> void:
	var entry := SoundData.new()
	entry.id = &"drip"
	entry.stream = AudioStreamWAV.new()
	entry.takes = [null]
	var made := SoundBank.new()
	made.entries = [entry]
	assert_eq(made.problems(), PackedStringArray(["drip has a take with no file"]))
	var round := AudioStreamWAV.new()
	round.loop_mode = AudioStreamWAV.LOOP_FORWARD
	entry.stream = round
	entry.loop = true
	entry.takes = [AudioStreamWAV.new()]
	assert_eq(made.problems(), PackedStringArray(["drip goes round, so it has one take"]))
