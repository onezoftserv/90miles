class_name WildlifeCritter
extends Node2D
## creature-tells "La desbandada": one ambient animal of a WildlifeView (a gull on the sand, a small
## crab). Drawing only. It stands at its `home`; when a threat comes within that threat's scare
## radius it waits its own short `react_s`, then gets away in the direction pointing from the threat
## (FLY: it crouches, then off and up until it is out of the picture; BURROW: a short run, then into the
## ground, one picture after another), stays gone until its spot has been clear for the kind's
## `return_s`, and comes back (los-bichos-vivos: flying in from the edge of the picture to land, or up out of
## its hole). A player walking up to it only makes it sidestep. Each has its own clock and its shadow. The
## view steps it; it reads nothing itself and writes nothing but its own drawing.

enum State {
	IDLE,
	STARTLED,
	FLEE,
	AWAY,
	RETURN,
	ASLEEP,
}

## el-animo-se-oye: it bolted from `at` (global pixels); `sound_id` is its kind's sound, empty for none.
signal scattered(at: Vector2, sound_id: StringName)
## los-bichos-vivos: a bird came down on its spot; a burrower began to dig (a-su-tiempo), and was all the way in the
## ground.
signal landed
signal digs
signal dug_in

const TILE: float = 16.0
## The animation of a burrower going into the ground.
const BURROW: StringName = &"burrow"
## Tiles per second of a sidestep and of the walk back to its spot.
const SIDESTEP_TILES_S: float = 2.0
const SHADOW: PackedScene = preload("res://scenes/art/shadow.tscn")
## la-balsa-se-mece: the z a gull goes over a vessel's riders at.
const OVER_Z: int = 2
## los-bichos-vivos: past its `flee_s` a bird flies on this much faster until it is out of the picture (at most
## OUT_S more), and comes in from EDGE_PX outside of it (never from farther than FAR_PX), down in the last LAND_S.
const OUT_SPEED: float = 1.5
const OUT_S: float = 6.0
const EDGE_PX: float = 20.0
const FAR_PX: float = 420.0
const LAND_S: float = 0.5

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
var sprite: AnimatedSprite2D = null
var shadow: DropShadow = null

var _tuning: CreatureMotionTuning = CreatureMotionTuning.standard()
var _pace: CreaturePace = null
## What the pace reads of a creature's art: this kind's stride and rest.
var _entry: CreatureArtEntry = null
var _low: float = 0.0
## 0 on the ground to 1 all the way in it.
var _dug: float = 0.0
var _digging: bool = false
## Where it comes in from, off its spot.
var _from: Vector2 = Vector2.ZERO
var _state_s: float = 0.0
var _calm_s: float = 0.0
var _lift: float = 0.0
var _facing: Vector2 = Vector2.DOWN


static func make(of_kind: WildlifeKind, at: Vector2, wait_s: float, facing: Vector2 = Vector2.DOWN) -> WildlifeCritter:
	var made := WildlifeCritter.new()
	made.kind = of_kind
	made.home = at
	made.position = at
	made.react_s = wait_s
	made._facing = facing
	made.sprite = AnimatedSprite2D.new()
	made.sprite.name = &"Sprite"
	made.sprite.sprite_frames = of_kind.frames
	made.sprite.scale = Vector2.ONE * of_kind.draw_scale
	made.sprite.modulate = of_kind.tint
	made.shadow = SHADOW.instantiate() as DropShadow
	made.add_child(made.shadow)
	made.add_child(made.sprite)
	made._pace = CreaturePace.new(StringName("%s %s %s" % [of_kind.id, at, wait_s]))
	made._entry = CreatureArtEntry.new()
	made._entry.stride_px = of_kind.stride_px
	made._entry.idle_rest_s = of_kind.idle_rest_s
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


## One step: `threats` as (x, y, radius px) and `players` as places, all in the view's coordinates;
## `out` is false in a day phase the kind is not out in.
func step(delta: float, threats: PackedVector3Array, players: PackedVector2Array, out: bool) -> void:
	_state_s += delta
	_low = 0.0
	var was: Vector2 = position
	if glide != null:
		glide.step(delta)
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
		State.FLEE:
			_flee(delta)
		State.AWAY:
			_calm_s = 0.0 if reaching(threats, home) != Vector2.INF else _calm_s + delta
			if _calm_s >= kind.return_s:
				_enter(State.RETURN if out else State.ASLEEP)
		State.RETURN:
			_return()
		State.ASLEEP:
			if out:
				_enter(State.RETURN)
	_pose(delta, position.distance_to(was))


func _idle(delta: float, threats: PackedVector3Array, players: PackedVector2Array, out: bool) -> void:
	visible = true
	_lift = _sea_lift()
	if _state_s < _tuning.crouch_s and not at_sea:
		_low = 1.0
	var threat: Vector2 = reaching(threats, position)
	if threat != Vector2.INF:
		flee_dir = away(threat, position)
		_facing = flee_dir
		_enter(State.STARTLED)
		return
	if not out:
		visible = false
		_enter(State.ASLEEP)
		return
	# A player close by: a sidestep, never farther than its shy distance from its spot.
	var shy_px: float = kind.shy_tiles * TILE
	var step_px: float = SIDESTEP_TILES_S * TILE * delta
	for player: Vector2 in players:
		if shy_px > 0.0 and player.distance_to(position) < shy_px:
			var next: Vector2 = position + away(player, position) * step_px
			if next.distance_to(home) <= shy_px:
				position = next
				_facing = away(player, position)
			return
	position = position.move_toward(home, step_px)


