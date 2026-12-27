class_name SignNote
extends Control
## The sign note (inventory-hud "Sign note", "Closing the sign note"; ui-shell "HUD layout"; design
## D2, D3): opened by the local player's interact press on a flavour sign, on this peer's HUD only.
## A light card (HudNote: cream fill, dark text) as wide as its words (lo-justo) and 240 px at most, in the
## middle at y 22, under the day phase, holds
## the sign's line in the game's language word-wrapped to at most 8 lines, a 4 px gap and the close
## line "[E] Cerrar" with the device's key; its height is fitted to the text as laid out. It never
## pauses. It closes when the player presses interact or pause (it takes both before anything else,
## pause before the pause menu), leaves the sign's reach, goes down, lies down to rest or leaves,
## or a screen shows.
## While it is open, and until interact is let go after it closes, the player's intent carries no
## interact press (`PlayerBody.hud_holds_interact`), so the host never sees a press meant for the note.
## el-fallo: opening it tells its sign (`IslandSign.note_opened`), and a POI's sign whose reading lands
## something (the piling's board) tells the host; every other sign does nothing.

## letra-fresca: the note is about to open at `at`: what it says to this peer's player is settled now.
signal opening(at: IslandSign)
signal opened
signal closed

## la-cara-del-jefe: every note, open or not, for what is drawn in its place (BossBar).
const GROUP: StringName = &"sign_notes"
const POSITION: Vector2 = Vector2(200.0, 22.0)
const WIDTH: float = 240.0
## comodidad: the card with large text, between the meters and the teammate list.
const LARGE_LEFT: float = 152.0
const LARGE_WIDTH: float = 336.0
## que-se-vea-de-lejos: and under the clock's window, which does not close up then.
const LARGE_TOP: float = 32.0
## Space inside the card's edge.
const PADDING: Vector2 = Vector2(7.0, 5.0)
const LINE_HEIGHT: float = 10.0
## The gap between the text and the close line.
const GAP: float = 5.0
## lo-justo: a card is never narrower than this.
const LEAST_TEXT_PX: float = 96.0
## The most lines a sign's text may take; a data test holds every sign to it.
const MAX_LINES: int = 8
const TEXT_WIDTH: float = WIDTH - 2.0 * PADDING.x
const TEXT_VARIATION: StringName = &"HudNoteText"
const INTERACT_ACTION: StringName = &"interact"
const CLOSE_LINE: StringName = &"close_note"

## The local player, or null.
var body: PlayerBody = null
var session: CoopSession = null
var text: HudText = HudText.load_default()
var device: InputLabels.Device = InputLabels.Device.KEYBOARD
## Whether the HUD takes input now (no pause menu, summary or host-lost screen); RunHud answers.
var input_open: Callable = func() -> bool: return true
var screen_shown: bool = false
## The sign the note is open at, or null.
var sign_node: IslandSign = null
var _open: bool = false
# The body whose interact press this note holds, until interact is let go.
var _held_body: PlayerBody = null

@onready var card: PanelContainer = $Card
@onready var text_label: Label = $Text
@onready var close_label: Label = $Close


## How many lines `line` takes wrapped to the card's text width, measured with the theme's font.
static func wrap_count(line: String) -> int:
	var probe := Label.new()
	probe.theme_type_variation = TEXT_VARIATION
	probe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	probe.visible = false
	# In the tree, so the theme's variation (its font) applies as it does to the note's own label.
	(Engine.get_main_loop() as SceneTree).root.add_child(probe)
	probe.size = Vector2(TEXT_WIDTH, LINE_HEIGHT)
	probe.text = line
	var count: int = probe.get_line_count()
	probe.get_parent().remove_child(probe)
	probe.free()
	return count


func _ready() -> void:
	add_to_group(GROUP)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Runs while the solo pause freezes the run, so a held interact is let go of there too.
	process_mode = Node.PROCESS_MODE_ALWAYS
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	visible = false


## Follows `player` from now on; an open note closes.
func bind(player: PlayerBody, run_session: CoopSession = null) -> void:
	close()
	_let_go()
	body = player
	session = run_session


func set_device(value: InputLabels.Device) -> void:
	device = value
	if _open:
		close_label.text = _close_line()


func set_screen_shown(value: bool) -> void:
	screen_shown = value
	if value:
		close()


func is_open() -> bool:
	return _open


