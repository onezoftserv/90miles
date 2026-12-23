class_name DominoBox
extends Node2D
## candado-de-domino (island-generation "The domino lock"): the locked box in the world, with its
## lock point. A tap on the lock is a try at the dials (the DominoKeeper opens the dial panel for
## that player); with a tool that can force it in hand the prompt and the hold are the tool verb's
## ("Forzar", slow), and the keeper makes the noise while the hold runs. Open, it takes no more
## presses. The DominoKeeper puts one in the session at the same path on every peer; it draws its
## own frame (art-objetos: `locked` with the domino tile on its lock, `open` with the lid up), and
## the drawing changes nothing.

const GROUP: StringName = &"domino_boxes"
const TOOL_KIND: StringName = &"domino_lock"
const PROMPT_ID: StringName = &"domino_lock"
const ART: SpriteFrames = preload("res://assets/art/structures/domino_box_frames.tres")
const ART_FOOT_PX: float = 1.0

## Whether the lock gave (every peer, as the host said).
var opened: bool = false

var interactable: Interactable = Interactable.new()


func _init() -> void:
	interactable.name = "Interactable"
	interactable.hold_time_s = 0.0
	interactable.prompt_id = PROMPT_ID
	interactable.tool_kind = TOOL_KIND
	add_child(interactable)
	# los-trastos-del-monte: it shows through a tall picture before it (SeeThrough.PLAIN_SIGHT).
	add_to_group(&"in_plain_sight")


func _ready() -> void:
	add_to_group(GROUP)
	y_sort_enabled = false


## The lock gave: no more presses, and the lid shows open.
func set_opened(value: bool) -> void:
	opened = value
	interactable.enabled = not value
	queue_redraw()


func _draw() -> void:
	PropLook.draw(self, ART, look(), ART_FOOT_PX)


## Where its picture is round it, for a tall one before it to open there (SeeThrough.PICTURE).
func picture_rect() -> Rect2:
	return PropLook.rect_of(ART, look(), ART_FOOT_PX)


## art-objetos: `open` once the lock gave, else `locked`.
func look() -> StringName:
	return &"open" if opened else &"locked"
