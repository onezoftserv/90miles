class_name FishingLook
extends Node2D
## las-manos-en-la-obra D7 (art-pass "Fishing is seen"): a player fishing, on every peer, from the task they
## are held to today (`BodyTask`): how long it takes and how far along it is. Nothing new is sent.
## - The line: the arm goes back, the float flies out over the water and lands with a splash; it rides there
##   with rings round it, dips once or twice while the wait lasts, and goes under at the end.
## - The net in the shallows: it opens in the air, falls flat on the water, sinks under its floats and is
##   drawn in.
## - The spear: held ready over the water, and one thrust at the end. The jug: dipped and lifted.
## When the task ends the fish comes out of the water where the line was (`TakeFly` tells it, `caught`), or
## the empty line comes back. Whether something bites is the host's roll at the end, so nothing here tells it
## before. Drawing only.
## por-donde-viene-la-ola: a raft's stern line is cast the same way, straight astern; once it is out it is the stern's
## (TrollPoint), which takes it over where the float lies.

## The float or the net has just met the water, or a fish has just come out of it: when a splash is seen.
signal splashed(at: Vector2)
## The float dipped, a nibble or the bite.
signal float_dipped(at: Vector2)

enum Kind { NONE, LINE, NET, SPEAR, SCOOP }

const KINDS: Dictionary[StringName, Kind] = {
	&"line_fish": Kind.LINE, TrollPoint.CAST_ID: Kind.LINE, &"net_cast": Kind.NET, &"spear_fish": Kind.SPEAR, &"sea_scoop": Kind.SCOOP,
}
## The frames of the body's `fish` gesture (tools/art/gestures.txt).
const BACK: int = 0
const CAST: int = 1
const WAIT: int = 2
const STRIKE: int = 3
## Where the hand is in each, by the way faced (left is right mirrored).
const HANDS: Dictionary[Vector2i, Array] = {
	Vector2i.RIGHT: [Vector2(-10.0, -11.0), Vector2(8.0, -7.0), Vector2(6.0, -7.0), Vector2(4.0, -10.0)],
	Vector2i.DOWN: [Vector2(6.0, -14.0), Vector2(-2.0, -4.0), Vector2(2.0, -6.0), Vector2(2.0, -8.0)],
	Vector2i.UP: [Vector2(6.0, -14.0), Vector2(5.0, -18.0), Vector2(4.0, -8.0), Vector2(4.0, -10.0)],
}
## A cast: the arm back, then the flight, in seconds; and how high the float goes.
const BACK_S: float = 0.25
const FLY_S: float = 0.35
const ARC_PX: float = 14.0
const FPS: float = 12.0
## How often the float rides up and down, and a ring opens round it.
const BOB_S: float = 0.5
const RING_S: float = 1.5
## A nibble pulls the float under this long, twice; the bite holds it under for the end of the wait.
const DIP_S: float = 0.17
const BITE_S: float = 0.35
## Where in the wait the nibbles may come, as shares of it, and the least wait that has them.
const NIBBLES: Array[Vector2] = [Vector2(0.32, 0.48), Vector2(0.58, 0.76)]
const NIBBLE_WAIT_S: float = 3.0
## The line comes back (or the fish out) in this long.
const IN_S: float = 0.34
## A catch may still be told of this long after the drawing ended (a client's row and its news come apart).
const LATE_S: float = 0.5
## A hold this near its end was held to it: a peer who watches is told a little early or late.
const DONE_SLACK_S: float = 0.15
## How far the line hangs while it is slack, and its colour.
const SAG_PX: float = 7.0
const LINE_COLOUR: Color = Color("cbdbfc")
## How far out the line goes at most, and the net, the spear and the jug work from the body.
const LINE_TILES: float = 3.2
const NET_PX: float = 26.0
const NEAR_PX: float = 15.0
## The share of the wait from which the net is drawn in.
const NET_DRAWN: float = 0.72
## A body in the water shows its head alone: facing this way, what it holds stays clear of the face, beside it
## (the spear) or below the chin (the jug, lifted and dipped), and the net goes out low.
const BESIDE_PX: float = 9.0
const CHIN_LIFTED_PX: float = 6.0
const CHIN_DIPPED_PX: float = 4.0
const LOW_ARC_PX: float = 3.0
const TILE_PX: float = 16.0

