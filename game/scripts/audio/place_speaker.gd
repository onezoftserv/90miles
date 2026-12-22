class_name PlaceSpeaker
extends Node2D
## cada-cayo-suena: where a place's voice comes from, on every peer: a child of what speaks (a set
## piece's site) or of the session (a POI's cell). It plays nothing: each peer's WorldSounds reads the
## speakers of its session and plays them for its own player.

const GROUP: StringName = &"place_speakers"
const NODE_NAME: String = "Voice"

var voice: PlaceVoice = null
## Whether it speaks now.
var speaking: Callable = func() -> bool: return true


## A speaker for `of_voice`, not yet in the tree; null for no voice.
static func make(of_voice: PlaceVoice, when: Callable = Callable()) -> PlaceSpeaker:
	if of_voice == null:
		return null
	var speaker := PlaceSpeaker.new()
	speaker.name = NODE_NAME
	speaker.voice = of_voice
	if when.is_valid():
		speaker.speaking = when
	return speaker


func _init() -> void:
	add_to_group(GROUP)


func is_speaking(phase: DataEnums.DayPhase) -> bool:
	return voice != null and voice.speaks_in(phase) and bool(speaking.call())
