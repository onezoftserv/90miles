class_name RaftPieces
extends Node2D
## What lies in the raft's site (ultima-vuelta): the raft drawn in the sand with a place for each thing it
## asks for, and each thing that was put in, lying in its place: a tube on the west side, a coil of rope on
## the east, the boards one over the other between them. Whoever comes back with a board sees at once what is
## still missing. A child of the site's look; drawing only.

## The whole raft's things, in the order they are drawn: a board nearer the viewer covers the one behind.
const ORDER: Array[StringName] = [&"inner_tube", &"driftwood", &"rope"]

## How many of each item lie in it now.
var lying: Dictionary[StringName, int] = {}
var _data: StructureArtData = StructureArtData.standard()


## Shows what is in the site, by item id; `at` is the top left of the site's frame.
func show_what_is_in(deposited: Dictionary[StringName, int], at: Vector2) -> void:
	visible = true
	position = at
	var now: Dictionary[StringName, int] = {}
	for id: StringName in ORDER:
		now[id] = clampi(deposited.get(id, 0), 0, _data.site_places[id].size())
	if now != lying:
		lying = now
		queue_redraw()


func _draw() -> void:
	draw_texture(_data.site_plan, Vector2.ZERO)
	for id: StringName in ORDER:
		var frames: Vector2i = _data.site_piece_frames[id]
		for at: int in range(lying.get(id, 0) - 1, -1, -1):
			var size: Vector2 = _data.site_piece_size
			var from := Rect2(Vector2((frames.x + at % frames.y) * size.x, 0.0), size)
			draw_texture_rect_region(_data.site_pieces, Rect2(_data.site_places[id][at] - size / 2.0, size), from)
