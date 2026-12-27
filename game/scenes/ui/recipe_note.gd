class_name RecipeNote
extends Control
## la-ficha-del-banco (inventory-hud "The list says what a recipe is for"): the highlighted recipe's own
## words, in a window of their own at the crafting list's right, its foot level with the list's: over the
## ground below the player, who stands at the picture's centre. It grows upward with its rows and follows
## the size the words are read at. CraftList feeds it. Drawing only.

const PANEL_STYLE: StringName = &"HudPanel"
## This far from the list, at most this wide, and this far from the picture's right edge.
const GAP_PX: float = 2.0
const WIDTH_PX: float = 256.0
const EDGE_PX: float = 4.0
const VIEW_WIDTH_PX: float = 640.0
const PADDING: Vector2 = Vector2(4.0, 3.0)

## al-alcance-del-dedo: how far to the right it may reach; less where a button of a phone's glass stands
## (TouchControls).
static var right_px: float = VIEW_WIDTH_PX - EDGE_PX

var _panel: PanelContainer = PanelContainer.new()
var _rows: Array[Label] = []


func _init() -> void:
	name = "RecipeNote"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.name = "Panel"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.theme_type_variation = PANEL_STYLE
	add_child(_panel)


## The note's window for `rows` lines beside the list's window `list`, in the list's coordinates: as wide as it may
## be, or `words_px` for its words.
static func rect_for(rows: int, list: Rect2, words_px: float = INF) -> Rect2:
	var left: float = list.end.x + GAP_PX
	var tall: float = rows * Letra.list_row_px() + 2.0 * PADDING.y + Letra.tail_px()
	return Rect2(left, list.end.y - tall, minf(ceilf(words_px) + 2.0 * PADDING.x, minf(WIDTH_PX, right_px - left)), tall)


## `words` broken into the rows the note shows beside `list`.
static func rows_of(words: String, list: Rect2) -> PackedStringArray:
	return Letra.balance(words, rect_for(1, list).size.x - 2.0 * PADDING.x)


## Shows `words` beside the list's window `list`; none hides the note.
func show_words(words: String, list: Rect2) -> void:
	var said: PackedStringArray = rows_of(words, list)
	visible = not said.is_empty()
	var rect: Rect2 = rect_for(said.size(), list, Letra.widest_px(said))
	position = rect.position
	size = rect.size
	_panel.size = rect.size
	while _rows.size() < said.size():
		var label := Label.new()
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(label)
		_rows.append(label)
	for i: int in _rows.size():
		_rows[i].visible = i < said.size()
		if not _rows[i].visible:
			continue
		_rows[i].text = said[i]
		Letra.dress(_rows[i])
		_rows[i].size = Vector2(rect.size.x - 2.0 * PADDING.x, Letra.list_row_px())
		_rows[i].position = PADDING + Vector2(0.0, i * Letra.list_row_px())


## The rows on show.
func texts() -> PackedStringArray:
	var shown := PackedStringArray()
	for label: Label in _rows:
		if visible and label.visible:
			shown.append(label.text)
	return shown
