class_name CueOut
extends RefCounted
## la-balsa-suena: how one of a peer's listeners (SeaSounds) plays what it noticed: a cue placed in the
## world around this peer's own player, as every world cue is (CreatureSoundTuning), or a loop held at a level.
## Playback only: it reads the player's place and writes nothing.

## Where the cues go: the AudioManager service unless a test hands each peer its own.
var audio: Node = null
var hearing: CreatureSoundTuning = null
## Cues played, in order, and the level each loop was last asked for (tests read them).
var played: Array[StringName] = []
var levels: Dictionary[StringName, float] = {}

var _session: CoopSession = null
var _peer: int = 0
var _bank: SoundBank = null


## From now on heard by `peer_id`'s player in `run_session`.
func bind(run_session: CoopSession, peer_id: int) -> void:
	_session = run_session
	_peer = peer_id
	if hearing == null:
		hearing = CreatureSoundTuning.standard()


## Whether `id` is a loop of the bank's.
func is_loop(id: StringName) -> bool:
	if _bank == null:
		_bank = load(SoundBank.STANDARD_PATH) as SoundBank
	var entry: SoundData = _bank.entry(id)
	return entry != null and entry.loop


## `guard`: what its repeat interval is counted under, its own id left out (AudioManager.play_sfx). `take`: which of
## its takes, for an instrument that says a vowel; -1 for any.
func play(id: StringName, db_offset: float = 0.0, side: float = 0.0, pitch: float = 1.0, guard: StringName = &"", take: int = -1) -> void:
	if id.is_empty():
		return
	played.append(id)
	if not guard.is_empty():
		_out().play_sfx_at(id, db_offset, clampf(side, -1.0, 1.0), pitch, take, guard)
	elif take >= 0:
		_out().play_sfx_at(id, db_offset, clampf(side, -1.0, 1.0), pitch, take)
	else:
		_out().play_sfx_at(id, db_offset, clampf(side, -1.0, 1.0), pitch)


## Plays `id` from `at`, unless that is out of hearing; `side` leans it further to one side; `guard` and `take` as in
## `play`.
func place(id: StringName, at: Vector2, db_offset: float = 0.0, side: float = 0.0, pitch: float = 1.0, guard: StringName = &"", take: int = -1) -> void:
	var heard: Variant = _heard(at)
	if heard != null:
		play(id, (heard as Vector2).x + db_offset, (heard as Vector2).y + side, pitch, guard, take)


## The guard for `id` when somebody else makes it: it never takes the place of the listener's own.
static func others(id: StringName) -> StringName:
	return StringName("others_%s" % id)


## The side `at` is heard from, 0 out of hearing.
func side_of(at: Vector2) -> float:
	var heard: Variant = _heard(at)
	return (heard as Vector2).y if heard != null else 0.0


## The side `at` lies on, however far it is.
func bearing(at: Vector2) -> float:
	var ear: Variant = EarSpot.at(_session, _peer)
	return hearing.side(at, ear as Vector2) if ear != null else 0.0


## Holds the loop `id` at `level` (0 silences it), from `side`.
func ask(id: StringName, level: float, side: float = 0.0) -> void:
	if id.is_empty():
		return
	var out: Node = _out()
	if level > 0.0 and out.has_method(&"set_loop_pan"):
		out.call(&"set_loop_pan", id, side)
	if is_equal_approx(level, levels.get(id, 0.0)):
		return
	levels[id] = level
	if out.has_method(&"set_loop_level"):
		out.call(&"set_loop_level", id, level)


## Every loop asked for but those in `kept` falls silent.
func hush(kept: Array[StringName] = []) -> void:
	for id: StringName in levels:
		if not kept.has(id):
			ask(id, 0.0)


# How a cue at `at` is heard by this peer's player: x its dB, y its side; null out of hearing.
func _heard(at: Vector2) -> Variant:
	var ear: Variant = EarSpot.at(_session, _peer)
	return hearing.placement(at, ear as Vector2) if ear != null else null


func _out() -> Node:
	return audio if audio != null else AudioManager
