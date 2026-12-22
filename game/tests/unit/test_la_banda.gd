extends GutTest
## la-banda (specs/audio "Music is data in the sound bank"): every score's file is Ogg Vorbis, the loops go
## round without a gap or a click, and each ending has a theme of its own. Decoded here through the engine's
## own playback, no audio device needed. What the pieces are (their notes, their length, their file) is
## checked by tools/audio/test_music.py.

## Seconds listened to on each side of a loop's seam.
const SIDE_S: float = 0.2
## A stretch this long with nothing in it at the seam would be heard as a hiccup.
const GAP_S: float = 0.03
const QUIET: float = 0.0005

var bank: SoundBank


func before_each() -> void:
	bank = load(SoundBank.STANDARD_PATH) as SoundBank


func _scores() -> Array[SoundData]:
	var found: Array[SoundData] = []
	for entry: SoundData in bank.entries:
		if entry.stream is AudioStreamOggVorbis:
			found.append(entry)
	return found


func test_the_scores_are_there() -> void:
	assert_gt(_scores().size(), 15, "the music is Ogg Vorbis")
	for entry: SoundData in _scores():
		assert_eq(entry.loop, (entry.stream as AudioStreamOggVorbis).loop, "%s's loop flag" % entry.id)
		assert_false(entry.pitch_spread > 0.0, "%s is never played out of tune" % entry.id)


func test_a_loop_goes_round_without_a_gap_or_a_click() -> void:
	var rate: float = AudioServer.get_mix_rate()
	var side: int = int(SIDE_S * rate)
	for entry: SoundData in _scores():
		if not entry.loop:
			continue
		var playback: AudioStreamPlayback = entry.stream.instantiate_playback()
		playback.start(entry.stream.get_length() - SIDE_S)
		var heard: PackedVector2Array = playback.mix_audio(1.0, side * 2)
		playback.stop()
		assert_eq(heard.size(), side * 2, "%s goes on past its end" % entry.id)
		var silent: int = 0
		var longest: int = 0
		var steepest: float = 0.0
		var at_seam: float = 0.0
		for i: int in range(1, heard.size()):
			silent = silent + 1 if heard[i].abs() < Vector2(QUIET, QUIET) else 0
			longest = maxi(longest, silent)
			var step: float = heard[i].distance_to(heard[i - 1])
			if absi(i - side) <= 64:
				at_seam = maxf(at_seam, step)
			else:
				steepest = maxf(steepest, step)
		assert_lt(longest / rate, GAP_S, "%s has no gap at its seam" % entry.id)
		assert_lt(at_seam, maxf(steepest * 1.5, 0.02), "%s has no click at its seam" % entry.id)


func test_each_ending_has_a_theme_of_its_own() -> void:
	var seen: Dictionary[StringName, bool] = {}
	for ending: int in DataEnums.Ending.size():
		var theme: StringName = bank.ending_theme(ending)
		assert_false(seen.has(theme), "%s plays under one ending only" % theme)
		seen[theme] = true
	assert_false(seen.has(bank.lost_music), "a run lost at sea has its own too")


func test_the_bank_knows_a_score_that_does_not_go_round() -> void:
	var once := AudioStreamOggVorbis.new()
	var entry := SoundData.new()
	entry.id = &"tune"
	entry.stream = once
	entry.loop = true
	var made := SoundBank.new()
	made.entries = [entry]
	assert_eq(made.problems(), PackedStringArray(["tune's loop flag is true but its file does not loop"]))
	once.loop = true
	assert_eq(made.problems(), PackedStringArray())
