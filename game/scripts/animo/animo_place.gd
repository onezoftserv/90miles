class_name AnimoPlace
extends IslandSign
## A place that lifts or sinks Ánimo (animo-auras, la-cruz): a set piece with an aura (the
## Virgencita in her niche of stones, a wrecked raft with an empty life vest), or a cross. It is a
## flavour sign, so looking at it opens its line on the reader's own HUD and changes nothing; it
## also joins the `animo_auras` group with the aura `animo_aura_id` names, which the host's meters
## read (AnimoAuras). AnimoPlaces puts it in the session at the same path on every peer. A cross is
## drawn with the kit's crossed sticks (its sign look); a set piece from simple shapes until it
## has art. Drawing is client-side and never changes the simulation.

## Simple shapes by set piece id; any other id draws a small pile of stones.
const SHAPE_SHRINE: StringName = &"virgen_del_cayo"
const SHAPE_WRECK: StringName = &"balsa_rota"
const STONE: Color = Color("#847e87")
const STONE_DARK: Color = Color("#595652")
const ROBE: Color = Color("#5b6ee1")
const ROBE_LIGHT: Color = Color("#cbdbfc")
const SKIN: Color = Color("#d9a066")
const FLAME: Color = Color("#fbf236")
const PLANK: Color = Color("#8f563b")
const PLANK_DARK: Color = Color("#663931")
const TUBE: Color = Color("#222034")
const VEST: Color = Color("#df7126")
const VEST_STRAP: Color = Color("#eec39a")
const PETAL: Color = Color("#d95763")
const LEAF: Color = Color("#6abe30")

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
	# A set piece is drawn here from shapes; a cross keeps the sign's own look.
	var sign_look := get_node_or_null(NodePath(StructureLook.NODE_NAME)) as CanvasItem
	if sign_look != null:
		sign_look.visible = piece_id.is_empty()
	queue_redraw()


## Whether it is drawn from shapes (a set piece) and not as a sign.
func drawn_from_shapes() -> bool:
	return not piece_id.is_empty()


func _draw() -> void:
	if piece_id.is_empty():
		return
	match piece_id:
		SHAPE_SHRINE:
			_draw_shrine()
		SHAPE_WRECK:
			_draw_wreck()
		_:
			_draw_stones()
	if tended:
		_draw_flower(Vector2(6.0, 4.0))


# A niche of piled stones, a small figure in a blue mantle, a stub of candle.
func _draw_shrine() -> void:
	draw_rect(Rect2(-7.0, -12.0, 14.0, 14.0), STONE_DARK)
	draw_rect(Rect2(-6.0, -13.0, 12.0, 2.0), STONE)
	draw_rect(Rect2(-8.0, -2.0, 16.0, 4.0), STONE)
	draw_rect(Rect2(-4.0, -10.0, 8.0, 9.0), TUBE)
	draw_rect(Rect2(-2.0, -7.0, 4.0, 6.0), ROBE)
	draw_rect(Rect2(-1.0, -6.0, 2.0, 5.0), ROBE_LIGHT)
	draw_rect(Rect2(-1.0, -9.0, 2.0, 2.0), SKIN)
	draw_rect(Rect2(4.0, -3.0, 1.0, 2.0), ROBE_LIGHT)
	draw_rect(Rect2(4.0, -4.0, 1.0, 1.0), FLAME)


# Broken planks, a burst inner tube, and an empty life vest laid on the sand.
func _draw_wreck() -> void:
	draw_rect(Rect2(-12.0, -4.0, 16.0, 3.0), PLANK)
	draw_rect(Rect2(-10.0, -1.0, 12.0, 2.0), PLANK_DARK)
	draw_rect(Rect2(-13.0, 1.0, 9.0, 2.0), PLANK)
	draw_line(Vector2(-6.0, -7.0), Vector2(2.0, 3.0), PLANK_DARK, 2.0)
	draw_rect(Rect2(3.0, -7.0, 7.0, 3.0), TUBE)
	draw_rect(Rect2(5.0, -6.0, 3.0, 1.0), STONE_DARK)
	draw_rect(Rect2(5.0, 0.0, 3.0, 5.0), VEST)
	draw_rect(Rect2(9.0, 0.0, 3.0, 5.0), VEST)
	draw_rect(Rect2(8.0, 1.0, 1.0, 1.0), VEST_STRAP)
	draw_rect(Rect2(8.0, 3.0, 1.0, 1.0), VEST_STRAP)


func _draw_stones() -> void:
	draw_rect(Rect2(-6.0, -2.0, 12.0, 4.0), STONE_DARK)
	draw_rect(Rect2(-4.0, -5.0, 8.0, 3.0), STONE)
	draw_rect(Rect2(-2.0, -8.0, 4.0, 3.0), STONE_DARK)


func _draw_flower(at: Vector2) -> void:
	draw_rect(Rect2(at.x - 1.0, at.y, 1.0, 3.0), LEAF)
	draw_rect(Rect2(at.x - 2.0, at.y - 2.0, 3.0, 2.0), PETAL)
	draw_rect(Rect2(at.x - 1.0, at.y - 2.0, 1.0, 1.0), FLAME)
