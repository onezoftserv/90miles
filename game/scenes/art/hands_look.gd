class_name HandsLook
extends Node2D
## las-manos-en-la-obra D3 (art-pass "The tool in the hand works", "Fishing is seen", "What is made shows on
## the bench", "Food and drink are seen in the hand"): what a drawn body holds and does with its hands, on
## every peer and for every player. A child of `PlayerLook`, which asks it each frame which gesture the task
## under way takes (`read`) and lets it draw over the body once the pose is settled (`show_over`). It reads
## the body's task as this peer has it (`BodyTask`) and writes nothing back. Drawing only.

## The gesture the body's hands make now (BodyGesture.WORK, FISH or &""), its frame when the task sets it
## (-1: the gesture's own), and what it is aimed at from the body.
var doing: StringName = &""
var frame: int = -1
var toward: Vector2 = Vector2.ZERO

var fishing: FishingLook = FishingLook.new()
var tool: ToolInHand = ToolInHand.new()
var making: MakingLook = MakingLook.new()
var mouthful: Mouthful = Mouthful.new()
## se-te-ve-en-el-cuerpo: what they hold out to somebody else.
var offered: OfferLook = OfferLook.new()


func _init() -> void:
	name = &"Hands"
	for part: Node2D in [fishing, tool, making, mouthful, offered]:
		add_child(part)


## What `body`'s hands are on now, `delta` seconds on.
func read(body: PlayerBody, look: PlayerLook, delta: float) -> void:
	var task: BodyTask = BodyTask.of(body) if PlayerPose.shows_body(look.pose) and not PlayerPose.lies(look.pose) else null
	fishing.step(delta, body, look, task)
	offered.take(body, delta)
	doing = &""
	frame = -1
	toward = Vector2.ZERO
	if fishing.kind != FishingLook.Kind.NONE:
		doing = BodyGesture.FISH
		frame = fishing.body_frame()
		toward = fishing.water - body.global_position
	elif offered.gift != null:
		doing = BodyGesture.WORK
		frame = BodyGesture.STRIKE_FRAME if offered.reaches() else 0
		toward = offered.gift.place() - body.global_position - body.drawn_off
	elif mouthful.body_frame() >= 0:
		doing = BodyGesture.USE
		frame = mouthful.body_frame()
	elif task != null:
		doing = BodyGesture.WORK
		toward = task.at - body.global_position
	tool.take(body, task if fishing.kind == FishingLook.Kind.NONE and offered.gift == null else null)
	making.follow(task)


## Draws what is held, now that `look` shows its frame.
func show_over(body: PlayerBody, look: PlayerLook, delta: float) -> void:
	# Turned away, what the hands hold is on the far side of the body.
	var away: bool = look.facing.dir == Facing.Dir.UP
	if away != show_behind_parent:
		show_behind_parent = away
	tool.hold(look)
	fishing.hold(look)
	making.beat(look.gesture.now == BodyGesture.WORK and look.gesture.frame == BodyGesture.STRIKE_FRAME, show_behind_parent)
	mouthful.step(delta, body, look)
	offered.hold(look)
