class_name TideMark
extends Control
## The tide mark beside the clock row (mareas, ui-shell "Tide mark"; lo-que-viene): in the gap left of the
## clock window, a small window with a post painted in bands on the shore and the water at its foot or up
## it, as the tide stands; beside it an arrow for the way it turns next (up: the flood is coming; down: the
## ebb) and three pips that go out as the turn comes; the arrow and pips turn orange inside the tide's
## warning time. It reads the island's TideKeeper on this peer and shows nothing where there is no tide (a
## crossing). Drawing only.
## las-noventa-millas: on a flooding island (the final bar) the water climbs the post a step at a time over
## the sand, the arrow points up, the pips are the steps still to come and they turn orange in the
## warning time before each step; at the last step the sand is gone.

const NAME: StringName = &"TideMark"
## que-se-vea-de-lejos: as tall as the clock window beside it, for pips that count from the couch.
const MARK_SIZE: Vector2 = Vector2(27.0, 26.0)
## The gap between the mark and the window it stands beside.
const GAP_PX: float = 3.0
const PIPS: int = 3
## ni-el-agua: 3:1 from the orange too. They are too low to be hollow.
const PIP_OFF: Color = Color("#323c39")
## The theme's sheet: a row of cells, low tide first, the last with no sand left.
const SHEET: StringName = &"tide_mark"
const CELL: Vector2 = Vector2(14.0, 18.0)
const CELLS: int = 6
const CELL_AT: Vector2 = Vector2(3.0, 4.0)
## The cell of an ordinary high tide.
const HIGH_CELL: int = 3
## The arrow's middle and top, its rows, and the pips under it.
const ARROW_AT: Vector2 = Vector2(21.0, 4.0)
const ARROW_ROWS: Array[int] = [1, 3, 5, 7, 3, 3]
const PIP_SIZE: Vector2 = Vector2(7.0, 3.0)
const PIPS_TOP_PX: float = 12.0
const PIP_STEP_PX: float = 4.0
const FRAME: StringName = &"HudPanelThin"

## What it shows now (tests read these).
var low: bool = false
var pips_lit: int = PIPS
var warning: bool = false
## las-noventa-millas: whether it shows the last tide, and the steps the flood has taken.
var flooding: bool = false
var flood_step: int = 0
var flood_steps: int = 0


## Makes or finds the mark on `hud`, places it just left of `beside` and shows the tide of
## `session`'s island; hidden with no tide, while `beside` is hidden, and for a player who is `away` from the
## island (at sea its tide is no news).
static func refresh_on(hud: Node, session: CoopSession, beside: Control, away: bool = false) -> TideMark:
	if hud == null or not is_instance_valid(hud):
		return null
	var mark := hud.get_node_or_null(NodePath(NAME)) as TideMark
	if mark == null:
		mark = TideMark.new()
		mark.name = NAME
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mark.custom_minimum_size = MARK_SIZE
		mark.size = MARK_SIZE
		# What is drawn over the world keeps clear of it, as of the windows.
		mark.add_to_group(RunHud.AVOID_GROUP)
		hud.add_child(mark)
		# Beside the clock in the tree too, so a paper being read lies over it as it lies over the clock.
		if beside != null and is_instance_valid(beside) and beside.get_parent() == hud:
			hud.move_child(mark, beside.get_index() + 1)
	var keeper := TideKeeper.of(session) if session != null and is_instance_valid(session) else null
	var shown: bool = not away and keeper != null and keeper.tuning != null and beside != null and is_instance_valid(beside) and beside.is_visible_in_tree()
	mark.visible = shown
	if not shown:
		return mark
	mark.global_position = (beside.global_position + Vector2(-MARK_SIZE.x - GAP_PX, 0.0)).floor()
	# con-ojos-frescos: a paper that would cut it in two has it go whole.
	mark.visible = not hud.has_method(&"under_paper") or not hud.call(&"under_paper", Rect2(mark.global_position, MARK_SIZE))
	if keeper.bar_floods:
		mark.show_flood(keeper.bar_step, keeper.bar_steps(), keeper.bar_warning())
	else:
		mark.show_tide(keeper.low, Tide.stretch_fraction(keeper.tuning, keeper.time_s()), Tide.warn_step(keeper.tuning, keeper.time_s()) > 0)
	return mark


## Shows a tide that is `now_low`, `fraction` of the way to its turn.
func show_tide(now_low: bool, fraction: float, now_warning: bool) -> void:
	var lit: int = clampi(ceili((1.0 - fraction) * float(PIPS)), 1, PIPS)
	if not flooding and now_low == low and lit == pips_lit and now_warning == warning:
		return
	flooding = false
	low = now_low
	pips_lit = lit
	warning = now_warning
	queue_redraw()


## las-noventa-millas: shows the last tide at step `step` of `steps`, warning when the next is near.
func show_flood(step: int, steps: int, now_warning: bool) -> void:
	var lit: int = clampi(steps - step, 0, PIPS)
	if flooding and step == flood_step and lit == pips_lit and now_warning == warning:
		return
	flooding = true
	low = false
	flood_step = step
	flood_steps = steps
	pips_lit = lit
	warning = now_warning
	queue_redraw()


## The sheet's cell on show: the water's height now.
func cell() -> int:
	if flooding:
		return clampi(roundi(float(CELLS - 1) * float(flood_step) / maxf(float(flood_steps), 1.0)), 0, CELLS - 1)
	return 0 if low else HIGH_CELL


func _draw() -> void:
	draw_style_box(get_theme_stylebox(&"panel", FRAME), Rect2(Vector2.ZERO, MARK_SIZE))
	var sheet: Texture2D = get_theme_icon(SHEET, PatrolHorizon.ICON_TYPE)
	draw_texture_rect_region(sheet, Rect2(CELL_AT, CELL), Rect2(Vector2(CELL.x * cell(), 0.0), CELL))
	# The arrow: the way the tide turns next (the last tide only rises).
	var ink: Color = HudStyle.ORANGE if warning else HudStyle.CREAM
	var rising: bool = low or flooding
	for i: int in ARROW_ROWS.size():
		var wide: int = ARROW_ROWS[i] if rising else ARROW_ROWS[ARROW_ROWS.size() - 1 - i]
		draw_rect(Rect2(ARROW_AT.x - floorf(wide / 2.0), ARROW_AT.y + i, wide, 1.0), ink)
	# The pips, the last to go at the bottom: how much of this tide is left.
	for i: int in PIPS:
		var at := Vector2(ARROW_AT.x - floorf(PIP_SIZE.x / 2.0), PIPS_TOP_PX + PIP_STEP_PX * float(PIPS - 1 - i))
		draw_rect(Rect2(at, PIP_SIZE), ink if i < pips_lit else PIP_OFF)
