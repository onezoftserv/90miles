class_name RumboPost
extends Interactable
## los-rumbos: the arrow post beside the raft site of an island with a fork ahead (endings-progression
## "Run structure"). Any player holds interact at it to turn the party's heading to the next island
## the fork offers; the host turns it (IslandTravel.turn_heading) and every peer hears it. Its prompt
## names the island the party heads for now; once a crossing has left the island the heading holds
## and the post can no longer be turned. Its keeper (RumboKeeper) puts it in the session at the same
## path on every peer and keeps its look; this node reports the hold and draws itself (drawing only).

const NODE_NAME: StringName = &"RumboPost"
const PROMPT_ID: StringName = &"turn_heading"
## A short hold, so a passing press never turns the party by mistake.
const HOLD_S: float = 0.6
## art: the board pointing left or right (rumbo_post_frames.tres), its foot below the post's origin.
const ART: SpriteFrames = preload("res://assets/art/structures/rumbo_post_frames.tres")
const ART_FOOT_PX: float = 4.0
const LOOK_LEFT: StringName = &"left"
const LOOK_RIGHT: StringName = &"right"

## The island the party heads for now and how many the fork offers (this peer's copy).
var heading: StringName = &""
## The heading's place among the fork's offers: the board points left for the first, right for the
## second, and so on, so a turn always shows.
var heading_place: int = 0
## True once a crossing has left the island: the heading holds.
var locked: bool = false


func _init() -> void:
	name = NODE_NAME
	hold_time_s = HOLD_S
	prompt_id = PROMPT_ID
	# la-hoja-se-ve: a tree or a tall picture before it opens round it (SeeThrough.PLAIN_SIGHT).
	add_to_group(&"in_plain_sight")


## Every peer: the heading the post shows, its place among the offers and whether it holds.
func show_heading(island_id: StringName, place: int, holds: bool) -> void:
	heading = island_id
	heading_place = place
	locked = holds
	enabled = not holds
	queue_redraw()


## "(ahora: El cayo del faro)", the island the party heads for now ("[E] Cambiar el rumbo (ahora: …)").
func prompt_target(_by: Node, locale: String) -> String:
	var words: HudText = HudText.load_default()
	if heading.is_empty():
		return words.prompt_label(PROMPT_ID, locale)
	return words.line(&"rumbo_now", locale) % heading_name(heading, locale)


## seguir-la-aguja: what a heading is called in `locale`: the island's name, or "seguir la aguja" for
## the secret cay, whose name is never shown before the party lands on it.
static func heading_name(island_id: StringName, locale: String = Habla.locale) -> String:
	if island_id == SecretTuning.standard().cay_layout_id:
		return HudText.load_default().line(&"rumbo_needle", locale)
	return Journey.island_name(island_id, locale)


## The board's look: left for the first offer, right for the second, alternating past that.
func look() -> StringName:
	return LOOK_LEFT if heading_place % 2 == 0 else LOOK_RIGHT


func _draw() -> void:
	PropLook.draw(self, ART, look(), ART_FOOT_PX)


## Where its picture is round it, for a tall one before it to open there (SeeThrough.PICTURE).
func picture_rect() -> Rect2:
	return PropLook.rect_of(ART, look(), ART_FOOT_PX)
