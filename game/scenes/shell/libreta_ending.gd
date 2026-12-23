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
## shade down over the picture in SHADE_S and goes on the card as before. Timings, presses, `texts()`
## and `finished` are the same with or without a picture.
## la-libreta-de-vuelta: the card is the libreta itself, open: the days are written down its left leaf,
## then its right one, and when both are full the leaf turns and the writing goes on at the top of a clean
## pair. An entry is never cut in two. The words are as large as the player asked (Letra). The landing
## begins the right leaf, under a photo of itself: the ending's picture, around whoever stands in it.
## otra-vez-de-este-lado: a scene this player has read before can be left for the summary with one press of
## Esc or a gamepad's B, and the hint says so; a new one is read to its end.

signal finished
## de-una-pantalla-a-otra: a line of the scene or of the libreta came in.
signal line_written
## de-una-pantalla-a-otra: both leaves were full, or the landing begins a clean pair: the leaf turns.
signal leaf_turned

## A press this soon after the card shows is a button still held from the run: it skips nothing.
const ACCEPT_DELAY_S: float = 0.5
## How long the full page stays after its last line's reading time.
const END_HOLD_S: float = 3.0
const TEXT_VARIATION: StringName = &"HudNoteText"
const HEAD_VARIATION: StringName = &"HudNoteHead"
## la-libreta-de-vuelta: how wide a leaf is written, how far down each leaf the writing may go (the left
## one has the title over it), and the room between an entry's day and its line.
const LEAF_PX: float = 252.0
const LEFT_PX: float = 270.0
const RIGHT_PX: float = 292.0
const DAY_ROOM_PX: int = 2
## The libreta's cover, over and under its paper.
const COVER_PX: float = 6.0
const PHOTO_SCENE: PackedScene = preload("res://scenes/shell/sight_picture.tscn")
const PHOTO: Vector2 = Vector2(250.0, 132.0)
const ACTIONS: Array[StringName] = [&"ui_accept", &"interact"]
const HINT: String = "Pulsa para seguir"
const HINT_KNOWN: String = "Pulsa para seguir · %s: al resumen"
## con-los-dedos: the glass has no button over an ending; the phone's own back leaves it.
const PHONE_BACK: String = "«Atrás» del teléfono"
## las-estampas: the shade over the libreta (as before), and how long it takes to come down over the
## picture once the scene's pages are read.
const SHADE_ALPHA: float = 0.92
const SHADE_S: float = 0.6
## las-estampas: the scene's lines on show on the caption under its heading; older ones leave.
const CAPTION_LINES: int = 2
## la-libreta-de-vuelta: how wide the caption is, by Letra.Size: large words take more of the picture's foot,
## not more of its height.
const CAPTION_PX: Array[float] = [456.0, 580.0]

## las-estampas: the picture behind the scene's pages while the card plays, else null.
var picture: EndingPicture = null
## otra-vez-de-este-lado: this player has read the ending's scene before; set before `play`.
var known: bool = false
## las-estampas: how many of the pages are the scene's, written on the caption (0 without a picture).
var scene_count: int = 0
## la-libreta-de-vuelta: which page is the landing's first (-1: none), and the photo over it, else null.
var landing_from: int = -1
var photo: SightPicture = null
## cada-cosa-a-su-hora: how many times the leaf has turned.
var leaves_turned: int = 0

## de-una-pantalla-a-otra: whether the shell's fade still hides the card: its time does not run meanwhile.
var in_the_dark: Callable = Callable()

# Each page is {header, text}; a page with an empty header is written with no header line.
var _pages: Array[Dictionary] = []
var _shown: int = 0
var _left_s: float = 0.0
var _age_s: float = 0.0
var _playing: bool = false
# la-libreta-de-vuelta: the landing is being written: nothing more goes on the left leaf.
var _landing: bool = false
var _shade_from: float = SHADE_ALPHA
var _shade_t: float = SHADE_S
# de-una-pantalla-a-otra: how the lines move on the caption.
var _caption_feed: LineFeed = null

