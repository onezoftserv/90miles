class_name LibretaEnding
extends Control
## The landing card (la-travesia, endings-progression "The landing card"): when the party lands,
## the paper card reads this peer's libreta back, one entry at a time under its day and mile, then
## the line written on land and the promise's answer, and only then the run summary shows. Each
## entry stays for its reading time (1 s plus 1 s per 15 characters) before the next is written
## under it; a press (accept, interact or a click) writes the next at once. After the last one it
## waits its reading time and END_HOLD_S more, or a press, and emits `finished`. It plays over the
## summary screen, so nothing of the run is under it and nothing can be paused or lost by it.
## las-estampas (endings-progression "The ending's picture"): handed the ending's picture and how many
## of its pages are the scene's, the card shows the picture at 2x behind a clear shade and writes the
## scene's pages on a caption low in the middle, like subtitles (the first, the title, as its heading;
## the last CAPTION_LINES lines on show). The first page after them hides the caption, brings the
## shade down over the picture in SHADE_S and goes on the centred card as before. Timings, presses,
## `texts()` and `finished` are the same with or without a picture.
## otra-vez-de-este-lado: a scene this player has read before can be left for the summary with one press of
## Esc or a gamepad's B, and the hint says so; a new one is read to its end.

signal finished

## A press this soon after the card shows is a button still held from the run: it skips nothing.
const ACCEPT_DELAY_S: float = 0.5
## How long the full page stays after its last line's reading time.
const END_HOLD_S: float = 3.0
const TEXT_VARIATION: StringName = &"HudNoteText"
const HEADER_ALPHA: float = 0.65
const ACTIONS: Array[StringName] = [&"ui_accept", &"interact"]
const HINT: String = "Pulsa para seguir"
const HINT_KNOWN: String = "Pulsa para seguir · %s: al resumen"
## las-estampas: the shade over the libreta (as before), and how long it takes to come down over the
## picture once the scene's pages are read.
const SHADE_ALPHA: float = 0.92
const SHADE_S: float = 0.6
## las-estampas: the scene's lines on show on the caption under its heading; older ones leave.
const CAPTION_LINES: int = 2

## las-estampas: the picture behind the scene's pages while the card plays, else null.
var picture: EndingPicture = null
## otra-vez-de-este-lado: this player has read the ending's scene before; set before `play`.
var known: bool = false
## las-estampas: how many of the pages are the scene's, written on the caption (0 without a picture).
var scene_count: int = 0

# Each page is {header, text}; a page with an empty header is written with no header line.
var _pages: Array[Dictionary] = []
var _shown: int = 0
var _left_s: float = 0.0
var _age_s: float = 0.0
var _playing: bool = false
var _shade_from: float = SHADE_ALPHA
var _shade_t: float = SHADE_S

@onready var card: PanelContainer = %Card
@onready var shade: ColorRect = %Shade
## las-estampas: the 2x view the picture is drawn in, and the caption card over its foot.
@onready var picture_view: SubViewportContainer = %Picture
@onready var caption: PanelContainer = %Caption
@onready var _lines: VBoxContainer = %Lines
@onready var _center: CenterContainer = %Center
@onready var _view: SubViewport = %View
@onready var _scene_title: Label = %SceneTitle
@onready var _scene_lines: VBoxContainer = %SceneLines
@onready var hint: Label = %Hint


## Reads `pages` back, the first at once. las-estampas: with `shown`, the ending's picture, the first
## `scene_pages` of them are the scene's, written on the caption over it.
func play(pages: Array[Dictionary], scene_pages: int = 0, shown: EndingPicture = null) -> void:
	_pages = pages
	_shown = 0
	_age_s = 0.0
	_playing = true
	for box: VBoxContainer in [_lines, _scene_lines]:
		for child: Node in box.get_children():
			box.remove_child(child)
			child.queue_free()
	_show_picture(shown, scene_pages)
	_say_keys()
	if _pages.is_empty():
		_finish()
	else:
		_write_next()


## las-estampas: whether the scene's pages are being written over the picture (the caption is up).
func in_scene() -> bool:
	return caption.visible


## las-estampas: the caption's heading and the lines on show under it, top to bottom.
func caption_texts() -> Array[String]:
	var found: Array[String] = [_scene_title.text]
	for entry: Node in _scene_lines.get_children():
		if entry.is_queued_for_deletion():
			continue
		var texts_in: Array[Node] = entry.get_children()
		found.append((texts_in.back() as Label).text)
	return found


