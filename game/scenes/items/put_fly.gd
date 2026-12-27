class_name PutFly
extends Node2D
## de-la-mano-al-sitio (art-pass "What is put in goes out of the hands"): TakeFly the other way round: what a
## player puts into a site, onto a fire or into a locker goes out of their hands to the place where it will lie,
## on every peer (`CoopSession.show_put`), and their body bends to it. What draws that place asks here how much of
## it has arrived (`landed`), so nothing is seen there before, whichever reaches a client first, the state or the
## flight. Its clock is the watcher's (EarClock). Drawing only; it frees itself.

const GROUP: StringName = &"put_flies"
## Seconds in the air, longer from further off, and how high it goes: hardly a hop, or it hides the giver's face.
const LIFE_S: float = 0.22
const NEAR_PX: float = 24.0
const S_PER_PX: float = 0.004
const LONG_S: float = 0.4
const HOP_PX: float = 4.0
const HOP_PER_PX: float = 0.1
const HOP_MAX_PX: float = 9.0
## que-se-vea-el-pescao: from a body's feet to where the middle of an icon over its head is.
const OVER_HEAD_PX: float = 33.0
## The next kind leaves the hands this long after the one before.
const NEXT_S: float = 0.1
const OVER_Z: int = 3
## A thing that lies nearer than this to the line down their middle lies on no side of them (`down_way`).
const ASIDE_PX: float = 5.0
## The middle of a thing that names no place of its own for what goes into it (`put_spot`), from its cell's.
const MIDDLE_PX: Vector2 = Vector2(0.0, -4.0)
## Where the thing is in the hands of a body bent to it, from its feet, by the way it faces.
const HANDS: Dictionary[Vector2i, Vector2] = {
	Vector2i.RIGHT: Vector2(9.0, -9.0),
	Vector2i.LEFT: Vector2(-9.0, -9.0),
	Vector2i.DOWN: Vector2(0.0, -6.0),
	Vector2i.UP: Vector2(0.0, -12.0),
}

## Who puts it in, into what (a node that may name a kind's place: `put_spot`), what it is, how many of it lay
## there before (`landed`), and where it ends (global pixels).
var giver: PlayerBody = null
var into: Node2D = null
var item_id: StringName = &""
var had: int = 0
var place: Vector2 = Vector2.ZERO
var texture: Texture2D = null
## Where it starts (global pixels); INF: the giver's hands. A heavy find lies on the ground.
var from: Vector2 = Vector2.INF
## Seconds until it leaves the hands: the kinds go one after another.
var wait_s: float = 0.0
## cada-cual-en-su-fila: how many of it go in, and whether they were taken again on the way (`call_back`).
var count: int = 1
var is_taken: bool = false

var _age_s: float = -1.0
var _way: Vector2i = Vector2i.DOWN
var _lob_px: float = 0.0
var _at: Vector2 = Vector2.ZERO
var _is_down: bool = false


## Host: `by` has just put `count` of `id` into `thing`, where `before` of it lay. The session above it tells every
## peer; it is found by what it can do, for its scene loads the scenes of the things that call this.
static func tell(thing: Node2D, by: PlayerBody, id: StringName, before: int, count: int = 1) -> void:
	tell_all(thing, by, {id: before}, {id: count})


## The same for several kinds at once: how many of each lay there, and how many went in; `start` when they do not come from the hands.
static func tell_all(thing: Node2D, by: PlayerBody, before: Dictionary[StringName, int], put: Dictionary[StringName, int], start: Vector2 = Vector2.INF) -> void:
	var above: Node = thing.get_parent()
	while above != null and not above.has_method(&"show_put"):
		above = above.get_parent()
	if above != null and by != null and not put.is_empty():
		above.call(&"show_put", thing, by, before, put, start)


## How many of the `count` of `id` (&"": of anything) in `thing` are seen there now: all but what is on its way.
static func landed(thing: Node, id: StringName, count: int) -> int:
	var seen: int = count
	if not thing.is_inside_tree():
		return seen
	for node: Node in thing.get_tree().get_nodes_in_group(GROUP):
		var fly := node as PutFly
		if fly.into == thing and (id.is_empty() or fly.item_id == id):
			seen = mini(seen, fly.had)
	return seen


