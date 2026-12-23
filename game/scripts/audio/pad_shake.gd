class_name PadShake
extends Node
## el-mando-tiembla: the gamepad in the player's hands shakes with the sounds that happen to them: a hit,
## a blow on the hull, a wave breaking over the deck, a bite on the line. How hard is data beside each
## sound (SoundData.rumble). One per run, under its HUD. It listens to AudioManager, so the volume does
## not matter and a placed sound shakes less from afar. Nothing shakes for who plays with keys; on a phone
## the phone does (PhoneShake). It writes nothing and never changes the simulation.

## What "Vibración del mando" shakes as it is turned on.
const SAMPLE: Vector2 = Vector2(0.4, 0.6)
const SAMPLE_S: float = 0.25

## This install's choice (GameSettings.vibration); GameShell writes it.
static var on: bool = true

## Where the sounds are heard from: the AudioManager service unless a test hands its own.
var audio: Node = null


func _init() -> void:
	name = &"PadShake"


func _ready() -> void:
	if audio == null:
		audio = AudioManager
	audio.connect(&"sfx_played", _on_played)
	audio.connect(&"sfx_placed", _on_placed)


func _exit_tree() -> void:
	var pad: int = InputLabels.pad_in_hand()
	if pad >= 0:
		Input.stop_joy_vibration(pad)


## Shakes the gamepad in hand, its light motor `motors.x` and its heavy one `motors.y`, for `seconds`.
static func shake(motors: Vector2, seconds: float) -> void:
	if TouchNames.glass():
		if on and seconds > 0.0:
			PhoneShake.shake(motors, seconds)
		return
	var pad: int = InputLabels.pad_in_hand()
	if on and pad >= 0 and seconds > 0.0:
		Input.start_joy_vibration(pad, clampf(motors.x, 0.0, 1.0), clampf(motors.y, 0.0, 1.0), seconds)


func _on_played(id: StringName) -> void:
	_shake_with(id, 1.0)


# AudioManager says that it played first and how far off next: the softer shake takes the first one's place.
func _on_placed(id: StringName, db_offset: float, _pan: float, _pitch: float) -> void:
	_shake_with(id, clampf(db_to_linear(db_offset), 0.0, 1.0))


func _shake_with(id: StringName, share: float) -> void:
	var sound: SoundData = (audio.get(&"bank") as SoundBank).entry(id)
	if sound != null and sound.rumble != Vector2.ZERO:
		shake(sound.rumble * share, sound.rumble_s)
