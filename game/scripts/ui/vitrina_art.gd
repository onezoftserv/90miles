class_name VitrinaArt
extends Resource
## la-vitrina: the pictures of what the Recuerdos page keeps, saved as res://resources/vitrina_art.tres and
## painted by tools/art/vitrina.py: every cay and every way off as a small picture, and the same not seen yet as
## a dark shape; a stamp for every ending; and what stands for a boost that is no item. A keepsake is its own
## item picture. A new cay, way off or ending is a new column on its sheet and its id at the end of the list
## here, with no script change; one with no picture yet shows the empty place. Drawing only.

const STANDARD_PATH: String = "res://resources/vitrina_art.tres"
## One picture on the sheets.
const CELL: Vector2 = Vector2(22.0, 16.0)
## How many sides the page has.
const SIDES: int = 3

## The sheets: a column each, in the order of their ids; on the first two, the second row is the ones not seen.
@export var cays: Texture2D = null
@export var ways: Texture2D = null
## The endings' stamps, and after the last one the empty place.
@export var endings: Texture2D = null
## A cay's id ("reef_traps", "reef_traps.hoyo"), a way off's profile count ("route_raft") and an ending's id.
@export var cay_ids: Array[StringName] = []
@export var way_ids: Array[StringName] = []
@export var ending_ids: Array[StringName] = []
## A boost's picture; one that starts the run with an item and is not here shows the item.
@export var boosts: Dictionary[StringName, Texture2D] = {}
## The buttons that turn the page, by the side they lead to (RecuerdosScreen.PageSide's order).
@export var sides: Array[Texture2D] = []


## The picture of `sight`, or its shape when it was not `seen`.
func of_sight(sight: Sight, seen: bool) -> Texture2D:
	var row: int = 0 if seen else 1
	if sight.family >= 0:
		return _cell(cays, cay_ids.find(cay_id(sight)), row)
	for key: String in sight.keys:
		if way_ids.has(StringName(key)):
			return _cell(ways, way_ids.find(StringName(key)), row)
	return empty()


## The stamp of ending `id`, or the empty place when it was not `read`.
func of_ending(id: StringName, read: bool) -> Texture2D:
	return _cell(endings, ending_ids.find(id), 0) if read else empty()


## What stands for `boost`: its own picture, or the item it starts a run with.
func of_boost(boost: StringName, tuning: PuntosTuning, catalog: ContentCatalog) -> Texture2D:
	if boosts.has(boost):
		return boosts[boost]
	var id: StringName = tuning.start_item.get(boost, &"")
	var item := catalog.get_entry(&"items", id) as ItemData if catalog != null and catalog.has_entry(&"items", id) else null
	return item.sprite if item != null else empty()


## The place of what is not there yet.
func empty() -> Texture2D:
	return _cell(endings, ending_ids.size(), 0, false)


## The name a cay goes by here: its island or chain, and its variant after a dot.
static func cay_id(sight: Sight) -> StringName:
	return sight.isle if sight.variant.is_empty() else StringName("%s%s%s" % [sight.isle, LoVisto.VARIANT_MARK, sight.variant])


func _cell(sheet: Texture2D, column: int, row: int, or_empty: bool = true) -> Texture2D:
	if column < 0 and or_empty:
		return empty()
	var made := AtlasTexture.new()
	made.atlas = sheet
	made.region = Rect2(Vector2(column, row) * CELL, CELL)
	return made


func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	for sheet: Array in [["cays", cays, cay_ids.size(), 2], ["ways", ways, way_ids.size(), 2], ["endings", endings, ending_ids.size() + 1, 1]]:
		var texture: Texture2D = sheet[1]
		if texture == null or texture.get_size() != CELL * Vector2(sheet[2], sheet[3]):
			found.append("the %s' sheet needs a column for each id" % sheet[0])
	if sides.size() != SIDES or sides.has(null):
		found.append("each side of the page needs a picture for its button")
	return found
