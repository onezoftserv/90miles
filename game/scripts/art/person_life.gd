class_name PersonLife
extends RefCounted
## la-gente-tambien (art-pass "Everybody's body lives"): what the drawn body of a person who is no player
## does with itself: a companion, a neighbour, a soldier, a guest at a wedding. One a figure, stepped by
## the node that draws it. Its legs keep the pace of the drawn place, it breathes, blinks and looks round in
## its own time, turns to a player who comes near, moves its hands while it talks, and shows a gesture it is
## told to (BodyGesture). It holds no node and writes nothing back: it is told where the figure is drawn,
## and says which frame to draw and how.

## What a figure rests in, by the animations' own names.
const STANDS: String = "idle"
const CROUCHES: String = "crouch"
const SITS: String = "sit"
## The figure's drawn height and its feet line under its origin, as PlayerLook has them.
const FIGURE_PX: float = 28.0
const FEET_PX: float = 4.0
const TILE: float = 16.0
## Where its shadow lies from its place, as a player's does: a rim of it shows under the feet.
const SHADOW: Vector2 = Vector2(0.0, 1.5)

var tuning: PersonTuning = PersonTuning.standard()
var facing: Facing = Facing.new()
var gesture: BodyGesture = null
var bounce: BodyBounce = BodyBounce.new()

## How it rests: standing, crouched or sitting, the way it faces then, and whether a front or back frame is
## drawn mirrored.
var stance: String = STANDS
var home: Facing.Dir = Facing.Dir.DOWN
var mirrored: bool = false
## Whether it turns to a player who comes near, and whether it stops looking at one who stays (a companion).
var notices: bool = true
var company: bool = false
## Both hands are full: it walks and stands holding them up.
var loaded: bool = false
## Hurt in one leg: it goes down a pixel at each step it takes on that one.
var limps: bool = false
## In water over its head: it swims as it goes and treads water where it stops.
var afloat: bool = false
## In water it stands in: how many px lower than on dry ground it is drawn (WadeDepth). It wades on its feet.
var sunk_px: int = 0
## The way it turns to while it stands, whoever is near (Vector2.ZERO: nowhere): a fire it fears at its back.
var heed: Vector2 = Vector2.ZERO
## Whether it keeps facing that way while its feet move too (a dance, a step back).
var sidesteps: bool = false
## A gesture's frame it is told to hold while it stands (a clap on the beat), or none.
var asked: StringName = &""
var asked_frame: int = 0
## Whether it runs when it goes fast.
var may_run: bool = true

## The player it looks at now, or null.
var seen: Node2D = null
## What to draw now: `mirror` the frame, scaled and moved (whole pixels) from the figure's place.
var animation: StringName = &"idle_down"
var frame: int = 0
var mirror: bool = false
var scale: Vector2 = Vector2.ONE
var rise: Vector2 = Vector2.ZERO

## camina-parejo: how far its drawing was let go without its having walked there (NetMotion.let_go).
var let_go: Vector2 = Vector2.ZERO
var _rate: float = 1.0
var _frames: SpriteFrames = null
var _step_at: float = 0.0
var _still_s: float = INF
var _was_moving: bool = false
var _voice_s: float = 0.0
var _was_talking: bool = false
var _watch_in_s: float = 0.0
var _near: Node2D = null
var _near_s: float = 0.0
var _far_s: float = 0.0
var _company_s: float = 0.0
var _seen_at: Vector2 = Vector2.INF


## `own` is a number of this figure's own (the hash of its name), the same on every peer: its breath, its
## blink and its glances start and run by it. `frames` are its look's.
func _init(own: int, frames: SpriteFrames) -> void:
	_frames = frames
	gesture = BodyGesture.new(absi(own))
	var share: float = float(posmod(own, 97)) / 96.0
	_rate = 1.0 + (share * 2.0 - 1.0) * tuning.breath_spread
	bounce.head_start(share * bounce.tuning.breath_half_s * 2.0)


## Rests in `still` (`idle_side`, `crouch_down`...), drawn left for right when `flipped`.
func rest_in(still: StringName, flipped: bool = false) -> void:
	var words: PackedStringArray = String(still).split("_")
	stance = words[0]
	match words[words.size() - 1]:
		"up":
			home = Facing.Dir.UP
		"side":
			home = Facing.Dir.LEFT if flipped else Facing.Dir.RIGHT
		_:
			home = Facing.Dir.DOWN
	mirrored = flipped
	if not facing.moving():
		facing.dir = home
	_pick()