var kind: Kind = Kind.NONE
## Where on the water (global pixels) this fishing is done.
var water: Vector2 = Vector2.ZERO
## The seconds since the task ended (below 0: it is under way), and whether something came out.
var ended_s: float = -1.0
var landed: bool = false

var _done_s: float = 0.0
var _takes_s: float = 0.0
var _way: Vector2i = Vector2i.RIGHT
var _drop: float = 0.0
var _icon: Texture2D = null
var _tip: Vector2i = Vector2i.DOWN
var _nibble_at: PackedFloat32Array = []
var _splash_s: float = -1.0
var _splash_at: Vector2 = Vector2.ZERO
var _shown: Array = []
var _dipped: bool = false
var _late_s: float = 0.0
# por-donde-viene-la-ola: whether it is a raft's stern line, and how long its float has waited for the host's word.
var _astern: bool = false
var _waited_s: float = 0.0
# What was caught, on its way to the hands (untyped: it frees itself as it gets there).
var _fly: Variant = null


## One frame of `body`'s fishing: `task` is what its hands are on (null: nothing).
func step(delta: float, body: PlayerBody, look: PlayerLook, task: BodyTask) -> void:
	var asked: Kind = KINDS.get(task.prompt_id, Kind.NONE) if task != null else Kind.NONE
	if asked != Kind.NONE and task.prompt_id == TrollPoint.CAST_ID and _stern_has_it(look):
		asked = Kind.NONE
	if asked != Kind.NONE and (asked != kind or ended_s >= 0.0):
		_begin(asked, body, look, task)
	if kind == Kind.NONE:
		_late_s = maxf(_late_s - delta, 0.0)
		return
	if _splash_s >= 0.0:
		_splash_s += delta
	if asked != Kind.NONE:
		var before_s: float = _done_s
		_done_s = task.done_s()
		_takes_s = task.takes_s
		_tell(before_s)
	elif _astern and (_stern_has_it(look) or _waits_for_stern(delta)):
		if _stern_has_it(look):
			kind = Kind.NONE
			_shown = []
	elif ended_s < 0.0:
		ended_s = 0.0
		if out() and kind != Kind.SCOOP:
			_splash()
	else:
		ended_s += delta
		if ended_s >= IN_S:
			_late_s = LATE_S if out() and not landed else 0.0
			kind = Kind.NONE
			_shown = []
	visible = kind != Kind.NONE


## `fly` brings something to this body: it comes out of the water where the line was, and hangs from it.
## Returns where it starts from now (global pixels), `from` when no fishing has just ended.
func caught(fly: TakeFly, from: Vector2) -> Vector2:
	if (kind == Kind.NONE and _late_s <= 0.0) or (kind != Kind.NONE and not out()):
		return from
	_late_s = 0.0
	landed = true
	_fly = fly
	return water


## Whether the float, the net or the spear is in the water by now.
func out() -> bool:
	return kind in [Kind.SPEAR, Kind.SCOOP] or _done_s >= BACK_S + FLY_S


## The frame of the body's gesture now.
func body_frame() -> int:
	if ended_s >= 0.0:
		return STRIKE if out() else WAIT
	match kind:
		Kind.LINE, Kind.NET:
			if _done_s < BACK_S:
				return BACK
			if _done_s < BACK_S + FLY_S + 0.1:
				return CAST
			return STRIKE if under() or (kind == Kind.NET and _drawn_in() and _beat(0.3)) else WAIT
		Kind.SPEAR:
			return CAST if _takes_s - _done_s <= DIP_S else BACK
	return WAIT


## Whether the float is pulled under now: a nibble, or the bite at the end of the wait.
func under() -> bool:
	if kind != Kind.LINE or _astern or not out() or ended_s >= 0.0:
		return false
	if _takes_s - _done_s <= BITE_S:
		return true
	for at_s: float in _nibble_at:
		var into: float = _done_s - at_s
		if (into >= 0.0 and into < DIP_S) or (into >= 2.0 * DIP_S and into < 3.0 * DIP_S):
			return true
	return false


## Follows the hands of `look` as it is drawn now; redraws only on a step.
func hold(look: PlayerLook) -> void:
	if kind == Kind.NONE:
		return
	_way = Facing.way_of(look.facing_way())
	_drop = look.hands_drop()
	var now: Array = [_way, _drop, body_frame(), under(), _bobbed(), ended_s >= 0.0, _step_of(_done_s if not out() else 0.0), _step_of(maxf(ended_s, 0.0)), _step_of(maxf(_splash_s, 0.0)), _ring(), _net_frame(), global_position.round(), _caught_at()]
	if now != _shown:
		_shown = now
		queue_redraw()


