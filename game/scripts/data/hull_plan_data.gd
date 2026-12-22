class_name HullPlanData
extends DataPart
## el-casco-por-dentro (island-generation "The freighter's hull"): the deck plan of a ship run aground,
## drawn cell by cell, which a painter stamps onto the island it has painted (FreighterPainter). Its
## `rows` are read with these glyphs:
## - `.` is not the ship: the cell keeps the island's ground, whatever it is.
## - `#` is a bulkhead or the hull's side: it stops a step (Terrain.BULKHEAD).
## - `=` is a rotten deck plate (Terrain.ROTTEN_DECK); `?` is one on a draw of `rotten_chance`, else a
##   sound plate.
## - `~` is flooded: deep water.
## - any other glyph is the room it names in `rooms`: sound deck (Terrain.WRECK_INTERIOR), or, for a
##   room listed in `ground_rooms`, the reef that came up through the bottom (`ground_terrain`), which
##   must be land before the ship lies on it.
## Every place the game puts something at is a named cell of `spots`, in the plan's own columns and
## rows. The whole plan is data: another wreck is another file and no script.

const OUTSIDE: String = "."
const WALL: String = "#"
const ROTTEN: String = "="
const MAYBE_ROTTEN: String = "?"
const FLOODED: String = "~"
const NO_CELL: Vector2i = Vector2i(-1, -1)

## The plan, one string a row, all as long as the first.
@export var rows: PackedStringArray = PackedStringArray()
## Room glyph -> room id; pick-ups name a room by its id (SpawnEntryData.room).
@export var rooms: Dictionary[String, StringName] = {}
## Rooms whose floor is the island's own ground, not a deck.
@export var ground_rooms: Array[StringName] = []
## What the ground of those rooms is.
@export var ground_terrain: DataEnums.Terrain = DataEnums.Terrain.ROCK
## The chance that a `?` plate is rotten.
@export_range(0.0, 1.0) var rotten_chance: float = 0.5
## Name -> plan cell (column, row): `anchor` is where the ship's POI stands.
@export var spots: Dictionary[StringName, Vector2i] = {}
## Spot name -> what is written there (a scrawl on a bulkhead): a sign the island's text carries like
## any other. The sign's `glyph` is the writer's to give and stays empty here.
@export var signs: Dictionary[StringName, IslandSignData] = {}
## el-cofre-del-capitan: set piece id -> the spot it stands at aboard (the captain's chest in the cabin).
## Its own dice still say whether it stands (SetPieceSites.rolled), and no pick-up is laid on its cell.
@export var set_pieces: Dictionary[StringName, StringName] = {}
## el-ahogado: set pieces the sea left on the shore by her, not aboard (the drowned man): each lies on the
## free shore cell nearest her POI (SetPieceSites.ashore), if its own dice say it stands.
@export var shore_pieces: Array[StringName] = []


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {&"set_pieces": &"set_pieces", &"shore_pieces": &"set_pieces"}


func size() -> Vector2i:
	return Vector2i(rows[0].length() if not rows.is_empty() else 0, rows.size())


func has(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < size().x and cell.y < size().y


## The glyph of plan cell `cell`; OUTSIDE off the plan.
func glyph_at(cell: Vector2i) -> String:
	return rows[cell.y][cell.x] if has(cell) else OUTSIDE


## The room of plan cell `cell` (empty for a wall, water, a rotten plate or a cell off the ship).
func room_at(cell: Vector2i) -> StringName:
	return rooms.get(glyph_at(cell), &"")


## Every plan cell of `room`, in reading order.
func cells_of(room: StringName) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for y: int in rows.size():
		for x: int in rows[y].length():
			if room_at(Vector2i(x, y)) == room:
				found.append(Vector2i(x, y))
	return found


## The plan cell of the spot `spot`, or NO_CELL.
func spot(spot_name: StringName) -> Vector2i:
	return spots.get(spot_name, NO_CELL)


## The island cell of `spot_name` on a ship whose POI stands at `anchor`; NO_CELL without the spot.
func spot_on(spot_name: StringName, anchor: Vector2i) -> Vector2i:
	if spot(spot_name) == NO_CELL or spot(&"anchor") == NO_CELL:
		return NO_CELL
	return anchor - spot(&"anchor") + spot(spot_name)


## The room of the island's `cell` on a ship whose anchor lies at `at`; empty off the ship and in no room.
func room_on(cell: Vector2i, at: Vector2i) -> StringName:
	return room_at(cell - origin_from(at))


## The island cell of the plan's first cell on a ship whose POI stands at `anchor`.
func origin_from(anchor: Vector2i) -> Vector2i:
	return anchor - spot(&"anchor")


## The island cell of each set piece aboard a ship whose POI stands at `anchor`, by set piece id.
func set_piece_cells(anchor: Vector2i) -> Dictionary[StringName, Vector2i]:
	var cells: Dictionary[StringName, Vector2i] = {}
	for piece_id: StringName in set_pieces:
		var cell: Vector2i = spot_on(set_pieces[piece_id], anchor)
		if cell != NO_CELL:
			cells[piece_id] = cell
	return cells


## What is wrong with the plan, one line each; empty when it can be stamped.
func problems() -> PackedStringArray:
	var found := PackedStringArray()
	if rows.is_empty():
		found.append("the plan has no rows")
		return found
	for y: int in rows.size():
		if rows[y].length() != rows[0].length():
			found.append("row %d is %d cells long, not %d" % [y, rows[y].length(), rows[0].length()])
		for x: int in rows[y].length():
			var glyph: String = rows[y][x]
			if not [OUTSIDE, WALL, ROTTEN, MAYBE_ROTTEN, FLOODED].has(glyph) and not rooms.has(glyph):
				found.append("'%s' at %d,%d is no room" % [glyph, x, y])
	for room: StringName in ground_rooms:
		if not rooms.values().has(room):
			found.append("ground room %s is no room" % room)
	if spot(&"anchor") == NO_CELL:
		found.append("the plan has no anchor")
	for spot_name: StringName in spots:
		if glyph_at(spots[spot_name]) == OUTSIDE:
			found.append("spot %s is not on the ship" % spot_name)
	for spot_name: StringName in signs:
		if spot(spot_name) == NO_CELL:
			found.append("the sign at %s has no spot" % spot_name)
	for piece_id: StringName in set_pieces:
		if room_at(spot(set_pieces[piece_id])).is_empty():
			found.append("set piece %s stands in no room" % piece_id)
	return found