## cada-cual-en-su-fila: `id` was taken again from the thing in `session` where it lies at `at` (global pixels, TakeWatch).
## What of it is still on its way there goes no further and is seen no more; returns where each was, for the flight to who
## took it starts there. Until it would have landed it counts on as on its way (`landed`): the state without it may reach a
## client after this.
static func call_back(session: Node, id: StringName, at: Vector2) -> Array[Vector2]:
	var there: Array[PutFly] = []
	for node: Node in session.get_tree().get_nodes_in_group(GROUP):
		var fly := node as PutFly
		if fly.get_parent() == session and fly.item_id == id and not fly.is_taken:
			there.append(fly)
	var turned: Array[Vector2] = []
	for fly: PutFly in there:
		if there.any(func(other: PutFly) -> bool: return other.into == fly.into and other._goes_to(at)):
			turned.append(fly._turn_back())
	return turned


## The hand a thing that `by` lets go of leaves, for a place `down` on the ground (both in the body's parent's coordinates): the
## low one on the side it lies on (`down_way`). Facing away it goes down beyond the body; where it cannot lie there, by its side.
static func low_hand(by: PlayerBody, down: Vector2) -> Vector2:
	return low_hand_of(by, down_way(by, down))


## que-se-vea-el-pescao: `by`'s low hand on the side `way` where the figure is now, in the body's parent's coordinates: lower
## in the water.
static func low_hand_of(by: PlayerBody, way: Vector2i) -> Vector2:
	var look := by.get_node_or_null(^"Look") as PlayerLook
	return by.position + by.drawn_off + HANDS[way] + Vector2(0.0, 3.0 + (look.hands_drop() if look != null else 0.0))


## The way `by`'s figure is turned as it lays a thing `down`: as it stands, or to the side the thing lies on where that is not
## the side it faces. The host lays it by the way they last walked, and their work may have turned the figure since.
static func down_way(by: PlayerBody, down: Vector2) -> Vector2i:
	var way: Vector2i = _faced(by)
	var off: Vector2 = down - by.position - by.drawn_off
	if off.dot(Vector2(way)) > 0.0 or (absf(off.x) < ASIDE_PX and way != Vector2i.UP):
		return way
	return Vector2i.LEFT if off.x < 0.0 else Vector2i.RIGHT


## `by`'s figure bends, turned to `toward` from its feet (zero: as it stands). One who crouches is bent already, and only turns.
static func bend(by: PlayerBody, toward: Vector2 = Vector2.ZERO) -> void:
	var look := by.get_node_or_null(^"Look") as PlayerLook
	if look != null:
		look.look_for(toward)
		look.bounce_take(toward)


static func _faced(by: PlayerBody) -> Vector2i:
	var look := by.get_node_or_null(^"Look") as PlayerLook
	return Facing.way_of(look.facing_way()) if look != null else Vector2i.DOWN


func _init() -> void:
	add_to_group(GROUP)
	visible = false


func _process(delta: float) -> void:
	step(EarClock.s(delta))


## One frame of `delta` seconds of the watcher's.
func step(delta: float) -> void:
	if _is_down or not is_instance_valid(into) or not is_instance_valid(giver):
		queue_free()
		return
	if _age_s < 0.0:
		wait_s -= delta
		if wait_s > 0.0:
			return
		_leave()
	_age_s += delta
	var t: float = progress()
	if t >= 1.0:
		_land()
	z_index = OVER_Z if _is_over() else 0
	_at = (from.lerp(place, t) + Vector2(0.0, -sin(PI * t) * height_px())).round()
	# Its place among the others is where it lies on the ground: behind the giver's row while it is before them, and before the
	# row of what it goes into, however high in that its place is.
	global_position = _at if z_index > 0 else Vector2(_at.x, minf(giver.global_position.y - 1.0, maxf(_at.y, maxf(place.y, _row_of(_whole())) + 1.0)))
	visible = not is_taken
	queue_redraw()


## Whether it has left the hands.
func flying() -> bool:
	return _age_s >= 0.0


## The share of its flight done, 0 to 1.
func progress() -> float:
	return clampf(_age_s / flight_s(), 0.0, 1.0)


func flight_s() -> float:
	return clampf(LIFE_S + (from.distance_to(place) + 2.0 * _lob_px - NEAR_PX) * S_PER_PX, LIFE_S, LONG_S)


