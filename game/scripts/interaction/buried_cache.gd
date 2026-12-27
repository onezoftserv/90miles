class_name BuriedCache
extends Interactable
## A buried cache (tool-verbs, island-generation "Buried caches"): a patch of disturbed sand with
## two crossed sticks. Holding interact digs it up, once: with the shovel-oar in hand ("Cavar") in
## a moment, with anything else ("Escarbar") slowly and at a cost in energy. What it holds is laid
## beside it by the island's BuriedCaches on the host; this node only reports the dig and draws
## itself (client-side drawing: the mound, then the open hole).

const KIND: StringName = &"buried_cache"
const PROMPT_ID: StringName = &"dig_cache"
## art-objetos: its look, `buried` (turned sand, two crossed sticks) or `dug` (the open hole).
const ART: SpriteFrames = preload("res://assets/art/decals/buried_cache_frames.tres")
const ART_FOOT_PX: float = 4.0

## Dug up, on this peer.
var dug: bool = false:
	set(value):
		if value == dug:
			return
		dug = value
		enabled = not dug and not covered
		queue_redraw()
## la-mar-se-lo-lleva: the sea stands over it now, on this peer: it is neither seen nor dug until the water leaves.
var covered: bool = false:
	set(value):
		if value == covered:
			return
		covered = value
		visible = not covered
		enabled = not dug and not covered


func _init() -> void:
	prompt_id = PROMPT_ID
	tool_kind = KIND
	hides_contents = true
	# Flat on the sand: under the players and the things that stand up.
	z_index = -1


## lo-que-cuesta: digging it up by hand tires, as far as `by` has strength for it; a tool does not.
func energy_for(by: Node) -> float:
	if tool_verb_for(by) != null:
		return 0.0
	var digger := by as PlayerBody
	return minf(BuriedCacheTable.standard().hand_energy, digger.meters.energy if digger != null else INF)


func _draw() -> void:
	PropLook.draw(self, ART, look(), ART_FOOT_PX)


## art-objetos: the turned mound with its crossed sticks, then the open hole once dug.
func look() -> StringName:
	return &"dug" if dug else &"buried"
