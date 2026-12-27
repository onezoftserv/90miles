class_name DecorArtData
extends Resource
## The decor looks, only in res://assets/art/structures/decor_art.tres (art-prop-polish D6;
## secret-cay "He left minutes ago"). DecorView draws each decor cell from the look of its decor id
## and terrain; an id with no look keeps its layout colour square, so a new kind stays a data edit.

const STANDARD_PATH: String = "res://assets/art/structures/decor_art.tres"

## a-la-vista: how far (tiles, Chebyshev) from the thing that carries its words a sign is laid (ParajeDresser).
const WORDS_WITHIN_TILES: int = 2
const NOWHERE: Vector2i = Vector2i(-1, -1)
## ultima-vuelta: a row and a pixel: who and what is on the row behind a bench or a board is drawn over it too.
const DEEP_PX: float = 17.0
## The bench's width, the wider of the two.
const WIDE_PX: float = 40.0

@export var looks: Array[DecorLook] = []

static var _standard: DecorArtData = null


static func standard() -> DecorArtData:
	if _standard == null:
		_standard = load(STANDARD_PATH) as DecorArtData
	return _standard


## The look of `decor_id` on `terrain`: the one for that terrain, else the one for any terrain, else
## null.
func look_for(decor_id: StringName, terrain: int) -> DecorLook:
	var any: DecorLook = null
	for look: DecorLook in looks:
		if look.decor_id != decor_id:
			continue
		if look.terrain == terrain:
			return look
		if look.terrain < 0 and any == null:
			any = look
	return any


## ultima-vuelta (art-pass "Nobody is lost behind the bench or a board"): how far behind its foot the bench or the
## plain board on `cell` is sorted: DEEP_PX, or 0 where scenery that stands on its row or the one behind would then
## be drawn over it.
func depth_at(built: IslandLayout, cell: Vector2i) -> float:
	for palm: Vector2i in built.palms:
		if cell.y - palm.y in [0, 1] and absi(palm.x - cell.x) <= 1:
			return 0.0
	for thing: Dictionary in built.decor:
		var at: Vector2i = thing["cell"]
		if not cell.y - at.y in [0, 1]:
			continue
		var look: DecorLook = look_for(thing["decor_id"], built.terrain.terrain_at(at))
		if look == null or not look.upright or look.depth > DEEP_PX:
			continue
		if absf(float((at.x - cell.x) * IslandLayout.TILE) + look.offset.x) < look.width_px() / 2.0 + WIDE_PX / 2.0:
			return 0.0
	return DEEP_PX


## a-la-vista (art-pass "Words written on a thing"): the cell of the thing that carries the words of `entry`, one
## of `built`'s signs: the nearest whose picture says so. NOWHERE for a sign with a look of its own, a POI's, or one
## with no such thing beside it. The island is not asked how its signs are drawn: what a run is dealt is rolled
## from the island's text, and a drawing may not move it.
func words_on(built: IslandLayout, entry: Dictionary) -> Vector2i:
	var data := entry["sign"] as IslandSignData
	var from: Vector2i = entry["cell"]
	var found: Vector2i = NOWHERE
	if not data.look.is_empty() or not data.poi_id.is_empty():
		return found
	for thing: Dictionary in built.decor:
		var cell: Vector2i = thing["cell"]
		if maxi(absi(cell.x - from.x), absi(cell.y - from.y)) > WORDS_WITHIN_TILES:
			continue
		var look: DecorLook = look_for(thing["decor_id"], built.terrain.terrain_at(cell))
		if look != null and look.carries_words and (found == NOWHERE or cell.distance_squared_to(from) < found.distance_squared_to(from)):
			found = cell
	return found
