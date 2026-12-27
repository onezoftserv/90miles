class_name DragLook
extends Node2D
## la-gente-tambien (art-pass "What is dragged has weight"): a downed teammate and whoever drags them, drawn as
## one thing: a line from the puller's hands to the body, however far behind it comes, a body that comes on in
## tugs, furrows in the sand and a puff at each tug. se-te-ve-en-el-cuerpo: the body comes to half a tile from whoever
## pulls, so its figure is drawn as far behind them as it takes for both to be seen. A child of the dragged player's look; the host knows who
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
## se-te-ve-en-el-cuerpo: the rope changes hands only once the body has come this far another way: a late word of the
## host's sets it back a little.
const ASTRAY_PX: float = 16.0
## A puller's hands are full this long after the last frame it was seen pulling.
const LET_GO_S: float = 0.12
## se-te-ve-en-el-cuerpo: how far from the puller's place the lying figure is drawn, in px: beside them, below them
## and above them, where the puller's own height is in the way; and how fast it goes there and back.
const BESIDE_PX: float = 22.0
const BELOW_PX: float = 16.0
const ABOVE_PX: float = 24.0
const BEHIND_PX_S: float = 40.0

## How far the dragged figure hangs back now, and whether this player pulls somebody.
var tug: Vector2 = Vector2.ZERO
var pulls: bool = false
## How far from its place the dragged figure is drawn, off whoever pulls it. It stays there until it gets up.
var behind: Vector2 = Vector2.ZERO
var puller: PlayerBody = null
var trail: DragTrail = null
var _way: Vector2 = Vector2.ZERO
var _last: Vector2 = Vector2.INF
var _tug_s: float = 0.0
var _tugs: int = 0
var _pulls_s: float = 0.0
var _behind_at: Vector2 = Vector2.ZERO
var _astray_px: float = 0.0


func _init() -> void:
	name = &"DragLook"
	# The line goes under the figure it is tied to.
	show_behind_parent = true


## One frame of `body`, drawn by `look`.
func step(delta: float, look: PlayerLook, body: PlayerBody) -> void:
	# Asked before the time goes: one long frame is no letting go.
	pulls = _pulls_s > 0.0
	_pulls_s = maxf(_pulls_s - delta, 0.0)
	var here: Vector2 = body.global_position + body.drawn_off
	var gone: Vector2 = here - _last if _last != Vector2.INF else Vector2.ZERO
	_last = here
	var moves: bool = look.facing.moving()
	if gone.length() > 0.01:
		_way = gone.normalized()
		_astray_px = 0.0 if is_instance_valid(puller) and _comes_to(puller, body) else _astray_px + gone.length()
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
	_step_behind(delta, look, body, gone)
	if trail == null and puller != null:
		trail = DragTrail.new()
		add_child(trail)
	if trail != null:
		trail.step(delta, here + behind + Vector2(0.0, PlayerLook.FEET_PX - 1.0), puller != null and moves)
	if puller != null or was != null:
		queue_redraw()


func _draw() -> void:
	if puller == null or not is_instance_valid(puller):
		return
	RopeLine.draw(self, BODY + tug + behind, (puller.global_position + puller.drawn_off + HANDS - global_position).round(), SAG_PX)


## How far from the place of `body` its figure is drawn for one who drags it: whatever goes over it goes along.
static func behind_of(body: PlayerBody) -> Vector2:
	var look := body.get_node_or_null(^"Look") as PlayerLook if body != null else null
	return look.acts.drag.behind if look != null and look.acts.drag != null else Vector2.ZERO


## How far from the place of `body` its figure is drawn by both: behind the host's word of it, and behind whoever drags it.
## se-ve-al-preso: or off the soldier who leads it on its feet.
static func off_of(body: PlayerBody) -> Vector2:
	return body.drawn_off + behind_of(body) + CaptiveLook.apart_of(body)


# Away from the puller while there is one, and where it was left once they let go. On its feet again it comes back to
# its place, once it stands.
func _step_behind(delta: float, look: PlayerLook, body: PlayerBody, gone: Vector2) -> void:
	if gone.length() > Facing.TELEPORT_TILES * IslandLayout.TILE:
		_behind_at = Vector2.ZERO
	var to: Vector2 = _behind_at
	if puller != null:
		var off: Vector2 = body.global_position + body.drawn_off - puller.global_position - puller.drawn_off
		var away: Vector2 = off.normalized() if off.length() > 0.5 else -_way
		to = away * maxf(_room_px(away) - off.length(), 0.0)
	elif not PlayerPose.lies(look.pose) and look.acts.held == &"":
		to = Vector2.ZERO
	_behind_at = _behind_at.move_toward(to, BEHIND_PX_S * delta)
	behind = _behind_at.round()


# How far off the figure has to lie on the side `away` of the puller.
static func _room_px(away: Vector2) -> float:
	return away.x * away.x * BESIDE_PX + away.y * away.y * (BELOW_PX if away.y > 0.0 else ABOVE_PX)


func _step_tug(delta: float, body: PlayerBody) -> void:
	var before: float = _tug_s
	_tug_s = fmod(_tug_s + delta, TUG_S)
	tug = (-_way * TUG_PX).round() if _tug_s < TUG_S / 2.0 else Vector2.ZERO
	if _tug_s < before:
		_tugs += 1
		if _tugs % PUFF_TUGS == 0 and GroundLook.is_dry(body, body.global_position):
			BeastFx.stamp(body, body.position + body.drawn_off + behind - _way * 12.0 + Vector2(0.0, PlayerLook.FEET_PX), BeastFx.Kind.PUFF, PUFF_BEHIND_PX)


# Who drags `body`: the host's own answer, else the nearest free player it is coming straight toward. A captive
# who is down is a soldier's to drag (SquadLook), never a teammate's who happens to stand that way. Whoever had the rope
# has it still, however far off, for they walk faster than it comes, and a friend it passes takes none: until it has
# come some way straight toward another.
func _puller_of(body: PlayerBody) -> PlayerBody:
	if body.captive:
		return null
	var known := body.drag_handle.dragger as PlayerBody
	if known != null and is_instance_valid(known):
		return known
	var best: PlayerBody = puller if is_instance_valid(puller) and _may_pull(puller, body) else null
	if best != null and _astray_px < ASTRAY_PX:
		return best
	var best_px: float = REACH_TILES * IslandLayout.TILE
	for node: Node in body.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var mate := node as PlayerBody
		if mate == null or not _may_pull(mate, body):
			continue
		var gap: float = mate.global_position.distance_to(body.global_position)
		if gap <= best_px and _comes_to(mate, body):
			best = mate
			best_px = gap
	return best


static func _may_pull(mate: PlayerBody, body: PlayerBody) -> bool:
	return mate != body and mate.multiplayer == body.multiplayer and not (mate.downed or mate.captive or mate.left_island)


func _comes_to(mate: PlayerBody, body: PlayerBody) -> bool:
	return (mate.global_position - body.global_position).normalized().dot(_way) >= IN_LINE
