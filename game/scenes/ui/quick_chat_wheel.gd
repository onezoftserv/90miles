class_name QuickChatWheel
extends Control
## The radial quick-chat (coop-networking "Quick chat"): shown while the `quick_chat` button
## is held; the phrase under the mouse (or the right stick) is picked on release. 8 sectors of
## 45°, clockwise from north, in the order of the quick-chat content file. A press let go within TAP_S
## opens nothing and points instead.

## The player released the button over `slot`.
signal phrase_picked(slot: int)
## mira-pa-lla: a quick press, let go before the wheel opened: point at what the player looks at.
signal pointed

const ACTION: StringName = &"quick_chat"
const SECTORS: int = 8
## Held this long, the button opens the wheel; let go sooner, it points.
const TAP_S: float = 0.2
## The same with one press for a hold (sin-apretar): the time to press again.
const PRESS_AGAIN_S: float = 0.35
## Below this length (stick units, or RADIUS_PX for the mouse) nothing is picked.
const DEAD_ZONE: float = 0.35
const RADIUS_PX: float = 56.0
## How far to each side a phrase sits: the widest, "¡Comida aquí!", stays inside the window.
const SIDE_PX: float = 84.0
## Said under the open wheel.
const TAP_HINT: String = "Un toque: señalar"
## How long one press keeps the phrase a stick pointed at after the stick springs back.
const KEEP_S: float = 1.5
## The selected phrase in the kit's sun yellow, the others in the HUD cream (hud-window-kit design D9).
const SELECTED_COLOR: Color = HudStyle.SUN
const IDLE_COLOR: Color = HudStyle.CREAM

## Set before the wheel enters the tree (or call rebuild()).
var phrases: QuickChatPhrases = QuickChatPhrases.new()
## The slot that would be picked now, or -1.
var selected: int = -1
var _labels: Array[Label] = []
var _hint: Label = null
var _press: PressLatch = PressLatch.new()
# Seconds the button has been held, or -1 while it is up.
var _held_s: float = -1.0
# Seconds since the stick last pointed at the phrase it left picked.
var _since_stick_s: float = 0.0

@onready var _slots: Control = $Slots


## The sector of `direction` (screen space, y down): 0 is north, then clockwise; -1 within
## the dead zone.
static func slot_for(direction: Vector2, dead_zone: float = DEAD_ZONE) -> int:
	if not direction.is_finite() or direction.length() < dead_zone:
		return -1
	var sector: float = TAU / SECTORS
	return posmod(roundi(atan2(direction.x, -direction.y) / sector), SECTORS)


func _ready() -> void:
	visible = false
	rebuild()


## Lays out one label per phrase around the center.
func rebuild() -> void:
	if _hint == null:
		_hint = Label.new()
		_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_hint.position = Vector2(-130.0, 74.0)
		_hint.size = Vector2(260.0, 12.0)
		_hint.add_theme_color_override(&"font_color", Color(IDLE_COLOR, 0.7))
		_hint.text = TAP_HINT
		add_child(_hint)
	for label: Label in _labels:
		label.queue_free()
	_labels.clear()
	for slot: int in phrases.size():
		var label := Label.new()
		label.text = phrases.text(slot)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var way: Vector2 = Vector2.UP.rotated(slot * TAU / SECTORS)
		label.position = Vector2(way.x * SIDE_PX, way.y * RADIUS_PX) - Vector2(52.0, 6.0)
		label.size = Vector2(104.0, 12.0)
		_slots.add_child(label)
		_labels.append(label)
	_highlight()


func slot_label(slot: int) -> Label:
	return _labels[slot] if slot >= 0 and slot < _labels.size() else null


func open() -> void:
	selected = -1
	visible = true
	_highlight()


## Points the wheel: a stick vector (length up to 1) or a mouse offset divided by RADIUS_PX.
func aim(direction: Vector2) -> void:
	selected = slot_for(direction)
	_highlight()


## suelta-al-caer: a frame of a gamepad's stick. With "Un toque en vez de mantener la tecla" the stick may
## spring back before the press that picks: the phrase it pointed at stays KEEP_S, and then nothing is.
func aim_stick(stick: Vector2, delta: float) -> void:
	if slot_for(stick) >= 0:
		_since_stick_s = 0.0
	elif PlayerInput.one_press and selected >= 0:
		_since_stick_s += delta
		if _since_stick_s < KEEP_S:
			return
	aim(stick)


## Closes the wheel and returns the picked slot (-1 for none), emitting phrase_picked.
func release() -> int:
	var picked: int = selected
	visible = false
	selected = -1
	_highlight()
	if picked >= 0 and picked < phrases.size():
		phrase_picked.emit(picked)
		return picked
	return -1


func _process(delta: float) -> void:
	# A "q" typed into a text field is not the quick-chat button.
	var typing: bool = get_viewport().gui_get_focus_owner() is LineEdit
	var off: bool = typing or _menu_open()
	# sin-apretar: one press opens the wheel and the next picks what it points at.
	# con-los-dedos: a finger that slides to a phrase picks it by leaving the glass.
	var one: bool = PlayerInput.one_press and not TouchNames.on
	var held: bool = _press.read(one, Input.is_action_pressed(ACTION), not off) and not off
	if off:
		# The menu came over the wheel: nothing was picked.
		selected = -1
		_held_s = -1.0
	if held:
		_held_s = 0.0 if _held_s < 0.0 else _held_s + delta
		if not visible and _held_s >= (PRESS_AGAIN_S if one else TAP_S):
			open()
	elif visible:
		release()
	elif _held_s >= 0.0:
		pointed.emit()
	if not held:
		_held_s = -1.0
	if visible and _by_pad():
		aim_stick(_stick(), delta)
	elif visible:
		aim((get_global_mouse_position() - global_position) / RADIUS_PX)


# The run menu is open over the run (run-menu design D2): quick chat waits until it closes.
func _menu_open() -> bool:
	var hud := get_parent() as RunHud
	return hud != null and hud.pause_menu != null and hud.pause_menu.visible


# suelta-al-caer: a pad's stick alone points for a pad. The mouse beside it rests somewhere too, and used to
# pick what lay under it whenever the stick was at its centre.
func _by_pad() -> bool:
	var hud := get_parent() as RunHud
	return (hud.device if hud != null else InputLabels.current) == InputLabels.Device.GAMEPAD


func _stick() -> Vector2:
	if TouchNames.on:
		return Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	# Any connected gamepad: one plugged in after another is not device 0.
	for device: int in Input.get_connected_joypads():
		var stick := Vector2(Input.get_joy_axis(device, JOY_AXIS_RIGHT_X), Input.get_joy_axis(device, JOY_AXIS_RIGHT_Y))
		if stick.length() >= DEAD_ZONE:
			return stick
	return Vector2.ZERO


func _highlight() -> void:
	for slot: int in _labels.size():
		_labels[slot].add_theme_color_override(&"font_color", SELECTED_COLOR if slot == selected else IDLE_COLOR)
