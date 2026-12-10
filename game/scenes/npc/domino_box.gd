class_name DominoBox
extends Node2D
## candado-de-domino (island-generation "The domino lock"): the locked box in the world, with its
## lock point. A tap on the lock is a try at the dials (the DominoKeeper opens the dial panel for
## that player); with a tool that can force it in hand the prompt and the hold are the tool verb's
## ("Forzar", slow), and the keeper makes the noise while the hold runs. Open, it takes no more
## presses. The DominoKeeper puts one in the session at the same path on every peer; the drawing is
## a few rectangles in master palette colours (no new art) and changes nothing.

const GROUP: StringName = &"domino_boxes"
const TOOL_KIND: StringName = &"domino_lock"
const PROMPT_ID: StringName = &"domino_lock"
## Master palette: the wood, its shade, the outline, the tile and its pips.
const WOOD: Color = Color("8f563b")
const WOOD_DARK: Color = Color("663931")
const OUTLINE: Color = Color("222034")
const TILE: Color = Color("ffffff")
const INSIDE: Color = Color("45283c")

## Whether the lock gave (every peer, as the host said).
var opened: bool = false

var interactable: Interactable = Interactable.new()


func _init() -> void:
	interactable.name = "Interactable"
	interactable.hold_time_s = 0.0
	interactable.prompt_id = PROMPT_ID
	interactable.tool_kind = TOOL_KIND
	add_child(interactable)


func _ready() -> void:
	add_to_group(GROUP)
	y_sort_enabled = false


## The lock gave: no more presses, and the lid shows open.
func set_opened(value: bool) -> void:
	opened = value
	interactable.enabled = not value
	queue_redraw()


func _draw() -> void:
	# A 14x10 box on its cell's centre, feet at the origin.
	draw_rect(Rect2(-8.0, -11.0, 16.0, 12.0), OUTLINE)
	draw_rect(Rect2(-7.0, -10.0, 14.0, 10.0), WOOD)
	draw_rect(Rect2(-7.0, -4.0, 14.0, 4.0), WOOD_DARK)
	if opened:
		draw_rect(Rect2(-6.0, -9.0, 12.0, 4.0), INSIDE)
		return
	# The lock: a domino tile with its bar and two pips.
	draw_rect(Rect2(-3.0, -8.0, 6.0, 7.0), OUTLINE)
	draw_rect(Rect2(-2.0, -7.0, 4.0, 5.0), TILE)
	draw_rect(Rect2(-2.0, -5.0, 4.0, 1.0), OUTLINE)
	draw_rect(Rect2(-1.0, -7.0, 1.0, 1.0), OUTLINE)
	draw_rect(Rect2(0.0, -3.0, 1.0, 1.0), OUTLINE)
