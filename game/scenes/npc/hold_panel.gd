class_name HudHoldPanel
extends Control
## A small HUD window the people changes open over the craft list's place (trade: the trade panel;
## candado-de-domino: the dial panel), built from the HUD window kit: the `HudPanel` window at
## (4,162)-(244,302), 8 px text rows 10 px apart inside a 4x3 padding. It never pauses and nothing
## in it changes the game: a choice is an intent sent to the host. Like the craft list it closes on
## pause (taken before the pause menu), when the player walks out of reach of what it is open at,
## goes down or leaves, when a screen or the capture scene takes the HUD, or when that thing goes.
## While it is open, and until interact is let go after it closes, the player's intent carries no
## interact press (`PlayerBody.hud_holds_interact`).

signal opened
signal closed

const RECT: Rect2 = Rect2(4.0, 162.0, 240.0, 140.0)
const PADDING: Vector2 = Vector2(4.0, 3.0)
const LINE_HEIGHT: float = 10.0
## Text rows the window holds.
const PANEL_LINES: int = floori((RECT.size.y - 2.0 * PADDING.y) / LINE_HEIGHT)
## la-ficha-en-grande: with large letters the window is this wide and ends here, over the notice row
## where that stands then, and grows up to hold the same rows.
const LARGE_WIDTH_PX: float = 304.0
const LARGE_BOTTOM_Y: float = 290.0
const PANEL_VARIATION: StringName = &"HudPanel"
const DIM: Color = Color(1.0, 1.0, 1.0, 0.4)
const FULL: Color = Color(1.0, 1.0, 1.0, 1.0)
const HIGHLIGHT: Color = HudStyle.SUN
const INTERACT_ACTION: StringName = &"interact"
const UP_ACTION: StringName = &"list_up"
const DOWN_ACTION: StringName = &"list_down"
## A press this soon after the window opens is the press that opened it: it chooses nothing.
const SKIP_AFTER_S: float = 0.2

var session: CoopSession = null
var hud: RunHud = null
var locale: String = CoopSession.DEFAULT_LOCALE
var text: HudText = HudText.load_default()
## What the window is open at, and how far the player may stand from it.
var anchor: Node2D = null
var reach_px: float = 48.0

var _open: bool = false
var _open_s: float = 0.0
# The body whose interact press this window holds, until interact is let go.
var _held_body: PlayerBody = null
var _panel: PanelContainer = PanelContainer.new()
var _rows: Array[Label] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Runs while the solo pause freezes the run, so the window closes under the run menu.
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_panel.theme_type_variation = PANEL_VARIATION
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	for index: int in PANEL_LINES:
		var row := Label.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.clip_text = true
		add_child(row)
		_rows.append(row)
	_lay_out()


## letra-propia: the room a row's words have, at the size they are read at.
static func row_width() -> float:
	return (LARGE_WIDTH_PX if Letra.is_large() else RECT.size.x) - 2.0 * PADDING.x


## The window that holds `rows_px` of rows: `RECT` at the normal size.
static func window(rows_px: float) -> Rect2:
	if not Letra.is_large():
		return RECT
	var tall: float = rows_px + 2.0 * PADDING.y + Letra.tail_px()
	return Rect2(RECT.position.x, LARGE_BOTTOM_Y - tall, LARGE_WIDTH_PX, tall)


# The window and its rows at the size the words are read at; again each time it opens.
func _lay_out() -> void:
	var rect: Rect2 = panel_rect()
	_panel.position = rect.position
	_panel.size = rect.size
	for index: int in _rows.size():
		Letra.dress(_rows[index])
		_rows[index].position = rect.position + PADDING + Vector2(0.0, Letra.list_row_px() * index)
		_rows[index].size = Vector2(rect.size.x - 2.0 * PADDING.x, Letra.list_row_px())


## Follows `run_session`'s local player, on `run_hud` (null in a test with no HUD).
func bind(run_session: CoopSession, run_hud: RunHud = null) -> void:
	session = run_session
	hud = run_hud
	locale = CoopSession.locale_of(session)


func is_open() -> bool:
	return _open


