class_name DragLook
extends Node2D
## la-gente-tambien (art-pass "What is dragged has weight"): a downed teammate and whoever drags them, drawn as
## one thing: a line from the puller's hands to the body, however far behind it comes, a body that comes on in
## tugs, furrows in the sand and a puff at each tug. A child of the dragged player's look; the host knows who
## drags, and every other peer sees it from where the body goes, straight toward the one who pulls.

## A tug each so many seconds: the body hangs back a pixel, then comes.
const TUG_S: float = 0.3
const TUG_PX: float = 1.0
const PUFF_TUGS: int = 3
const PUFF_BEHIND_PX: float = 8.0
## The puller's hands and the tied body, from their places; how much the line hangs.
const HANDS: Vector2 = Vector2(0.0, -6.0)
const BODY: Vector2 = Vector2(0.0, 0.0)
const SAG_PX: float = 2.0
## Whoever pulls is within this many tiles and in the way it goes.
const REACH_TILES: float = 8.0
const IN_LINE: float = 0.85
## A puller's hands are full this long after the last frame it was seen pulling.
const LET_GO_S: float = 0.12

## How far the dragged figure hangs back now, and whether this player pulls somebody.
var tug: Vector2 = Vector2.ZERO
var pulls: bool = false
var puller: PlayerBody = null
var trail: DragTrail = null
var _way: Vector2 = Vector2.ZERO
var _last: Vector2 = Vector2.INF
var _tug_s: float = 0.0
var _tugs: int = 0
var _pulls_s: float = 0.0


func _init() -> void:
	name = &"DragLook"
	# The line goes under the figure it is tied to.
	show_behind_parent = true


## One frame of `body`, drawn by `look`.
func step(delta: float, look: PlayerLook, body: PlayerBody) -> void:
	_pulls_s = maxf(_pulls_s - delta, 0.0)
	pulls = _pulls_s > 0.0
	var here: Vector2 = body.global_position + body.drawn_off
	var gone: Vector2 = here - _last if _last != Vector2.INF else Vector2.ZERO
	_last = here
	var moves: bool = look.facing.moving()
	if gone.length() > 0.01:
		_way = gone.normalized()
	var was: PlayerBody = puller
	if look.pose != PlayerPose.Pose.DRAGGED or not is_instance_valid(puller):
		puller = null
	if look.pose == PlayerPose.Pose.DRAGGED and moves:
		puller = _puller_of(body)
	if puller != null:
		var pullers_look := puller.get_node_or_null(^"Look") as PlayerLook
		if pullers_look != null and pullers_look.acts.drag != null:
			pullers_look.acts.drag._pulls_s = LET_GO_S
	# Whoever pulls stands a moment: the rope and their hands stay on it, and nothing comes on.
	if puller != null and moves:
		_step_tug(delta, body)
	else:
		tug = Vector2.ZERO
		_tug_s = 0.0
	if trail == null and puller != null:
		trail = DragTrail.new()
		add_child(trail)
	if trail != null:
		trail.step(delta, here + Vector2(0.0, PlayerLook.FEET_PX - 1.0), puller != null and moves)
	if puller != null or was != null:
		queue_redraw()


func _draw() -> void:
	if puller == null or not is_instance_valid(puller):
		return
	RopeLine.draw(self, BODY + tug, (puller.global_position + puller.drawn_off + HANDS - global_position).round(), SAG_PX)


func _step_tug(delta: float, body: PlayerBody) -> void:
	var before: float = _tug_s
	_tug_s = fmod(_tug_s + delta, TUG_S)
	tug = (-_way * TUG_PX).round() if _tug_s < TUG_S / 2.0 else Vector2.ZERO
	if _tug_s < before:
		_tugs += 1
		if _tugs % PUFF_TUGS == 0 and GroundLook.is_dry(body, body.global_position):
			BeastFx.stamp(body, body.position + body.drawn_off - _way * 12.0 + Vector2(0.0, PlayerLook.FEET_PX), BeastFx.Kind.PUFF, PUFF_BEHIND_PX)


# Who drags `body`: the host's own answer, else the nearest free player it is coming straight toward. A captive
# who is down is a soldier's to drag (SquadLook), never a teammate's who happens to stand that way.
func _puller_of(body: PlayerBody) -> PlayerBody:
	if body.captive:
		return null
	var known := body.drag_handle.dragger as PlayerBody
	if known != null and is_instance_valid(known):
		return known
	var best: PlayerBody = null
	var best_px: float = REACH_TILES * IslandLayout.TILE
	for node: Node in body.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var mate := node as PlayerBody
		if mate == null or mate == body or mate.multiplayer != body.multiplayer or mate.downed or mate.captive or mate.left_island:
			continue
		var to: Vector2 = mate.global_position - body.global_position
		if to.length() <= best_px and to.normalized().dot(_way) >= IN_LINE:
			best = mate
			best_px = to.length()
	return best
