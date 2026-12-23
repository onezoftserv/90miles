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
	# la-hoja-se-ve: a tree or a tall picture before it opens round it (SeeThrough.PLAIN_SIGHT).
	add_to_group(&"in_plain_sight")


func _draw() -> void:
	PropLook.draw(self, ART, LOOK, ART_FOOT_PX)


## Where its picture is round it, for a tall one before it to open there (SeeThrough.PICTURE).
func picture_rect() -> Rect2:
	return PropLook.rect_of(ART, LOOK, ART_FOOT_PX)
