class_name TouchBag
extends Control
## la-jaba-en-la-mano: the player's bag on a phone's glass. The strip of a run draws each slot 26 of the
## picture's pixels wide, 5 mm in the hand, with a picture of 3 mm in it. Here the same slots are as wide as
## the glass has room for, up to 36, in the same row at the foot, and what is in them is drawn as large as the
## row is high. A finger on the row picks the slot under it and may slide along to another; that slot stands
## up over the finger that covers it. Held still on one, its card shows until the finger lifts.
##
## The strip stays the one that knows: it is asked what each slot holds and told which one is picked
## (InventoryStrip.put_on_glass, select, card_on_glass). Rows and slots are in the picture's pixels, and the
## drawing at the screen's own. PhoneFrame brings the fingers; nothing here runs on a computer.

const TOP_PX: float = PhoneFit.BASE.y - InventoryStrip.BOTTOM_MARGIN - StripSlot.SIZE.y
## The row's foot is this near the picture's.
const FOOT_PX: float = 1.0
const TALL_PX: float = PhoneFit.BASE.y - TOP_PX - FOOT_PX
const GAP_PX: float = 2.0
## From one slot to the next: as much as there is room for. Every phone has more than the 28 of a computer; one
## with no bars, a camera hole at the thumb's side and the widest bag comes down to the least.
const PITCH_PX: float = 36.0
const LEAST_PITCH_PX: float = 24.0
## A finger this far over the row, or beside its ends, still means it; under it there is nothing else.
const SLACK_UP_PX: float = 4.0
const SLACK_SIDE_PX: float = 6.0
const UNDER_PX: float = 400.0
## This long on one slot shows its card.
const HOLD_S: float = 0.4
## Kept free round a slot's picture.
const ICON_EDGE_PX: float = 1.0
const ICON_PX: float = 16.0
## The slot that stands up over the finger, over the item's line even with large letters.
const RAISED: Vector2 = Vector2(46.0, 40.0)
const RAISED_FOOT_PX: float = TOP_PX - 20.0

## Set by PhoneFrame.
var fit: PhoneFit = PhoneFit.new(PhoneFit.BASE)
var shell: GameShell = null
## From where to where the row may go.
var room: Vector2 = Vector2(0.0, PhoneFit.BASE.x)
var _finger: int = -1
var _index: int = -1
var _held_s: float = 0.0
# telefono-humilde: the row as it was drawn last.
var _drawn: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS


func lay_out(to: PhoneFit, room_for_row: Vector2) -> void:
	fit = to
	room = room_for_row
	queue_redraw()


## Where `count` slots go between `within`'s ends: in the middle of the picture, or as near as they fit.
static func row_of(count: int, within: Vector2) -> Rect2:
	if count <= 0:
		return Rect2()
	var pitch: float = clampf(floorf((within.y - within.x + GAP_PX) / count), LEAST_PITCH_PX, PITCH_PX)
	var wide: float = count * pitch - GAP_PX
	var left: float = clampf(floorf((PhoneFit.BASE.x - wide) / 2.0), ceilf(within.x), maxf(ceilf(within.x), floorf(within.y - wide)))
	return Rect2(left, TOP_PX, wide, TALL_PX)


## The strip whose slots are here now, or null: outside a run, at sea, under a menu, with a gamepad or keys in
## hand, and while the run's picture is covered, the strip has them back.
func strip() -> InventoryStrip:
	if TouchNames.away or not is_instance_valid(shell) or not is_instance_valid(shell.hud) or shell.flow != GameShell.Flow.RUN:
		return null
	var found: InventoryStrip = shell.hud.strip
	if not is_instance_valid(found) or not is_instance_valid(found.body) or not found.is_visible_in_tree():
		return null
	return found if found.slot_count() > 0 and shell.hud.input_open() and not shell.load_wait.is_up() else null


## One slot in the picture's pixels.
func slot_rect(index: int, count: int) -> Rect2:
	var row: Rect2 = row_of(count, room)
	var pitch: float = (row.size.x + GAP_PX) / count
	return Rect2(row.position.x + index * pitch, row.position.y, pitch - GAP_PX, row.size.y)


## Whether a finger at `at` (the picture's pixels) means the bag.
func takes(at: Vector2) -> bool:
	var found := strip()
	if found == null or not found.accepts_input():
		return false
	return row_of(found.slot_count(), room).grow_individual(SLACK_SIDE_PX, SLACK_UP_PX, SLACK_SIDE_PX, UNDER_PX).has_point(at)


## A finger lands at `at`. True when the bag takes it.
func press(finger: int, at: Vector2) -> bool:
	if _finger >= 0 or not takes(at):
		return false
	_finger = finger
	_index = -1
	_pick(at)
	return true


## The finger moved. True while it is the bag's: it goes along the row however high it strays.
func drag(finger: int, at: Vector2) -> bool:
	if finger != _finger or _finger < 0:
		return false
	_pick(at)
	return true


func release(finger: int) -> bool:
	if finger != _finger or _finger < 0:
		return false
	let_go()
	return true


## No finger is on it any more; the slot stays picked.
func let_go() -> void:
	_finger = -1
	_index = -1
	_held_s = 0.0
	var found := _any_strip()
	if found != null:
		found.card_on_glass = false


## The slot under the finger now, or -1.
func under_finger() -> int:
	return _index


func _any_strip() -> InventoryStrip:
	return shell.hud.strip if is_instance_valid(shell) and is_instance_valid(shell.hud) and is_instance_valid(shell.hud.strip) else null