## The point of the water a line cast by `body` goes to: over the nearest deep water in the reach of the hold
## (`HandWork.near_deep_water`), and on out the same way while it is deep. la-pita-en-lo-hondo: measured `from` where
## the host has them throw it, not from where they are drawn: a teammate is seen a moment late, perhaps still over
## the deep they came out of. And it always goes some way: the cell thrown from is never the water it lands on.
static func line_water(body: PlayerBody, from: Vector2) -> Vector2:
	var reach: int = maxi(Spoilage.tuning().line_reach_tiles, 0)
	var here := Vector2i(((from - body.global_position + body.position) / TILE_PX).floor())
	var best := Vector2.INF
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			if (dx != 0 or dy != 0) and body.terrain.terrain_at(here + Vector2i(dx, dy)) == DataEnums.Terrain.DEEP:
				var gap := Vector2(dx, dy) * TILE_PX
				if gap.length() < best.length():
					best = gap
	if not best.is_finite():
		return (from + Vector2(0.0, TILE_PX)).round()
	var way: Vector2 = best.normalized()
	var far: Vector2 = best
	while far.length() + TILE_PX / 2.0 <= LINE_TILES * TILE_PX and _is_water(body, here, far + way * TILE_PX / 2.0, true):
		far += way * TILE_PX / 2.0
	return (from + far).round()


## The water the net, the spear and the jug work, `reach_px` from `body`: the way it faces, or the nearest way
## that is water.
static func near_water(body: PlayerBody, faced: Vector2, reach_px: float) -> Vector2:
	for way: Vector2 in [faced, Vector2.DOWN, Vector2.RIGHT, Vector2.LEFT, Vector2.UP]:
		if _is_water(body, body.cell(), way * reach_px, false):
			return (body.global_position + way * reach_px).round()
	return (body.global_position + faced * reach_px).round()


static func _is_water(body: PlayerBody, here: Vector2i, gap: Vector2, deep: bool) -> bool:
	var ground: DataEnums.Terrain = body.terrain.terrain_at(here + Vector2i((gap / TILE_PX).round()))
	return ground == DataEnums.Terrain.DEEP if deep else TerrainQuery.is_water(ground)


# Whether the crossing's stern line is out: the hand's part is done.
func _stern_has_it(look: PlayerLook) -> bool:
	var crossing: Crossing = look.water.crossing if look.water != null else null
	return crossing != null and crossing.troll.state != CrossingTroll.State.IN


# A cast held to its end lies on the water until the host's word that the line is out, which a client waits for.
func _waits_for_stern(delta: float) -> bool:
	if ended_s >= 0.0 or _takes_s - _done_s > DONE_SLACK_S or _waited_s >= TrollPoint.ANSWER_S:
		return false
	_waited_s += delta
	return true


func _begin(asked: Kind, body: PlayerBody, look: PlayerLook, task: BodyTask) -> void:
	kind = asked
	_astern = task.prompt_id == TrollPoint.CAST_ID
	_waited_s = 0.0
	ended_s = -1.0
	landed = false
	_fly = null
	_splash_s = -1.0
	_dipped = false
	_done_s = task.done_s()
	_takes_s = task.takes_s
	match kind:
		Kind.LINE:
			water = (task.at + Vector2(0.0, TrollPoint.CAST_PX)).round() if _astern else line_water(body, task.at)
		Kind.NET:
			water = near_water(body, look.facing_way(), NET_PX)
		_:
			water = near_water(body, look.facing_way(), NEAR_PX)
			_way = Facing.way_of(look.facing_way())
			_drop = look.hands_drop()
			if kind == Kind.SPEAR and _faces_us_from_water():
				water.x += BESIDE_PX
	var held: ItemData = ToolVerbs.held_item(body)
	if held == null and kind == Kind.SCOOP:
		held = _container_of(body)
	_icon = held.sprite if held != null else null
	_tip = held.tip if held != null else Vector2i.DOWN
	# The nibbles are this player's own, the same on every peer.
	_nibble_at = []
	for index: int in NIBBLES.size():
		var share: float = (hash([body.name, index, roundi(water.x)]) & 0xff) / 255.0
		if _takes_s >= NIBBLE_WAIT_S:
			_nibble_at.append(_takes_s * lerpf(NIBBLES[index].x, NIBBLES[index].y, share))