func _flee(delta: float) -> void:
	var t: float = clampf(_state_s / maxf(kind.flee_s, 0.001), 0.0, 1.0)
	var step_px: float = kind.flee_speed_tiles_s * TILE * delta
	if kind.escape == WildlifeKind.Escape.FLY:
		position += flee_dir * step_px * (OUT_SPEED if t >= 1.0 else 1.0)
		_lift = _sea_lift() + roundf(kind.flee_lift_px * (1.0 - (1.0 - t) * (1.0 - t)))
		if t < 1.0 or (_in_picture() and _state_s < kind.flee_s + OUT_S):
			return
	else:
		var dig_from: float = maxf(kind.flee_s - kind.burrow_s, 0.0)
		if _state_s < dig_from:
			position += flee_dir * step_px
		else:
			if not _digging:
				_digging = true
				digs.emit()
			_dug = clampf((_state_s - dig_from) / maxf(kind.burrow_s, 0.001), 0.0, 1.0)
		if t < 1.0:
			return
	if kind.escape == WildlifeKind.Escape.BURROW:
		dug_in.emit()
	visible = false
	_calm_s = 0.0
	_enter(State.AWAY)


# Back to its spot: a bird in from the edge of the picture and down, a burrower up out of its hole.
func _return() -> void:
	if kind.escape == WildlifeKind.Escape.BURROW:
		position = home
		_dug = 1.0 - clampf(_state_s / maxf(kind.fade_in_s, 0.001), 0.0, 1.0)
		if _dug <= 0.0:
			_enter(State.IDLE)
		return
	var flight_s: float = _from.length() / maxf(kind.flee_speed_tiles_s * OUT_SPEED * TILE, 1.0)
	var left: float = clampf(1.0 - _state_s / maxf(flight_s, 0.001), 0.0, 1.0)
	position = home + _from * left
	_facing = -_from if _from != Vector2.ZERO else _facing
	var down: float = clampf(left * flight_s / LAND_S, 0.0, 1.0)
	_lift = _sea_lift() + roundf(kind.flee_lift_px * down * down * (3.0 - 2.0 * down))
	if left <= 0.0:
		position = home
		if at_sea:
			# Beside the vessel again, in the air: it lands on nothing.
			_facing = Vector2.UP
		else:
			landed.emit()
		_enter(State.IDLE)


func _enter(next: State) -> void:
	state = next
	_state_s = 0.0
	_digging = false
	if next == State.FLEE or next == State.AWAY:
		_dug = 0.0
	if next == State.RETURN:
		visible = true
		position = home
		_from = _way_in() if kind.escape == WildlifeKind.Escape.FLY else Vector2.ZERO
		_dug = 1.0 if kind.escape == WildlifeKind.Escape.BURROW else 0.0
		_lift = _sea_lift()


func _in_picture() -> bool:
	return is_inside_tree() and get_viewport_rect().grow(EDGE_PX).has_point(get_global_transform_with_canvas().origin)


# How far off its spot the edge of the picture is, on the nearer side; zero when its spot is out of it.
func _way_in() -> Vector2:
	if not _in_picture():
		return Vector2.ZERO
	var at: Vector2 = get_global_transform_with_canvas().origin
	var wide: float = get_viewport_rect().size.x
	var scale_x: float = maxf(get_global_transform_with_canvas().get_scale().x, 0.01)
	var gap: float = (minf(at.x, wide - at.x) + EDGE_PX) / scale_x
	return Vector2((-1.0 if at.x < wide - at.x else 1.0) * minf(gap, FAR_PX), -gap / 6.0)


# The animation, its picture, and where the sprite sits: its feet on the animal's place, lifted while in
# the air; its shadow under it.
func _pose(delta: float, travel_px: float) -> void:
	if sprite == null or kind.frames == null:
		return
	var flying: bool = kind.escape == WildlifeKind.Escape.FLY and (state == State.FLEE or state == State.RETURN)
	var moving: bool = state == State.FLEE or flying or (at_sea and state != State.AWAY)
	var wanted: StringName = kind.flee_state if moving else kind.idle_state
	var digging: bool = _dug > 0.0 and kind.frames.has_animation(BURROW)
	var animation: StringName = BURROW if digging else CreatureAnim.pick(kind.frames.get_animation_names(), wanted, _facing, moving)
	if animation.is_empty():
		return
	var started: bool = sprite.animation != animation or (not sprite.is_playing() and kind.frames.get_animation_loop(animation))
	if started:
		sprite.play(animation)
	if digging:
		sprite.speed_scale = 0.0
		var count: int = kind.frames.get_frame_count(BURROW)
		sprite.frame = mini(floori(_dug * float(count)), count - 1)
	elif glide != null and state != State.FLEE:
		# la-balsa-se-mece: at sea its own flight says which picture, and when its wings are still.
		sprite.speed_scale = 0.0
		sprite.frame = mini(glide.frame, kind.frames.get_frame_count(animation) - 1)
	else:
		_pace.show(sprite, _entry, animation, 0.0, travel_px, delta, started)
	sprite.flip_h = CreatureAnim.flipped(animation, _facing)
	var height: float = kind.frames.get_frame_texture(animation, 0).get_size().y
	# la-balsa-se-mece: at sea it drifts round its place, and so does its shadow on the water, which is not
	# drawn over the vessel.
	var drift: Vector2 = glide.offset() if glide != null else Vector2.ZERO
	sprite.position = drift + Vector2(0.0, (kind.foot_px - height / 2.0) * sprite.scale.y - _lift + _low)
	shadow.visible = _dug <= 0.0 and not going_over
	shadow.position = drift + Vector2(0.0, kind.foot_px * kind.draw_scale - 1.0)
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
