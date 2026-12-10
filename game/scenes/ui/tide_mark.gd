class_name TideMark
extends Control
## The tide mark beside the clock row (mareas, ui-shell "Tide mark"): in the gap left of the clock
## window, a small column of water with a wave on it, low or high as the tide stands, an arrow for
## the way it turns next (up: the flood is coming; down: the ebb) and three pips that go out as the
## turn comes; the arrow and pips turn orange inside the tide's warning time. It reads the island's
## TideKeeper on this peer and shows nothing where there is no tide (a crossing). Drawing only.

const NAME: StringName = &"TideMark"
const MARK_SIZE: Vector2 = Vector2(13.0, 9.0)
## The gap between the mark and the window it stands beside.
const GAP_PX: float = 2.0
const PIPS: int = 3
const WATER: Color = Color("#5b6ee1")
const CREST: Color = Color("#5fcde4")
const SAND: Color = Color("#d9a066")
const BOX: Color = Color("#222034")
const PIP_OFF: Color = Color("#595652")

## What it shows now (tests read these).
var low: bool = false
var pips_lit: int = PIPS
var warning: bool = false


## Makes or finds the mark on `hud`, places it just left of `beside` and shows the tide of
## `session`'s island; hidden with no tide or while `beside` is hidden.
static func refresh_on(hud: Node, session: CoopSession, beside: Control) -> TideMark:
	if hud == null or not is_instance_valid(hud):
		return null
	var mark := hud.get_node_or_null(NodePath(NAME)) as TideMark
	if mark == null:
		mark = TideMark.new()
		mark.name = NAME
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mark.custom_minimum_size = MARK_SIZE
		mark.size = MARK_SIZE
		hud.add_child(mark)
	var keeper := TideKeeper.of(session) if session != null and is_instance_valid(session) else null
	var shown: bool = keeper != null and keeper.tuning != null and beside != null and is_instance_valid(beside) and beside.is_visible_in_tree()
	mark.visible = shown
	if not shown:
		return mark
	mark.global_position = (beside.global_position + Vector2(-MARK_SIZE.x - GAP_PX, floorf((beside.size.y - MARK_SIZE.y) / 2.0))).floor()
	mark.show_tide(keeper.low, Tide.stretch_fraction(keeper.tuning, keeper.time_s()), Tide.warn_step(keeper.tuning, keeper.time_s()) > 0)
	return mark


## Shows a tide that is `now_low`, `fraction` of the way to its turn.
func show_tide(now_low: bool, fraction: float, now_warning: bool) -> void:
	var lit: int = clampi(ceili((1.0 - fraction) * float(PIPS)), 1, PIPS)
	if now_low == low and lit == pips_lit and now_warning == warning:
		return
	low = now_low
	pips_lit = lit
	warning = now_warning
	queue_redraw()


func _draw() -> void:
	# A dark backing, so the mark reads over any ground.
	draw_rect(Rect2(-1.0, -1.0, MARK_SIZE.x + 2.0, MARK_SIZE.y + 2.0), BOX)
	# The water column: sand at the bottom at low tide, water to its level, a crest.
	var depth: float = 2.0 if low else 6.0
	if low:
		draw_rect(Rect2(0.0, 7.0, 7.0, 2.0), SAND)
	var top: float = (7.0 if low else 9.0) - depth
	draw_rect(Rect2(0.0, top, 7.0, depth), WATER)
	for x: int in 7:
		draw_rect(Rect2(float(x), top - (1.0 if x % 4 == 1 else 0.0), 1.0, 1.0), CREST)
	# The arrow: the way the tide turns next.
	var ink: Color = HudStyle.ORANGE if warning else HudStyle.CREAM
	for i: int in 3:
		var y: float = float(i) if low else (2.0 - float(i))
		draw_rect(Rect2(10.0 - float(i), y, 1.0 + 2.0 * float(i), 1.0), ink)
	# The pips: how much of this tide is left.
	for i: int in PIPS:
		draw_rect(Rect2(8.0 + float(i) * 2.0, 6.0, 1.0, 2.0), ink if i < pips_lit else PIP_OFF)
