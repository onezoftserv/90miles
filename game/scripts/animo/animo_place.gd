class_name AnimoPlace
extends IslandSign
## A place that lifts or sinks Ánimo (animo-auras, la-cruz): a set piece with an aura (the
## Virgencita in her niche of stones, a wrecked raft with an empty life vest), or a cross. It is a
## flavour sign, so looking at it opens its line on the reader's own HUD and changes nothing; it
## also joins the `animo_auras` group with the aura `animo_aura_id` names, which the host's meters
## read (AnimoAuras). AnimoPlaces puts it in the session at the same path on every peer. A cross is
## drawn with the kit's crossed sticks (its sign look); a set piece from its own frames
## (art-objetos). Drawing is client-side and never changes the simulation.

## The set pieces with a look of their own; any other id draws a cairn of stones.
const SHAPE_SHRINE: StringName = &"virgen_del_cayo"
const SHAPE_WRECK: StringName = &"balsa_rota"
## art-objetos: the set pieces' looks (`shrine`, `wreck`, `stones`), and the flower a tended place
## gets (`flower`), drawn over the piece.
const ART: SpriteFrames = preload("res://assets/art/structures/animo_places_frames.tres")
const ART_FOOT_PX: float = 4.0
const FLOWER: StringName = &"flower"
const SEE_THROUGH_PATH: String = "res://scenes/art/see_through.gd"

## The aura it carries now (a row of animo_auras.tres); empty carries none.
var animo_aura_id: StringName = &""
## What it is: a set piece's id, or empty for a cross.
var piece_id: StringName = &""
## la-cruz: the libreta pool a reader's visit writes from, and the key that makes it once a run;
## empty writes nothing.
var visit_pool: StringName = &""
var visit_key: StringName = &""
## la-cruz: the cross a run before left, from this peer's host's profile.
var remembered: bool = false
## cada-uno-en-su-lao: the place is a POI the island draws already (the reef's empty raft): nothing is
## drawn for it here but the flower of a rite.
var drawn_by_poi: bool = false:
	set(value):
		drawn_by_poi = value
		queue_redraw()
## luto: a rite was held here (a memorial): a flower lies on it from then on.
var tended: bool = false:
	set(value):
		if value == tended:
			return
		tended = value
		queue_redraw()


func _ready() -> void:
	super._ready()
	add_to_group(AnimoAuras.GROUP)
	# A set piece is drawn here from its frames; a cross keeps the sign's own look.
	var sign_look := get_node_or_null(NodePath(StructureLook.NODE_NAME)) as CanvasItem
	if sign_look != null:
		sign_look.visible = piece_id.is_empty()
	queue_redraw()
	# los-trastos-del-monte: tall enough to hide a person, it opens round whoever stands behind it. Loaded and
	# not named: SeeThrough knows the players, whose scripts reach this one.
	(load(SEE_THROUGH_PATH) as GDScript).call(&"over", self)


## Where the set piece is drawn round it (SeeThrough.PICTURE); empty for a cross, a sign like any other.
func picture_rect() -> Rect2:
	return PropLook.rect_of(ART, piece_look(), ART_FOOT_PX) if drawn_from_shapes() and not drawn_by_poi else Rect2()


## Whether it draws itself (a set piece) and not as a sign.
func drawn_from_shapes() -> bool:
	return not piece_id.is_empty()


func _draw() -> void:
	if piece_id.is_empty():
		return
	if not drawn_by_poi:
		PropLook.draw(self, ART, piece_look(), ART_FOOT_PX)
	if tended:
		PropLook.draw(self, ART, FLOWER, ART_FOOT_PX)


## art-objetos: the set piece's look: the Virgencita's niche, the wrecked raft, else the cairn.
func piece_look() -> StringName:
	match piece_id:
		SHAPE_SHRINE:
			return &"shrine"
		SHAPE_WRECK:
			return &"wreck"
	return &"stones"