func height_px() -> float:
	return maxf(clampf(from.distance_to(place) * HOP_PER_PX, HOP_PX, HOP_MAX_PX), _lob_px)


# The giver bends, turned to where it goes; it starts at the hands as they are then.
func _leave() -> void:
	_age_s = 0.0
	# To where it stands, not to how high the thing goes: whoever is beside a fire would turn their back on it.
	var toward: Vector2 = (into.call(&"aim_from", giver.global_position) if into.has_method(&"aim_from") else into.global_position) - giver.global_position
	var look := giver.get_node_or_null(^"Look") as PlayerLook
	_way = _faced(giver)
	if toward.length() >= PlayerLook.FACE_PX and (look == null or not look.facing.moving()):
		_way = Facing.way_of(toward)
	if from == Vector2.INF:
		from = _hands(_way)
		# que-se-vea-el-pescao: what goes no higher than the head of one with their back to us would be behind them all the
		# way: it goes up over the head and down into its place.
		var feet: Vector2 = giver.global_position + giver.drawn_off
		if not _is_over() and place.y > feet.y - OVER_HEAD_PX and absf(place.x - feet.x) < PlayerLook.TILE_PX:
			_lob_px = (from.y + place.y) / 2.0 - feet.y + OVER_HEAD_PX
	bend(giver, toward)


# Where a thing is in the giver's hands as they are now, turned `way`.
func _hands(way: Vector2i) -> Vector2:
	var look := giver.get_node_or_null(^"Look") as PlayerLook
	return giver.global_position + giver.drawn_off + HANDS[way] + Vector2(0.0, look.hands_drop() if look != null else 0.0)


# Whether `at` is where its kind lies in what it goes into, for any number of them up to all there are with it.
func _goes_to(at: Vector2) -> bool:
	if not is_instance_valid(into) or not into.has_method(&"put_spot"):
		return false
	for took: int in range(1, had + count + 1):
		if (into.call(&"put_spot", item_id, 0, took) as Vector2).distance_to(at) < 1.0:
			return true
	return false


# It is seen no more. Returns where it was: in the hands, if it has not left them yet, and then nobody bends for it.
func _turn_back() -> Vector2:
	is_taken = true
	visible = false
	if flying():
		return _at
	_age_s = 0.0
	if from == Vector2.INF:
		from = _hands(_faced(giver)) if is_instance_valid(giver) else place
	return from


# Whether it goes over everybody: from all but a body that faces away, and from that one too where what it goes into is drawn
# over them. que-se-vea-el-pescao: that is a fire they stand on, or a thing whose row is before theirs; and they may walk
# there or off it while this is on its way.
func _is_over() -> bool:
	if _way != Vector2i.UP:
		return true
	var whole: Node2D = _whole()
	var look := whole.get_node_or_null(^"Look") as Node2D
	var level: int = look.z_index if look != null else 0
	return level > 0 or (level == 0 and giver.global_position.y - 1.0 <= _row_of(whole))


# cada-cual-en-su-fila: the row `whole` is sorted on, which for a fire is that of whoever stands on it (StructureLook).
func _row_of(whole: Node2D) -> float:
	var look: Node = whole.get_node_or_null(^"Look")
	return look.call(&"row") if look != null and look.has_method(&"row") else whole.global_position.y


# What stands among the others where it goes: that thing, or what it is a part of (a pot's fire).
func _whole() -> Node2D:
	var whole: Node2D = into
	while whole.get_parent() is Node2D and not (whole.get_parent() as Node2D).y_sort_enabled:
		whole = whole.get_parent() as Node2D
	return whole


# What draws the place has had its turn in this frame, so this lies there until the next.
func _land() -> void:
	_is_down = true
	remove_from_group(GROUP)
	if not is_taken and into.has_method(&"put_landed"):
		into.call(&"put_landed", item_id, place)


func _draw() -> void:
	var off: Vector2 = _at - global_position
	if texture != null:
		draw_texture(texture, off - (texture.get_size() / 2.0).floor())
	else:
		draw_rect(Rect2(off - Vector2(2.0, 2.0), Vector2(4.0, 4.0)), Color(0.95, 0.92, 0.84))