func _pick(at: Vector2) -> void:
	var found := strip()
	if found == null or not found.accepts_input():
		return
	var count: int = found.slot_count()
	var first: Rect2 = slot_rect(0, count)
	var index: int = clampi(floori((at.x - first.position.x + GAP_PX / 2.0) / (first.size.x + GAP_PX)), 0, count - 1)
	if index == _index:
		return
	_index = index
	_held_s = 0.0
	found.select(index)


func _process(delta: float) -> void:
	var known := _any_strip()
	var found := strip()
	if known != null:
		known.put_on_glass(row_of(known.slot_count(), room) if found != null else Rect2(), room.y)
	if _finger >= 0:
		if found == null:
			let_go()
		else:
			_held_s += delta
			found.card_on_glass = found.card_on_glass or _held_s >= HOLD_S
	modulate.a = _seen()
	var now: Array = _to_draw(found)
	if now != _drawn:
		_drawn = now
		queue_redraw()


# It goes out with the picture it stands on, and comes up with a run's first one, not over the dark before it.
func _seen() -> float:
	if not is_instance_valid(shell) or not is_instance_valid(shell.fade):
		return 1.0
	return 0.0 if shell.fade.opening and shell.fade.is_dark() else 1.0 - shell.fade.alpha


# --- drawing ----------------------------------------------------------------------------------------

# telefono-humilde: all that _draw reads and that changes with no `lay_out`.
func _to_draw(found: InventoryStrip) -> Array:
	if found == null:
		return []
	var now: Array = [_index, found.card_shown()]
	for index: int in found.slot_count():
		now.append(found.slot_view(index).looks())
		now.append(HudPop.offset_of(found.slot_view(index).icon))
	return now


func _draw() -> void:
	var found := strip()
	if found == null:
		return
	var count: int = found.slot_count()
	for index: int in count:
		_draw_slot(found.slot_view(index), slot_rect(index, count))
	if _index >= 0 and _index < count and not found.card_shown():
		var from: Rect2 = slot_rect(_index, count)
		var left: float = clampf(from.get_center().x - RAISED.x / 2.0, 0.0, PhoneFit.BASE.x - RAISED.x)
		_draw_slot(found.slot_view(_index), Rect2(Vector2(left, RAISED_FOOT_PX - RAISED.y).round(), RAISED))
	draw_set_transform(Vector2.ZERO)


# What `view` says, in `rect`. The well keeps the picture's own pixels; what is in it has larger ones, a whole
# number of the screen's each.
func _draw_slot(view: StripSlot, rect: Rect2) -> void:
	var px: float = fit.scale
	var from: Vector2 = (fit.picture().position + rect.position * px).round()
	draw_set_transform(from, 0.0, Vector2(px, px))
	draw_style_box(get_theme_stylebox(&"panel", view.theme_type_variation), Rect2(Vector2.ZERO, rect.size))
	var dot: float = maxf(1.0, floorf((minf(rect.size.x, rect.size.y) - 2.0 * ICON_EDGE_PX) * px / ICON_PX))
	var wide: Vector2 = rect.size * px / dot
	draw_set_transform(from, 0.0, Vector2(dot, dot))
	if view.icon.visible and view.icon.texture != null:
		var size_px: Vector2 = view.icon.texture.get_size()
		# On a whole pixel of the screen, or its columns would not all be as wide.
		var at: Vector2 = ((wide - size_px) / 2.0 * dot).round() / dot
		# la-pantalla-responde: it shakes when it says no and dips when one is used, as the strip's own would.
		var moved: Vector2 = HudPop.offset_of(view.icon) - Vector2(0.0, view.hop_px())
		draw_texture_rect(view.icon.texture, Rect2(at + moved, size_px), false, view.icon.modulate)
	elif not view.name_label.text.is_empty():
		_draw_letters(view.name_label.text, wide, view.name_label.modulate)
	view.draw_marks_on(self, wide)
	_draw_count(view, from, rect.size * px, maxf(px, dot - 1.0))
	draw_set_transform(from, 0.0, Vector2(dot, dot))
	if view.ring > 0.0:
		var start: float = -PI / 2.0
		draw_arc(wide / 2.0, minf(wide.x, wide.y) / 2.0 - 1.0, start, start + TAU * view.ring, StripSlot.RING_POINTS, StripSlot.RING_COLOR, StripSlot.RING_WIDTH)


func _draw_letters(letters: String, wide: Vector2, tone: Color) -> void:
	var font: Font = HudStyle.FONT
	var tall: int = HudStyle.FONT_PX
	draw_string(font, Vector2(0.0, floorf((wide.y + font.get_ascent(tall)) / 2.0)), letters, HORIZONTAL_ALIGNMENT_CENTER, wide.x, tall, Color(HudStyle.CREAM, tone.a))


# In the corner, a little smaller than the picture it stands on, which a tool's uses would half cover.
func _draw_count(view: StripSlot, from: Vector2, size_px: Vector2, dot: float) -> void:
	var digits: HudDigits = view.count_digits
	var corner: Vector2 = from + size_px - Vector2(2.0, 2.0) * dot
	draw_set_transform(corner - (digits.anchor + Vector2(0.0, HudDigits.GLYPH.y)) * dot, 0.0, Vector2(dot, dot))
	# The bag under a thumb is drawn larger by itself, whatever the letters.
	var rects: Array[Rect2] = digits.glyph_rects(1.0)
	for index: int in rects.size():
		draw_texture_rect_region(digits.atlas(), Rect2(rects[index].position - Vector2.ONE, HudDigits.CELL), digits.source(index), digits.modulate)
