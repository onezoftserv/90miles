class_name EndingArtData
extends Resource
## One ending's picture (las-estampas, endings-progression "The ending's picture"): a still estampa
## drawn behind the ending's scene, composed at the end of the run from this data and the run summary
## by EndingPicture. Its ground is a few rows of glyphs drawn in the game's own terrain art, its hour a
## tint, then props, a trail of footprints, lights, and where the people who made it stand. One file
## per ending in res://assets/art/endings/, named like its scene (`ending_todos.tres` ...). Drawing
## only: nothing here is read by the simulation.

const FOLDER: String = "res://assets/art/endings/"
## The picture's view in px; the card draws it at twice this, filling the 640x360 screen.
const VIEW: Vector2i = Vector2i(320, 180)

@export_group("Ground")
## One string per row of 16 px cells, all the same length; the top-left cell is at (0, 0).
@export var rows: PackedStringArray = PackedStringArray()
@export var terrain_glyphs: Dictionary[String, DataEnums.Terrain] = {}
## The hour: a modulate over the whole picture, sea and foam included.
@export var tint: Color = Color.WHITE

@export_group("Props")
@export var props: Array[EndingPropData] = []
## Bare footprints along these points (px), one every `trail_step_px`, the feet alternating.
@export var trail: PackedVector2Array = PackedVector2Array()
@export var trail_step_px: float = 7.0
## Small lamps at these points (px), drawn bright over the tint: a coast at night.
@export var lights: PackedVector2Array = PackedVector2Array()

@export_group("People")
## The feet of the middle of the party's first row (px).
@export var party_at: Vector2 = Vector2(100.0, 100.0)
## From one figure of a row to the next.
@export var party_step: Vector2 = Vector2(18.0, 0.0)
## Figures in a row before the next row starts.
@export var party_per_row: int = 4
## From one row to the next.
@export var party_row_step: Vector2 = Vector2(9.0, 14.0)
## The animation whose first frame every figure is drawn in (`idle_up`: their backs to us).
@export var pose: StringName = &"idle_down"
## Where the companion whose arrival picked this ending stands (El Niño's kid), and how; a negative
## x has no lead spot, and that companion stands with the others.
@export var lead_at: Vector2 = Vector2(-1.0, -1.0)
@export var lead_pose: StringName = &"idle_down"
## Coast guards standing over the party (Devuelto), drawn in the squad's first soldier look.
@export var guards: PackedVector2Array = PackedVector2Array()
@export var guard_pose: StringName = &"idle_down"

## los-que-se-quedan: the people whose place it is (NPC ids: Rosita on her porch), each drawn in their NPC
## look on the spot of the same number (px); one with no look or no spot is left out.
@export var hosts: Array[StringName] = []
@export var hosts_at: PackedVector2Array = PackedVector2Array()
@export var host_pose: StringName = &"idle_down"

@export_group("Chairs")
## One empty chair per loss, drawn with this texture; null draws none.
@export var chair: Texture2D = null
## The feet of the first chair, and from one chair to the next.
@export var chairs_at: Vector2 = Vector2.ZERO
@export var chairs_step: Vector2 = Vector2(14.0, 0.0)
## Where what was left on a chair sits, from the chair's feet (the icon's centre).
@export var chair_icon_offset: Vector2 = Vector2(0.0, -10.0)

@export_group("Album")
## las-estampas-guardadas: who stands with the player when the picture is looked at again on the "Finales"
## page (NPC ids), whose empty chairs stand by, and the route whose vessel lies behind them.
@export var album_party: Array[StringName] = []
@export var album_lost: Array[StringName] = []
@export var album_route: StringName = &"raft"


## The picture of `ending` (a DataEnums.Ending), or null when it has none.
static func of(ending: int) -> EndingArtData:
	if not EndingScene.IDS.has(ending):
		return null
	var path: String = FOLDER + String(EndingScene.IDS[ending]) + ".tres"
	return load(path) as EndingArtData if ResourceLoader.exists(path) else null


## The ground as a grid: every glyph cell set to its terrain (a glyph not in the legend is left out).
func grid() -> GridTerrain:
	var made := GridTerrain.new()
	for y: int in rows.size():
		var row: String = rows[y]
		for x: int in row.length():
			var glyph: String = row[x]
			if terrain_glyphs.has(glyph):
				made.set_cell(Vector2i(x, y), terrain_glyphs[glyph])
	return made


## What is wrong with the data, one line each; empty when it is whole.
func problems() -> PackedStringArray:
	var found := PackedStringArray()
	if rows.is_empty():
		found.append("no ground rows")
	var width: int = rows[0].length() if not rows.is_empty() else 0
	for y: int in rows.size():
		if rows[y].length() != width:
			found.append("row %d is %d cells wide, not %d" % [y, rows[y].length(), width])
		for glyph: String in rows[y]:
			if not terrain_glyphs.has(glyph):
				found.append("row %d: glyph %s names no terrain" % [y, glyph])
				break
	if width * IslandLayout.TILE < VIEW.x or rows.size() * IslandLayout.TILE < VIEW.y:
		found.append("the ground does not cover the %dx%d view" % [VIEW.x, VIEW.y])
	if party_per_row < 1:
		found.append("party_per_row is under 1")
	if hosts.size() != hosts_at.size():
		found.append("%d hosts for %d spots" % [hosts.size(), hosts_at.size()])
	for index: int in props.size():
		if props[index] == null or props[index].texture == null:
			found.append("prop %d names no texture" % index)
	return found
