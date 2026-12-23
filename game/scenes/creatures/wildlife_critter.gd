class_name WildlifeCritter
extends Node2D
## creature-tells "La desbandada": one ambient animal of a WildlifeView (a gull on the sand, a small
## crab). Drawing only. It stands at its `home`; when a threat comes within that threat's scare
## radius it waits its own short `react_s`, then gets away in the direction pointing from the threat
## (FLY: it crouches, then off and up until it is out of the picture; BURROW: a short run, then into the
## ground, one picture after another), stays gone until its spot has been clear for the kind's
## `return_s`, and comes back (los-bichos-vivos: flying in from the edge of the picture to land, or up out of
## its hole). A player walking up to it only makes it sidestep, or flutter out from under their feet. The
## view steps it; it reads nothing itself and writes nothing but its own drawing.
## la-tierra-viva: left alone it stands, looks, pecks and walks a few pixels in its own time
## (CritterBeats, a place beside its spot that no distance is measured from), and when its hours end it
## goes the same way it flees, scared by nobody.

enum State {
	IDLE,
	STARTLED,
	FLEE,
	AWAY,
	RETURN,
	ASLEEP,
	## la-tierra-viva: its hours are over and it goes, scared by nobody.
	LEAVE,
}

## el-animo-se-oye: it bolted from `at` (global pixels); `sound_id` is its kind's sound, empty for none.
signal scattered(at: Vector2, sound_id: StringName)
## los-bichos-vivos: a bird came down on its spot; a burrower began to dig (a-su-tiempo), and was all the way in the
## ground.
signal landed
signal digs
signal dug_in
## la-tierra-viva: it fluttered out from under a player's feet.
signal hopped

const TILE: float = 16.0
## Tiles per second of a sidestep and of the walk back to its spot.
const SIDESTEP_TILES_S: float = 2.0
## The steps' own beat, in frames a second.
const WALK_FPS: float = 8.0
const FLAP_FPS: float = 10.0
## A player this near (tiles) makes a flyer hop: how long it lasts, how high, and how long until the next.
const HOP_TILES: float = 0.6
const HOP_S: float = 0.35
const HOP_PX: float = 10.0
const HOP_AGAIN_S: float = 0.5
const SHADOW: PackedScene = preload("res://scenes/art/shadow.tscn")
## la-balsa-se-mece: the z a gull goes over a vessel's riders at; in the air over an island it is over the
## trees and the palms as well, whatever stands in front of its spot.
const OVER_Z: int = 2
## los-bichos-vivos: past its `flee_s` a bird flies on this much faster until it is out of the picture (at most
## OUT_S more), and comes in from EDGE_PX outside of it (never from farther than FAR_PX), down in the last
## LAND_S, its wings held open for BRAKE_S.
const OUT_SPEED: float = 1.5
const OUT_S: float = 6.0
const EDGE_PX: float = 20.0
const FAR_PX: float = 420.0
const LAND_S: float = 0.5
const BRAKE_S: float = 0.25
## The animation of a burrower going into the ground; coming out, its eyes wait this long above the sand
## (EYES of the way in) before the rest comes.
const BURROW: StringName = &"burrow"
const PEEP_S: float = 0.4
const EYES: float = 0.62
## The sand it throws up: seconds, and its two colours.
const SAND_S: float = 0.25
const SAND_LIGHT: Color = Color("#f6dcb4")
const SAND_DARK: Color = Color("#c08a5a")
## The share of its wait after which one whose spot is under water goes.
const WET_SHARE: float = 0.1

var kind: WildlifeKind = null
## Its spot, in the view's coordinates.
var home: Vector2 = Vector2.ZERO
var state: State = State.IDLE
## The way it went (or goes) to get away: a unit vector pointing from the threat.
var flee_dir: Vector2 = Vector2.ZERO
## Seconds it waits between noticing a threat and bolting.
var react_s: float = 0.0
## True for one that flies along with a crossing: it hovers at the kind's `sea_lift_px`.
var at_sea: bool = false
## la-balsa-se-mece: how it flies along with a vessel, null for one on land; true while it goes over the vessel
## to its other side.
var glide: GullGlide = null
var going_over: bool = false
## How many times it has scattered.
var scatters: int = 0
## la-tierra-viva: seconds after its hours end, or begin, that it goes or comes; 0 is at once and unseen.
var hours_wait_s: float = 0.0
## la-tierra-viva: the sea is over its spot: it does not wait that long to go.
var wet: bool = false
var beats: CritterBeats = null
var sprite: AnimatedSprite2D = null
var shadow: DropShadow = null

