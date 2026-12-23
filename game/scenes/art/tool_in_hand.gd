class_name ToolInHand
extends Node2D
## las-manos-en-la-obra D5 (art-pass "The tool in the hand works"): the tool a body works with, held in its
## hands while the work lasts: up before a stroke, down on the thing with it. The tool is the item in hand
## where this peer knows it, else the one the player carries that the task's verb asks for (`ToolVerbTable`),
## so a teammate's machete shows too. A trap being set goes down with the hands. Its icon in quarter turns.
## Drawing only.

const TRAP_SET: StringName = &"trap_set"
## Where the hands are and where the tool points from them with the hands up and with the stroke down, by the
## way faced (gestures.txt `work`); left is right mirrored.
const HANDS: Dictionary[Vector2i, Array] = {
	Vector2i.RIGHT: [Vector2(4.0, -8.0), Vector2(3.0, -5.0)],
	Vector2i.DOWN: [Vector2(3.0, -7.0), Vector2(0.0, -4.0)],
	Vector2i.UP: [Vector2(4.0, -13.0), Vector2(4.0, -12.0)],
}
const POINTS: Dictionary[Vector2i, Array] = {
	Vector2i.RIGHT: [Vector2i(1, -1), Vector2i(1, 1)],
	Vector2i.DOWN: [Vector2i(1, -1), Vector2i(-1, 1)],
	Vector2i.UP: [Vector2i(1, -1), Vector2i(-1, -1)],
}
## A tool whose working end is a side of its picture (a shovel) is held upright: its hands, up and down.
const UPRIGHT: Dictionary[Vector2i, Array] = {
	Vector2i.RIGHT: [Vector2(7.0, -11.0), Vector2(7.0, -7.0)],
	Vector2i.DOWN: [Vector2(5.0, -9.0), Vector2(4.0, -5.0)],
	Vector2i.UP: [Vector2(5.0, -15.0), Vector2(5.0, -12.0)],
}
## How far a trap goes down with the hands over the whole hold.
const LAID_PX: float = 7.0

## What is held now (null: nothing worth showing).
var item: ItemData = null
var _laid: float = -1.0
var _way: Vector2i = Vector2i.RIGHT
var _down: bool = false
var _drop: float = 0.0


## What `body` works `task` with (null: nothing).
func take(body: PlayerBody, task: BodyTask) -> void:
	var now: ItemData = tool_for(body, task)
	_laid = task.fraction if task != null and task.prompt_id == TRAP_SET else -1.0
	if now != item or _laid >= 0.0:
		item = now
		queue_redraw()


## The tool `task` is worked with, or null: `body`'s item in hand if it does the verb, else the first it carries that does.
static func tool_for(body: PlayerBody, task: BodyTask) -> ItemData:
	if task == null or body.inventory == null:
		return null
	var needs: DataEnums.Capability = DataEnums.Capability.TRAP if task.prompt_id == TRAP_SET else DataEnums.Capability.NONE
	var held: ItemData = ToolVerbs.held_item(body)
	if needs == DataEnums.Capability.NONE:
		for verb: ToolVerb in ToolVerbTable.standard().verbs:
			if verb == null or verb.prompt_id.is_empty() or verb.prompt_id != task.prompt_id:
				continue
			if held != null and held.capabilities.has(verb.capability):
				return held
			if needs == DataEnums.Capability.NONE and body.inventory.capability_slot(verb.capability) >= 0:
				needs = verb.capability
	elif held != null and held.capabilities.has(needs):
		return held
	var slot: int = body.inventory.capability_slot(needs) if needs != DataEnums.Capability.NONE else -1
	return body.inventory.item_for(body.inventory.slots[slot].item_id) if slot >= 0 else null


## Follows the hands of `look` as it is drawn now.
func hold(look: PlayerLook) -> void:
	var shown: bool = item != null and look.gesture.now == BodyGesture.WORK
	if shown != visible:
		visible = shown
	if not shown:
		return
	var way: Vector2i = Facing.way_of(look.facing_way())
	var down: bool = look.gesture.frame == BodyGesture.STRIKE_FRAME
	if way != _way or down != _down or look.hands_drop() != _drop:
		_way = way
		_down = down
		_drop = look.hands_drop()
		queue_redraw()


func _draw() -> void:
	if item == null or item.sprite == null:
		return
	var key: Vector2i = Vector2i.RIGHT if _way.x != 0 else _way
	var mirror := Vector2(-1.0 if _way == Vector2i.LEFT else 1.0, 1.0)
	var beat: int = 1 if _down else 0
	if _laid >= 0.0:
		# A trap in both hands, going down to the sand.
		var before: Vector2 = Vector2(_way) * Vector2(9.0, 5.0) + Vector2(0.0, -6.0 + floorf(_laid * LAID_PX) + _drop)
		draw_texture(item.sprite, (before - item.sprite.get_size() / 2.0).round())
		return
	var upright: bool = item.tip.x == 0 or item.tip.y == 0
	var hand: Vector2 = (UPRIGHT if upright else HANDS)[key][beat]
	var to: Vector2i = Vector2i.DOWN if upright else POINTS[key][beat]
	HandsArt.draw_held(self, item.sprite, item.tip, hand * mirror + Vector2(0.0, _drop), Vector2i(Vector2(to) * mirror))
