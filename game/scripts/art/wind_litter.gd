class_name WindLitter
extends RefCounted
## el-tiempo-se-ve-venir: what a storm tears off the land and carries west over the view: a sea grape
## leaf, the dry sheath of a palm, a whole frond, tumbling in 4 frames. Each sets off from a cell where something
## grows (never from the sea or a deck), in the gusts, and flies till it leaves the view. Every place is a
## hash of its slot of time, never a roll. Drawing only.

const CELL_PX: int = 16
const FRAME_PX: int = 16
const FRAMES: int = 4
const KINDS: int = 3
const FPS: float = 10.0
## How far a piece dips and climbs as it flies, and how often.
const DIP_PX: float = 7.0
const DIP_S: float = 0.8
const SINK_PX_S: float = 14.0
## The gust it takes to tear one off, and how many cells it tries.
const GUST_FROM: float = 0.4
const TRIES: int = 10
## Ground with something on it to tear off.
const GROWS: Array[DataEnums.Terrain] = [
	DataEnums.Terrain.SCRUB, DataEnums.Terrain.HAMMOCK, DataEnums.Terrain.CASUARINA, DataEnums.Terrain.MANGROVE, DataEnums.Terrain.DUNE,
]

# Per piece: the slot it is in, and the corner of the cell it left, or INF when nothing was torn off.
var _slot: Dictionary[int, int] = {}
var _from: Dictionary[int, Vector2] = {}


## Draws up to `count` pieces over `view` on `on`: `time_s` is the overlay's clock, `day_s` the sky's,
## `ground` the terrain whose cells start at `origin`, `alpha` what the shelter leaves of them.
func draw(on: CanvasItem, view: Rect2, sheet: Texture2D, count: int, time_s: float, day_s: float, storm: StormRampTuning, ground: TerrainQuery, origin: Vector2, alpha: float) -> void:
	if sheet == null or ground == null:
		return
	for index: int in count:
		var piece: Array = piece_at(index, view, time_s, day_s, storm, ground, origin)
		if piece.is_empty():
			continue
		var source := Rect2(int(piece[1]) * FRAME_PX, int(piece[2]) * FRAME_PX, FRAME_PX, FRAME_PX)
		on.draw_texture_rect_region(sheet, Rect2(piece[0], Vector2(FRAME_PX, FRAME_PX)), source, Color(1.0, 1.0, 1.0, alpha))


## Piece `index` now: its top left corner (whole pixels), its frame and its kind, or nothing. It keeps
## the cell it left for its whole flight, wherever the view goes.
func piece_at(index: int, view: Rect2, time_s: float, day_s: float, storm: StormRampTuning, ground: TerrainQuery, origin: Vector2) -> Array:
	if storm == null or storm.litter_px_s <= 0.0 or not view.has_area():
		return []
	var flight_s: float = (view.size.x + FRAME_PX) / storm.litter_px_s
	var clock: float = time_s / flight_s + float(index) * 0.618
	var slot: int = floori(clock)
	var flown_s: float = (clock - float(slot)) * flight_s
	var mixed: int = TerrainArt.mix32(slot * 0x27d4eb2f + index * 0x165667b1 + 0x2f0b4a27)
	if _slot.get(index, -1) != slot:
		_slot[index] = slot
		_from[index] = _torn_from(mixed, view, day_s - flown_s, storm, ground, origin)
	var start: Vector2 = _from[index]
	if start == Vector2.INF:
		return []
	var dip: float = roundf(DIP_PX * sin(TAU * (flown_s / DIP_S + float(mixed % 7) / 7.0)))
	var at := Vector2(floorf(start.x - flown_s * storm.litter_px_s), floorf(start.y + flown_s * SINK_PX_S) + dip)
	return [at, posmod(floori(flown_s * FPS) + mixed, FRAMES), (mixed >> 18) % clampi(storm.litter_kinds, 1, KINDS)]


# The corner of the cell in `view` a piece is torn from: the first of its tries where something grows and a
# gust blows, or INF with none.
func _torn_from(mixed: int, view: Rect2, day_s: float, storm: StormRampTuning, ground: TerrainQuery, origin: Vector2) -> Vector2:
	var corner := Vector2i(((view.position - origin) / CELL_PX).floor())
	var size := Vector2i(maxi(ceili(view.size.x / CELL_PX), 1), maxi(ceili(view.size.y / CELL_PX), 1))
	for attempt: int in TRIES:
		var place: int = TerrainArt.mix32(mixed + attempt * 0x5bd1e995)
		var cell := corner + Vector2i(place % size.x, (place >> 9) % size.y)
		var start: Vector2 = origin + Vector2(cell * CELL_PX)
		if WindGust.share(day_s, start.x, storm.gust_period_s, storm.gust_px_s) >= GUST_FROM and GROWS.has(ground.terrain_at(cell)):
			return start
	return Vector2.INF
