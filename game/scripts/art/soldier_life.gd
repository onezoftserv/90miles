class_name SoldierLife
extends RefCounted
## la-gente-tambien (art-pass "Soldiers show what they are doing"): what a shore soldier's drawn body does,
## from the state, the place and the facing every peer has of it. It runs after a player it saw with the legs
## of a run, and starts with a hop and a mark over its cap; it bends to look round the place it searches; its
## hands are on the captive's rope while it leads one; it breathes and moves its hands as it calls. Whenever it
## stands it faces the way it really looks, so its cone is where it is drawn looking.

## The mark over its cap, and the hop it starts with.
const NOTICE_S: float = 0.7
const NOTICE_HOP_PX: float = 4.0
const NOTICE_HOP_S: float = 0.18
const NOTICE_SQUASH: float = 0.15
## Searching a place: bent over it, then up again.
const BEND_S: float = 0.85
const UP_S: float = 0.5
const BEND_FPS: float = 4.0
## The grab: the arm goes out to the one it caught.
const GRAB_KICK: float = -0.15
## te-llevan-preso: how long after the end of its run whoever it caught may show up on its rope: a squad that has
## everybody turns back at once, and the place of the one it holds comes a moment later.
const GRAB_WAIT_S: float = 0.4

var life: PersonLife = null
## Seconds the mark over its cap still shows.
var mark_s: float = 0.0
## What happened this frame, for whoever tells it: it saw a player, or it caught one.
var noticed: bool = false
var grabbed: bool = false

var _state: int = -1
var _state_s: float = 0.0
var _grabs_s: float = 0.0


func _init(own: int, frames: SpriteFrames) -> void:
	life = PersonLife.new(own, frames)
	life.notices = false


## One frame of the soldier `creature`, drawn at `at`; `captive` is the way to the one it leads
## (Vector2.ZERO: nobody).
func step(delta: float, creature: Creature, at: Vector2, captive: Vector2 = Vector2.ZERO) -> void:
	noticed = false
	grabbed = false
	mark_s = maxf(mark_s - delta, 0.0)
	_state_s += delta
	var state: int = creature.state_id
	if state != _state:
		_enter(state)
	_grabs_s = maxf(_grabs_s - delta, 0.0)
	if _grabs_s > 0.0 and captive != Vector2.ZERO:
		_grabs_s = 0.0
		grabbed = true
		life.bounce.kick(GRAB_KICK)
		life.gesture.play(BodyGesture.TAKE, captive)
	life.may_run = state == SearchCapture.State.CHASE
	life.heed = creature.facing
	life.loaded = false
	life.asked = &""
	if state == SearchCapture.State.POINT_SEARCH and not life.facing.moving() and life.gesture.now == &"":
		var into: float = fmod(_state_s, BEND_S + UP_S)
		if into < BEND_S:
			life.asked = &"crouch"
			life.asked_frame = floori(into * BEND_FPS) % 2
	life.step(delta, at)


# A state first seen (a late joiner's) began before: only what changes before one's eyes starts anything.
func _enter(state: int) -> void:
	var seen_live: bool = _state >= 0
	var ran: bool = _state == SearchCapture.State.CHASE
	_state = state
	_state_s = 0.0
	if not seen_live:
		return
	if state == SearchCapture.State.CHASE:
		noticed = true
		mark_s = NOTICE_S
		life.bounce.kick(NOTICE_SQUASH)
		life.bounce.hop(NOTICE_HOP_PX, NOTICE_HOP_S)
	elif state == SearchCapture.State.ESCORT or (state == SearchCapture.State.RETURN and ran):
		_grabs_s = GRAB_WAIT_S
