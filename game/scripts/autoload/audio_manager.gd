extends Node
## AudioManager autoload (core-services spec; sound-pass design D4): plays the game's sounds by id.
## Thin on purpose: the sounds and their levels are content (SoundBank, res://resources/sound_bank.tres)
## and every rule about when to play is in RunSounds and the HUD's cues. It holds a pool of voices for
## one-shots, one player per loop that fades to the level asked for, and the volume setting on the
## Master bus. It reports every sound it plays (sfx_played, loop_level_set), so checks read what was
## asked for without an audio device. It never reads or writes game state, and its random pitch has
## its own generator. Its players keep the default pausable mode, so the solo pause freezes the sea
## with the world; the menus' few voices (play_ui) go on.

## A one-shot was played.
signal sfx_played(id: StringName)
## patrol-sounds: a one-shot was played through play_sfx_at, with what it was asked for.
signal sfx_placed(id: StringName, db_offset: float, pan: float, pitch: float)
## A loop was asked for a new level (0 to 1).
signal loop_level_set(id: StringName, level: float)
## el-monte-suena: a loop was asked to be heard from a new side (-1 left, 0 centre, 1 right).
signal loop_pan_set(id: StringName, pan: float)
## danger-music: a music stem was asked for a new level (0 to 1), whether or not the bank has it.
signal music_level_set(id: StringName, level: float)

## The sound bank; loaded from SoundBank.STANDARD_PATH at start unless set first (tests).
var bank: SoundBank = null
## Seconds, for the repeat guard; tests replace it.
var clock: Callable = func() -> float: return Time.get_ticks_msec() / 1000.0

var _rng := RandomNumberGenerator.new()
var _voices: Array[AudioStreamPlayer] = []
var _next_voice: int = 0
# los-avisos: the menus' own voices, and whether the play under way is theirs.
var _ui_voices: Array[AudioStreamPlayer] = []
var _for_ui: bool = false
var _last_voice: AudioStreamPlayer = null
var _last_played_s: Dictionary[StringName, float] = {}
var _warned: Array[StringName] = []
var _loops: Dictionary[StringName, AudioStreamPlayer] = {}
var _loop_level: Dictionary[StringName, float] = {}
var _loop_target: Dictionary[StringName, float] = {}
# que-la-musica-respire: how long each loop that keeps its place has lain silent, in seconds; one that is heard is not here.
var _lain_s: Dictionary[StringName, float] = {}
var _volume: float = 1.0
# danger-music: the level each music stem was last asked for.
var _music_target: Dictionary[StringName, float] = {}
# el-monte-suena: the side each panned loop was last asked for.
var _loop_pan: Dictionary[StringName, float] = {}
# las-tomas: the take each sound was last heard in (0 its `stream`, then its `takes`).
var _last_take: Dictionary[StringName, int] = {}
## la-vitrola: the highest turn (SoundData.turn) among the loops asked for now, 0 with none.
var _turn: int = 0
## la-musica-callada: each loop's stream as played, a copy with no resource path (see _loop_stream).
var _loop_streams: Dictionary[StringName, AudioStream] = {}
# a-tono: the loops of a run that ended, on their way out (stop_run_loops), each with its id: nobody asks for them any more.
var _leaving: Dictionary[AudioStreamPlayer, StringName] = {}
# la-musica-cuando-toca: how long each score that nobody plays any more has waited to leave a phone's memory, in seconds.
var _idle_s: Dictionary[StringName, float] = {}
# a-tono: the voices whose one-shot is on its way out (let_go_sfx).
var _hushing: Dictionary[AudioStreamPlayer, Tween] = {}
# sin-esperar-la-orquesta: reads the bank's files behind the title; null once all are in.
var _warmer: SoundWarmer = null


func _ready() -> void:
	AudioBuses.ensure()
	if bank == null:
		bank = load(SoundBank.STANDARD_PATH) as SoundBank
	_warmer = SoundWarmer.new(bank)
	_warmer.start()
	_rng.randomize()


func _process(delta: float) -> void:
	if _warmer != null and not _warmer.step():
		_warmer = null
	step_loops(EarClock.s(delta))


