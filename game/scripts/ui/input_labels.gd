class_name InputLabels
extends RefCounted
## The keys the HUD shows (inventory-hud "Key labels follow the device", design D10), read from
## the input map for the last device used: a key as the player's keyboard layout prints it, a
## mouse or gamepad button by its name in the HUD text file. Only a gamepad button press or a
## stick past its action's deadzone counts as picking up the gamepad, so drift and trigger noise
## never flip the labels; a key press or a mouse button switches back.

enum Device {
	KEYBOARD,
	GAMEPAD,
}
## el-mando-a-la-mano: whose names a gamepad's buttons go by. The order of GameSettings' picker, after
## its "automatic".
enum Pad {
	XBOX,
	PLAYSTATION,
	NINTENDO,
}

## USB vendor ids (Input.get_joy_info's vendor_id), and words in a gamepad's name for one that comes
## without its id. Anything else goes by Xbox names, which most gamepads for a PC print.
const SONY_VENDOR: int = 0x054C
const NINTENDO_VENDOR: int = 0x057E
const SONY_WORDS: Array[String] = ["playstation", "dualshock", "dualsense", "sony", "ps3", "ps4", "ps5"]
const NINTENDO_WORDS: Array[String] = ["nintendo", "switch", "joy-con"]
## The menus' "back": B, which every gamepad menu and every window of a run closes with.
const CANCEL_ACTION: StringName = &"ui_cancel"
const PAUSE_ACTION: StringName = &"pause"
const INTERACT_ACTION: StringName = &"interact"

## A stick or trigger pushed this far is in a hand, not drifting.
const PUSHED: float = 0.5

## What `arrow_label` leaves of a gamepad's "Cruz ↑".
const ARROWS: PackedStringArray = ["↑", "↓"]

## Above this keycode Godot's keys are named keys (Shift, F11, arrows), not printed characters.
const LAST_PRINTED_KEY: int = 0xFFFF

## con-su-dibujo: the keys whose own names are long or are arrows, as the HUD writes them.
const SHORT_KEYS: Dictionary[int, String] = {KEY_ESCAPE: "Esc", KEY_UP: "↑", KEY_DOWN: "↓", KEY_LEFT: "←", KEY_RIGHT: "→"}
## Keys with a name instead of a letter, in Spanish: the game calls them so on the controls card and in a run.
const NAMED_KEYS: Dictionary[int, String] = {
	KEY_SHIFT: "Mayús",
	KEY_CTRL: "Ctrl",
	KEY_ALT: "Alt",
	KEY_ENTER: "Intro",
	KEY_SPACE: "Espacio",
	KEY_TAB: "Tab",
}

## The device this install's player used last, from the title on: what a HUD starts with. The shell keeps
## it (GameShell) and forgets it as it goes.
static var current: Device = Device.KEYBOARD
## The names the player picked for their gamepad (a Pad), or -1 to go by the gamepad itself. The shell
## writes it from the settings.
static var picked_pad: int = -1
# The gamepad used last, by device id, or -1.
static var _last_pad: int = -1
static var _pads_seen: Dictionary[String, Pad] = {}


## The label of `action`'s first binding for `device`, or "" when it has none there. Keyboard:
## a key, else a mouse button; gamepad: a button, else a stick or trigger.
static func label_for(action: StringName, device: Device, text: HudText = null, locale: String = Habla.locale) -> String:
	if not InputMap.has_action(action):
		return ""
	if not TouchNames.of(action).is_empty():
		return TouchNames.of(action)
	var names: HudText = text if text != null else HudText.load_default()
	var events: Array[InputEvent] = InputMap.action_get_events(action)
	if device == Device.KEYBOARD:
		for event: InputEvent in events:
			var key := event as InputEventKey
			if key != null:
				return key_label(key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode)
		for event: InputEvent in events:
			var mouse := event as InputEventMouseButton
			if mouse != null:
				return names.mouse_button(mouse.button_index, locale)
		return ""
	var all: PackedStringArray = pad_labels(action, names, locale)
	return all[0] if not all.is_empty() else ""


## la-primera-pagina: the label of a key that moves a highlight, for a window's foot: a gamepad's "Cruz ↑" is
## its arrow there, so the foot keeps its one row.
static func arrow_label(action: StringName, device: Device, text: HudText = null, locale: String = Habla.locale) -> String:
	var named: String = label_for(action, device, text, locale)
	return named.right(1) if ARROWS.has(named.right(1)) else named


## Every gamepad input of `action`, by the names of the gamepad in use: its buttons, then its sticks and
## triggers.
static func pad_labels(action: StringName, text: HudText, locale: String = Habla.locale) -> PackedStringArray:
	var buttons := PackedStringArray()
	var axes := PackedStringArray()
	if not InputMap.has_action(action):
		return buttons
	if not TouchNames.of(action).is_empty():
		return PackedStringArray([TouchNames.of(action)])
	for event: InputEvent in InputMap.action_get_events(action):
		var button := event as InputEventJoypadButton
		var motion := event as InputEventJoypadMotion
		if button != null:
			buttons.append(text.joy_button(button.button_index, locale, pad()))
		elif motion != null:
			axes.append(text.joy_axis(motion.axis, locale, pad()))
	buttons.append_array(axes)
	return buttons


