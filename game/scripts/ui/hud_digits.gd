class_name HudDigits
extends Control
## Small 3x5 digits from the kit's atlas (inventory-hud "Slot contents"; hud-window-kit design D6):
## a slot's count bottom-right and its key top-left, each glyph in a baked 1 px dark outline, at a
## 4 px pitch so neighbouring outlines overlap. DCSS draws its quantities the same way, from digit
## tiles rather than a font (`GridRegion::draw_number`). The node covers its slot; `anchor` is where
## the glyphs sit in it: the first glyph's top-left pixel, or with `right_aligned` the pixel just
## right of the last glyph's right column.
## que-se-vea-de-lejos: with large letters (Letra) a slot's count is drawn twice as large, up and to the left from where
## its last pixel is.

## The atlas, named by the theme (`HudDigits/icons/atlas`) so the art rules find it in use.
const ATLAS_PATH: String = "res://assets/art/ui/digits_3x5.png"
## The atlas's glyph order: one 5x7 cell each, a 3x5 glyph at (1,1) inside its outline.
const GLYPHS: String = "0123456789-="
const CELL: Vector2 = Vector2(5.0, 7.0)
const GLYPH: Vector2 = Vector2(3.0, 5.0)
const PITCH: float = 4.0

## The atlas rows: the cream digits, and the orange ones for a tool's last use.
enum Tone { CREAM, ORANGE }

var text: String = ""
var tone: Tone = Tone.CREAM
var right_aligned: bool = false
## Whether large letters make it larger: a slot's count, and not its key, which is on the keyboard already.
var grows: bool = false
var anchor: Vector2 = Vector2.ZERO
# How many times its size a glyph was drawn at last.
var _drawn_at: float = 1.0


## Whether every character of `value` has a glyph in the atlas.
static func can_show(value: String) -> bool:
	for i: int in value.length():
		if not GLYPHS.contains(value[i]):
			return false
	return true


## How many times its size in the atlas a glyph is drawn now.
func drawn_at() -> float:
	return 2.0 if grows and Letra.is_large() else 1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Shows `value` (only atlas characters; anything else shows nothing) in `shown_tone`.
func show_text(value: String, shown_tone: Tone = Tone.CREAM) -> void:
	var next: String = value if can_show(value) else ""
	if next == text and shown_tone == tone and _drawn_at == drawn_at():
		return
	text = next
	tone = shown_tone
	queue_redraw()


## Each glyph's box in this node, left to right, drawn `by` times its 3x5.
func glyph_rects(by: float = drawn_at()) -> Array[Rect2]:
	var rects: Array[Rect2] = []
	var count: int = text.length()
	for i: int in count:
		var at := Vector2(anchor.x + i * PITCH * by, anchor.y)
		if right_aligned:
			at = Vector2(anchor.x - GLYPH.x * by - (count - 1 - i) * PITCH * by, anchor.y + GLYPH.y - GLYPH.y * by)
		rects.append(Rect2(at, GLYPH * by))
	return rects


## Where the glyph of character `i`, in its outline, is in the atlas.
func source(i: int) -> Rect2:
	return Rect2(Vector2(GLYPHS.find(text[i]) * CELL.x, int(tone) * CELL.y), CELL)


## The digit atlas, from the theme.
func atlas() -> Texture2D:
	return get_theme_icon(&"atlas", &"HudDigits")


func _draw() -> void:
	var rects := glyph_rects()
	_drawn_at = drawn_at()
	for i: int in rects.size():
		draw_texture_rect_region(atlas(), Rect2(rects[i].position - Vector2.ONE * _drawn_at, CELL * _drawn_at), source(i))
