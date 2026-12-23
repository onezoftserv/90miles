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
## art-objetos: the shore's `wild` flowers, and the flower `laid` once one was cast from here.
const ART: SpriteFrames = preload("res://assets/art/structures/rite_flowers_frames.tres")
const ART_FOOT_PX: float = 6.0

## Its number among the island's rite points, the same on every peer.
var index: int = 0
## The island's keeper, which answers who may hold the rite here and how.
var keeper: AnimoPlaces = null
## The memorial it stands beside, or null on the shore.
var memorial: AnimoPlace = null:
	set(value):
		memorial = value
		_show_through()
## A rite was held here.
var held: bool = false
## A cross was planted here: the next rite here is a flower.
var cross_planted: bool = false
## Flowers cast from here, drawn on the sand by the water (never shown as a number).
var flowers: int = 0:
	set(value):
		flowers = value
		_show_through()
		queue_redraw()


func _init() -> void:
	prompt_id = PROMPT_FLOWER
	hides_contents = true
	# Flat on the sand: under the players and the things that stand up.
	z_index = -1
	_show_through()


func usable_by(by: Node) -> bool:
	return keeper != null and is_instance_valid(keeper) and keeper.can_hold_rite(by, self)


func prompt_id_for(by: Node) -> StringName:
	if keeper != null and is_instance_valid(keeper) and keeper.rite_form(by, self) == AnimoPlaces.Form.CROSS:
		return PROMPT_CROSS
	return PROMPT_FLOWER


func _draw() -> void:
	# Beside a memorial the place itself is the mark; the shore has its wild flowers.
	for frame: StringName in looks():
		PropLook.draw(self, ART, frame, ART_FOOT_PX)


## art-objetos: what is drawn here, in order: the shore's wild flowers (none beside a memorial),
## then the laid flower once any was cast.
func looks() -> Array[StringName]:
	var out: Array[StringName] = []
	if memorial == null:
		out.append(&"wild")
	if flowers > 0:
		out.append(&"laid")
	return out


## Where its picture is round it, for a tall one before it to open there (SeeThrough.PICTURE).
func picture_rect() -> Rect2:
	var around := Rect2()
	for frame: StringName in looks():
		var one: Rect2 = PropLook.rect_of(ART, frame, ART_FOOT_PX)
		around = around.merge(one) if around.has_area() else one
	return around


# la-hoja-se-ve: a tree or a tall picture before the flowers opens round them (SeeThrough.PLAIN_SIGHT); beside a
# memorial there is nothing of its own to show until one is cast.
func _show_through() -> void:
	if looks().is_empty():
		remove_from_group(&"in_plain_sight")
	else:
		add_to_group(&"in_plain_sight")
