class_name HudHoldPanel
extends Control
## A small HUD window the people changes open over the craft list's place (trade: the trade panel;
## candado-de-domino: the dial panel), built from the HUD window kit: the `HudPanel` window at the left
## edge, its foot at y 302, with 8 px text rows 10 px apart. con-su-dibujo: it is as tall as what it says
## (never past `RECT`), its first rows are its head, over a rule, its last row the keys, and a blue bar lies
## under the row in hand, as in the crafting list. It never pauses and nothing
## in it changes the game: a choice is an intent sent to the host. Like the craft list it closes on
## pause (taken before the pause menu), when the player walks out of reach of what it is open at,
## goes down, lies down to rest or leaves, when a screen or the capture scene takes the HUD, or when that thing goes.
## While it is open, and until interact is let go after it closes, the player's intent carries no
## interact press (`PlayerBody.hud_holds_interact`).

signal opened
signal closed
## los-avisos, sound only (MenuSounds): the highlight moved, a row was chosen that is not heard by itself, the player
## shut the window.
signal moved
signal chosen
signal dismissed

## The room of the tallest window; the crafting list's too.
const RECT: Rect2 = Rect2(4.0, 154.0, 284.0, 148.0)
const PADDING: Vector2 = Vector2(6.0, 4.0)
const LINE_HEIGHT: float = 10.0
## Text rows the window holds, the keys' row with them.
const PANEL_LINES: int = 13
const FOOT_ROW: int = PANEL_LINES - 1
## la-ficha-en-grande: with large letters the window is this wide and ends here, over the notice row
## where that stands then, and grows up to hold the same rows.
const LARGE_WIDTH_PX: float = 304.0
const LARGE_BOTTOM_Y: float = 290.0
## con-su-dibujo: the room under the head, with the rule in it, and over the keys, by the size of the letters.
const GAP_PX: Array[float] = [5.0, 3.0]
const PANEL_VARIATION: StringName = &"HudPanel"
const DIM: Color = Color(1.0, 1.0, 1.0, 0.5)
const FULL: Color = Color(1.0, 1.0, 1.0, 1.0)
## The keys' row, quieter than what it chooses.
const FOOT: Color = Color(1.0, 1.0, 1.0, 0.7)
const HIGHLIGHT: Color = HudStyle.SUN
## The bar under the row in hand reaches this far past its words.
const BAR_PX: float = 3.0
const INTERACT_ACTION: StringName = &"interact"
const UP_ACTION: StringName = &"list_up"
const DOWN_ACTION: StringName = &"list_down"
## A press this soon after the window opens is the press that opened it: it chooses nothing.
const SKIP_AFTER_S: float = 0.2
## Every window that is open now is in this group (HandSounds: a thing put away here was not broken).
const OPEN_GROUP: StringName = &"hold_panels_open"

var session: CoopSession = null
var hud: RunHud = null
## ultima-vuelta: the language of its words, asked each time (unless one was set by hand): the pause menu may change it
## in the middle of a run.
var locale: String = "":
	get:
		return CoopSession.locale_of(session) if locale.is_empty() else locale
var text: HudText = HudText.load_default()
## What the window is open at, and how far the player may stand from it.
var anchor: Node2D = null
var reach_px: float = 48.0
## con-su-dibujo: how many of the first rows are the head, and the fewest rows over the keys: a window whose
## words come and go keeps their room, so nothing moves under the highlight.
var head_rows: int = 1
var least_rows: int = 0

var _open: bool = false
var _open_s: float = 0.0
# The body whose interact press this window holds, until interact is let go.
var _held_body: PlayerBody = null
var _panel: PanelContainer = PanelContainer.new()
var _rows: Array[Label] = []
var _rule: ColorRect = ColorRect.new()
var _bar: ColorRect = ColorRect.new()
# toca-la-fila: how much taller than its rows a choice is, for a finger; 0 on a computer.
var _finger_px: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Runs while the solo pause freezes the run, so the window closes under the run menu.
	process_mode = Node.PROCESS_MODE_ALWAYS
	# As the crafting list: with large letters it reaches up to the libreta's card, and what the player opened
	# reads over it.
	z_index = 1
	visible = false
	_panel.theme_type_variation = PANEL_VARIATION
	_rule.color = HudStyle.TRACK
	_bar.color = HudStyle.BAR
	for node: Control in [_panel, _rule, _bar]:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(node)
	for index: int in PANEL_LINES:
		var row := Label.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# con-ojos-frescos: trimmed and not clipped, or the accents over the row and a key cap's top row are cut off.
		row.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
		row.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		add_child(row)
		_rows.append(row)
	_lay_out()