var _tuning: CreatureMotionTuning = CreatureMotionTuning.standard()
var _state_s: float = 0.0
var _calm_s: float = 0.0
var _hours_s: float = 0.0
var _lift: float = 0.0
# A pixel lower as it crouches; 0 on the ground to 1 all the way in it; where it comes in from, off its spot.
var _low: float = 0.0
var _dug: float = 0.0
var _from: Vector2 = Vector2.ZERO
var _facing: Vector2 = Vector2.DOWN
# Its own clock for wing beats, its walk's pictures so far, and whether it stepped aside this step.
var _anim_s: float = 0.0
var _strides: float = 0.0
var _stepping: bool = false
# A hop: seconds into it (-1 for none), from where to where.
var _hop_s: float = -1.0
var _hop_from: Vector2 = Vector2.ZERO
var _hop_to: Vector2 = Vector2.ZERO
var _hop_wait_s: float = 0.0
var _sand_s: float = -1.0
# The animation last looked up, by state and facing.
var _named: Dictionary[StringName, StringName] = {}


static func make(of_kind: WildlifeKind, at: Vector2, wait_s: float, facing: Vector2 = Vector2.DOWN) -> WildlifeCritter:
	var made := WildlifeCritter.new()
	made.kind = of_kind
	made.home = at
	made.position = at
	made.react_s = wait_s
	made._facing = facing
	var own_seed: int = hash([String(of_kind.id), Vector2i(at), int(wait_s * 1000.0)])
	made.beats = CritterBeats.new(own_seed, -1.0 if facing.x < 0.0 else 1.0)
	made._anim_s = float(posmod(own_seed, 1000)) / 1000.0
	made.shadow = SHADOW.instantiate() as DropShadow
	made.shadow.name = &"Shadow"
	made.add_child(made.shadow)
	made.sprite = AnimatedSprite2D.new()
	made.sprite.name = &"Sprite"
	made.sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	made.sprite.sprite_frames = of_kind.frames
	made.sprite.scale = Vector2.ONE * of_kind.draw_scale
	made.sprite.modulate = of_kind.tint
	made.add_child(made.sprite)
	made._pose()
	return made


## The nearest threat that reaches `at`: (x, y, its radius in pixels) entries. Returns its place, or
## Vector2.INF when none reaches.
static func reaching(threats: PackedVector3Array, at: Vector2) -> Vector2:
	var best := Vector2.INF
	var best_gap: float = INF
	for threat: Vector3 in threats:
		var from := Vector2(threat.x, threat.y)
		var gap: float = from.distance_to(at)
		if gap <= threat.z and gap < best_gap:
			best = from
			best_gap = gap
	return best


## The unit vector pointing from `threat` to `at` (up when they coincide).
static func away(threat: Vector2, at: Vector2) -> Vector2:
	var dir: Vector2 = at - threat
	return dir.normalized() if dir.length() > 0.001 else Vector2.UP


## Asleep or gone from the first moment (an island reached outside its hours).
func rest_now() -> void:
	_enter(State.ASLEEP)
	_pose()


## One step: `threats` as (x, y, radius px) and `players` as places, all in the view's coordinates;
## `out` is false in a day phase the kind is not out in.
func step(delta: float, threats: PackedVector3Array, players: PackedVector2Array, out: bool) -> void:
	_state_s += delta
	_anim_s += delta
	_stepping = false
	_low = 0.0
	var was: Vector2 = position + beats.place
	if glide != null:
		glide.step(delta)
	_hours_s = 0.0 if out == (state != State.ASLEEP) else _hours_s + delta
	match state:
		State.IDLE:
			_idle(delta, threats, players, out)
		State.STARTLED:
			if _state_s >= react_s - _tuning.crouch_s:
				_low = 1.0
			if _state_s >= react_s:
				_enter(State.FLEE)
				scatters += 1
				scattered.emit(global_position, kind.scatter_sound_id)
		State.FLEE, State.LEAVE:
			_flee(delta)
		State.AWAY:
			_calm_s = 0.0 if reaching(threats, home) != Vector2.INF else _calm_s + delta
			if _calm_s >= kind.return_s:
				_enter(State.RETURN if out else State.ASLEEP)
		State.RETURN:
			_return()
		State.ASLEEP:
			if out and _hours_s >= hours_wait_s and reaching(threats, home) == Vector2.INF:
				_enter(State.RETURN)
	if _sand_s >= 0.0:
		_sand_s += delta
		if _sand_s >= SAND_S:
			_sand_s = -1.0
		queue_redraw()
	var went: float = (position + beats.place).distance_to(was)
	# At a run no more pictures a second than any animal shows; at its own walk each step is a step.
	var most: float = _tuning.max_step_fps * delta if state in [State.FLEE, State.LEAVE] else INF
	_strides += minf(went / kind.stride_px, most) if kind.stride_px > 0.0 else delta * WALK_FPS
	_pose()


