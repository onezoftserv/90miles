class_name PhoneShake
extends RefCounted
## en-la-mano: the phone itself shakes with what shakes a gamepad (PadShake). A phone has one motor and most
## have one strength, so a softer shake is also a shorter one.

## A gamepad's light motor is felt this much of its heavy one.
const LIGHT_SHARE: float = 0.6
## Softer than this nothing is felt: the motor is left alone.
const LEAST: float = 0.1
## The softest shake lasts this share of its time.
const SHORTEST: float = 0.4

## What shakes: the phone's motor, with milliseconds and a strength from 0 to 1. Tests answer it.
static var motor: Callable = Input.vibrate_handheld


static func shake(motors: Vector2, seconds: float) -> void:
	var strength: float = clampf(maxf(motors.y, motors.x * LIGHT_SHARE), 0.0, 1.0)
	if strength >= LEAST:
		motor.call(roundi(seconds * 1000.0 * lerpf(SHORTEST, 1.0, strength)), strength)