## letra-propia: the room a row's words have, at the size they are read at.
static func row_width() -> float:
	return (LARGE_WIDTH_PX if Letra.is_large() else RECT.size.x) - 2.0 * PADDING.x


static func gap_px() -> float:
	return GAP_PX[Letra.size]


## The window that holds `inner_px` of rows and gaps, its foot where it always is.
static func window(inner_px: float) -> Rect2:
	var tall: float = inner_px + 2.0 * PADDING.y + Letra.tail_px()
	if not Letra.is_large():
		return Rect2(RECT.position.x, RECT.end.y - tall, RECT.size.x, tall)
	return Rect2(RECT.position.x, LARGE_BOTTOM_Y - tall, LARGE_WIDTH_PX, tall)


## The window with every row in it: the tallest it gets.
static func tallest() -> Rect2:
	return window(PANEL_LINES * Letra.list_row_px() + 2.0 * gap_px())


# The window round the rows it shows now, and the rows, the rule and the bar in it.
func _lay_out() -> void:
	var line_px: float = Letra.list_row_px()
	_finger_px = _spare_px()
	var rect: Rect2 = panel_rect()
	_panel.position = rect.position
	_panel.size = rect.size
	var used: int = _used_rows()
	var lit := Rect2()
	for index: int in _rows.size():
		var row: Label = _rows[index]
		Letra.dress(row, true)
		var at: float = _row_top(index, used)
		var left: float = _row_left(index)
		row.position = rect.position + PADDING + Vector2(left, at)
		row.size = Vector2(rect.size.x - 2.0 * PADDING.x - left, line_px)
		if row.self_modulate == HIGHLIGHT and index < FOOT_ROW and not row.text.is_empty():
			var under := Rect2(rect.position.x + PADDING.x + left - BAR_PX, row.position.y, _bar_width(rect) - left, line_px).grow_individual(0.0, floorf(_finger_px / 2.0), 0.0, ceilf(_finger_px / 2.0))
			lit = under if lit.size.y <= 0.0 else lit.merge(under)
	_bar.visible = lit.size.y > 0.0
	_bar.position = lit.position
	_bar.size = lit.size
	_rule.visible = head_rows > 0 and used > head_rows
	_rule.position = rect.position + PADDING + Vector2(_row_left(head_rows), head_rows * line_px + floorf(gap_px() / 2.0))
	_rule.size = Vector2(rect.size.x - 2.0 * PADDING.x - _row_left(head_rows), 1.0)


# How many rows stand over the keys now.
func _used_rows() -> int:
	var used: int = 0
	for index: int in FOOT_ROW:
		if not _rows[index].text.is_empty():
			used = index + 1
	return maxi(used, least_rows)


# How far under the window's first row `index` stands, `used` of them over the keys.
func _row_top(index: int, used: int) -> float:
	var line_px: float = Letra.list_row_px()
	if index >= FOOT_ROW:
		return _inner_px() - line_px
	var over: float = _choices_over(mini(index, used)) * _finger_px + (floorf(_finger_px / 2.0) if choice_at(index) >= 0 else 0.0)
	return minf(index, used) * line_px + (gap_px() if head_rows > 0 and index >= head_rows else 0.0) + over


func _inner_px() -> float:
	var used: int = _used_rows()
	return (used + 1) * Letra.list_row_px() + gap_px() * (2.0 if head_rows > 0 and used > head_rows else 1.0) + _choices_over(used) * _finger_px


## How many rows can be chosen.
func choice_count() -> int:
	return 0


## toca-la-fila: the choice that row `index` belongs to, or -1 for a row that only says something. A finger
## presses the choice, which on a phone is as tall as there is room for.
func choice_at(_index: int) -> int:
	return -1


## Where choice `index` is in the HUD, its bar and all; an empty rectangle for one that is not on show.
func choice_rect(index: int) -> Rect2:
	var found := Rect2()
	for at: int in FOOT_ROW:
		if choice_at(at) == index and not _rows[at].text.is_empty():
			var row := Rect2(_rows[at].position, Vector2(_rows[at].size.x, Letra.list_row_px()))
			found = row if found.size.y <= 0.0 else found.merge(row)
	return found.grow_individual(BAR_PX, floorf(_finger_px / 2.0), BAR_PX, ceilf(_finger_px / 2.0)) if found.size.y > 0.0 else found


