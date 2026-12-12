class_name CaveCache
extends Interactable
## The find at the bottom of the cave's inner chamber (mareas "The low-tide chamber"): a crevice in
## the chamber floor that can be searched only while the tide is low and the floor is dry. Holding
## interact searches it, once; what it holds is laid beside it by the island's TideKeeper on the
## host. This node only reports the search and draws itself (client-side drawing).

const PROMPT_ID: StringName = &"cave_cache"
## art-objetos: its look while the floor is dry, `closed` (a glint in the crevice) or `opened`.
const ART: SpriteFrames = preload("res://assets/art/structures/cave_cache_frames.tres")
const ART_FOOT_PX: float = 3.0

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
	PropLook.draw(self, ART, look(), ART_FOOT_PX)


## art-objetos: `opened` once searched, else `closed`.
func look() -> StringName:
	return &"opened" if opened else &"closed"
