class_name QuickChatWheel
extends Control
## The radial quick-chat (coop-networking "Quick chat"): shown while the `quick_chat` button
## is held; the phrase under the mouse (or the right stick) is picked on release. 8 sectors of
## 45°, clockwise from north, in the order of the quick-chat content file. A press let go within TAP_S
## opens nothing and points instead.
## lo-justo: a dial. Each phrase is a small window as wide as its words, standing round a disc whose arrow
## turns to the one that would be picked, so the world shows between them; the picked one has the
## selected slot's ring. A mouse over a phrase picks it, whatever its angle.

## The player released the button over `slot`.
signal phrase_picked(slot: int)
## mira-pa-lla: a quick press, let go before the wheel opened: point at what the player looks at.
signal pointed

const ACTION: StringName = &"quick_chat"
const SECTORS: int = 8
const WAYS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1)]
## Held this long, the button opens the wheel; let go sooner, it points.
const TAP_S: float = 0.2
## The same with one press for a hold (sin-apretar): the time to press again.
const PRESS_AGAIN_S: float = 0.35
## Below this length (stick units, or RADIUS_PX for the mouse) nothing is picked.
const DEAD_ZONE: float = 0.35
const RADIUS_PX: float = 56.0
## The disc's radius, and where the phrases stand round it: the middle of the top and bottom ones from the
## centre, the corner ones' near end and middle, the side ones' near end. LARGE_SCALE with large letters.
const DISC_PX: float = 15.0
const POLE_PX: float = 46.0
const CORNER_PX: Vector2 = Vector2(19.0, 28.0)
const FLANK_PX: float = 25.0
## The gap between the bottom phrase and the hint under it.
const HINT_GAP_PX: float = 4.0
const LARGE_SCALE: float = 1.45
const RIM_COLOR: Color = Color("#4a85a8")
const TICK_PX: float = 11.0
const ARROW_REACH_PX: float = 5.0
const CHIP: StringName = &"HudChip"
const CHIP_LIT: StringName = &"HudChipLit"
const HINT_COLOR: Color = Color("#9badb7")
const ARROW_STRAIGHT: Texture2D = preload("res://assets/art/ui/arrow_straight.png")
const ARROW_DIAGONAL: Texture2D = preload("res://assets/art/ui/arrow_diagonal.png")
## Said under the open wheel.
const TAP_HINT: String = "Un toque: señalar"
## The same with "Un toque en vez de mantener la tecla", whose single press opens the wheel.
const TAP_HINT_ONE: String = "Dos toques: señalar"
## How long one press keeps the phrase a stick pointed at after the stick springs back.
const KEEP_S: float = 1.5
## The selected phrase in the kit's sun yellow, the others in the HUD cream (hud-window-kit design D9).
const SELECTED_COLOR: Color = HudStyle.SUN
const IDLE_COLOR: Color = HudStyle.CREAM

## Set before the wheel enters the tree (or call rebuild()).
var phrases: QuickChatPhrases = QuickChatPhrases.new()
## sin-llamada: whether a quick press would point now. At sea, for the dead and with no friend
## connected it would not, and the hint is not shown.
var can_point: Callable = func() -> bool: return true
## The slot that would be picked now, or -1.
var selected: int = -1
var _labels: Array[Label] = []
var _chips: Array[PanelContainer] = []
var _hint: PanelContainer = null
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


## Lays out one small window per phrase round the disc, and the hint under them.
func rebuild() -> void:
	if _hint == null:
		_hint = _chip(TAP_HINT)
		(_hint.get_child(0) as Label).add_theme_color_override(&"font_color", HINT_COLOR)
	for chip: PanelContainer in _chips:
		chip.queue_free()
	_chips.clear()
	_labels.clear()
	for slot: int in phrases.size():
		var chip := _chip(phrases.text(slot))
		_chips.append(chip)
		_labels.append(chip.get_child(0) as Label)
	lay_out()
	_highlight()


## ultima-vuelta: the player changed the language in the pause menu (RunHud.say_again).
func say_again() -> void:
	rebuild()


func _chip(words: String) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.theme_type_variation = CHIP
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = words
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chip.add_child(label)
	_slots.add_child(chip)
	return chip


## Sizes each phrase's window to its words, in the letters' size now, and stands it in its place.
func lay_out() -> void:
	var grown: float = LARGE_SCALE if Letra.is_large() else 1.0
	for slot: int in _chips.size():
		var size_px: Vector2 = _fit(_chips[slot])
		var way: Vector2i = WAYS[slot % SECTORS]
		var middle: Vector2
		if way.x == 0:
			middle = Vector2(0.0, way.y * POLE_PX * grown)
		else:
			var near: Vector2 = CORNER_PX if way.y != 0 else Vector2(FLANK_PX, 0.0)
			middle = Vector2(way.x * (roundf(near.x * grown) + size_px.x / 2.0), way.y * near.y * grown)
		_chips[slot].position = (middle - size_px / 2.0).round()
	var hint_px: Vector2 = _fit(_hint)
	_hint.position = Vector2(-hint_px.x / 2.0, POLE_PX * grown + hint_px.y / 2.0 + HINT_GAP_PX).round()
	queue_redraw()


func _fit(chip: PanelContainer) -> Vector2:
	Letra.dress(chip.get_child(0) as Label)
	chip.size = Vector2.ZERO
	chip.size = chip.get_combined_minimum_size()
	return chip.size


