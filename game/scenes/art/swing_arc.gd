class_name SwingArc
extends Node2D
## la-pelea: a swing drawn on every peer, from the swinger towards what it swung at (or the way it faces on a
## miss). las-manos-en-la-obra D1, D2 ("A swing, then its blow"): three frames in step with the body's own
## swing. The tool goes back, the stroke crosses all at once with the tool at its far end, and a thin trail
## hangs while the arm comes down. A blade cuts, a spear thrusts, a fist jabs, and a thing thrown leaves the
## hand. The tool is its own icon in quarter turns, never blurred. What the blow does to its target
## (`HitFlash`, `DeathPuff`) waits for the stroke through `until_blow`; the hit itself is long applied.
## Drawing only; it frees itself.

enum Style { SLASH, THRUST, JAB, THROW }

const GROUP: StringName = &"swing_arcs"
const FRAMES: int = 3
const OVER_Z: int = 3
## The stroke's frame, and how far into the swing the blow is seen to land, as a share of its life: a breath
## after the stroke shows.
const STROKE_FRAME: int = 1
const BLOW_SHARE: float = 0.42
## A blow is the one a creature within this many px of its target waits for.
const NEAR_PX: float = 32.0
## Two swings aimed this near each other struck the same animal.
const SAME_PX: float = 8.0
const SHOULDER: Vector2 = Vector2(0.0, -8.0)
## Where the swinging hand is in the body's three swing frames (tools/art/gestures.txt), and where the tool
## points from it, by the way faced; left is right mirrored.
const HANDS: Dictionary[Vector2i, Array] = {
	Vector2i.RIGHT: [Vector2(-10.0, -11.0), Vector2(6.0, -7.0), Vector2(4.0, -4.0)],
	Vector2i.DOWN: [Vector2(6.0, -14.0), Vector2(-2.0, -3.0), Vector2(2.0, -3.0)],
	Vector2i.UP: [Vector2(6.0, -14.0), Vector2(5.0, -18.0), Vector2(6.0, -4.0)],
}
const POINTS: Dictionary[Vector2i, Array] = {
	Vector2i.RIGHT: [Vector2i(-1, -1), Vector2i(1, 1), Vector2i(1, 1)],
	Vector2i.DOWN: [Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, 1)],
	Vector2i.UP: [Vector2i(1, -1), Vector2i(-1, -1), Vector2i(1, -1)],
}
## Upward, the stroke is drawn this much higher, so it clears the head.
const OVER_HEAD: Vector2 = Vector2(0.0, -7.0)
## A jab's air, past the knuckles.
const KNUCKLES_PX: float = 4.0
## A spear thrust up the screen keeps its reach past the head as the arm comes down.
const HIGH_HAND: Vector2 = Vector2(5.0, -14.0)

var direction: Vector2 = Vector2.RIGHT
var landed: bool = false
## el-golpe: the icon of what was swung (null: a bare hand), and the end of it that works (ItemData.tip).
var weapon: Texture2D = null
var tip: Vector2i = ItemData.TIP_UP_RIGHT
var style: Style = Style.SLASH
## Where what it struck stands (global pixels); INF for a miss.
var struck_at: Vector2 = Vector2.INF
var life_s: float = PeleaTuning.standard().swing_s
var _age_s: float = 0.0
var _way: Vector2i = Vector2i.RIGHT
var _drawn_frame: int = -1
# Where the hands are over its player's figure.
var _home: Vector2 = Vector2.ZERO


func _init() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	# el-rebote: the swinger lunges into the swing (a stretch on its drawn body).
	var look := get_parent().get_node_or_null(^"Look") if get_parent() != null else null
	# la-gente-se-mueve: a miss has nobody to point at, so it goes the way the body is drawn facing.
	if direction == Vector2.ZERO:
		direction = look.call(&"facing_way") as Vector2 if look != null and look.has_method(&"facing_way") else Vector2.DOWN
	if look != null and look.has_method(&"bounce_swing"):
		look.call(&"bounce_swing", direction.normalized())
	if look != null and look.has_method(&"hands_drop"):
		_home = Vector2(0.0, look.call(&"hands_drop") as float)
		position = _home
	_way = Facing.way_of(direction)
	_settle()