# How many whole choices lie over row `index`.
func _choices_over(index: int) -> int:
	if choice_at(index) >= 0:
		return choice_at(index)
	for at: int in range(mini(index, FOOT_ROW) - 1, -1, -1):
		if choice_at(at) >= 0:
			return choice_at(at) + 1
	return 0


# How much taller than its rows a choice can be on a phone.
func _spare_px() -> float:
	if not TouchNames.on:
		return 0.0
	var choices: int = _choices_over(FOOT_ROW)
	var bare: float = _inner_px() - choices * _finger_px
	return FingerPanels.spare_px(choices, bare + 2.0 * PADDING.y + Letra.tail_px())


# How far row `index` starts from the window's padding: a window with a picture keeps its words clear of it.
func _row_left(_index: int) -> float:
	return 0.0


# How wide the bar under a row is.
func _bar_width(rect: Rect2) -> float:
	return rect.size.x - 2.0 * PADDING.x + 2.0 * BAR_PX


## Follows `run_session`'s local player, on `run_hud` (null in a test with no HUD).
func bind(run_session: CoopSession, run_hud: RunHud = null) -> void:
	session = run_session
	hud = run_hud


func is_open() -> bool:
	return _open


## The window's rectangle in the HUD: as tall as what it says.
func panel_rect() -> Rect2:
	return window(_inner_px())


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
	remove_from_group(OPEN_GROUP)
	closed.emit()


## Opens the window at `at`, the player allowed `reach` pixels from it.
func _start(at: Node2D, reach: float) -> bool:
	if hud != null and (not is_instance_valid(hud) or not hud.input_open()):
		return false
	var was_open: bool = _open
	anchor = at
	reach_px = reach
	_open = true
	add_to_group(OPEN_GROUP)
	_open_s = 0.0
	_hold()
	_refresh()
	_lay_out()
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
	_lay_out()


# Pause first, before the pause menu; then the window's own keys.
func _input(event: InputEvent) -> void:
	if not _open or event.is_echo() or PlayerInput.is_to_get_up(event, _body()):
		return
	if not event.is_action_pressed(INTERACT_ACTION) and InputLabels.closes(event):
		close()
		dismissed.emit()
	elif event.is_action_pressed(UP_ACTION):
		_move(-1)
		moved.emit()
	elif event.is_action_pressed(DOWN_ACTION):
		_move(1)
		moved.emit()
	elif event.is_action_pressed(INTERACT_ACTION):
		if _open_s >= SKIP_AFTER_S:
			choose_lit()
	else:
		return
	get_viewport().set_input_as_handled()


## Does the row in hand, for the key and for a finger alike (a-la-pelota: a finger's was not heard).
func choose_lit() -> void:
	# que-no-canse: asked first, while what the row gives is still there.
	var heard: bool = _is_heard()
	_choose()
	if not heard:
		chosen.emit()


## The rows' texts and colours, from the state now.
func _refresh() -> void:
	pass


## Up (-1) or down (1).
func _move(_direction: int) -> void:
	pass


## Interact.
func _choose() -> void:
	pass


## que-no-canse, sound only: whether what interact would choose now is heard by itself, so that the press is not.
func _is_heard() -> bool:
	return false


# Row `index` shows `line`, dimmed or highlighted.
func _set_row(index: int, line: String, dimmed: bool = false, lit: bool = false) -> void:
	if index < 0 or index >= _rows.size():
		return
	_rows[index].text = line
	_rows[index].modulate = DIM if dimmed else (FOOT if index == FOOT_ROW else FULL)
	_rows[index].self_modulate = HIGHLIGHT if lit else FULL


func _clear_rows(from: int = 0) -> void:
	for index: int in range(from, _rows.size()):
		_set_row(index, "")


func _key(action: StringName) -> String:
	return InputLabels.label_for(action, _device(), text, locale)


# la-primera-pagina: "[↑/↓]", the keys that move the highlight, as every window's foot begins.
func _move_keys() -> Array[String]:
	return [InputLabels.arrow_label(UP_ACTION, _device(), text, locale), InputLabels.arrow_label(DOWN_ACTION, _device(), text, locale)]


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
	# primero-lo-que-pasa: it closes as they lie down, or the press that gets them up would choose in the dark.
	if body.downed or body.left_island or body.meters.dead or body.rest_state != 0:
		return false
	if not is_instance_valid(anchor) or not anchor.is_inside_tree() or anchor.is_queued_for_deletion():
		return false
	return NpcBody.gap(anchor, body.global_position) <= reach_px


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
		body.hold_interact(self)


func _let_go() -> void:
	if is_instance_valid(_held_body):
		_held_body.release_interact(self)
	_held_body = null