## Where the open dial is drawn, its hint included, in HUD pixels.
func area() -> Rect2:
	var whole := Rect2(global_position, Vector2.ZERO).grow(_disc_px())
	for chip: PanelContainer in _chips:
		whole = whole.merge(chip.get_global_rect())
	return whole.merge(_hint.get_global_rect()) if _hint != null and _hint.visible else whole


## The phrase whose window holds `point` (HUD pixels), or -1.
func slot_under(point: Vector2) -> int:
	for slot: int in _chips.size():
		if _chips[slot].get_global_rect().has_point(point):
			return slot
	return -1


func _disc_px() -> float:
	return roundf(DISC_PX * (LARGE_SCALE if Letra.is_large() else 1.0))


# The disc, row by row so its edge is whole pixels, a mark for each phrase, and the arrow (a dot while it
# points at none).
func _draw() -> void:
	var radius: float = _disc_px()
	for band: Array in [[radius, HudStyle.OUTLINE], [radius - 1.0, RIM_COLOR], [radius - 2.0, HudStyle.OUTLINE]]:
		var reach: float = band[0]
		for y: int in range(-int(reach), int(reach) + 1):
			var half: float = roundf(sqrt(maxf(reach * reach - y * y, 0.0)))
			draw_rect(Rect2(-half, y, half * 2.0 + 1.0, 1.0), band[1])
	for slot: int in SECTORS:
		var spot: Vector2 = (Vector2.UP.rotated(slot * TAU / SECTORS) * (radius - (DISC_PX - TICK_PX))).round()
		draw_rect(Rect2(spot, Vector2.ONE), SELECTED_COLOR if slot == selected else IDLE_COLOR)
	if selected < 0:
		draw_rect(Rect2(-1.0, -1.0, 3.0, 3.0), IDLE_COLOR)
		return
	# As SiteArrow draws it: the straight arrow turned from east, the diagonal one from north-east.
	var texture: Texture2D = ARROW_STRAIGHT if selected % 2 == 0 else ARROW_DIAGONAL
	var turns: int = posmod(selected / 2 - 1, 4) if selected % 2 == 0 else selected / 2
	var at: Vector2 = (Vector2.UP.rotated(selected * TAU / SECTORS) * ARROW_REACH_PX).round() + Vector2(0.5, 0.5)
	draw_set_transform(at, float(turns) * PI / 2.0, Vector2.ONE)
	draw_texture(texture, -texture.get_size() / 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func slot_label(slot: int) -> Label:
	return _labels[slot] if slot >= 0 and slot < _labels.size() else null


func open() -> void:
	selected = -1
	visible = true
	_hint.visible = can_point.call()
	(_hint.get_child(0) as Label).text = TAP_HINT_ONE if twice() else TAP_HINT
	lay_out()
	# la-pantalla-responde: the phrases open out from the middle.
	for slot: int in _labels.size():
		HudPop.play(_labels[slot], HudPop.SLIDE, -Vector2.UP.rotated(slot * TAU / SECTORS))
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


## Whether pointing takes two presses: one alone opens the wheel.
static func twice() -> bool:
	return PlayerInput.one_press and not TouchNames.glass()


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
	var off: bool = typing or _menu_open() or _called()
	# sin-apretar: one press opens the wheel and the next picks what it points at.
	# con-los-dedos: a finger that slides to a phrase picks it by leaving the glass.
	var one: bool = twice()
	var held: bool = _press.read(one, Input.is_action_pressed(ACTION), not off) and not off
	if off:
		# The menu or a call came over the wheel: nothing was picked.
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
		var under: int = slot_under(get_global_mouse_position())
		if under >= 0:
			selected = under
			_highlight()
		else:
			aim((get_global_mouse_position() - global_position) / RADIUS_PX)


# The run menu is open over the run (run-menu design D2): quick chat waits until it closes.
func _menu_open() -> bool:
	var hud := get_parent() as RunHud
	return hud != null and hud.pause_menu != null and hud.pause_menu.visible


# seguir-sin: the key that answers "¿Sigues ahí?" says and points at nothing.
func _called() -> bool:
	var hud := get_parent() as RunHud
	return hud != null and hud.luna != null and hud.luna.holds()


# suelta-al-caer: a pad's stick alone points for a pad. The mouse beside it rests somewhere too, and used to
# pick what lay under it whenever the stick was at its centre.
func _by_pad() -> bool:
	var hud := get_parent() as RunHud
	return (hud.device if hud != null else InputLabels.current) == InputLabels.Device.GAMEPAD


func _stick() -> Vector2:
	if TouchNames.glass():
		return Vector2(Input.get_joy_axis(TouchNames.DEVICE, JOY_AXIS_RIGHT_X), Input.get_joy_axis(TouchNames.DEVICE, JOY_AXIS_RIGHT_Y))
	# Any connected gamepad: one plugged in after another is not device 0.
	for device: int in Input.get_connected_joypads():
		var stick := Vector2(Input.get_joy_axis(device, JOY_AXIS_RIGHT_X), Input.get_joy_axis(device, JOY_AXIS_RIGHT_Y))
		if stick.length() >= DEAD_ZONE:
			return stick
	return Vector2.ZERO


func _highlight() -> void:
	for slot: int in _labels.size():
		_labels[slot].add_theme_color_override(&"font_color", SELECTED_COLOR if slot == selected else IDLE_COLOR)
		_chips[slot].theme_type_variation = CHIP_LIT if slot == selected else CHIP
	queue_redraw()