## Opens the note at `at` for the bound player.
func open(at: IslandSign) -> void:
	if not is_instance_valid(body) or not is_instance_valid(at) or screen_shown or not input_open.call():
		return
	opening.emit(at)
	sign_node = at
	_hold()
	_open = true
	_lay_out()
	visible = true
	# la-pantalla-responde: the paper slides in, and out as a copy; the note itself opens and closes at once.
	HudPop.play(self, HudPop.SLIDE, Vector2.UP)
	opened.emit()
	# el-fallo: a POI's sign whose reading lands something tells the host (any other sign does nothing).
	at.note_opened()


func close() -> void:
	if not _open:
		return
	_open = false
	# primero-lo-que-pasa: not as they lie down: the picture that darkens would keep the copy half way.
	if not is_instance_valid(body) or body.rest_state == 0:
		HudGhost.leave(self, Vector2.UP)
	visible = false
	sign_node = null
	closed.emit()


## The sign's line as the note shows it; "" while closed.
func text_shown() -> String:
	return text_label.text if _open else ""


## The close line with the device's key ("[E] Cerrar"); "" while closed.
func close_text() -> String:
	return close_label.text if _open else ""


## How many lines the note's text takes as laid out.
func line_count() -> int:
	return text_label.get_line_count()


## The card's rect in HUD pixels.
func card_rect() -> Rect2:
	return card.get_global_rect()


# Pause and interact first, before the pause menu and before anything else takes the press.
func _input(event: InputEvent) -> void:
	if not _open or event.is_echo() or PlayerInput.is_to_get_up(event, body):
		return
	if event.is_action_pressed(INTERACT_ACTION) or InputLabels.closes(event):
		close()
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if _open and not _may_stay_open():
		close()
	elif _open:
		close_label.text = _close_line()
	if _held_body != null and not _open and not Input.is_action_pressed(INTERACT_ACTION):
		_let_go()


func _may_stay_open() -> bool:
	if not is_instance_valid(body) or not is_instance_valid(sign_node) or screen_shown or not input_open.call():
		return false
	# primero-lo-que-pasa: nor over closed eyes, where it would take the press that gets them up.
	if body.downed or body.left_island or body.rest_state != 0:
		return false
	return body.global_position.distance_to(sign_node.global_position) <= PlayerBody.HOLD_REACH_PX


## comodidad: with large text the card is wider, about the same middle, so a long sign grows down less.
static func left() -> float:
	return LARGE_LEFT if Letra.is_large() else POSITION.x


static func top() -> float:
	return LARGE_TOP if Letra.is_large() else POSITION.y


static func width() -> float:
	return LARGE_WIDTH if Letra.is_large() else WIDTH


static func text_width() -> float:
	return width() - 2.0 * PADDING.x


## lo-justo: how wide a card's text is laid out: no wider than its rows need, with room for `other` (a
## header, the close line), and the card's left edge then, about the same middle.
static func snug_width(words: String, other: String) -> float:
	var wide: float = maxf(Letra.label_px(words, text_width()), Letra.width_px(other))
	# An even width, so the card's middle is the view's to the pixel.
	return clampf(ceilf(wide / 2.0) * 2.0, LEAST_TEXT_PX, text_width())


static func left_of(wide: float) -> float:
	return left() + floorf((text_width() - wide) / 2.0)


# The text wrapped to the card, the card as tall as it, the close line under it.
func _lay_out() -> void:
	var row: float = Letra.row_px()
	Letra.dress(text_label)
	Letra.dress(close_label)
	close_label.text = _close_line()
	var words: String = sign_node.line(CoopSession.locale_of(session))
	var wide: float = snug_width(words, close_label.text)
	var at := Vector2(left_of(wide), top())
	text_label.size = Vector2(wide, row)
	text_label.text = words
	var lines: int = maxi(text_label.get_line_count(), 1)
	var text_height: float = Letra.text_px(lines)
	text_label.size = Vector2(wide, text_height)
	text_label.position = at + PADDING
	close_label.size = Vector2(wide, row)
	close_label.position = at + PADDING + Vector2(0.0, text_height + GAP)
	card.position = at
	card.size = Vector2(wide + 2.0 * PADDING.x, 2.0 * PADDING.y + text_height + GAP + row)


func _close_line() -> String:
	var locale: String = CoopSession.locale_of(session)
	var key: String = InputLabels.label_for(INTERACT_ACTION, device, text, locale)
	return text.line(CLOSE_LINE, locale) % key


func _hold() -> void:
	if _held_body != body:
		_let_go()
	_held_body = body
	body.hold_interact(self)


func _let_go() -> void:
	if is_instance_valid(_held_body):
		_held_body.release_interact(self)
	_held_body = null
