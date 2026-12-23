class_name CompassNeedle
extends Control
## The broken compass's needle (secret-cay "Needle on the carrier's HUD", "Needle target", "Needle
## bands"; design.md decision 5): a 24x24 dial at (384,20), under the weather window and right of the
## objective row (hud-clarity), on the HUD of the
## local player only, shown while that player carries an item that points to secrets. It points
## from the carrier to the nearest concealed item lying in the session, else the island's unopened
## chest, else spins. It ignores north: it is never a compass. Its swing narrows band by band with
## the straight-line distance in tiles (the same metric as the reveal radius): it spins beyond the
## first edge, wobbles inside it, and holds still inside the last. It rattles once on entering the
## first edge and re-arms beyond it. seguir-la-aguja: at sea it shows only while the carrier rides a
## crossing that follows the needle to the cay, and there it holds still on the cay's bearing, dead
## ahead (the vessel heads up the screen). Drawing only: it reads the session and writes nothing back.

## The carrier came within the first band edge of the target (a cue for AudioManager when its
## sound exists).
signal rattled

const SIZE: Vector2 = Vector2(24.0, 24.0)
const TILE_PX: float = 16.0
const CHEST_NAME: StringName = &"Chest"
## art-lo-que-falta: the dial (a dark cracked face in a brass ring) and the needle (a red point and
## a pale tail), drawn every 22.5 degrees; the needle shows the frame nearest its angle.
const ART: SpriteFrames = preload("res://assets/art/fx/compass_frames.tres")
const NEEDLE_FRAMES: int = 16
## seguir-la-aguja: the bearing of the cay at sea: dead ahead, up the screen, as every crossing's
## vessel heads.
const AHEAD_RAD: float = -PI / 2.0
## The session's island keeper and its crossings, by name (GameShell names its IslandTravel so;
## Crossing.node_name_for numbers each crossing after this).
const TRAVEL_NAME: NodePath = ^"Travel"
const CROSSING_PREFIX: String = "Crossing"

var tuning: SecretTuning = SecretTuning.standard()
## The local player, or null.
var body: PlayerBody = null
var session: CoopSession = null
## What it points at now (a concealed WorldItem or the chest), or null while it spins.
var target: Node2D = null
## The bearing from the carrier to the target, radians (0 east, clockwise on screen).
var bearing_rad: float = 0.0
## Where the needle points now.
var angle_rad: float = 0.0
## True while it spins (no target, or the target beyond the first edge).
var spinning: bool = true
## The wobble's half-width now, degrees (0 while it holds still or spins).
var wobble_deg: float = 0.0
## seguir-la-aguja: true while the carrier is at sea on a crossing bound for the cay.
var at_sea: bool = false
## con-ojos-frescos: whether a paper lies on a rect in HUD pixels; the needle goes on turning under it, unseen.
var covered: Callable = func(_rect: Rect2) -> bool: return false

var _clock_s: float = 0.0
var _armed: bool = true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_to_group(RunHud.AVOID_GROUP)
	custom_minimum_size = SIZE
	size = SIZE
	visible = false


## Follows `player` of `run_session` from now on.
func bind(player: PlayerBody, run_session: CoopSession) -> void:
	body = player
	session = run_session
	_armed = true


func _process(delta: float) -> void:
	step(delta)


## Advances the needle by `delta` seconds.
func step(delta: float) -> void:
	_clock_s += delta
	var carried: bool = _carried()
	var shown: bool = carried and not covered.call(get_global_rect())
	if visible != shown:
		visible = shown
	if not carried:
		_armed = true
		return
	if at_sea:
		target = null
		spinning = false
		wobble_deg = 0.0
		bearing_rad = AHEAD_RAD
		angle_rad = AHEAD_RAD
		_armed = true
		queue_redraw()
		return
	target = _target()
	var tiles: float = INF
	if target != null:
		var offset: Vector2 = target.global_position - body.global_position
		tiles = offset.length() / TILE_PX
		bearing_rad = offset.angle()
	var edges: Array[float] = tuning.band_edges_tiles
	var outer: float = edges[0] if not edges.is_empty() else INF
	if tiles <= outer:
		if _armed:
			_armed = false
			rattled.emit()
	else:
		_armed = true
	spinning = tiles > outer
	if spinning:
		wobble_deg = 0.0
		angle_rad = wrapf(angle_rad + tuning.spin_turns_per_s * TAU * delta, -PI, PI)
	else:
		wobble_deg = _wobble_for(tiles, edges)
		angle_rad = bearing_rad + deg_to_rad(wobble_deg) * sin(_clock_s * tuning.wobble_rad_per_s)
	queue_redraw()


func _draw() -> void:
	var dial: Texture2D = PropLook.frame_of(ART, &"dial")
	if dial != null:
		draw_texture(dial, Vector2.ZERO)
	var needle: Texture2D = PropLook.frame_of(ART, needle_look())
	if needle != null:
		draw_texture(needle, Vector2.ZERO)


## The needle's frame for where it points now: the nearest of NEEDLE_FRAMES, clockwise from east.
func needle_look() -> StringName:
	return StringName("needle_%d" % needle_frame(angle_rad))


## The frame nearest `angle` (radians, 0 east, clockwise on screen).
static func needle_frame(angle: float) -> int:
	return posmod(roundi(angle / (TAU / float(NEEDLE_FRAMES))), NEEDLE_FRAMES)


# The half-width of the band `tiles` falls in: the wobble of the innermost edge it is within, 0
# inside the last edge.
func _wobble_for(tiles: float, edges: Array[float]) -> float:
	var wobble: float = 0.0
	for i: int in edges.size():
		if tiles > edges[i]:
			break
		wobble = tuning.band_wobble_deg[i] if i < tuning.band_wobble_deg.size() else 0.0
	return wobble


func _carried() -> bool:
	at_sea = false
	if not is_instance_valid(body) or session == null:
		return false
	if body.inventory.capability_slot(DataEnums.Capability.POINT_TO_SECRET) < 0:
		return false
	if not body.left_island:
		return true
	at_sea = _bound_for_cay()
	return at_sea


# seguir-la-aguja: whether the carrier rides a crossing under way whose island ahead is the cay. The
# crossing and the travel keeper are read by name (as the run HUD reads them): their scripts preload
# the island and crossing scenes, which name the HUD, so naming their classes here would load a cycle.
func _bound_for_cay() -> bool:
	var travel: Node = session.get_node_or_null(TRAVEL_NAME)
	if travel == null or not travel.has_method(&"secret_detour") or not bool(travel.call(&"secret_detour")):
		return false
	var peer: int = session.peer_of(body)
	for child: Node in session.get_children():
		if not String(child.name).begins_with(CROSSING_PREFIX) or not child.has_method(&"peers") or child.is_queued_for_deletion():
			continue
		if bool(child.get(&"finished")) or child.get(&"plan") == null:
			continue
		var riders: Variant = child.call(&"peers")
		if riders is Array and (riders as Array).has(peer):
			return true
	return false


# The nearest concealed item lying in the session, else the unopened chest, else null.
func _target() -> Node2D:
	var best: Node2D = null
	var best_px: float = INF
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.is_queued_for_deletion() or not item.concealed:
			continue
		var px: float = item.global_position.distance_to(body.global_position)
		if px < best_px:
			best_px = px
			best = item
	if best != null:
		return best
	var chest := session.get_node_or_null(NodePath(CHEST_NAME)) as Node2D
	if chest != null and not bool(chest.get(&"opened")):
		return chest
	return null