@onready var card: PanelContainer = %Card
@onready var shade: ColorRect = %Shade
## las-estampas: the 2x view the picture is drawn in, and the caption card over its foot.
@onready var picture_view: SubViewportContainer = %Picture
@onready var caption: PanelContainer = %Caption
@onready var _book: TextureRect = %Book
@onready var _left: VBoxContainer = %LeftLines
@onready var _right: VBoxContainer = %RightLines
@onready var _view: SubViewport = %View
@onready var _scene_title: Label = %SceneTitle
@onready var _scene_lines: VBoxContainer = %SceneLines
@onready var hint: Label = %Hint


func _ready() -> void:
	_caption_feed = LineFeed.new(_scene_lines, caption)


## Reads `pages` back, the first at once. las-estampas: with `shown`, the ending's picture, the first
## `scene_pages` of them are the scene's, written on the caption over it. la-libreta-de-vuelta: the page
## `landing_page` is the first one written on land.
func play(pages: Array[Dictionary], scene_pages: int = 0, shown: EndingPicture = null, landing_page: int = -1) -> void:
	_pages = pages
	landing_from = landing_page
	photo = null
	_shown = 0
	leaves_turned = 0
	_age_s = 0.0
	_playing = true
	_landing = false
	for box: VBoxContainer in [_left, _right, _scene_lines]:
		_wipe(box)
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


## las-estampas: the texts on the open libreta, down the left leaf and then the right.
func card_texts() -> Array[String]:
	return leaf_texts(_left) + leaf_texts(_right)


## la-libreta-de-vuelta: the texts on one leaf, top to bottom.
func leaf_texts(leaf: VBoxContainer) -> Array[String]:
	var found: Array[String] = []
	for entry: Node in leaf.get_children():
		if entry is SightPicture:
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
	if in_the_dark.is_valid() and in_the_dark.call():
		return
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
	var way_out: String = Habla.t(PHONE_BACK) if TouchNames.glass() else InputLabels.close_label(InputLabels.current)
	var said: String = Habla.t(HINT_KNOWN) % way_out if known else Habla.t(HINT)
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
		if index == landing_from:
			_begin_landing()
		var fresh: VBoxContainer = _entry(page)
		_write_on_leaf(fresh)
		LineFeed.come_in(fresh)
	var carry: float = minf(_left_s, 0.0)
	_left_s = Libreta.reading_time(page.get("text", "")) + carry
	if _shown >= _pages.size():
		_left_s += END_HOLD_S
	line_written.emit()


# la-libreta-de-vuelta: the days are over: the landing begins the right leaf, or a clean pair when the days
# reached that one, with its photo first when the ending has a picture.
func _begin_landing() -> void:
	_landing = _right.get_child_count() == 0
	if not _landing:
		_turn()
	if picture == null:
		return
	photo = PHOTO_SCENE.instantiate() as SightPicture
	photo.custom_minimum_size = PHOTO + Vector2.ONE * SightPicture.EDGE_PX * 2.0
	_write_on_leaf(photo)
	var cut := AtlasTexture.new()
	cut.atlas = _view.get_texture()
	cut.region = photo_region(picture, Vector2(_view.size))
	photo.show_photo(cut)
	HudPop.play(photo, HudPop.SLIDE, Vector2.DOWN)


## la-libreta-de-vuelta: what the photo shows of a picture `whole` large: whoever stands in it, in the middle.
static func photo_region(of: EndingPicture, whole: Vector2) -> Rect2:
	var middle: Vector2 = whole / 2.0
	var figures: Array[Node2D] = of.figures()
	if not figures.is_empty():
		middle = Vector2.ZERO
		for figure: Node2D in figures:
			middle += figure.position / float(figures.size())
	return Rect2((middle - PHOTO / 2.0).round().clamp(Vector2.ZERO, whole - PHOTO), PHOTO)


