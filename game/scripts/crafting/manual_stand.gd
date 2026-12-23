class_name ManualStand
extends Interactable
## Where the soaked manual is put together (el-manual): its covers under a stone on a flat rock.
## While pages are missing the prompt only looks at it and counts them; with every page found,
## holding interact puts it together, once. The island's ManualPuzzle does the rest on the host;
## this node reports the hold and draws itself (client-side drawing).

const PROMPT_ID: StringName = &"manual_stand"
const PROMPT_SHORT_ID: StringName = &"manual_stand_short"
## art-objetos: its look, `found_0` to `found_3`, then `done`.
const ART: SpriteFrames = preload("res://assets/art/structures/manual_stand_frames.tres")
const ART_FOOT_PX: float = 4.0

## Pages found and pages there are, and whether it has been put together, on this peer.
var found: int = 0
var pages: int = 0
var done: bool = false


func _init() -> void:
	prompt_id = PROMPT_ID
	z_index = -1
	# Below a pick-up, a drag handle or a revive at the same spot (the rank la-cruz gave its cross).
	priority = -1
	# la-hoja-se-ve: a tree or a tall picture before it opens round it (SeeThrough.PLAIN_SIGHT).
	add_to_group(&"in_plain_sight")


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
	PropLook.draw(self, ART, look(), ART_FOOT_PX)


## Where its picture is round it, for a tall one before it to open there (SeeThrough.PICTURE).
func picture_rect() -> Rect2:
	return PropLook.rect_of(ART, look(), ART_FOOT_PX)


## art-objetos: the covers on their rock with a page more under the stone for each one found (up
## to three drawn), then `done`, strapped together.
func look() -> StringName:
	if done:
		return &"done"
	return StringName("found_%d" % clampi(found, 0, 3))
