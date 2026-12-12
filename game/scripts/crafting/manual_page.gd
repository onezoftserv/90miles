class_name ManualPage
extends Interactable
## One loose page of the soaked manual (el-manual): a sheet of paper on the ground. Holding interact
## picks it up for the party; the island's ManualPuzzle counts it on the host. This node only
## reports the hold and draws itself (client-side drawing).

const PROMPT_ID: StringName = &"manual_page"
## art-objetos: its look, a wet sheet with its ink run.
const ART: SpriteFrames = preload("res://assets/art/structures/manual_page_frames.tres")
const ART_FOOT_PX: float = 6.0
const LOOK: StringName = &"page"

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
	PropLook.draw(self, ART, LOOK, ART_FOOT_PX)