## Dresses the swing as one with `item` (null: a bare hand).
func arm(item: ItemData) -> void:
	if item == null:
		style = Style.JAB
		return
	weapon = item.sprite
	tip = item.tip
	if Pelea.is_thrown(item) and landed:
		style = Style.THROW
	elif item.weapon_class == ItemData.WeaponClass.SPEAR:
		style = Style.THRUST
	else:
		style = Style.SLASH


func _process(delta: float) -> void:
	_age_s += delta
	if _age_s >= life_s:
		queue_free()
		return
	var body := get_parent() as PlayerBody
	if body != null:
		position = _home + body.drawn_off
		# se-te-ve-en-el-cuerpo: no blade swings by itself: it goes with the body that holds it. The node stays its
		# time, for the blow it stands for still lands (`until_blow`).
		var look := body.get_node_or_null(^"Look") as PlayerLook
		if visible and look != null and not look.holds_swing():
			hide()
	if frame() != _drawn_frame or style == Style.THROW:
		_settle()


# Up the screen is the far side of the body, and a spear drawn back passes behind the head: both go before it.
func _settle() -> void:
	show_behind_parent = _way == Vector2i.UP or (style == Style.THRUST and frame() < STROKE_FRAME)
	z_index = 0 if show_behind_parent else OVER_Z
	queue_redraw()


## The frame shown now: 0 the arm back, 1 the stroke, 2 the arm coming down.
func frame() -> int:
	return clampi(floori(_age_s / life_s * FRAMES), 0, FRAMES - 1)


## Seconds from the press until the stroke is drawn across, when a swing that found nobody looks once more
## (bicho-que-se-ve-venir, Pelea.Open).
static func stroke_at_s() -> float:
	return PeleaTuning.standard().swing_s * STROKE_FRAME / FRAMES


## bicho-que-se-ve-venir: the stroke of what looked like a miss has found something `toward` the swinger, with `item`
## (null: a bare hand). It is turned there if it is still crossing; an arm already on its way down stays as it is.
func lands(toward: Vector2, item: ItemData) -> void:
	var swinger := get_parent() as Node2D
	landed = true
	struck_at = swinger.global_position + toward if swinger != null else Vector2.INF
	if frame() > STROKE_FRAME or toward == Vector2.ZERO:
		return
	direction = toward.normalized()
	arm(item)
	_way = Facing.way_of(direction)
	var look := swinger.get_node_or_null(^"Look") as PlayerLook if swinger != null else null
	if look != null and look.gesture.now == BodyGesture.SWING:
		look.gesture.toward = direction * PlayerLook.FACE_PX * 2.0
	_settle()


## Seconds until the blow is seen to land (0: it has); a thing thrown has its flight to make first.
func blow_in_s() -> float:
	var flight_s: float = WorldItem.THROW_S if style == Style.THROW else 0.0
	return maxf(life_s * BLOW_SHARE + flight_s - _age_s, 0.0)


## Seconds until the swing is heard through the air (0: it has been): a stroke as the arm crosses, a thing thrown as
## it leaves the hand (a-su-tiempo).
func stroke_in_s() -> float:
	if style == Style.THROW:
		return maxf(blow_in_s() - WorldItem.THROW_S, 0.0)
	return maxf(life_s * STROKE_FRAME / FRAMES - _age_s, 0.0)


## How long what a swing did at `at` (global pixels) waits before `asker` shows it on this peer: the seconds
## left to the blow of the landed swing aimed nearest there, or 0 when none is under way (a trap, a fire, a
## client that hears of the blow after it saw the stroke).
static func until_blow(asker: Node, at: Vector2) -> float:
	if asker == null or not asker.is_inside_tree():
		return 0.0
	var wait_s: float = 0.0
	var nearest: float = NEAR_PX
	for node: Node in asker.get_tree().get_nodes_in_group(GROUP):
		var arc := node as SwingArc
		if arc == null or arc.is_queued_for_deletion() or not arc.struck_at.is_finite() or arc.multiplayer != asker.multiplayer:
			continue
		var gap: float = arc.struck_at.distance_to(at)
		if gap > minf(nearest + SAME_PX, NEAR_PX):
			continue
		# Two players on one animal: the blow still to come is the one that asks, whoever's body is first in the tree.
		wait_s = maxf(wait_s, arc.blow_in_s()) if gap >= nearest - SAME_PX else arc.blow_in_s()
		nearest = minf(nearest, gap)
	return wait_s