func _idle(delta: float, threats: PackedVector3Array, players: PackedVector2Array, out: bool) -> void:
	_lift = _sea_lift()
	if _state_s < _tuning.crouch_s and not at_sea:
		_low = 1.0
	var threat: Vector2 = reaching(threats, position)
	if threat != Vector2.INF:
		flee_dir = away(threat, position)
		_facing = flee_dir
		beats.startle(kind.rest_s)
		_hop_s = -1.0
		_enter(State.STARTLED)
		return
	if not out and _hours_s >= hours_wait_s * (WET_SHARE if wet else 1.0):
		if hours_wait_s <= 0.0:
			_enter(State.ASLEEP)
			return
		flee_dir = Vector2(beats.side, -0.35).normalized()
		_facing = flee_dir
		_enter(State.LEAVE)
		return
	if at_sea:
		position = position.move_toward(home, SIDESTEP_TILES_S * TILE * delta)
		return
	if _hop_s >= 0.0:
		_hop(delta)
		return
	_hop_wait_s = maxf(_hop_wait_s - delta, 0.0)
	# A player close by: a sidestep, never farther than its shy distance from its spot.
	var shy_px: float = kind.shy_tiles * TILE
	var step_px: float = SIDESTEP_TILES_S * TILE * delta
	for player: Vector2 in players:
		if shy_px <= 0.0 or player.distance_to(position) >= shy_px:
			continue
		beats.startle(kind.rest_s)
		if kind.escape == WildlifeKind.Escape.FLY and player.distance_to(position) < HOP_TILES * TILE:
			if _hop_wait_s <= 0.0:
				_begin_hop(player, shy_px)
			return
		var next: Vector2 = position + away(player, position) * step_px
		if next.distance_to(home) <= shy_px:
			position = next
			_facing = away(player, position)
			_stepping = true
		return
	if position != home:
		var back: Vector2 = position.move_toward(home, step_px)
		for player: Vector2 in players:
			if shy_px > 0.0 and player.distance_to(back) < shy_px:
				# Somebody stands in its way home: it waits where it is.
				return
		_facing = home - position
		position = back
		_stepping = true
		return
	beats.step(delta, kind)
	_facing = Vector2(beats.side, 0.0)


# Out from under a player's feet, to whichever side of its spot is farthest from them.
func _begin_hop(player: Vector2, shy_px: float) -> void:
	var best_gap: float = -1.0
	for turn: int in 8:
		var to: Vector2 = home + (Vector2.RIGHT.rotated(TAU * float(turn) / 8.0) * shy_px * 0.9).round()
		if to.distance_to(player) > best_gap:
			best_gap = to.distance_to(player)
			_hop_to = to
	_hop_from = position
	_hop_s = 0.0
	_facing = _hop_to - _hop_from
	hopped.emit()


func _hop(delta: float) -> void:
	_hop_s += delta
	var t: float = clampf(_hop_s / HOP_S, 0.0, 1.0)
	position = _hop_from.lerp(_hop_to, t).round()
	_lift = roundf(HOP_PX * 4.0 * t * (1.0 - t))
	if t >= 1.0:
		_hop_s = -1.0
		_hop_wait_s = HOP_AGAIN_S


