class_name RitePoint
extends Interactable
## luto (survival-meters "The rite"): where the rite is held. One stands on the shore of each
## island from the second on (a few wild flowers by the waterline) and one beside a memorial set
## piece. Holding interact there plants a cross of driftwood when the player carries the wood, or
## casts a flower to the sea when they do not. It only reports the hold; AnimoPlaces, on the host,
## decides who may hold it and what it lifts. On the shore it is offered only to a player who
## carries a death from an earlier island; beside a memorial, once, to anyone.

const PROMPT_CROSS: StringName = &"rite_cross"
const PROMPT_FLOWER: StringName = &"rite_flower"
const PETAL: Color = Color("#d95763")
const PETAL_PALE: Color = Color("#eec39a")
const HEART: Color = Color("#fbf236")
const LEAF: Color = Color("#6abe30")
const LEAF_DARK: Color = Color("#37946e")

## Its number among the island's rite points, the same on every peer.
var index: int = 0
## The island's keeper, which answers who may hold the rite here and how.
var keeper: AnimoPlaces = null
## The memorial it stands beside, or null on the shore.
var memorial: AnimoPlace = null
## A rite was held here.
var held: bool = false
## A cross was planted here: the next rite here is a flower.
var cross_planted: bool = false
## Flowers cast from here, drawn on the sand by the water (never shown as a number).
var flowers: int = 0:
	set(value):
		flowers = value
		queue_redraw()


func _init() -> void:
	prompt_id = PROMPT_FLOWER
	hides_contents = true
	# Flat on the sand: under the players and the things that stand up.
	z_index = -1


func usable_by(by: Node) -> bool:
	return keeper != null and is_instance_valid(keeper) and keeper.can_hold_rite(by, self)


func prompt_id_for(by: Node) -> StringName:
	if keeper != null and is_instance_valid(keeper) and keeper.rite_form(by, self) == AnimoPlaces.Form.CROSS:
		return PROMPT_CROSS
	return PROMPT_FLOWER


func _draw() -> void:
	# Beside a memorial the place itself is the mark; the shore has its wild flowers.
	if memorial == null:
		draw_rect(Rect2(-6.0, 1.0, 1.0, 3.0), LEAF_DARK)
		draw_rect(Rect2(-7.0, -1.0, 3.0, 2.0), PETAL)
		draw_rect(Rect2(-6.0, -1.0, 1.0, 1.0), HEART)
		draw_rect(Rect2(4.0, 2.0, 1.0, 3.0), LEAF)
		draw_rect(Rect2(3.0, 0.0, 3.0, 2.0), PETAL_PALE)
		draw_rect(Rect2(4.0, 0.0, 1.0, 1.0), HEART)
		draw_rect(Rect2(-1.0, 4.0, 1.0, 2.0), LEAF)
	if flowers > 0:
		draw_rect(Rect2(0.0, -4.0, 3.0, 2.0), PETAL)
		draw_rect(Rect2(1.0, -4.0, 1.0, 1.0), HEART)
		draw_rect(Rect2(1.0, -2.0, 1.0, 2.0), LEAF_DARK)
