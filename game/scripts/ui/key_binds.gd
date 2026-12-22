class_name KeyBinds
extends RefCounted
## las-teclas-tuyas: the keys and gamepad buttons this install's player chose, over the project's
## own (the `[input]` section of project.godot). GameSettings keeps them; `apply` writes them into the
## input map, which everything already reads: the player, the panels and every key the HUD names.
## Drawing and input of this install only: never synced.
##
## An input is a short code: "k69" (a key by its place on the keyboard), "b9" (a gamepad button) or
## "a5" (a trigger). Choosing one another action uses swaps the two, so no action is ever left without
## its key and none shares one. Menus, slots, the pause and the sticks keep theirs.

## What a choice did.
enum Result {
	SET,
	## The other action (`swapped_with`) took this one's old input.
	SWAPPED,
	## The menus, the slots or the pause need it.
	RESERVED,
}

## The actions with a key of the player's choice, in the order the screen lists them.
const KEY_ACTIONS: Array[StringName] = [
	&"move_up", &"move_down", &"move_left", &"move_right", &"run", &"crouch", &"interact", &"use_item",
	&"attack", &"give_item", &"rest", &"item_card", &"map", &"quick_chat",
	&"list_up", &"list_down", &"list_left", &"list_right",
]
## Those with a gamepad button of the player's choice.
const PAD_ACTIONS: Array[StringName] = [
	&"run", &"crouch", &"interact", &"use_item", &"attack", &"give_item", &"rest", &"item_card", &"map", &"quick_chat",
]
## Enter works every menu, and with Alt the whole screen.
const MENU_KEYS: Array[Key] = [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]
const TRIGGERS: Array[JoyAxis] = [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]
const TRIGGER_PRESS: float = 0.5
const KEY_MARK: String = "k"
const BUTTON_MARK: String = "b"
const TRIGGER_MARK: String = "a"
## The gamepad's own middle button belongs to the system.
const LAST_BUTTON: int = JOY_BUTTON_DPAD_RIGHT

# Whether the input map holds a player's choice now.
static var _changed: bool = false
## The action the last SWAPPED choice traded with.
static var swapped_with: StringName = &""


## Writes the project's own inputs with `keys` and `pads` (action id -> code) over them. With nothing
## chosen, now or before, the input map stays as it is.
static func apply(keys: Dictionary[StringName, String], pads: Dictionary[StringName, String]) -> void:
	if keys.is_empty() and pads.is_empty() and not _changed:
		return
	_changed = not (keys.is_empty() and pads.is_empty())
	for action: StringName in KEY_ACTIONS:
		if not InputMap.has_action(action):
			continue
		var kept: Array[InputEvent] = []
		_add_events(kept, action, keys, true)
		_add_events(kept, action, pads, false)
		InputMap.action_erase_events(action)
		for event: InputEvent in kept:
			InputMap.action_add_event(action, event)
		# A key held through the change is let go under a map that no longer knows it.
		Input.action_release(action)


# The keyboard half (or the gamepad half) of `action`: the chosen input, else the project's own ones
# that no other action was given.
static func _add_events(into: Array[InputEvent], action: StringName, chosen: Dictionary[StringName, String], keyboard: bool) -> void:
	if chosen.has(action):
		into.append(event_of(chosen[action]))
		return
	for event: InputEvent in default_events(action):
		if (event is InputEventKey) != keyboard:
			continue
		if not chosen.values().has(code_of(event)):
			into.append(event)


## Gives `action` the input `code` in `chosen` (GameSettings.keys or .pads) and says what came of it.
## The caller applies and saves.
static func choose(chosen: Dictionary[StringName, String], action: StringName, code: String) -> Result:
	var keyboard: bool = code.begins_with(KEY_MARK)
	var actions: Array[StringName] = KEY_ACTIONS if keyboard else PAD_ACTIONS
	if not actions.has(action) or is_reserved(code):
		return Result.RESERVED
	var before: String = code_for(chosen, action, keyboard)
	var owner: StringName = &""
	for other: StringName in actions:
		if other != action and codes_for(chosen, other, keyboard).has(code):
			owner = other
	chosen[action] = code
	if owner.is_empty() or codes_for(chosen, owner, keyboard).size() > 0 and codes_for(chosen, owner, keyboard)[0] != code:
		return Result.SET
	chosen[owner] = before
	swapped_with = owner
	return Result.SWAPPED


