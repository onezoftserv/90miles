class_name ManualPage
extends Interactable
## One loose page of the soaked manual (el-manual): a sheet of paper on the ground. Holding interact
## picks it up for the party; the island's ManualPuzzle counts it on the host. This node only
## reports the hold and draws itself (client-side drawing).

const PROMPT_ID: StringName = &"manual_page"
const PAPER: Color = Color("#eec39a")
const PAPER_EDGE: Color = Color("#8f563b")
const INK: Color = Color("#595652")
const STAIN: Color = Color("#5fcde4")

## Picked up, on this peer.
var found: bool = false:
	set(value):
		if value == found:
			return
		found = value
		enabled = not found
		visible = not found


func _init() -> void:
	prompt_id = PROMPT_ID
	z_index = -1
	# Below a pick-up, a drag handle or a revive at the same spot (the rank la-cruz gave its cross).
	priority = -1


func _draw() -> void:
	draw_rect(Rect2(-4.0, -5.0, 9.0, 11.0), PAPER_EDGE)
	draw_rect(Rect2(-3.0, -4.0, 7.0, 9.0), PAPER)
	draw_rect(Rect2(-2.0, -2.0, 5.0, 1.0), INK)
	draw_rect(Rect2(-2.0, 0.0, 4.0, 1.0), INK)
	draw_rect(Rect2(-2.0, 2.0, 5.0, 1.0), INK)
	draw_rect(Rect2(1.0, 2.0, 3.0, 3.0), Color(STAIN, 0.6))
