class_name DrawnShift
extends RefCounted
## las-manos-en-la-obra D4: moves how a still thing is drawn by a pixel or two, and nothing else. A mound, a
## chest or a palm draws itself in its own `_draw`, so there is no sprite to move and moving the node would
## move what the simulation reads. This moves only its canvas item on the renderer: the node's position, its
## interactable and its reach stay. Only for things that do not move (a node that moves draws itself where it
## is again).


## Draws `thing` `by` whole pixels off its place; Vector2.ZERO puts it back.
static func shift(thing: Node2D, by: Vector2) -> void:
	if is_instance_valid(thing) and thing.is_inside_tree():
		RenderingServer.canvas_item_set_transform(thing.get_canvas_item(), Transform2D(0.0, by.round()) * thing.transform)
