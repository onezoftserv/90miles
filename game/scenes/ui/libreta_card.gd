class_name LibretaCard
extends Control
## The libreta's card on the HUD (la-travesia "The story: la libreta"): the cream paper of the sign
## note, in the same place and width, with a header ("Día 2 · Milla 20") and a line of the libreta
## under it. It shows the run's promise and each island's line on this peer only. It never pauses or
## holds anything: the player moves and acts under it. A page leaves by itself after its reading
## time (1 s plus 1 s per 15 characters), or at once on an interact press, which still reaches the
## game. Pages asked for while one shows wait their turn.

signal page_shown(header: String, body: String)
## The last page left and nothing waits.
signal emptied

const POSITION: Vector2 = SignNote.POSITION
const WIDTH: float = SignNote.WIDTH
const PADDING: Vector2 = SignNote.PADDING
const LINE_HEIGHT: float = SignNote.LINE_HEIGHT
## The gap between the header and the line.
const GAP: float = SignNote.GAP
const TEXT_WIDTH: float = SignNote.TEXT_WIDTH
## The most lines a page's text may take (the sign note's cap); a data test holds every line to it.
const MAX_LINES: int = SignNote.MAX_LINES
const DISMISS_ACTION: StringName = &"interact"
## A press this soon after a page shows is the press that was already under way: it dismisses nothing.
const DISMISS_AFTER_S: float = 0.4

# Pages waiting: {header, body, hold_s}.
var _queue: Array[Dictionary] = []
var _showing: bool = false
var _left_s: float = 0.0
var _shown_s: float = 0.0

@onready var card: PanelContainer = $Card
@onready var header_label: Label = $Header
@onready var text_label: Label = $Text


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	visible = false


## Shows `body` under `header` for its reading time (or `hold_s` when given), after any page
## already showing or waiting.
func show_page(header: String, body: String, hold_s: float = -1.0) -> void:
	if body.is_empty():
		return
	_queue.append({"header": header, "body": body, "hold_s": hold_s if hold_s >= 0.0 else Libreta.reading_time(body)})
	if not _showing:
		_next()


func is_showing() -> bool:
	return _showing


## The page on show: its header and its line ("" while hidden).
func header_shown() -> String:
	return header_label.text if _showing else ""


func text_shown() -> String:
	return text_label.text if _showing else ""


## Seconds the page on show still has.
func time_left() -> float:
	return _left_s if _showing else 0.0


func waiting() -> int:
	return _queue.size()


func line_count() -> int:
	return text_label.get_line_count()


func card_rect() -> Rect2:
	return card.get_global_rect()


## The page on show leaves now; the next one, if any, shows.
func dismiss() -> void:
	if _showing:
		_next()


## Every page leaves: the one on show and those waiting (another note opened, or the run ended).
func clear() -> void:
	_queue.clear()
	if _showing:
		_next()


func _process(delta: float) -> void:
	if not _showing:
		return
	_shown_s += delta
	_left_s -= delta
	if _left_s <= 0.0:
		_next()


# The press is not taken: it still reaches the player, so the card never blocks play.
func _input(event: InputEvent) -> void:
	if _showing and _shown_s >= DISMISS_AFTER_S and not event.is_echo() and event.is_action_pressed(DISMISS_ACTION):
		dismiss()


func _next() -> void:
	if _queue.is_empty():
		_showing = false
		visible = false
		emptied.emit()
		return
	var page: Dictionary = _queue.pop_front()
	_showing = true
	_left_s = page["hold_s"]
	_shown_s = 0.0
	_lay_out(page["header"], page["body"])
	visible = true
	page_shown.emit(page["header"], page["body"])


# The header on one line, the text wrapped under it, the card as tall as both.
func _lay_out(header: String, body: String) -> void:
	header_label.text = header
	header_label.position = POSITION + PADDING
	header_label.size = Vector2(TEXT_WIDTH, LINE_HEIGHT)
	text_label.size = Vector2(TEXT_WIDTH, LINE_HEIGHT)
	text_label.text = body
	var text_height: float = maxi(text_label.get_line_count(), 1) * LINE_HEIGHT
	text_label.size = Vector2(TEXT_WIDTH, text_height)
	text_label.position = POSITION + PADDING + Vector2(0.0, LINE_HEIGHT + GAP)
	card.position = POSITION
	card.size = Vector2(WIDTH, 2.0 * PADDING.y + LINE_HEIGHT + GAP + text_height)
