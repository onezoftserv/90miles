class_name TuneTurns
extends RefCounted
## otra-conga: the scores that take turns at one thing (the danger, the patrol's march), so that a run does not hear the
## same one all the time. Pure but for what it asks of the service: whether it keeps a score's place, and hears it.
## - Which one a run begins with is this peer's own dice, never the game's.
## - Wanted again, one goes on where it was for as long as the service keeps its place (SoundData.keeps_place_s). Once
##   that is lost, the next one comes in.
## - One that has come round once gives way to the next at its seam, however long the thing lasts.
## What counts is how long a score is heard, not asked for: fading out it still runs, and under another's turn it stands.

## Sound bank loops, in turn.
var tunes: Array[StringName] = []

var _at: int = 0
var _begun: bool = false
var _wanted: bool = false
# How far into its round each one is, in seconds, for as long as its place is kept.
var _heard_s: Dictionary[StringName, float] = {}


## Starts over with `ids`. `first` is the one that begins; left out, the dice say.
func begin(ids: Array[StringName], first: int = -1) -> void:
	tunes = ids.duplicate()
	_heard_s.clear()
	_begun = false
	_wanted = false
	var dice := RandomNumberGenerator.new()
	dice.randomize()
	_at = first if first >= 0 else dice.randi_range(0, maxi(tunes.size() - 1, 0))


## The one whose turn it is, &"" with none.
func now() -> StringName:
	return tunes[_at % tunes.size()] if not tunes.is_empty() else &""


## One frame of `delta` seconds in which a score is wanted of `out` (the AudioManager service) or not, before it is asked.
## One that keeps no places (a check's) goes on with the one it has.
func step(out: Node, wanted: bool, delta: float) -> void:
	if not is_instance_valid(out) or not out.has_method(&"loop_player"):
		return
	for id: StringName in tunes:
		var player := out.call(&"loop_player", id) as AudioStreamPlayer
		if player == null:
			_heard_s.erase(id)
		elif bool(out.call(&"loop_playing", id)) and not player.stream_paused:
			_heard_s[id] = _heard_s.get(id, 0.0) + delta
	if wanted:
		var id: StringName = now()
		if _begun and not _wanted and out.call(&"loop_player", id) == null:
			_at += 1
		elif _heard_s.get(id, 0.0) >= _round_s(out, id):
			_heard_s[id] -= _round_s(out, id)
			_at += 1
		_begun = true
	_wanted = wanted


# How long a round of `id` is. Nobody reads the file of one that was not heard only to know.
func _round_s(out: Node, id: StringName) -> float:
	var sound: SoundData = (out.get(&"bank") as SoundBank).entry(id) if _heard_s.has(id) else null
	return sound.stream.get_length() if sound != null and sound.stream != null else INF
