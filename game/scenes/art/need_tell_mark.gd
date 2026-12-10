class_name NeedTellMark
extends Node2D
## body-tells "Meter idles": the marks drawn over a standing figure for its worst need, so a
## teammate reads it from the body: a hand at the throat (parched), hands on the belly (hungry),
## hands on the knees with a slow heave (exhausted), a hand fanning by the head with a drop of
## sweat (overheated), a sagging line over a sunk head (low Ánimo). Simple shapes in the HUD's cream
## on its dark outline, placed from the top of the head. PlayerLook makes it, feeds it and sinks
## the sprite by `sink_px()`. Drawing only (`art_view`): it reads and writes nothing of the body.

## Rows below the top of the head (px) of the throat, the belly and the knees on the standing figure.
const THROAT_Y: float = 10.0
const BELLY_Y: float = 16.0
const KNEE_Y: float = 22.0
## How far a side-facing figure's marks sit toward its front (px).
const SIDE_PX: float = 2.0
const SWEAT: Color = Color(0.45, 0.8, 1.0)
const GLOOM: Color = Color(0.62, 0.62, 0.78)

## The need drawn now.
var need: NeedTell.Need = NeedTell.Need.NONE
## The top of the standing head in the body's pixels (BodyLook.head_y).
var head_top_y: float = -24.0
var facing: Facing.Dir = Facing.Dir.DOWN
var tuning: BodyTellTuning = BodyTellTuning.standard()
var _clock_s: float = 0.0
var _beat: int = 0
var _slow: int = 0


func _init() -> void:
	name = &"NeedTell"
	add_to_group(&"art_view")


## One frame: shows `next` (NONE hides) on a figure whose head top is at `top_y` facing `dir`.
func show_need(next: NeedTell.Need, top_y: float, dir: Facing.Dir, delta: float) -> void:
	_clock_s += maxf(delta, 0.0)
	var beat: int = floori(_clock_s * tuning.fan_hz * 2.0)
	var slow: int = floori(_clock_s * tuning.slow_hz * 2.0)
	if next == need and top_y == head_top_y and dir == facing and beat == _beat and slow == _slow:
		return
	need = next
	head_top_y = top_y
	facing = dir
	_beat = beat
	_slow = slow
	visible = need != NeedTell.Need.NONE
	queue_redraw()


## How far the sprite is drawn lower for the need on show: bent over the knees (with the breath's
## heave) or sunk with low Ánimo.
func sink_px() -> float:
	match need:
		NeedTell.Need.EXHAUSTED:
			return 2.0 + float(_slow % 2)
		NeedTell.Need.SLUMPED:
			return 2.0
	return 0.0


## The rects of the marks drawn now, in the body's pixels (outlines not included), for checks.
func mark_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	var front: float = 0.0
	if facing == Facing.Dir.RIGHT:
		front = SIDE_PX
	elif facing == Facing.Dir.LEFT:
		front = -SIDE_PX
	var top: float = head_top_y + sink_px()
	match need:
		NeedTell.Need.PARCHED:
			# The hand at the throat (it lifts a pixel on the swallow) and the bent elbow under it.
			rects.append(Rect2(front - 1.0, top + THROAT_Y - float(_slow % 2), 3.0, 2.0))
			rects.append(Rect2(front + 2.0, top + THROAT_Y + 3.0, 2.0, 2.0))
		NeedTell.Need.HUNGRY:
			# Both hands across the belly, rubbing a pixel side to side.
			rects.append(Rect2(front - 3.0 + float(_slow % 2), top + BELLY_Y, 5.0, 2.0))
		NeedTell.Need.EXHAUSTED:
			rects.append(Rect2(front - 5.0, top + KNEE_Y, 2.0, 2.0))
			rects.append(Rect2(front + 3.0, top + KNEE_Y, 2.0, 2.0))
		NeedTell.Need.OVERHEATED:
			# The fanning hand beside the head, and a drop of sweat on the other side.
			var side: float = -1.0 if facing == Facing.Dir.LEFT else 1.0
			rects.append(Rect2(side * 7.0 - 1.0, top + 3.0 + float(_beat % 2) * 3.0, 3.0, 3.0))
			rects.append(Rect2(-side * 6.0, top + 5.0 + float(_slow % 3), 1.0, 2.0))
		NeedTell.Need.SLUMPED:
			# A sagging line over the head: its ends hang lower than its middle.
			rects.append(Rect2(-2.0, top - 4.0, 4.0, 1.0))
			rects.append(Rect2(-4.0, top - 3.0, 2.0, 1.0))
			rects.append(Rect2(2.0, top - 3.0, 2.0, 1.0))
	return rects


func _draw() -> void:
	var rects: Array[Rect2] = mark_rects()
	for rect: Rect2 in rects:
		draw_rect(rect.grow(1.0), HudStyle.OUTLINE)
	for i: int in rects.size():
		draw_rect(rects[i], _colour(i))


func _colour(index: int) -> Color:
	if need == NeedTell.Need.OVERHEATED and index == 1:
		return SWEAT
	if need == NeedTell.Need.SLUMPED:
		return GLOOM
	return HudStyle.CREAM