## Plays the one-shot `id` at its bank level plus `db_offset`. An empty id does nothing; an id the
## bank does not list, or a loop's id, does nothing and warns once. Requests inside the id's repeat
## interval play once. `take` names one of the sound's takes (0 its own file), for a voice's syllable
## (Habladera); left out, it is any but the one just heard. `guard` counts the repeat interval under another
## name (los-pasos-ajenos: a friend's step never takes the place of one's own). a-tono: a tune written in C
## (SoundData.in_c) is played in the key of the score that is heard (key_step).
func play_sfx(id: StringName, db_offset: float = 0.0, take: int = -1, guard: StringName = &"") -> void:
	if id == &"":
		return
	var sound: SoundData = bank.entry(id) if bank != null else null
	if sound == null or not sound.has_file() or sound.loop:
		_warn_once(id, "is not a one-shot in the sound bank")
		return
	var now: float = clock.call()
	var key: StringName = id if guard.is_empty() else guard
	if _last_played_s.has(key) and now - _last_played_s[key] < sound.min_interval_s:
		return
	_last_played_s[key] = now
	var voice: AudioStreamPlayer = _take_voice()
	_hush(voice)
	voice.stream = _next_take(sound) if take < 0 else _take_of(sound, take)
	voice.bus = AudioBuses.name_of(sound.bus)
	voice.volume_db = sound.volume_db + db_offset
	voice.pitch_scale = 1.0 + _rng.randf_range(-sound.pitch_spread, sound.pitch_spread)
	if sound.in_c:
		voice.pitch_scale *= pow(2.0, key_step() / 12.0)
	voice.play()
	_last_voice = voice
	sfx_played.emit(id)


## a-tono: how many semitones the tunes written in C are moved now: the `key_step` of the score heard most, 0 with none
## at SoundBank.key_level or more, or with the music's own volume at nothing.
func key_step() -> int:
	var step: int = 0
	var loudest: float = bank.key_level if AudioBuses.share(AudioBuses.MUSIC) >= AudioBuses.SILENT else INF
	for id: StringName in _loops:
		if _is_score(id) and _loop_level[id] >= loudest:
			loudest = _loop_level[id]
			step = bank.entry(id).key_step
	return step


## a-tono: the one-shot `id` goes out over SoundBank.run_out_s wherever it is still heard: whoever leaves a screen takes
## its tune along. A voice that something else takes meanwhile is that sound's.
func let_go_sfx(id: StringName) -> void:
	var sound: SoundData = bank.entry(id) if bank != null else null
	if sound == null or sound.loop:
		return
	var takes: Array[AudioStream] = []
	for number: int in sound.take_count() + 1:
		takes.append(sound.take(number))
	for voice: AudioStreamPlayer in _voices + _ui_voices:
		if not voice.playing or _hushing.has(voice) or not takes.has(voice.stream):
			continue
		var fade: Tween = voice.create_tween()
		fade.set_ignore_time_scale(true)
		fade.tween_property(voice, ^"volume_linear", 0.0, bank.run_out_s)
		fade.tween_callback(_hush.bind(voice))
		_hushing[voice] = fade


## los-avisos: plays the one-shot `id` as play_sfx does (`pitch` times its pitch), on voices the solo pause does not
## freeze: the menus are heard over a run that waits.
func play_ui(id: StringName, pitch: float = 1.0) -> void:
	_for_ui = true
	play_sfx_at(id, 0.0, 0.0, pitch)
	_for_ui = false


# las-tomas: the file this play is: any of the sound's takes but the one just heard.
func _next_take(sound: SoundData) -> AudioStream:
	if sound.take_count() == 0:
		return sound.take(0)
	var number: int = _rng.randi_range(0, sound.take_count() - 1)
	if _last_take.has(sound.id) and number >= _last_take[sound.id]:
		number += 1
	_last_take[sound.id] = number
	return _take_of(sound, number)


func _take_of(sound: SoundData, number: int) -> AudioStream:
	return sound.take(number if number > 0 and number <= sound.take_count() else 0)


## patrol-sounds: plays the one-shot `id` as play_sfx does, heard from one side (`pan`: -1 left, 0
## centre, 1 right) and at `pitch` times its own pitch (its bank spread still applies). A sound off
## centre plays on its bus's side bus, whose one panner is turned here, so two sounds of a bus placed at
## once share the later side. `sfx_placed` tells the pitch asked for, and not where a tune's key took it.
func play_sfx_at(id: StringName, db_offset: float = 0.0, pan: float = 0.0, pitch: float = 1.0, take: int = -1, guard: StringName = &"") -> void:
	var before: AudioStreamPlayer = _last_voice
	_last_voice = null
	play_sfx(id, db_offset, take, guard)
	var voice: AudioStreamPlayer = _last_voice
	if voice == null:
		_last_voice = before
		return
	var side: float = clampf(pan, -1.0, 1.0)
	voice.pitch_scale *= maxf(pitch, 0.01)
	if not is_zero_approx(side) and AudioBuses.SIDES.has(voice.bus):
		AudioBuses.panner(voice.bus).pan = side
		voice.bus = AudioBuses.SIDES[voice.bus]
	sfx_placed.emit(id, db_offset, side, pitch)


