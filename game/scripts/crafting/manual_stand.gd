class_name ManualStand
extends Interactable
## Where the soaked manual is put together (el-manual): its covers under a stone on a flat rock.
## While pages are missing the prompt only looks at it and counts them; with every page found,
## holding interact puts it together, once. The island's ManualPuzzle does the rest on the host;
## this node reports the hold and draws itself (client-side drawing).

const PROMPT_ID: StringName = &"manual_stand"
const PROMPT_SHORT_ID: StringName = &"manual_stand_short"
const STONE: Color = Color("#847e87")
const STONE_DARK: Color = Color("#595652")
const COVER: Color = Color("#663931")
const PAPER: Color = Color("#eec39a")
const STRAP: Color = Color("#df7126")

## Pages found and pages there are, and whether it has been put together, on this peer.
var found: int = 0
var pages: int = 0
var done: bool = false


func _init() -> void:
	prompt_id = PROMPT_ID
	z_index = -1
	# Below a pick-up, a drag handle or a revive at the same spot (the rank la-cruz gave its cross).
	priority = -1


## Every peer: what the party has found so far.
func show_state(now_found: int, of_pages: int, now_done: bool) -> void:
	found = now_found
	pages = of_pages
	done = now_done
	enabled = not done
	queue_redraw()


func is_ready() -> bool:
	return not done and pages > 0 and found >= pages


## A look while pages are missing is instant; putting it together is a hold.
func hold_time_for(by: Node) -> float:
	return super.hold_time_for(by) if is_ready() else 0.0


func prompt_id_for(_by: Node) -> StringName:
	return PROMPT_ID if is_ready() else PROMPT_SHORT_ID


## "el manual (2/3)".
func prompt_target(_by: Node, locale: String) -> String:
	return "%s (%d/%d)" % [HudText.load_default().prompt_label(PROMPT_ID, locale), found, pages]


func _draw() -> void:
	draw_rect(Rect2(-7.0, -2.0, 14.0, 6.0), STONE_DARK)
	draw_rect(Rect2(-6.0, -3.0, 12.0, 6.0), STONE)
	draw_rect(Rect2(-4.0, -4.0, 8.0, 5.0), COVER)
	for i: int in mini(found, 3):
		draw_rect(Rect2(-3.0, -3.0 + float(i), 6.0, 1.0), PAPER)
	if done:
		draw_rect(Rect2(-1.0, -4.0, 2.0, 5.0), STRAP)
