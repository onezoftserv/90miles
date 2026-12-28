class_name FrontRow
extends RefCounted
## cada-cual-en-su-fila: sorts the pictures of one thing some rows nearer to us than the thing stands, all of them
## together and in the order they had, and moves none of them: each is drawn on the pixels it was on. On the renderer
## alone, as DrawnShift: their nodes are also where a hand reaches, where a flight ends and where a sound comes from, and
## those stay where they are. The renderer sorts a canvas item by its own place and draws all that is in it there: so the
## pictures go into one that stands on the row, and in that one into another, as far back up as the first is down.

## How far before the thing's own place its pictures are sorted now, in whole pixels.
var px: float = 0.0

var _row: RID = RenderingServer.canvas_item_create()
var _back: RID = RenderingServer.canvas_item_create()


## The pictures of `thing`, children of its (null: one it has not), in a row of their own. A picture that leaves the tree and
## comes back is on the thing's own row again.
static func of(thing: Node2D, pictures: Array[Node2D]) -> FrontRow:
	var row := FrontRow.new()
	RenderingServer.canvas_item_set_parent(row._row, thing.get_canvas_item())
	RenderingServer.canvas_item_set_parent(row._back, row._row)
	RenderingServer.canvas_item_set_sort_children_by_y(thing.get_canvas_item(), true)
	for picture: Node2D in pictures:
		if picture != null:
			RenderingServer.canvas_item_set_parent(picture.get_canvas_item(), row._back)
	return row


## They are sorted `before_px` before the thing's place from now on; 0 is its own row.
func stand(before_px: float) -> void:
	if before_px == px:
		return
	px = before_px
	RenderingServer.canvas_item_set_transform(_row, Transform2D(0.0, Vector2(0.0, px)))
	RenderingServer.canvas_item_set_transform(_back, Transform2D(0.0, Vector2(0.0, -px)))


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		RenderingServer.free_rid(_back)
		RenderingServer.free_rid(_row)
