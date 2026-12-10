class_name CaveCache
extends Interactable
## The find at the bottom of the cave's inner chamber (mareas "The low-tide chamber"): a crevice in
## the chamber floor that can be searched only while the tide is low and the floor is dry. Holding
## interact searches it, once; what it holds is laid beside it by the island's TideKeeper on the
## host. This node only reports the search and draws itself (client-side drawing).

const PROMPT_ID: StringName = &"cave_cache"
const CREVICE: Color = Color("#222034")
const RIM: Color = Color("#696a6a")
const GLINT: Color = Color("#fbf236")

## Searched, on this peer.
var opened: bool = false:
	set(value):
		if value == opened:
			return
		opened = value
		_refresh()
## Whether the chamber floor is dry (the tide is low), on this peer.
var dry: bool = false:
	set(value):
		if value == dry:
			return
		dry = value
		_refresh()


func _init() -> void:
	prompt_id = PROMPT_ID
	hides_contents = true
	enabled = false
	z_index = -1
	# Below a pick-up, a drag handle or a revive at the same spot (the rank la-cruz gave its cross).
	priority = -1


func _refresh() -> void:
	enabled = dry and not opened
	queue_redraw()


func _draw() -> void:
	if not dry:
		return
	draw_rect(Rect2(-5.0, -3.0, 10.0, 6.0), RIM)
	draw_rect(Rect2(-4.0, -2.0, 8.0, 4.0), CREVICE)
	if not opened:
		draw_rect(Rect2(-1.0, -1.0, 2.0, 1.0), GLINT)