## Asks the loop `id` for `level` (0 to 1, on top of its bank level). It starts silent and fades
## toward the level over its fade time; at 0 it fades out and stops.
func set_loop_level(id: StringName, level: float) -> void:
	var sound: SoundData = bank.entry(id) if bank != null else null
	if sound == null or not sound.has_file() or not sound.loop:
		_warn_once(id, "is not a loop in the sound bank")
		return
	var target: float = clampf(level, 0.0, 1.0)
	if target < AudioBuses.SILENT:
		target = 0.0
	if _loop_target.get(id, -1.0) == target:
		return
	_loop_target[id] = target
	_turn = _highest_turn()
	loop_level_set.emit(id, target)
	if target > 0.0 and not _loops.has(id):
		var player := AudioStreamPlayer.new()
		player.name = "Loop_%s" % id
		player.stream = _loop_stream(id, sound.stream)
		player.bus = AudioBuses.name_of(sound.bus)
		player.volume_db = linear_to_db(AudioBuses.SILENT) + sound.volume_db
		if _loop_pan.has(id):
			player.bus = AudioBuses.loop_pan_bus(id)
		add_child(player)
		player.play()
		_loops[id] = player
		_loop_level[id] = 0.0
		_idle_s.erase(id)


## el-monte-suena: the loop `id` is heard from one side (`pan`: -1 left, 0 centre, 1 right) from now
## on, playing or not. A loop asked for a side plays on its own side bus (AudioBuses.loop_panner),
## which sends to its bank bus, so the volume setting and the mix still reach it. An id that is not a
## loop of the bank does nothing and warns once.
func set_loop_pan(id: StringName, pan: float) -> void:
	var sound: SoundData = bank.entry(id) if bank != null else null
	if sound == null or not sound.has_file() or not sound.loop:
		_warn_once(id, "is not a loop in the sound bank")
		return
	var side: float = clampf(pan, -1.0, 1.0)
	if _loop_pan.has(id) and is_equal_approx(_loop_pan[id], side):
		return
	_loop_pan[id] = side
	AudioBuses.loop_panner(id, AudioBuses.name_of(sound.bus)).pan = side
	if _loops.has(id):
		_loops[id].bus = AudioBuses.loop_pan_bus(id)
	loop_pan_set.emit(id, side)


## The side the loop `id` was last asked for (0 when never asked).
func loop_pan(id: StringName) -> float:
	return _loop_pan.get(id, 0.0)


## Moves every loop toward its level by `delta` seconds of fade; stops the ones that reach silence. A score
## whose turn is taken (turn_taken) fades out too, and waits paused where it was until its turn comes back.
## que-la-musica-respire: so does one that keeps its place (SoundData.keeps_place_s), for as long as it says.
func step_loops(delta: float) -> void:
	for id: StringName in _loops.keys():
		var sound: SoundData = bank.entry(id)
		var target: float = _loop_target.get(id, 0.0)
		var waits: bool = sound.turn > 0 and sound.turn < _turn
		var level: float = move_toward(_loop_level[id], 0.0 if waits else target, delta / maxf(sound.fade_s, 0.001))
		_loop_level[id] = level
		var player: AudioStreamPlayer = _loops[id]
		var over: bool = level <= 0.0 and target <= 0.0
		if over and _lain_s.get(id, 0.0) + delta < sound.keeps_place_s:
			_lain_s[id] = _lain_s.get(id, 0.0) + delta
		elif over:
			_drop_loop(id)
			continue
		else:
			_lain_s.erase(id)
		player.volume_db = sound.volume_db + linear_to_db(maxf(level, AudioBuses.SILENT))
		player.stream_paused = over or waits and level <= 0.0
	_put_away(delta)


## la-vitrola: true while a score with a higher turn than the loop `id` is asked for, so `id` is not heard
## whatever its level. False for a loop that takes no part.
func turn_taken(id: StringName) -> bool:
	var sound: SoundData = bank.entry(id) if bank != null else null
	return sound != null and sound.turn > 0 and sound.turn < _turn


# A score heard from so far off that it is under SoundBank.turn_level takes nobody's turn.
func _highest_turn() -> int:
	var highest: int = 0
	for id: StringName in _loop_target:
		if _loop_target[id] >= bank.turn_level:
			var sound: SoundData = bank.entry(id)
			highest = maxi(highest, sound.turn if sound != null else 0)
	return highest