## The key that closes a window of a run: Esc, or a gamepad's B; Start for whoever gave B to interact, where B chooses.
static func close_label(device: Device, text: HudText = null, locale: String = Habla.locale) -> String:
	return label_for(PAUSE_ACTION if device == Device.KEYBOARD or _b_interacts() else CANCEL_ACTION, device, text, locale)


# la-otra-mitad: whether the gamepad button that closes a window is the one the player works things with.
static func _b_interacts() -> bool:
	for event: InputEvent in InputMap.action_get_events(CANCEL_ACTION):
		if event is InputEventJoypadButton and InputMap.event_is_action(event, INTERACT_ACTION):
			return true
	return false


## Whether `event` closes a window of a run: the pause button, or a gamepad's B. B is also crouch, so
## the press is taken (PlayerInput.take) and the player does not duck as the window goes.
static func closes(event: InputEvent) -> bool:
	if not event.is_action_pressed(PAUSE_ACTION) and not event.is_action_pressed(CANCEL_ACTION):
		return false
	PlayerInput.take(event)
	return true


## Whose names the gamepad in use goes by: the player's pick, else the gamepad's own.
static func pad() -> Pad:
	if picked_pad >= 0:
		return picked_pad as Pad
	var plugged: Array[int] = Input.get_connected_joypads()
	if plugged.is_empty():
		return Pad.XBOX
	var device: int = _last_pad if plugged.has(_last_pad) else plugged[0]
	var called: String = Input.get_joy_name(device)
	# Asked for each label of each frame: a gamepad's names are worked out once.
	if not _pads_seen.has(called):
		_pads_seen[called] = pad_of(called, Input.get_joy_info(device))
	return _pads_seen[called]


## el-mando-tiembla: the gamepad in the player's hands, by device id, or -1 while they play with keys.
static func pad_in_hand() -> int:
	return _last_pad if current == Device.GAMEPAD else -1


## The names a gamepad called `joy_name`, with the `info` its driver gives, goes by.
static func pad_of(joy_name: String, info: Dictionary = {}) -> Pad:
	var vendor: int = int(str(info.get("vendor_id", 0)))
	if vendor == SONY_VENDOR:
		return Pad.PLAYSTATION
	if vendor == NINTENDO_VENDOR:
		return Pad.NINTENDO
	var called: String = joy_name.to_lower()
	for word: String in SONY_WORDS:
		if called.contains(word):
			return Pad.PLAYSTATION
	for word: String in NINTENDO_WORDS:
		if called.contains(word):
			return Pad.NINTENDO
	return Pad.XBOX


## The shell hands every event over: the device in use, and which gamepad.
static func note(event: InputEvent) -> void:
	var button := event as InputEventJoypadButton
	var motion := event as InputEventJoypadMotion
	if (button != null and button.pressed) or (motion != null and absf(motion.axis_value) >= PUSHED):
		_last_pad = event.device
	# A stick in use sends an event a frame, which says nothing new.
	if current == Device.GAMEPAD and (button != null or motion != null):
		return
	current = device_after(event, current)


## Back to the keyboard and to each gamepad's own names: the shell is going.
static func forget() -> void:
	current = Device.GAMEPAD if TouchNames.on else Device.KEYBOARD
	picked_pad = -1
	_last_pad = -1


## What the key at `physical` prints on this keyboard: "E", "-", or "¡" on a Spanish layout. The
## headless display server has no layout, nor has a phone, so there the US key position stands for itself.
static func key_label(physical: Key) -> String:
	if SHORT_KEYS.has(physical):
		return SHORT_KEYS[physical]
	if NAMED_KEYS.has(physical):
		return Habla.t(NAMED_KEYS[physical])
	var printed: int = physical
	if DisplayServer.get_name() != "headless" and not TouchNames.on:
		printed = DisplayServer.keyboard_get_label_from_physical(physical)
	if printed > KEY_SPACE and printed <= LAST_PRINTED_KEY:
		return String.chr(printed).to_upper()
	return OS.get_keycode_string(printed)


## The last device after `event`, from `current`.
static func device_after(event: InputEvent, current: Device) -> Device:
	# con-los-dedos: on a phone's glass the buttons are a gamepad's, and a tap or a letter changes nothing.
	if TouchNames.glass():
		return Device.GAMEPAD
	# con-mando-y-teclas: the phone's own back, with a gamepad or keys in hand.
	if event.device == TouchNames.DEVICE:
		return current
	if event is InputEventJoypadButton:
		return Device.GAMEPAD if event.is_pressed() else current
	if event is InputEventJoypadMotion:
		return Device.GAMEPAD if _presses_an_action(event) else current
	if event is InputEventKey or event is InputEventMouseButton:
		return Device.KEYBOARD if event.is_pressed() else current
	return current


# A stick or trigger counts only past the deadzone of an action it is bound to.
static func _presses_an_action(event: InputEvent) -> bool:
	for action: StringName in InputMap.get_actions():
		if event.is_action_pressed(action):
			return true
	return false