# What a teammate dips, on a client, which is not told what their hand holds: the container in their bag.
static func _container_of(body: PlayerBody) -> ItemData:
	for slot: InventorySlot in body.inventory.slots:
		if not slot.is_empty() and Spoilage.tuning().scoop_container_ids.has(slot.item_id):
			return body.inventory.item_for(slot.item_id)
	return null


# Tells what has just happened to the float or the net since `before_s`.
func _tell(before_s: float) -> void:
	var lands_s: float = BACK_S + FLY_S
	if kind in [Kind.LINE, Kind.NET] and before_s < lands_s and _done_s >= lands_s and _done_s < lands_s + 0.5:
		_splash()
	if kind == Kind.SPEAR and before_s < _takes_s - DIP_S and _done_s >= _takes_s - DIP_S:
		_splash()
	var dips: bool = under()
	if dips and not _dipped:
		float_dipped.emit(water)
	_dipped = dips


func _splash() -> void:
	_splash_s = 0.0
	_splash_at = water
	splashed.emit(water)


# --- the steps the drawing goes in -------------------------------------------------------------------

func _step_of(seconds: float) -> int:
	return floori(seconds * FPS)


func _beat(every_s: float) -> bool:
	return floori(_done_s / every_s) % 2 == 1


func _bobbed() -> bool:
	return out() and _beat(BOB_S)


# The ring round the float: its frame, or -1.
func _ring() -> int:
	if kind == Kind.SCOOP or not out() or ended_s >= 0.0:
		return -1
	return floori(fmod(_done_s, RING_S) * 4.0)


# Where what was caught is now, from the body (INF: nowhere).
func _caught_at() -> Vector2:
	return to_local((_fly as TakeFly).global_position).round() if is_instance_valid(_fly) else Vector2.INF


func _drawn_in() -> bool:
	return _done_s >= _takes_s * NET_DRAWN


# The net's picture now: gathered, opening and open in the air, sinking, drawn in, closed.
func _net_frame() -> int:
	if kind != Kind.NET:
		return -1
	if ended_s >= 0.0:
		return 5
	if _done_s < BACK_S:
		return 0
	if _done_s < BACK_S + FLY_S:
		return 1 if _done_s < BACK_S + FLY_S * 0.5 else 2
	if _done_s < BACK_S + FLY_S + 0.35:
		return 2
	return 4 if _drawn_in() else 3


# --- the drawing -------------------------------------------------------------------------------------

func _hand(frame: int) -> Vector2:
	var key: Vector2i = Vector2i.RIGHT if _way.x != 0 else _way
	return (HANDS[key][frame] as Vector2) * Vector2(-1.0 if _way == Vector2i.LEFT else 1.0, 1.0) + Vector2(0.0, _drop)


func _draw() -> void:
	if kind == Kind.NONE:
		return
	var at: Vector2 = to_local(water).round()
	match kind:
		Kind.LINE:
			_draw_line(at)
		Kind.NET:
			_draw_net(at)
		Kind.SPEAR:
			_draw_spear(at)
		Kind.SCOOP:
			_draw_scoop(at)
	if _splash_s >= 0.0:
		HandsArt.draw(self, &"splash", _step_of(_splash_s), to_local(_splash_at))


func _draw_line(at: Vector2) -> void:
	var hand: Vector2 = _hand(body_frame())
	if ended_s >= 0.0:
		# The fish hangs from the line (TakeFly draws it on its way); an empty one comes back with its hook.
		if landed:
			if _caught_at().is_finite():
				_draw_rope(hand, _caught_at(), 0.0)
		else:
			var back: float = _flight(ended_s / IN_S)
			var home: Vector2 = (at.lerp(hand, back) + Vector2(0.0, -sin(PI * back) * ARC_PX)).round()
			_draw_rope(hand, home, SAG_PX * (1.0 - back))
			HandsArt.draw(self, &"hook", 0, home)
		return
	if _done_s < BACK_S:
		HandsArt.draw(self, &"float", 0, hand + Vector2(-2.0 * (-1.0 if _way == Vector2i.LEFT else 1.0), 5.0))
		return
	if not out():
		var gone: float = _flight((_done_s - BACK_S) / FLY_S)
		var flying: Vector2 = (hand.lerp(at, gone) + Vector2(0.0, -sin(PI * gone) * ARC_PX)).round()
		_draw_rope(hand, flying, 2.0)
		HandsArt.draw(self, &"float", 0, flying)
		return
	var down: bool = under()
	HandsArt.draw(self, &"ripple", _ring(), at)
	_draw_rope(hand, at + Vector2(0.0, 0.0 if down else -2.0), 0.0 if down else SAG_PX)
	HandsArt.draw(self, &"float", 2 if down else (1 if _bobbed() else 0), at)


