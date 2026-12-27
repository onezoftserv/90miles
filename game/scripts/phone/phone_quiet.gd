class_name PhoneQuiet
extends RefCounted
## con-el-telefono-callao: whether the phone's sound is down. A phone is played on the bus and in bed, most of
## the time in silence, and the game tells a lot by ear: while it cannot be heard, the run writes it.
##
## Android has a volume for each kind of sound and for each way out (its speaker, a pair of headphones). A
## game's is the media one, which says 0 when it is muted too.

const LOOK_S: float = 2.0
const RUNTIME: String = "AndroidRuntime"
## android.content.Context.AUDIO_SERVICE and android.media.AudioManager.STREAM_MUSIC.
const SERVICE: String = "audio"
const MEDIA: int = 3
## What a phone that does not say answers.
const UNKNOWN: int = -1

## The media volume. Tests answer it.
var volume: Callable = _of_this_phone
## What it said last.
var heard: int = UNKNOWN
var _since_s: float = LOOK_S


## `delta` more. True when the volume is another.
func pass_time(delta: float) -> bool:
	_since_s += delta
	if _since_s < LOOK_S:
		return false
	_since_s = 0.0
	var before: int = heard
	heard = int(volume.call())
	return heard != before


## Whether what is heard is written though nobody asked: `settings` are the player's.
func writes(settings: GameSettings) -> bool:
	return heard == 0 and not settings.written_chosen


# Android's own classes, asked for by name: nothing here exists on another system.
static func _of_this_phone() -> int:
	if not Engine.has_singleton(RUNTIME):
		return UNKNOWN
	var activity: Object = Engine.get_singleton(RUNTIME).call(&"getActivity")
	var sounds: Object = activity.call(&"getSystemService", SERVICE) if activity != null else null
	return int(sounds.call(&"getStreamVolume", MEDIA)) if sounds != null else UNKNOWN