# Getting away, or going home for the night (LEAVE): a flyer off and up, whole until it is out of the
# picture; a digger a few steps and into the sand.
func _flee(delta: float) -> void:
	var t: float = clampf(_state_s / maxf(kind.flee_s, 0.001), 0.0, 1.0)
	var step_px: float = kind.flee_speed_tiles_s * TILE * delta
	if kind.escape == WildlifeKind.Escape.FLY:
		position += flee_dir * step_px * (OUT_SPEED if t >= 1.0 else 1.0)
		_lift = _sea_lift() + roundf(kind.flee_lift_px * (1.0 - (1.0 - t) * (1.0 - t)))
		# Neither the bird, high over its place, nor its shadow is seen to go.
		if t < 1.0 or ((_in_picture() or _in_picture(sprite.position)) and _state_s < kind.flee_s + OUT_S):
			return
	else:
		var dig_from: float = maxf(kind.flee_s - kind.burrow_s, 0.0)
		if _state_s < dig_from:
			position += flee_dir * step_px
		else:
			if _dug <= 0.0:
				_sand_s = 0.0
				digs.emit()
			_dug = clampf((_state_s - dig_from) / maxf(kind.burrow_s, 0.001), 0.001, 1.0)
		if t < 1.0:
			return
		dug_in.emit()
	_calm_s = 0.0
	_enter(State.AWAY if state == State.FLEE else State.ASLEEP)


# Back to its spot: a bird in from the edge of the picture, wings open as it brakes, and down; a burrower's
# eyes, then all of it.
func _return() -> void:
	if kind.escape == WildlifeKind.Escape.BURROW:
		var up: float = clampf((_state_s - PEEP_S) / maxf(kind.fade_in_s - PEEP_S, 0.001), 0.0, 1.0)
		_dug = EYES * (1.0 - up)
		if up >= 1.0:
			_sand_s = 0.0
			_enter(State.IDLE)
		return
	var flight_s: float = _flight_s()
	var left: float = clampf(1.0 - _state_s / maxf(flight_s, 0.001), 0.0, 1.0)
	position = home + (_from * left).round()
	_facing = -_from if _from != Vector2.ZERO else _facing
	var down: float = clampf(left * flight_s / LAND_S, 0.0, 1.0)
	_lift = _sea_lift() + roundf(kind.flee_lift_px * down * down * (3.0 - 2.0 * down))
	if left <= 0.0:
		position = home
		if at_sea:
			# Beside the vessel again, in the air: it lands on nothing.
			_facing = Vector2.UP
		else:
			_sand_s = 0.0
			landed.emit()
		_enter(State.IDLE)


func _flight_s() -> float:
	return _from.length() / maxf(kind.flee_speed_tiles_s * OUT_SPEED * TILE, 1.0)


func _enter(next: State) -> void:
	state = next
	_state_s = 0.0
	_dug = 0.0
	match next:
		State.RETURN:
			beats.reset(kind.rest_s)
			position = home
			_lift = _sea_lift()
			_from = _way_in() if kind.escape == WildlifeKind.Escape.FLY else Vector2.ZERO
			if kind.escape == WildlifeKind.Escape.BURROW:
				_dug = EYES
			elif _from != Vector2.ZERO:
				position = home + _from.round()
				_lift += kind.flee_lift_px
		State.IDLE:
			_hop_s = -1.0
			beats.side = -1.0 if _facing.x < 0.0 else 1.0
		State.AWAY, State.ASLEEP:
			_hours_s = 0.0


# Whether the point `at` from its place is in the picture, or nearly.
func _in_picture(at: Vector2 = Vector2.ZERO) -> bool:
	return is_inside_tree() and get_viewport_rect().grow(EDGE_PX).has_point(get_global_transform_with_canvas() * at)


# How far off its spot the edge of the picture is, on the nearer side; zero when its spot is out of it.
func _way_in() -> Vector2:
	if not _in_picture():
		return Vector2.ZERO
	var at: Vector2 = get_global_transform_with_canvas().origin
	var wide: float = get_viewport_rect().size.x
	var scale_x: float = maxf(get_global_transform_with_canvas().get_scale().x, 0.01)
	var gap: float = (minf(at.x, wide - at.x) + EDGE_PX) / scale_x
	return Vector2((-1.0 if at.x < wide - at.x else 1.0) * minf(gap, FAR_PX), -gap / 6.0)