func _draw_net(at: Vector2) -> void:
	var hand: Vector2 = _hand(body_frame())
	var frame: int = _net_frame()
	if ended_s >= 0.0:
		_draw_rope(hand, at.lerp(hand, _flight(ended_s / IN_S)), 0.0)
		HandsArt.draw(self, &"net", frame, at.lerp(hand, _flight(ended_s / IN_S)))
		return
	if frame == 0:
		HandsArt.draw(self, &"net", 0, hand)
		return
	if not out():
		var gone: float = _flight((_done_s - BACK_S) / FLY_S)
		HandsArt.draw(self, &"net", frame, hand.lerp(at, gone) + Vector2(0.0, -sin(PI * gone) * (LOW_ARC_PX if _faces_us_from_water() else ARC_PX)))
		return
	# Drawn in towards the hands, hand over hand.
	var pulled: float = clampf((_done_s / maxf(_takes_s, 0.001) - NET_DRAWN) / (1.0 - NET_DRAWN), 0.0, 1.0)
	var lies: Vector2 = at.lerp(at * 0.45, floorf(pulled * 6.0) / 6.0).round() + Vector2(0.0, 1.0 if _bobbed() else 0.0)
	_draw_rope(hand, lies, 3.0)
	HandsArt.draw(self, &"net", frame, lies)


func _draw_spear(at: Vector2) -> void:
	var thrust: bool = ended_s >= 0.0 or _takes_s - _done_s <= DIP_S
	HandsArt.draw(self, &"ripple", _ring(), at)
	var hand: Vector2 = (_hand(CAST) if thrust else Vector2(_way) * 3.0 + Vector2(0.0, -9.0 + _drop)) + Vector2(0.0, 0.0 if thrust or not _bobbed() else -1.0)
	if _faces_us_from_water():
		hand.x = BESIDE_PX
	HandsArt.draw_turned(self, &"spear_side", 0, hand + Vector2(_way) * (9.0 if thrust else 0.0), _way)


func _draw_scoop(at: Vector2) -> void:
	if _icon == null or ended_s >= 0.0:
		return
	# Dipped and lifted, twice a second.
	var dip: bool = _beat(BOB_S)
	if dip:
		HandsArt.draw(self, &"ripple", floori(fmod(_done_s, BOB_S) * 6.0), at + Vector2(0.0, 2.0))
	var lift: float = -4.0 if dip else -9.0
	if _faces_us_from_water():
		lift += CHIN_DIPPED_PX if dip else CHIN_LIFTED_PX
	draw_texture(_icon, (at * 0.8 + Vector2(0.0, lift) - _icon.get_size() / 2.0).round())


# Whether the body is in the water and turned to the screen: its head is all there is, and its face shows.
func _faces_us_from_water() -> bool:
	return _drop >= PlayerPose.SWIM_DROP_PX - 2.0 and _way == Vector2i.DOWN


# Whole twelfths of a flight, so it steps as everything drawn by hand does.
func _flight(share: float) -> float:
	var steps: float = maxf(FLY_S * FPS, 1.0)
	return clampf(ceilf(share * steps) / steps, 0.0, 1.0)


# A line of single pixels from `from` to `to`, hanging `sag` pixels at its middle: down, or to a side when it
# runs up or down the screen, where a hanging line would look stiff.
func _draw_rope(from: Vector2, to: Vector2, sag: float) -> void:
	var gap: Vector2 = to - from
	var count: int = maxi(roundi(maxf(absf(gap.x), absf(gap.y)) + sag), 1)
	var length: float = maxf(gap.length(), 1.0)
	var hang := Vector2(sag * 0.7 * gap.y / length, sag * absf(gap.x) / length)
	var last := Vector2.INF
	for index: int in count + 1:
		var t: float = float(index) / count
		var point: Vector2 = (from.lerp(to, t) + hang * 4.0 * t * (1.0 - t)).round()
		if point != last:
			draw_rect(Rect2(point, Vector2.ONE), LINE_COLOUR)
			last = point