## The input `action` answers first, as a code ("" for none).
static func code_for(chosen: Dictionary[StringName, String], action: StringName, keyboard: bool) -> String:
	var all: PackedStringArray = codes_for(chosen, action, keyboard)
	return all[0] if not all.is_empty() else ""


## Every input `action` answers on the keyboard (or the gamepad) with `chosen`, as codes.
static func codes_for(chosen: Dictionary[StringName, String], action: StringName, keyboard: bool) -> PackedStringArray:
	var events: Array[InputEvent] = []
	_add_events(events, action, chosen, keyboard)
	var codes := PackedStringArray()
	for event: InputEvent in events:
		codes.append(code_of(event))
	return codes


## Whether the menus, the slots, the pause or the sticks need `code` (or it is no input we take).
static func is_reserved(code: String) -> bool:
	if event_of(code) == null:
		return true
	if code.begins_with(KEY_MARK) and MENU_KEYS.has(int(code.substr(1))):
		return true
	var free: Array[StringName] = KEY_ACTIONS if code.begins_with(KEY_MARK) else PAD_ACTIONS
	for action: StringName in _project_actions():
		if free.has(action):
			continue
		for event: InputEvent in default_events(action):
			if code_of(event) == code:
				return true
	return false


## `raw` (a settings section) as choices, or none when any of it is not one: an unknown action, a
## reserved or malformed code, or the same input twice.
static func checked(raw: Dictionary, keyboard: bool) -> Dictionary[StringName, String]:
	var good: Dictionary[StringName, String] = {}
	var actions: Array[StringName] = KEY_ACTIONS if keyboard else PAD_ACTIONS
	for key: Variant in raw:
		var action := StringName(str(key))
		var code: Variant = raw[key]
		if not actions.has(action) or not code is String or (code as String).begins_with(KEY_MARK) != keyboard or is_reserved(code) or good.values().has(code):
			return {}
		good[action] = code
	# No action may end with nothing: its own input given away and none taken.
	for action: StringName in actions:
		if codes_for(good, action, keyboard).is_empty():
			return {}
	return good


## The project's own events of `action`.
static func default_events(action: StringName) -> Array[InputEvent]:
	var found: Array[InputEvent] = []
	var setting: Variant = ProjectSettings.get_setting("input/%s" % action, {})
	if setting is Dictionary:
		for event: Variant in (setting as Dictionary).get("events", []):
			if event is InputEvent:
				found.append(event)
	return found


# The project's named actions, but the engine's own menu ones.
static func _project_actions() -> Array[StringName]:
	var found: Array[StringName] = []
	for action: StringName in InputMap.get_actions():
		if not String(action).begins_with("ui_") and ProjectSettings.has_setting("input/%s" % action):
			found.append(action)
	return found


## The code of a press: a key, a gamepad button or a trigger past half way; "" for anything else.
static func code_of(event: InputEvent) -> String:
	var key := event as InputEventKey
	if key != null:
		return KEY_MARK + str(key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode)
	var button := event as InputEventJoypadButton
	if button != null:
		return BUTTON_MARK + str(button.button_index)
	var motion := event as InputEventJoypadMotion
	if motion != null and TRIGGERS.has(motion.axis) and motion.axis_value >= TRIGGER_PRESS:
		return TRIGGER_MARK + str(motion.axis)
	return ""


## The event `code` stands for, or null.
static func event_of(code: String) -> InputEvent:
	var number: String = code.substr(1)
	if not number.is_valid_int():
		return null
	var value: int = int(number)
	match code.left(1):
		KEY_MARK:
			if value <= 0 or OS.get_keycode_string(value).is_empty():
				return null
			var key := InputEventKey.new()
			key.device = -1
			key.physical_keycode = value as Key
			return key
		BUTTON_MARK:
			if value < 0 or value > LAST_BUTTON or value == JOY_BUTTON_GUIDE:
				return null
			var button := InputEventJoypadButton.new()
			button.device = -1
			button.button_index = value as JoyButton
			return button
		TRIGGER_MARK:
			if not TRIGGERS.has(value):
				return null
			var motion := InputEventJoypadMotion.new()
			motion.device = -1
			motion.axis = value as JoyAxis
			motion.axis_value = 1.0
			return motion
	return null