## How long a thing thrown from `from` (global pixels) is still in the hand: by the thrower, for it may come to
## rest far from what it struck (a shark in deep water).
static func until_thrown(asker: Node, from: Vector2) -> float:
	if asker == null or not asker.is_inside_tree():
		return 0.0
	var wait_s: float = 0.0
	var nearest: float = NEAR_PX
	for node: Node in asker.get_tree().get_nodes_in_group(GROUP):
		var arc := node as SwingArc
		var thrower := arc.get_parent() as Node2D if arc != null else null
		if thrower == null or arc.is_queued_for_deletion() or arc.style != Style.THROW or arc.multiplayer != asker.multiplayer:
			continue
		var gap: float = thrower.global_position.distance_to(from)
		if gap <= nearest:
			nearest = gap
			wait_s = maxf(arc.blow_in_s() - WorldItem.THROW_S, 0.0)
	return wait_s


func _draw() -> void:
	_drawn_frame = frame()
	var stroke: int = _drawn_frame - STROKE_FRAME
	var mirror := Vector2(-1.0 if _way == Vector2i.LEFT else 1.0, -1.0 if _way == Vector2i.UP else 1.0)
	var side: bool = _way.x != 0
	match style:
		Style.SLASH:
			HandsArt.draw(self, &"slash_side" if side else &"slash_down", stroke, SHOULDER + (OVER_HEAD if _way == Vector2i.UP else Vector2.ZERO), mirror)
			_draw_tool()
		Style.JAB:
			HandsArt.draw(self, &"jab_side" if side else &"jab_down", stroke, hand() + Vector2(_way) * KNUCKLES_PX, mirror)
		Style.THRUST:
			HandsArt.draw(self, &"thrust_side" if side else &"thrust_down", stroke, hand(), mirror)
			HandsArt.draw_turned(self, &"spear_side", 0, hand(), _way)
		Style.THROW:
			# In the hand until it leaves it (WorldItem flies it from there).
			if blow_in_s() > WorldItem.THROW_S:
				_draw_tool()


func _draw_tool() -> void:
	HandsArt.draw_held(self, weapon, tip, hand(), points())


## Where the swinging hand is now, from the swinger.
func hand() -> Vector2:
	var key: Vector2i = Vector2i.RIGHT if _way == Vector2i.LEFT else _way
	var at: Vector2 = HIGH_HAND if style == Style.THRUST and key == Vector2i.UP and frame() > STROKE_FRAME else HANDS[key][frame()]
	return Vector2(-at.x, at.y) if _way == Vector2i.LEFT else at


## de-mano-a-mano: where the hand goes back to for a stroke along `way`, from the swinger.
static func back_hand(way: Vector2i) -> Vector2:
	var at: Vector2 = HANDS[Vector2i.RIGHT if way.x != 0 else way][0]
	return Vector2(-at.x, at.y) if way == Vector2i.LEFT else at


## Where the tool points now. An icon that stands upright cannot lie on a corner without blur, so it goes back
## straight up and strikes straight out.
func points() -> Vector2i:
	if tip.x == 0 or tip.y == 0:
		return Vector2i.UP if frame() < STROKE_FRAME else _way
	var key: Vector2i = Vector2i.RIGHT if _way == Vector2i.LEFT else _way
	var to: Vector2i = POINTS[key][frame()]
	return Vector2i(-to.x, to.y) if _way == Vector2i.LEFT else to


## el-golpe: where the swung tool's middle is drawn now, relative to the swinger (tests read it), or null with
## a bare hand.
func weapon_point() -> Variant:
	if weapon == null:
		return null
	return hand() + Vector2(points() * HandsArt.GRIP_PX)
