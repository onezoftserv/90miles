class_name LibretaEnding
extends Control
## The landing card (la-travesia, endings-progression "The landing card"): when the party lands,
## the paper card reads this peer's libreta back, one entry at a time under its day and mile, then
## the line written on land and the promise's answer, and only then the run summary shows. Each
## entry stays for its reading time (1 s plus 1 s per 15 characters) before the next is written
## under it; a press (accept, interact or a click) writes the next at once. After the last one it
## waits its reading time and END_HOLD_S more, or a press, and emits `finished`. It plays over the
## summary screen, so nothing of the run is under it and nothing can be paused or lost by it.

signal finished

## A press this soon after the card shows is a button still held from the run: it skips nothing.
const ACCEPT_DELAY_S: float = 0.5
## How long the full page stays after its last line's reading time.
const END_HOLD_S: float = 3.0
const TEXT_VARIATION: StringName = &"HudNoteText"
const HEADER_ALPHA: float = 0.65
const ACTIONS: Array[StringName] = [&"ui_accept", &"interact"]

# Each page is {header, text}; a page with an empty header is written with no header line.
var _pages: Array[Dictionary] = []
var _shown: int = 0
var _left_s: float = 0.0
var _age_s: float = 0.0
var _playing: bool = false

@onready var card: PanelContainer = %Card
@onready var _lines: VBoxContainer = %Lines


## Reads `pages` back, the first at once.
func play(pages: Array[Dictionary]) -> void:
	_pages = pages
	_shown = 0
	_age_s = 0.0
	_playing = true
	for child: Node in _lines.get_children():
		_lines.remove_child(child)
		child.queue_free()
	if _pages.is_empty():
		_finish()
	else:
		_write_next()


func is_playing() -> bool:
	return _playing


## How many pages are written so far.
func shown_count() -> int:
	return _shown


## The texts written so far, top to bottom.
func texts() -> Array[String]:
	var found: Array[String] = []
	for index: int in _shown:
		found.append(_pages[index]["text"])
	return found


## `seconds` pass: the next page is written when the one before has had its reading time, and the
## card ends after the last one's.
func advance(seconds: float) -> void:
	if not _playing:
		return
	_age_s += seconds
	_left_s -= seconds
	while _playing and _left_s <= 0.0:
		_step()


## A press: the next page now, or the end after the last (nothing in the first ACCEPT_DELAY_S).
func skip() -> void:
	if _playing and _age_s >= ACCEPT_DELAY_S:
		_step()


func _process(delta: float) -> void:
	advance(delta)


func _input(event: InputEvent) -> void:
	if not _playing or event.is_echo():
		return
	var pressed: bool = event is InputEventMouseButton and (event as InputEventMouseButton).pressed
	for action: StringName in ACTIONS:
		pressed = pressed or event.is_action_pressed(action)
	if pressed:
		get_viewport().set_input_as_handled()
		skip()


func _step() -> void:
	if _shown >= _pages.size():
		_finish()
	else:
		_write_next()


func _write_next() -> void:
	var page: Dictionary = _pages[_shown]
	_shown += 1
	var entry := VBoxContainer.new()
	entry.mouse_filter = Control.MOUSE_FILTER_IGNORE
	entry.add_theme_constant_override(&"separation", 0)
	var header: String = page.get("header", "")
	if not header.is_empty():
		var head := _label(header)
		head.modulate.a = HEADER_ALPHA
		entry.add_child(head)
	entry.add_child(_label(page.get("text", "")))
	_lines.add_child(entry)
	var carry: float = minf(_left_s, 0.0)
	_left_s = Libreta.reading_time(page.get("text", "")) + carry
	if _shown >= _pages.size():
		_left_s += END_HOLD_S


func _label(text: String) -> Label:
	var label := Label.new()
	label.theme_type_variation = TEXT_VARIATION
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = text
	return label


func _finish() -> void:
	if not _playing:
		return
	_playing = false
	finished.emit()