# How it is drawn now: which picture, where the sprite sits (its feet on its place, lifted while in the
# air) and its shadow on the ground.
func _pose() -> void:
	visible = state != State.AWAY and state != State.ASLEEP
	if sprite == null or kind.frames == null or not visible:
		return
	var going: bool = state in [State.FLEE, State.LEAVE]
	var flying: bool = (kind.escape == WildlifeKind.Escape.FLY and (going or state == State.RETURN)) or at_sea or _hop_s >= 0.0
	var digging: bool = _dug > 0.0 and kind.frames.has_animation(BURROW)
	var frames: SpriteFrames = kind.frames
	var wanted: StringName = kind.idle_state
	var frame: int = 0
	if digging:
		wanted = BURROW
		frame = mini(floori(_dug * float(_count(frames, BURROW))), _count(frames, BURROW) - 1)
	elif flying:
		wanted = kind.flee_state
		frame = floori(_anim_s * FLAP_FPS)
		if glide != null and not going:
			# la-balsa-se-mece: at sea its own flight says which picture, and when its wings are still.
			frame = glide.frame
		elif state == State.RETURN and _flight_s() - _state_s < BRAKE_S:
			frame = 1
	elif going:
		wanted = kind.flee_state
		frame = floori(_strides)
	elif state == State.IDLE and (_stepping or beats.act == CritterBeats.Act.WALK):
		wanted = kind.walk_state
		frame = floori(_strides)
	elif state == State.IDLE and beats.act == CritterBeats.Act.BEAT:
		frames = kind.beat_frames
		wanted = kind.beat_state
		frame = floori(fposmod(beats.clock_s, kind.beat_s) / kind.beat_s * float(_count(frames, wanted)))
	var animation: StringName = BURROW if digging else _animation(frames, wanted)
	if animation.is_empty():
		return
	if sprite.sprite_frames != frames:
		sprite.sprite_frames = frames
	if sprite.animation != animation:
		sprite.animation = animation
	sprite.frame = posmod(frame, frames.get_frame_count(animation))
	sprite.flip_h = CreatureAnim.flipped(animation, _facing)
	var height: float = frames.get_frame_texture(animation, 0).get_size().y
	# la-balsa-se-mece: at sea it drifts round its place, and so does its shadow on the water, which is not
	# drawn over the vessel.
	var at: Vector2 = beats.place + (glide.offset() if glide != null else Vector2.ZERO)
	sprite.position = at + Vector2(0.0, (kind.foot_px - height / 2.0) * sprite.scale.y - roundf(_lift) + _low)
	sprite.z_index = OVER_Z if _lift > _tuning.high_px and not at_sea else 0
	shadow.visible = not digging and not going_over
	shadow.position = at + Vector2(0.0, kind.foot_px * sprite.scale.y - 1.0)
	shadow.size = DropShadow.Size.SMALL if _lift >= _tuning.high_px or kind.escape == WildlifeKind.Escape.BURROW else DropShadow.Size.MEDIUM


# How high it flies along with a vessel; on the ground on land.
func _sea_lift() -> float:
	if not at_sea:
		return 0.0
	return glide.lift(kind.sea_lift_px) if glide != null else kind.sea_lift_px


## la-balsa-se-mece: it goes over the vessel, `way` (a unit vector), or has come to its other side (Vector2.ZERO).
func go_over(way: Vector2) -> void:
	going_over = way != Vector2.ZERO
	z_as_relative = not going_over
	z_index = OVER_Z if going_over else 0
	if state == State.IDLE:
		_facing = way if going_over else Vector2.UP


# The animation of `frames` for `wanted` and the way it faces, looked up once each.
func _animation(frames: SpriteFrames, wanted: StringName) -> StringName:
	var key := StringName("%s_%s" % [wanted, CreatureAnim.facing_suffix(_facing)])
	if not _named.has(key):
		_named[key] = CreatureAnim.pick(frames.get_animation_names(), wanted, _facing, wanted == kind.flee_state)
	return _named[key]


static func _count(frames: SpriteFrames, animation: StringName) -> int:
	return frames.get_frame_count(animation) if frames != null and frames.has_animation(animation) else 1


# The sand it throws up as it digs or lands: four grains, out and down again in three steps.
func _draw() -> void:
	if _sand_s < 0.0:
		return
	var stage: int = mini(floori(_sand_s / SAND_S * 3.0), 2)
	var foot: Vector2 = (beats.place + Vector2(0.0, kind.foot_px * kind.draw_scale - 1.0)).round()
	for grain: int in 4:
		var out: float = (-1.0 if grain % 2 == 0 else 1.0) * float(3 + stage + (grain >> 1) * 2)
		var up: float = [1.0, 3.0, 0.0][stage] + float(grain >> 1)
		draw_rect(Rect2(foot + Vector2(out, -up), Vector2.ONE), SAND_LIGHT if grain < 2 else SAND_DARK)