## It says `text` out loud: its hands move for as long as the words take.
func speak(text: String) -> void:
	_voice_s = clampf(text.length() * tuning.letter_s, tuning.talk_least_s, tuning.talk_most_s)
	_company_s = tuning.company_look_s


## Whether it moves its hands to its words now.
func talking() -> bool:
	return _was_talking


## One frame of a figure drawn at `at`: `watcher` is a node of its own tree and peer, by which the players
## are found (null: it notices nobody). `doing` is what it is at (BodyGesture's WORK, ROW, TALK...), aimed at
## `toward` from the body.
func step(delta: float, at: Vector2, watcher: Node = null, doing: StringName = &"", toward: Vector2 = Vector2.ZERO) -> void:
	facing.observe(at - let_go, delta)
	var moving: bool = facing.moving()
	_still_s = 0.0 if moving else _still_s + delta
	_watch(delta, at, watcher)
	_voice_s = maxf(_voice_s - delta, 0.0)
	var does: StringName = doing
	if does == &"" and _voice_s > 0.0:
		does = BodyGesture.TALK
	var talks: bool = does == BodyGesture.TALK
	if talks and not _was_talking:
		bounce.kick(tuning.talk_kick)
	_was_talking = talks
	gesture.step(delta, stance == STANDS and not loaded and not afloat, moving, does, toward)
	if not moving or (sidesteps and heed != Vector2.ZERO):
		_turn(at, does, toward)
	_bounce(delta, moving)
	_pick()
	if moving:
		_step_at += PlayerPose.fps(_gait(), true, facing.speed()) * delta
		frame = floori(_step_at) % maxi(_count(animation), 1)
		if limps and not afloat and frame * 2 < _count(animation):
			rise.y += 1.0
	elif afloat:
		_step_at += PlayerPose.fps(PlayerPose.Pose.FLOAT, false) * delta
		frame = floori(_step_at) % maxi(_count(animation), 1)
	else:
		_step_at = 0.0


## Whether its legs run.
func running() -> bool:
	return may_run and not loaded and not afloat and facing.moving() and facing.speed() >= tuning.run_tiles_s


## Shows it on `figure` (a Sprite2D or an AnimatedSprite2D with its origin at the feet's), `shift` whole
## pixels from its own place.
func draw_on(figure: Node2D, shift: Vector2 = Vector2.ZERO) -> void:
	if _frames == null or not _frames.has_animation(animation):
		return
	var still := figure as Sprite2D
	if still != null:
		var texture: Texture2D = _frames.get_frame_texture(animation, frame)
		if still.texture != texture:
			still.texture = texture
		still.flip_h = mirror
	var played := figure as AnimatedSprite2D
	if played != null:
		if played.sprite_frames != _frames:
			played.sprite_frames = _frames
		if played.is_playing() or played.animation != animation:
			played.stop()
			played.animation = animation
		played.frame = frame
		played.flip_h = mirror
	figure.scale = scale
	figure.position = shift + rise


## Whether it is drawn from the front and on its feet, as a mark drawn over the standing frame needs.
func fronts() -> bool:
	return Facing.row_name(facing.dir) == &"down"


## The way `dir` points, as a unit vector.
static func way(dir: Facing.Dir) -> Vector2:
	match dir:
		Facing.Dir.UP:
			return Vector2.UP
		Facing.Dir.LEFT:
			return Vector2.LEFT
		Facing.Dir.RIGHT:
			return Vector2.RIGHT
	return Vector2.DOWN


## The nearest player to `at` that `watcher`'s peer can see (on their feet or down, never hidden, held or
## gone), within `reach` pixels; null with none.
static func nearest_seen(watcher: Node, at: Vector2, reach: float) -> Node2D:
	if watcher == null or not watcher.is_inside_tree():
		return null
	var best: Node2D = null
	var best_px: float = reach
	for node: Node in watcher.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var player := node as PlayerBody
		if player == null or player.multiplayer != watcher.multiplayer or player.left_island or player.taken or player.captive_aboard:
			continue
		if player.stealth_state != MovementStep.Stealth.VISIBLE or (player.meters != null and player.meters.dead):
			continue
		var gap: float = player.global_position.distance_to(at)
		if gap <= best_px:
			best = player
			best_px = gap
	return best