## las-estampas: the texts on the centred card, top to bottom.
func card_texts() -> Array[String]:
	var found: Array[String] = []
	for entry: Node in _lines.get_children():
		if entry.is_queued_for_deletion():
			continue
		var texts_in: Array[Node] = entry.get_children()
		found.append((texts_in.back() as Label).text)
	return found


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
	_step_shade(seconds)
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


## otra-vez-de-este-lado: the rest of a scene read before is left: straight to the summary, which has the
## libreta too. Nothing for a new scene, nor in the first ACCEPT_DELAY_S.
func leave() -> void:
	if _playing and known and _age_s >= ACCEPT_DELAY_S:
		_finish()


func _process(delta: float) -> void:
	_say_keys()
	advance(delta)


func _input(event: InputEvent) -> void:
	if not _playing or event.is_echo():
		return
	if known and InputLabels.closes(event):
		get_viewport().set_input_as_handled()
		leave()
		return
	var pressed: bool = event is InputEventMouseButton and (event as InputEventMouseButton).pressed
	for action: StringName in ACTIONS:
		pressed = pressed or event.is_action_pressed(action)
	if pressed:
		get_viewport().set_input_as_handled()
		skip()


# The keys of the device in hand.
func _say_keys() -> void:
	var said: String = Habla.t(HINT_KNOWN) % InputLabels.close_label(InputLabels.current) if known else Habla.t(HINT)
	if hint.text != said:
		hint.text = said


func _step() -> void:
	if _shown >= _pages.size():
		_finish()
	else:
		_write_next()


func _write_next() -> void:
	var page: Dictionary = _pages[_shown]
	var index: int = _shown
	_shown += 1
	if picture != null and index < scene_count:
		_write_caption(page, index == 0)
	else:
		if caption.visible:
			_close_scene()
		_lines.add_child(_entry(page))
	var carry: float = minf(_left_s, 0.0)
	_left_s = Libreta.reading_time(page.get("text", "")) + carry
	if _shown >= _pages.size():
		_left_s += END_HOLD_S


# A page as the card writes it: its header (dimmed) when it has one, then its text.
func _entry(page: Dictionary) -> VBoxContainer:
	var entry := VBoxContainer.new()
	entry.mouse_filter = Control.MOUSE_FILTER_IGNORE
	entry.add_theme_constant_override(&"separation", 0)
	var header: String = page.get("header", "")
	if not header.is_empty():
		var head := _label(header)
		head.modulate.a = HEADER_ALPHA
		entry.add_child(head)
	entry.add_child(_label(page.get("text", "")))
	return entry


# las-estampas: the picture behind a clear shade and the caption up, or the card as before.
func _show_picture(shown: EndingPicture, scene_pages: int) -> void:
	if picture != null and picture != shown and is_instance_valid(picture):
		picture.queue_free()
	picture = shown
	scene_count = clampi(scene_pages, 0, _pages.size()) if shown != null else 0
	var with_picture: bool = picture != null and scene_count > 0
	if not with_picture:
		# A picture with no scene to stand behind is not drawn: it goes now, never parented.
		if picture != null and not picture.is_inside_tree():
			picture.free()
		picture = null
		scene_count = 0
	elif picture.get_parent() != _view:
		_view.add_child(picture)
	picture_view.visible = with_picture
	caption.visible = with_picture
	_center.visible = not with_picture
	_scene_title.text = ""
	shade.color.a = 0.0 if with_picture else SHADE_ALPHA
	_shade_from = shade.color.a
	_shade_t = SHADE_S


# las-estampas: a scene page on the caption: the first as its heading, the rest as lines, the oldest
# leaving past CAPTION_LINES.
func _write_caption(page: Dictionary, first: bool) -> void:
	if first:
		_scene_title.text = page.get("text", "")
		return
	_scene_lines.add_child(_entry(page))
	while _scene_lines.get_child_count() > CAPTION_LINES:
		_scene_lines.get_child(0).free()


# las-estampas: the scene is read: the caption goes, the centred card comes and the shade comes down.
func _close_scene() -> void:
	caption.visible = false
	_center.visible = true
	_shade_from = shade.color.a
	_shade_t = 0.0


func _step_shade(seconds: float) -> void:
	if _shade_t >= SHADE_S:
		return
	_shade_t = minf(_shade_t + seconds, SHADE_S)
	shade.color.a = lerpf(_shade_from, SHADE_ALPHA, _shade_t / SHADE_S)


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