# la-libreta-de-vuelta: `entry` goes under the last one on the leaf being written; on the right leaf when
# the left has no room for it or the landing begins, and on a clean pair when neither has.
func _write_on_leaf(entry: Control) -> void:
	if _right.get_child_count() == 0 and not _landing:
		_left.add_child(entry)
		if _left.get_child_count() == 1 or _left.get_combined_minimum_size().y <= LEFT_PX:
			return
		_left.remove_child(entry)
	_right.add_child(entry)
	if _right.get_child_count() == 1 or _right.get_combined_minimum_size().y <= RIGHT_PX:
		return
	_right.remove_child(entry)
	_turn()
	_left.add_child(entry)


# la-libreta-de-vuelta: the leaf turns: a clean pair, to be written from the top of its left leaf.
# de-una-pantalla-a-otra: and it is seen to turn.
func _turn() -> void:
	LeafTurn.play(_book, false, COVER_PX)
	leaf_turned.emit()
	_wipe(_left)
	_wipe(_right)
	_landing = false
	leaves_turned += 1


func _wipe(box: VBoxContainer) -> void:
	for child: Node in box.get_children():
		box.remove_child(child)
		child.queue_free()


# A page as the card writes it: its day and mile when it has them, then its text.
func _entry(page: Dictionary) -> VBoxContainer:
	var entry := VBoxContainer.new()
	entry.mouse_filter = Control.MOUSE_FILTER_IGNORE
	entry.add_theme_constant_override(&"separation", DAY_ROOM_PX)
	var header: String = page.get("header", "")
	if not header.is_empty():
		var head := _label(header)
		head.theme_type_variation = HEAD_VARIATION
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
		EndingLife.give(picture)
	picture_view.visible = with_picture
	caption.visible = with_picture
	caption.custom_minimum_size.x = CAPTION_PX[Letra.size]
	_book.visible = not with_picture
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
	_caption_feed.before()
	var line: VBoxContainer = _entry(page)
	var words := line.get_child(-1) as Label
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# renglones-parejos: its rows about as long as each other, never a full row over a single word.
	words.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	words.custom_minimum_size.x = Letra.label_px(words.text, caption_text_px())
	words.size.x = words.custom_minimum_size.x
	_scene_lines.add_child(line)
	while _scene_lines.get_child_count() > CAPTION_LINES:
		_scene_lines.get_child(0).free()
	_caption_feed.write()


## renglones-parejos: how wide a line of the caption may be: the caption without its edges.
func caption_text_px() -> float:
	var margin := caption.get_child(0) as MarginContainer
	return CAPTION_PX[Letra.size] - caption.get_theme_stylebox(&"panel").get_minimum_size().x \
			- margin.get_theme_constant(&"margin_left") - margin.get_theme_constant(&"margin_right")


# las-estampas: the scene is read: the caption goes, the libreta comes and the shade comes down.
func _close_scene() -> void:
	HudGhost.leave(caption, Vector2.DOWN, true)
	caption.visible = false
	_book.visible = true
	HudPop.play(_book, HudPop.SLIDE, Vector2.DOWN)
	_shade_from = shade.color.a
	_shade_t = 0.0


func _step_shade(seconds: float) -> void:
	if _shade_t >= SHADE_S:
		return
	_shade_t = minf(_shade_t + seconds, SHADE_S)
	# de-una-pantalla-a-otra: in the fade's own even steps.
	shade.color.a = lerpf(_shade_from, SHADE_ALPHA, roundf(_shade_t / SHADE_S * ScreenFade.SHADE_STEPS) / ScreenFade.SHADE_STEPS)


func _label(text: String) -> Label:
	var label := Label.new()
	label.theme_type_variation = TEXT_VARIATION
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = text
	Letra.dress(label)
	# Its width before it is laid out, so its height is right as soon as it is written.
	label.size.x = LEAF_PX
	return label


func _finish() -> void:
	if not _playing:
		return
	_playing = false
	finished.emit()
