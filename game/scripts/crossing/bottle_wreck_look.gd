class_name BottleWreckLook
extends Node2D
## botella-al-mar: the mark of the bottle's wreck on its island: a pole planted in the sand with a
## rag tied to it and a few ribs of a boat beside it (drawing only, on every peer; simple drawn
## shapes in the master palette until it has art). What lies there is laid by the host as ordinary
## pick-ups and a heavy find.

const POLE: Color = Color("663931")
const RAG: Color = Color("d95763")
const RAG_SHADE: Color = Color("ac3232")
const RIB: Color = Color("8f563b")
const OUTLINE: Color = Color("222034")
const SAND: Color = Color("d9a066")


func _draw() -> void:
	draw_rect(Rect2(-6.0, 2.0, 12.0, 3.0), SAND)
	for x: float in [-7.0, -3.0, 5.0]:
		draw_line(Vector2(x, 4.0), Vector2(x + 1.0, -2.0), OUTLINE, 3.0)
		draw_line(Vector2(x, 4.0), Vector2(x + 1.0, -2.0), RIB, 1.0)
	draw_line(Vector2(0.0, 4.0), Vector2(0.0, -22.0), OUTLINE, 3.0)
	draw_line(Vector2(0.0, 4.0), Vector2(0.0, -22.0), POLE, 1.0)
	var rag := PackedVector2Array([Vector2(1.0, -22.0), Vector2(9.0, -19.0), Vector2(6.0, -16.0), Vector2(1.0, -15.0)])
	draw_colored_polygon(rag, RAG)
	draw_polyline(PackedVector2Array([rag[0], rag[1], rag[2], rag[3], rag[0]]), OUTLINE, 1.0)
	draw_line(Vector2(2.0, -18.0), Vector2(6.0, -18.0), RAG_SHADE, 1.0)
