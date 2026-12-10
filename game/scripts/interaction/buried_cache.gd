class_name BuriedCache
extends Interactable
## A buried cache (tool-verbs, island-generation "Buried caches"): a patch of disturbed sand with
## two crossed sticks. Holding interact digs it up, once: with the shovel-oar in hand ("Cavar") in
## a moment, with anything else ("Escarbar") slowly and at a cost in energy. What it holds is laid
## beside it by the island's BuriedCaches on the host; this node only reports the dig and draws
## itself (client-side drawing: the mound, then the open hole).

const KIND: StringName = &"buried_cache"
const PROMPT_ID: StringName = &"dig_cache"
## Simple drawn shapes until it has art: turned sand, a darker rim, two sticks.
const SAND_TURNED: Color = Color("#d9a066")
const SAND_RIM: Color = Color("#8f563b")
const STICK: Color = Color("#663931")
const HOLE: Color = Color("#45283c")

## Dug up, on this peer.
var dug: bool = false:
	set(value):
		if value == dug:
			return
		dug = value
		enabled = not dug
		queue_redraw()


func _init() -> void:
	prompt_id = PROMPT_ID
	tool_kind = KIND
	hides_contents = true
	# Flat on the sand: under the players and the things that stand up.
	z_index = -1


func _draw() -> void:
	if dug:
		draw_rect(Rect2(-6.0, -3.0, 12.0, 7.0), SAND_RIM)
		draw_rect(Rect2(-5.0, -2.0, 10.0, 5.0), HOLE)
		draw_rect(Rect2(-8.0, 2.0, 4.0, 2.0), SAND_TURNED)
		draw_rect(Rect2(5.0, -4.0, 3.0, 2.0), SAND_TURNED)
		return
	draw_rect(Rect2(-6.0, -2.0, 12.0, 6.0), SAND_RIM)
	draw_rect(Rect2(-5.0, -3.0, 10.0, 6.0), SAND_TURNED)
	draw_rect(Rect2(-7.0, 1.0, 2.0, 1.0), SAND_RIM)
	draw_rect(Rect2(6.0, -1.0, 1.0, 1.0), SAND_RIM)
	draw_line(Vector2(-3.0, -3.0), Vector2(3.0, 3.0), STICK, 1.0)
	draw_line(Vector2(3.0, -3.0), Vector2(-3.0, 3.0), STICK, 1.0)