# Looks for a player near and keeps or drops the one it looks at.
func _watch(delta: float, at: Vector2, watcher: Node) -> void:
	if not notices or watcher == null:
		seen = null
		return
	if seen != null and not is_instance_valid(seen):
		seen = null
	_company_s = maxf(_company_s - delta, 0.0)
	_near_s += delta
	_watch_in_s -= delta
	if _watch_in_s <= 0.0:
		_watch_in_s = tuning.watch_every_s
		var found: Node2D = nearest_seen(watcher, at, (tuning.forget_tiles if seen != null else tuning.notice_tiles) * TILE)
		if found != _near:
			_near = found
			_near_s = 0.0
		if found != null:
			_far_s = 0.0
			if found.global_position.distance_to(_seen_at) > TILE:
				# They went somewhere, or it did: worth a look again.
				_seen_at = found.global_position
				_company_s = tuning.company_look_s
	if _near == null or not is_instance_valid(_near):
		_far_s += delta
		if _far_s >= tuning.forget_after_s:
			seen = null
	elif _near_s >= tuning.notice_after_s:
		seen = _near
	if company and _company_s <= 0.0:
		seen = null


# The way a body that stands faces: what it works at, the one it talks to or looks at, then its rest.
func _turn(at: Vector2, does: StringName, toward: Vector2) -> void:
	if does != &"" and toward.length() >= FEET_PX:
		facing.turn(toward)
	elif gesture.now != &"" and gesture.toward.length() >= FEET_PX:
		facing.turn(gesture.toward)
	elif heed != Vector2.ZERO:
		facing.turn(heed)
	elif seen != null and is_instance_valid(seen):
		_look_at(seen.global_position - at)
	elif _still_s >= tuning.settle_s:
		facing.dir = home


# Turns to `way`, and not back and forth when it lies on the corner between two ways.
func _look_at(way: Vector2) -> void:
	if way.length() < FEET_PX:
		return
	var sideways: bool = facing.dir == Facing.Dir.LEFT or facing.dir == Facing.Dir.RIGHT
	var along: float = absf(way.x) if sideways else absf(way.y)
	var across: float = absf(way.y) if sideways else absf(way.x)
	if across > along and across < along * tuning.turn_hold:
		way = Vector2(way.x, 0.0) if sideways else Vector2(0.0, way.y)
	facing.turn(way)


func _bounce(delta: float, moving: bool) -> void:
	if moving and not _was_moving:
		bounce.kick(bounce.tuning.start_kick)
	elif _was_moving and not moving:
		bounce.kick(bounce.tuning.stop_kick)
	_was_moving = moving
	bounce.step(delta * _rate, not moving)
	if afloat or sunk_px > 0:
		# The water holds it: no spring, or the line it is cut at would go up and down with it.
		scale = Vector2.ONE
		rise = Vector2(0.0, PlayerPose.SWIM_DROP_PX if afloat else float(sunk_px))
		return
	scale = bounce.scale(FIGURE_PX)
	# About the feet, which never leave the ground but in a hop.
	rise = Vector2(0.0, roundf(FEET_PX * (1.0 - scale.y)) - bounce.hop_px())


# The frame of what it does now: its legs, its gesture, or how it rests.
func _pick() -> void:
	var row: StringName = Facing.row_name(facing.dir)
	var front: bool = row != &"side"
	mirror = facing.dir == Facing.Dir.LEFT or (front and mirrored)
	frame = 0
	if facing.moving() or afloat or loaded:
		animation = PlayerPose.animation(_gait(), facing.dir, facing.moving())
		if loaded and not afloat:
			animation = StringName("carry_%s" % row)
		return
	if asked != &"":
		animation = BodyGesture.animation(asked, row)
		frame = mini(asked_frame, maxi(_count(animation) - 1, 0))
		return
	if gesture.now != &"":
		var found: StringName = BodyGesture.animation(gesture.now, row)
		if _count(found) > 0:
			animation = found
			frame = mini(gesture.frame, _count(found) - 1)
			return
	animation = StringName("%s_%s" % [stance, row])
	if stance == SITS and gesture.eyes_shut:
		frame = 1


func _gait() -> PlayerPose.Pose:
	if afloat:
		return PlayerPose.Pose.SWIM
	return PlayerPose.Pose.RUN if running() else PlayerPose.Pose.WALK


func _count(of_animation: StringName) -> int:
	return _frames.get_frame_count(of_animation) if _frames != null and _frames.has_animation(of_animation) else 0
