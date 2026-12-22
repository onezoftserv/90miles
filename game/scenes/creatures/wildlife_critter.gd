class_name WildlifeCritter
extends Node2D
## creature-tells "La desbandada": one ambient animal of a WildlifeView (a gull on the sand, a small
## crab). Drawing only. It stands at its `home`; when a threat comes within that threat's scare
## radius it waits its own short `react_s`, then gets away in the direction pointing from the threat
## (FLY: off and up, fading; BURROW: a short run, then into the ground), stays gone until its spot
## has been clear for the kind's `return_s`, and shows again. A player walking up to it only makes
## it sidestep. The view steps it; it reads nothing itself and writes nothing but its own drawing.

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

const TILE: float = 16.0
## Tiles per second of a sidestep and of the walk back to its spot.
const SIDESTEP_TILES_S: float = 2.0
## la-balsa-se-mece: the shadow a gull at sea leaves on the water, and the z it goes over the riders at.
const SHADOW: Color = Color(0.133333, 0.12549, 0.203922, 0.5)
const OVER_Z: int = 2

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

var _state_s: float = 0.0
var _calm_s: float = 0.0
var _lift: float = 0.0
var _facing: Vector2 = Vector2.DOWN
var _shadow_at: Vector2 = Vector2.INF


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
	made.add_child(made.sprite)
	made._show(1.0, 1.0)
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
	if glide != null:
		glide.step(delta)
	match state:
		State.IDLE:
			_idle(delta, threats, players, out)
		State.STARTLED:
			if _state_s >= react_s:
				_enter(State.FLEE)
				scatters += 1
				scattered.emit(global_position, kind.scatter_sound_id)
		State.FLEE:
			_flee(delta)
		State.AWAY:
			_calm_s = 0.0 if reaching(threats, home) != Vector2.INF else _calm_s + delta
			if _calm_s >= kind.return_s:
				position = home
				_enter(State.RETURN if out else State.ASLEEP)
		State.RETURN:
			var t: float = clampf(_state_s / maxf(kind.fade_in_s, 0.001), 0.0, 1.0)
			_show(t, 1.0)
			if t >= 1.0:
				_enter(State.IDLE)
		State.ASLEEP:
			if out:
				_enter(State.RETURN)
	_pose()
	_shade()


func _idle(delta: float, threats: PackedVector3Array, players: PackedVector2Array, out: bool) -> void:
	_show(1.0, 1.0)
	_lift = _sea_lift()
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
	if kind.escape == WildlifeKind.Escape.FLY:
		position += flee_dir * kind.flee_speed_tiles_s * TILE * delta
		_lift = _sea_lift() + kind.flee_lift_px * t
		_show(1.0 - t * t, 1.0)
	else:
		var dig_from: float = maxf(kind.flee_s - kind.burrow_s, 0.0)
		if _state_s < dig_from:
			position += flee_dir * kind.flee_speed_tiles_s * TILE * delta
		else:
			_show(1.0, 1.0 - clampf((_state_s - dig_from) / maxf(kind.burrow_s, 0.001), 0.0, 1.0))
	if t >= 1.0:
		visible = false
		_calm_s = 0.0
		_enter(State.AWAY)


func _enter(next: State) -> void:
	state = next
	_state_s = 0.0
	if next == State.RETURN:
		visible = true
		_lift = _sea_lift()
		_show(0.0, 1.0)


# How it is drawn: `alpha`, and `standing` of its height out of the ground (a burrower sinks).
func _show(alpha: float, standing: float) -> void:
	visible = alpha > 0.0 and standing > 0.0
	if sprite == null:
		return
	sprite.modulate = Color(kind.tint.r, kind.tint.g, kind.tint.b, kind.tint.a * alpha)
	sprite.scale = Vector2(kind.draw_scale, kind.draw_scale * maxf(standing, 0.05))


# The animation and where the sprite sits: its feet on the animal's place, lifted while in the air.
func _pose() -> void:
	if sprite == null or kind.frames == null:
		return
	var moving: bool = state == State.FLEE or (at_sea and state != State.AWAY)
	var wanted: StringName = kind.flee_state if moving else kind.idle_state
	var animation: StringName = CreatureAnim.pick(kind.frames.get_animation_names(), wanted, _facing, moving)
	if animation.is_empty():
		return
	var gliding: bool = glide != null and state != State.FLEE
	if gliding:
		# la-balsa-se-mece: at sea its own flight says which frame, and when its wings are still.
		if sprite.animation != animation or sprite.is_playing():
			sprite.play(animation)
			sprite.pause()
		sprite.frame = mini(glide.frame, kind.frames.get_frame_count(animation) - 1)
	elif sprite.animation != animation or not sprite.is_playing():
		sprite.play(animation)
	sprite.flip_h = CreatureAnim.flipped(animation, _facing)
	var height: float = kind.frames.get_frame_texture(animation, 0).get_size().y
	sprite.position = Vector2(0.0, (kind.foot_px - height / 2.0) * sprite.scale.y - _lift)
	if gliding and not going_over:
		sprite.position += glide.offset()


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


# The small shadow a gull at sea leaves on the water under it.
func _shade() -> void:
	var at := Vector2.INF
	if glide != null and not going_over and (state == State.IDLE or state == State.STARTLED):
		at = glide.offset()
	if at != _shadow_at:
		_shadow_at = at
		queue_redraw()


func _draw() -> void:
	if _shadow_at != Vector2.INF:
		draw_rect(Rect2(_shadow_at + Vector2(-2.0, -1.0), Vector2(5.0, 1.0)), SHADOW)
		draw_rect(Rect2(_shadow_at + Vector2(-3.0, 0.0), Vector2(7.0, 1.0)), SHADOW)
