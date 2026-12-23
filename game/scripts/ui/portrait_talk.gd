class_name PortraitTalk
extends RefCounted
## de-una-pantalla-a-otra (guardacostas-stealth "Capture staging", npcs-dialogue "The speaker's picture
## talks"; design D9): a portrait bobs a pixel, six times a second, while its line is being written; it
## rests where the line does, at a comma or a full stop, and is still once the line is whole. On its
## drawing only. No flash in it, so "Reducir destellos" leaves it be.

const BOB_FPS: float = 6.0
## The letters after a pause mark during which it rests: 0.15 s of them.
const REST_CHARS: int = 6
const PAUSES: String = ".,;:!?…"


## Draws `portrait` as it is with `shown` letters of `line` written, `elapsed_s` into the line.
static func show_on(portrait: Control, line: String, shown: int, elapsed_s: float) -> void:
	var up: float = up_px(line, shown, elapsed_s)
	portrait.offset_transform_enabled = up > 0.0
	portrait.offset_transform_position = Vector2(0.0, -up)


## How many pixels up it is now: 0 or 1.
static func up_px(line: String, shown: int, elapsed_s: float) -> float:
	if shown >= line.length() or rests(line, shown):
		return 0.0
	return float(posmod(floori(elapsed_s * BOB_FPS), 2))


## Whether one of the last letters written is a pause.
static func rests(line: String, shown: int) -> bool:
	for index: int in range(maxi(shown - REST_CHARS, 0), mini(shown, line.length())):
		if PAUSES.contains(line[index]):
			return true
	return false
