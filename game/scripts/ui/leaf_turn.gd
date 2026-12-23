class_name LeafTurn
extends Control
## de-una-pantalla-a-otra (ui-shell "A leaf of the libreta turns"; design D13): a page of paper gives way to
## the next as a leaf does. The new page is all there from the first frame, for the eye, the focus and the
## clicks; over it lies a still of the old one, which the leaf's edge uncovers in STEPS even steps from right
## to left, or from left to right when it goes `back`. It takes no press, runs while the tree is paused and
## leaves nothing. Nothing on a display that draws nothing.
## Call `play` before the page changes: the still is of the last frame drawn.

const NODE_NAME: StringName = &"LeafTurn"
const STEPS: int = 6
const STEP_S: float = 0.05
## The leaf on its edge: how wide it is, its paper and its outline.
const LEAF_PX: float = 5.0

var _still: Texture2D = null
var _back: bool = false
var _inset_px: float = 0.0
var _age_s: float = 0.0
var _began: int = -1


## Turns the leaf of `sheet`, a control on show that no container places. `inset_px`: how much of its height,
## over and under, is cover and not paper.
static func play(sheet: Control, back: bool = false, inset_px: float = 0.0) -> LeafTurn:
	if sheet == null or not sheet.is_visible_in_tree() or DisplayServer.get_name() == "headless":
		return null
	var picture: ViewportTexture = sheet.get_viewport().get_texture()
	var still: Image = picture.get_image() if picture != null else null
	if still == null or still.is_empty():
		return null
	# The picture is as large as the window when the pixels are not drawn one to one (PixelFilter).
	var scaled: Vector2 = Vector2(still.get_size()) / sheet.get_viewport_rect().size
	var drawn: Rect2 = sheet.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, sheet.size)
	var part := Rect2i(Rect2(drawn.position * scaled, drawn.size * scaled)).intersection(Rect2i(Vector2i.ZERO, still.get_size()))
	if not part.has_area():
		return null
	return turn(sheet, ImageTexture.create_from_image(still.get_region(part)), back, inset_px)


## The same with a `still` of the old page at hand.
static func turn(sheet: Control, still: Texture2D, back: bool = false, inset_px: float = 0.0) -> LeafTurn:
	var parent: Node = sheet.get_parent()
	if still == null or parent == null or parent is Container:
		return null
	for child: Node in parent.get_children(true):
		if child is LeafTurn:
			child.queue_free()
	var leaf := LeafTurn.new()
	leaf.name = NODE_NAME
	leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	leaf.process_mode = Node.PROCESS_MODE_ALWAYS
	leaf._still = still
	leaf._back = back
	leaf._inset_px = inset_px
	leaf._began = Engine.get_process_frames()
	parent.add_child(leaf, false, Node.INTERNAL_MODE_BACK)
	leaf.position = sheet.position
	leaf.size = sheet.size
	return leaf


func _process(delta: float) -> void:
	if Engine.get_process_frames() != _began:
		step(delta)


## One frame of the turn.
func step(delta: float) -> void:
	var was: int = _step_now()
	_age_s += delta
	if _step_now() >= STEPS:
		queue_free()
		hide()
	elif _step_now() != was:
		queue_redraw()


## Where the leaf's edge is now, from the sheet's left: what is before it (after it, going back) is the old page.
func edge_px() -> float:
	var gone: float = roundf(size.x * float(_step_now() + 1) / float(STEPS + 1))
	return gone if _back else size.x - gone


func _step_now() -> int:
	return floori(_age_s / STEP_S + 0.01)


func _draw() -> void:
	var x: float = edge_px()
	var old := Rect2(x, 0.0, size.x - x, size.y) if _back else Rect2(0.0, 0.0, x, size.y)
	var scaled: Vector2 = _still.get_size() / size
	draw_texture_rect_region(_still, old, Rect2(old.position * scaled, old.size * scaled))
	var leaf := Rect2(x - LEAF_PX if _back else x, _inset_px, LEAF_PX, size.y - _inset_px * 2.0)
	draw_rect(leaf, HudStyle.OUTLINE)
	draw_rect(leaf.grow_individual(-1.0, 0.0, -1.0, 0.0), HudStyle.CREAM)
