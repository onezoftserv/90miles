class_name LifePart
extends Node2D
## la-tierra-viva: one kind of small life of an island, a child of its SmallLife, which lays it out and
## ticks it. It keeps its own beat (`pace` steps a second), does nothing between two steps, asks for a new
## drawing only when one looks different, and comes and goes with its hours and its weather in steps of
## strength. Drawing only: nothing here is on the simulation, is synced or is ever near an entity.

## The steps of strength something fades in or out by.
const SHARES: int = 4

## Seconds a step of that.
@export var share_s: float = 0.25

## What it is drawn from; SmallLife hands it over before `lay`.
var tuning: SmallLifeTuning = null
## How much of it is there: 0 (gone) to SHARES (all of it).
var share: int = 0

var _since_s: float = 0.0
var _share_s: float = 0.0


## Lays it out on a new island: `ground` null clears it.
func lay(_ground: LifeGround) -> void:
	pass


## Whether it is out in this hour and weather.
func wanted(_seen: LifeSeen) -> bool:
	return true


## Steps a second it needs now.
func pace() -> float:
	return 10.0


## `delta` seconds on; true when it looks different.
func advance(_delta: float, _seen: LifeSeen) -> bool:
	return false


func tick(delta: float, seen: LifeSeen) -> void:
	var goal: int = SHARES if wanted(seen) else 0
	if share != goal:
		_share_s += delta
		if _share_s >= share_s:
			_share_s = 0.0
			share += signi(goal - share)
			queue_redraw()
	if share == 0:
		visible = false
		return
	visible = true
	_since_s += delta
	if _since_s * pace() < 1.0:
		return
	var passed: float = _since_s
	_since_s = 0.0
	if advance(passed, seen):
		queue_redraw()


## Straight to what its hour asks for (an island just come to).
func settle(seen: LifeSeen) -> void:
	share = SHARES if wanted(seen) else 0


## `alpha` at the strength it has now.
func faded(alpha: float) -> float:
	return alpha * float(share) / float(SHARES)