## The window's rectangle in the HUD.
func panel_rect() -> Rect2:
	return window(PANEL_LINES * Letra.list_row_px())


## The texts of the rows on show, top first (empty rows left out).
func row_texts() -> PackedStringArray:
	var texts: PackedStringArray = []
	for row: Label in _rows:
		if row.visible and not row.text.is_empty():
			texts.append(row.text)
	return texts


func close() -> void:
	if not _open:
		return
	_open = false
	visible = false
	anchor = null
	closed.emit()


## Opens the window at `at`, the player allowed `reach` pixels from it.
func _start(at: Node2D, reach: float) -> bool:
	if hud != null and (not is_instance_valid(hud) or not hud.input_open()):
		return false
	var was_open: bool = _open
	anchor = at
	reach_px = reach
	_open = true
	_open_s = 0.0
	_hold()
	_lay_out()
	_refresh()
	visible = true
	if not was_open:
		# la-pantalla-responde: it comes from the side it hangs on; it closes at once.
		HudPop.play(self, HudPop.SLIDE, Vector2.LEFT)
		opened.emit()
	return true


func _process(delta: float) -> void:
	step(delta)


## One frame: closes when the window may not stay, else redraws its rows.
func step(delta: float) -> void:
	if _held_body != null and not _open and not Input.is_action_pressed(INTERACT_ACTION):
		_let_go()
	if not _open:
		return
	if not _may_stay_open():
		close()
		return
	_open_s += delta
	_refresh()


# Pause first, before the pause menu; then the window's own keys.
func _input(event: InputEvent) -> void:
	if not _open or event.is_echo():
		return
	if not event.is_action_pressed(INTERACT_ACTION) and InputLabels.closes(event):
		close()
	elif event.is_action_pressed(UP_ACTION):
		_move(-1)
	elif event.is_action_pressed(DOWN_ACTION):
		_move(1)
	elif event.is_action_pressed(INTERACT_ACTION):
		if _open_s >= SKIP_AFTER_S:
			_choose()
	else:
		return
	get_viewport().set_input_as_handled()


## The rows' texts and colours, from the state now.
func _refresh() -> void:
	pass


## Up (-1) or down (1).
func _move(_direction: int) -> void:
	pass


## Interact.
func _choose() -> void:
	pass


# Row `index` shows `line`, dimmed or highlighted.
func _set_row(index: int, line: String, dimmed: bool = false, lit: bool = false) -> void:
	if index < 0 or index >= _rows.size():
		return
	_rows[index].text = line
	_rows[index].modulate = DIM if dimmed else FULL
	_rows[index].self_modulate = HIGHLIGHT if lit else FULL


func _clear_rows(from: int = 0) -> void:
	for index: int in range(from, _rows.size()):
		_set_row(index, "")


func _key(action: StringName) -> String:
	return InputLabels.label_for(action, _device(), text, locale)


# The key the window's foot says closes it.
func _close_key() -> String:
	return InputLabels.close_label(_device(), text, locale)


func _device() -> InputLabels.Device:
	return hud.device if hud != null and is_instance_valid(hud) else InputLabels.Device.KEYBOARD


func _may_stay_open() -> bool:
	if hud != null and (not is_instance_valid(hud) or not hud.input_open()):
		return false
	if session != null and is_instance_valid(session) and session.capture != null and session.capture.playing:
		return false
	var body := _body()
	if body == null:
		return hud == null
	if body.downed or body.left_island or body.meters.dead:
		return false
	if not is_instance_valid(anchor) or not anchor.is_inside_tree() or anchor.is_queued_for_deletion():
		return false
	return body.global_position.distance_to(anchor.global_position) <= reach_px


func _body() -> PlayerBody:
	if session == null or not is_instance_valid(session) or not session.is_inside_tree():
		return null
	return session.body(session.multiplayer.get_unique_id())


func _hold() -> void:
	var body := _body()
	if _held_body != body:
		_let_go()
	_held_body = body
	if body != null:
		body.hud_holds_interact = true


func _let_go() -> void:
	if is_instance_valid(_held_body):
		_held_body.hud_holds_interact = false
	_held_body = null