## danger-music: asks the music stem `id` for `level` (0 to 1), as set_loop_level does for a loop of
## the bank. A stem the bank does not list (music not made yet) is silent and warns nobody: the
## request is still reported (music_level_set), so the state behind the music can be read. A stem
## never asked for is at 0, so asking it for 0 does nothing.
func set_music_level(id: StringName, level: float) -> void:
	if id == &"":
		return
	var target: float = clampf(level, 0.0, 1.0)
	if _music_target.get(id, 0.0) == target:
		return
	_music_target[id] = target
	music_level_set.emit(id, target)
	if has_loop(id):
		set_loop_level(id, target)


## The level the music stem `id` was last asked for (0 when never asked).
func music_target(id: StringName) -> float:
	return _music_target.get(id, 0.0)


## True when the bank lists `id` as a loop with a file.
func has_loop(id: StringName) -> bool:
	var sound: SoundData = bank.entry(id) if bank != null else null
	return sound != null and sound.has_file() and sound.loop


## la-musica: the title's loop plays from the first frame, so at quit a loop can still hold its
## stream; every loop is stopped and freed as the autoload leaves the tree.
func _exit_tree() -> void:
	stop_loops()
	if _warmer != null:
		_warmer.finish()
		_warmer = null


## Stops every loop at once, with no fade, and what is on its way out too (the game closing). A run that ends calls
## stop_run_loops.
func stop_loops() -> void:
	for id: StringName in _loops.keys():
		_drop_loop(id)
	for player: AudioStreamPlayer in _leaving.keys():
		_free_player(player)
	_loop_target.clear()
	_music_target.clear()
	_loop_pan.clear()
	_turn = 0


## la-musica: stops every loop but the shell's music (SoundBank.shell_music), which goes on under
## the summary as the run that ended takes its sounds with it. a-tono: they are nobody's at once, and go out over
## SoundBank.run_out_s, for a sea that is cut off is heard more than one that dies away; or over their own fade when
## that is shorter, for a heart does not beat on after a death.
func stop_run_loops() -> void:
	var kept: Array[StringName] = bank.shell_music() if bank != null else []
	for id: StringName in _loops.keys():
		if not kept.has(id):
			_let_go(id)
	for id: StringName in _loop_target.keys():
		if not kept.has(id):
			_loop_target.erase(id)
	_music_target.clear()
	_loop_pan.clear()
	_turn = _highest_turn()


## a-tono: whether a score that nobody asks for any more is still heard on its way out: the title's as a menu shuts, or that
## of a run just left.
func music_goes_out() -> bool:
	if AudioBuses.share(AudioBuses.MUSIC) < AudioBuses.SILENT:
		return false
	for id: StringName in _loops:
		if _is_score(id) and _loop_target.get(id, 0.0) <= 0.0 and _loop_level[id] >= AudioBuses.SILENT:
			return true
	return _leaving.values().any(_is_score)


func _is_score(id: StringName) -> bool:
	return bank.entry(id).bus == SoundData.Bus.MUSIC


## Sets the volume setting (0 to 1) on the Master bus; 0 mutes.
func set_volume(level: float) -> void:
	_volume = clampf(level, 0.0, 1.0)
	AudioServer.set_bus_mute(0, _volume <= 0.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(_volume, AudioBuses.SILENT)) if _volume < 1.0 else 0.0)


func volume() -> float:
	return _volume


## Forgets when each id last played, so the next request plays (tests that share this autoload).
func reset_guard() -> void:
	_last_played_s.clear()


# --- for checks ----------------------------------------------------------------------------------

## The loop's current level (0 to 1), 0 when it is not playing.
func loop_level(id: StringName) -> float:
	return _loop_level.get(id, 0.0)


## The level the loop was last asked for.
func loop_target(id: StringName) -> float:
	return _loop_target.get(id, 0.0)


## False for one that has faded out, also while its place is kept.
func loop_playing(id: StringName) -> bool:
	return _loops.has(id) and not _lain_s.has(id)


func loop_player(id: StringName) -> AudioStreamPlayer:
	return _loops.get(id, null)


func playing_loops() -> Array[StringName]:
	var ids: Array[StringName] = []
	ids.assign(_loops.keys().filter(loop_playing))
	return ids


func last_voice() -> AudioStreamPlayer:
	return _last_voice


func voice_count() -> int:
	return _voices.size()


func warned_ids() -> Array[StringName]:
	return _warned.duplicate()


# --- inside ----------------------------------------------------------------------------------------

