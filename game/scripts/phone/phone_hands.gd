class_name PhoneHands
extends RefCounted
## con-mando-y-teclas: what the player holds. Many people clip a gamepad to their phone, and a tablet may have
## a keyboard: the first press of either puts the glass's buttons away, and the first finger brings them back.
## PhoneFrame does the putting away; this says when.

## Whether `event` is a press of a real gamepad, or of a key the game does something with. `writing`: a text field
## has the focus, and the phone's own keyboard speaks in keys too.
static func picks_up(event: InputEvent, writing: bool) -> bool:
	if event.device == TouchNames.DEVICE or event is InputEventMouse:
		return false
	var button := event as InputEventJoypadButton
	if button != null:
		return button.pressed
	var motion := event as InputEventJoypadMotion
	if motion != null:
		# A stick at rest drifts.
		return absf(motion.axis_value) >= InputLabels.PUSHED
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or writing:
		return false
	return InputMap.get_actions().any(func(action: StringName) -> bool: return key.is_action_pressed(action))