func _take_voice() -> AudioStreamPlayer:
	if _for_ui:
		return _take_ui_voice()
	if _voices.size() < AudioBuses.VOICES:
		var voice := AudioStreamPlayer.new()
		voice.name = "Voice%d" % _voices.size()
		add_child(voice)
		_voices.append(voice)
		return voice
	# los-avisos: a voice that has finished, before one still being heard; then the one that began first.
	for offset: int in _voices.size():
		var index: int = (_next_voice + offset) % _voices.size()
		if not _voices[index].playing:
			_next_voice = (index + 1) % _voices.size()
			return _voices[index]
	var reused: AudioStreamPlayer = _voices[_next_voice]
	_next_voice = (_next_voice + 1) % _voices.size()
	reused.stop()
	return reused


func _take_ui_voice() -> AudioStreamPlayer:
	if _ui_voices.size() < AudioBuses.UI_VOICES:
		var voice := AudioStreamPlayer.new()
		voice.name = "UiVoice%d" % _ui_voices.size()
		voice.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(voice)
		_ui_voices.append(voice)
		return voice
	# One that has finished first, as the run's.
	for voice: AudioStreamPlayer in _ui_voices:
		if not voice.playing:
			_ui_voices.erase(voice)
			_ui_voices.append(voice)
			return voice
	var reused: AudioStreamPlayer = _ui_voices.pop_front()
	_ui_voices.append(reused)
	reused.stop()
	return reused


# la-musica-callada: a loop plays a copy of its bank stream that has no resource path, made once per
# id and kept for as long as its file is (`_put_away`; the copy shares the sample data). A stopped
# stream's playback is let go by the audio thread on its next mix; a loop stopped as the game quits
# (the title music, playing from the first frame) can miss that mix, and the engine clears its resource
# cache before the audio server, so a playback still held there kept the cached .wav alive and the exit
# reported "1 resources still in use" (CI's main-scene launch, now and then). The copy is outside the
# cache, so nothing cached is held.
func _loop_stream(id: StringName, stream: AudioStream) -> AudioStream:
	if stream == null or stream.resource_path.is_empty():
		return stream
	if not _loop_streams.has(id):
		_loop_streams[id] = stream.duplicate() as AudioStream
	return _loop_streams[id]


func _drop_loop(id: StringName) -> void:
	var player: AudioStreamPlayer = _loops[id]
	_loops.erase(id)
	_loop_level.erase(id)
	_lain_s.erase(id)
	_free_player(player)
	_note_idle(id)


# The loop `id` goes out by itself, no slower than it would for whoever plays it: whoever asks for it from now on gets one
# of their own. One that was not heard has nothing to fade.
func _let_go(id: StringName) -> void:
	var player: AudioStreamPlayer = _loops[id]
	if _loop_level[id] < AudioBuses.SILENT or player.stream_paused:
		_drop_loop(id)
		return
	_loops.erase(id)
	_loop_level.erase(id)
	_lain_s.erase(id)
	_leaving[player] = id
	var fade: Tween = player.create_tween()
	fade.set_ignore_time_scale(true)
	fade.tween_property(player, ^"volume_linear", 0.0, minf(bank.run_out_s, bank.entry(id).fade_s))
	fade.tween_callback(_free_player.bind(player))


# The voice is free: whatever was going out on it is over.
func _hush(voice: AudioStreamPlayer) -> void:
	if _hushing.has(voice):
		_hushing[voice].kill()
		_hushing.erase(voice)
		voice.stop()


func _free_player(player: AudioStreamPlayer) -> void:
	var id: StringName = _leaving.get(player, &"")
	_leaving.erase(player)
	player.stop()
	remove_child(player)
	player.free()
	if not id.is_empty():
		_note_idle(id)


# la-musica-cuando-toca: a player of the loop `id` is gone: on a phone, if it was the last one, the score waits to be put away.
func _note_idle(id: StringName) -> void:
	if PhoneMusic.comes_and_goes(bank.entry(id)) and not _loops.has(id) and not _leaving.values().has(id):
		_idle_s[id] = 0.0


# The scores that nobody has asked for in all that time leave the memory.
func _put_away(delta: float) -> void:
	for id: StringName in _idle_s.keys():
		_idle_s[id] += delta
		if _idle_s[id] < PhoneMusic.KEPT_S:
			continue
		_idle_s.erase(id)
		_loop_streams.erase(id)
		var sound: SoundData = bank.entry(id)
		if sound != null:
			sound.forget()


func _warn_once(id: StringName, why: String) -> void:
	if _warned.has(id):
		return
	_warned.append(id)
	push_warning("AudioManager: %s %s" % [id, why])
