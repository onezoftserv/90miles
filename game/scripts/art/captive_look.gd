class_name CaptiveLook
extends RefCounted
## la-gente-tambien (art-pass "Captives are led on their feet"): how a player whom a soldier caught is drawn,
## from what every peer has (PlayerBody.captive, the soldiers' states and places, the squad's dinghy): caught,
## they start; led, they walk with their hands before them on a rope from the soldier's own; brought to the
## dinghy, they sit in it. A captive who was already down is dragged as before. Drawing only.
## te-llevan-preso: whoever is out of play and still led away is a captive like any other; the one who sits in a boat
## is that boat's to draw (BoatRider).
## se-ve-al-preso: the body comes to half a tile from the soldier, who would hide it, so its figure is drawn as far off
## them as it takes for both and the rope to be seen (`apart`). And whoever gets out of the dinghy has their body in the
## middle of its hull: their figure stands beside it, and goes round it to them once they walk.

## A soldier's hand on the rope, and the captive's, from their places.
const HAND: Vector2 = Vector2(0.0, -4.0)
const TIED_HANDS: Vector2 = Vector2(0.0, -5.0)
const SAG_PX: float = 2.0
## As near as this to the middle of a dinghy that lies ashore, one who stands still sits in it.
const IN_BOAT_PX: float = 8.0
const LOOK_EVERY_S: float = 0.15
## Seated in the boat: so far over the keel, and so far apart when there is more than one.
const SEAT_LIFT_PX: float = DinghyCrew.SEAT_LIFT_PX
const APART_PX: float = 7.0
## se-ve-al-preso: how far from the soldier's place a led figure is drawn, in px: beside them and below them, on the way
## behind; above them, where their own height is in the way, a little behind and to one side; and to one side below them
## too, or the rope would be behind the captive's own head. Up at a hull they are no farther than AT_HULL_PX, within
## HULL_NEAR_PX of it.
const BESIDE_PX: float = 22.0
const BELOW_PX: float = 22.0
const ABOVE_PX: float = 10.0
const ASIDE_ABOVE_PX: float = 14.0
const ASIDE_BELOW_PX: float = 8.0
const AT_HULL_PX: float = 14.0
const HULL_NEAR_PX: float = 24.0
## hasta-la-lancha: whoever is led is this near to the one who leads them (caught at a tile, they follow at half of one):
## a guest does not ask again while they are.
const LEADS_WITHIN_PX: float = 24.0
## They keep the side they are on until the way goes this much to the other one (the sideways part of it).
const OTHER_SIDE: float = 0.35
## How fast the figure falls behind the soldier (slower than it is led, so it never walks backwards), comes back to its
## place once let go, and goes round a hull.
const FALLS_BACK_PX_S: float = 20.0
const COMES_BACK_PX_S: float = 60.0
const ROUND_PX_S: float = 120.0

## Whether they are led now, whether they sit in the boat, and whether they were caught this frame.
var led: bool = false
var seated: bool = false
var caught: bool = false
## How far the figure is drawn from its place while it sits in the boat.
var seat_px: Vector2 = Vector2.ZERO
## te-llevan-preso: where they last stood on their own feet as they were led (INF: they were not), in absolute px: the
## host sets a body down in the boat from one instant to the next.
var stood_at: Vector2 = Vector2.INF
## se-ve-al-preso: how far from its place the figure is drawn, and the same in whole pixels.
var apart: Vector2 = Vector2.ZERO
var apart_px: Vector2 = Vector2.ZERO
## The dinghy they got out of, until they are clear of it, and the side of it they went over.
var out_of: DinghyLook = null
var out_by: Vector2i = Vector2i.ZERO
var _was: int = -1
var _look_in_s: float = 0.0
# The way from the soldier to them, the side of the soldier they are on (0: none yet), where the body was last, and
# where the figure of one beside a hull stands (absolute px).
var _away: Vector2 = Vector2.UP
var _side: float = 0.0
var _last: Vector2 = Vector2.INF
var _beside: Vector2 = Vector2.INF


## One frame of `body`, whose drawn figure moves or not.
func step(delta: float, body: PlayerBody, moving: bool) -> void:
	var held: bool = is_led(body)
	caught = held and _was == 0
	_was = 1 if held else 0
	_look_in_s -= delta
	if not held or moving:
		seated = false
		_look_in_s = 0.0
	elif _look_in_s <= 0.0:
		_look_in_s = LOOK_EVERY_S
		seated = in_boat(body)
	led = held and not seated
	if not body.captive or not in_boat(body):
		if held:
			stood_at = body.global_position + body.drawn_off + apart_px
		else:
			# se-ve-al-preso: one beside the hull goes in again from there.
			stood_at = _beside if out_of != null else Vector2.INF
	seat_px = Vector2(_apart(body), -SEAT_LIFT_PX) if seated else Vector2.ZERO


## se-ve-al-preso: how far from the place of `body` its figure is drawn for the soldier who leads it or the hull it got
## out of: whatever goes over it goes along.
static func apart_of(body: PlayerBody) -> Vector2:
	var look := body.get_node_or_null(^"Look") as PlayerLook if body != null else null
	return look.acts.captive.apart_px if look != null else Vector2.ZERO


## se-ve-al-preso: one frame of `apart`, before anything of the figure is placed.
func follow(delta: float, body: PlayerBody) -> void:
	if not body.is_inside_tree():
		return
	var here: Vector2 = body.global_position + body.drawn_off
	var gone_px: float = here.distance_to(_last) if _last.is_finite() else 0.0
	var went: bool = gone_px > Facing.TELEPORT_TILES * IslandLayout.TILE
	_last = here
	var held: bool = is_led(body)
	if out_of != null and (body.captive or went or body.left_island or not is_instance_valid(out_of) or not out_of.lies_there()):
		_leave_hull(body)
	if went or (body.left_island and not body.led_away) or BoatRider.of(body) != null:
		# Set down somewhere else, or in a boat, which draws them itself.
		apart = Vector2.ZERO
		_side = 0.0
	elif held:
		apart = apart.move_toward(_behind_the_soldier(body, here), FALLS_BACK_PX_S * delta)
	elif out_of != null:
		_go_round(maxf(ROUND_PX_S * delta, gone_px * 2.0), body, here)
	else:
		_side = 0.0
		apart = apart.move_toward(Vector2.ZERO, COMES_BACK_PX_S * delta)
	apart_px = apart.round()


## se-ve-al-preso: over the side `by` of `hull` and out of it: from now on the figure stands at `at` (absolute px).
func get_out(body: PlayerBody, hull: DinghyLook, by: Vector2i, at: Vector2) -> void:
	out_of = hull
	out_by = by
	_beside = at
	stood_at = at
	apart = at - body.global_position - body.drawn_off
	apart_px = apart.round()
	body.add_to_group(BoatAfloat.RIDES)
	# It shows from this very frame, and it was placed before.
	var look := body.get_node(^"Look") as PlayerLook
	look.position = body.drawn_off + apart_px
	look.z_index = sorts_by(body)


## se-ve-al-preso: how the figure beside the hull it got out of sorts with it: 1 before it and -1 behind it, where the
## place of `body` would sort it the other way, else 0.
func sorts_by(body: PlayerBody) -> int:
	if out_of == null or not is_instance_valid(out_of):
		return 0
	var keel: float = out_of.global_position.y
	if _beside.y > keel:
		return 1 if body.global_position.y <= keel + NearSide.FRONT_PX else 0
	return -1 if body.global_position.y >= keel else 0


# Where the figure belongs, from its place: behind the soldier who leads them on the way, or to one side.
func _behind_the_soldier(body: PlayerBody, here: Vector2) -> Vector2:
	var soldier: Creature = leader_of(body)
	if soldier == null:
		return Vector2.ZERO
	var off: Vector2 = here - soldier.global_position
	if off.length() > 0.5:
		_away = off.normalized()
	if absf(_away.x) > OTHER_SIDE:
		_side = signf(_away.x)
	elif _side == 0.0:
		# The same side on every screen; one who first sees them on a way that is straight up or down may see them on the
		# other until it turns.
		_side = 1.0 if body.look_slot % 2 == 0 else -1.0
	var free: float = clampf(_hull_gap(body, here) / HULL_NEAR_PX, 0.0, 1.0)
	var below: bool = _away.y > 0.0
	var along := Vector2(lerpf(AT_HULL_PX, BESIDE_PX, free), lerpf(AT_HULL_PX, BELOW_PX, free) if below else ABOVE_PX)
	var aside: float = absf(_away.y) * (ASIDE_BELOW_PX if below else ASIDE_ABOVE_PX)
	return soldier.global_position + Vector2(_side * maxf(absf(_away.x) * along.x, aside), _away.y * along.y) - here


# How far `here` is from the hull of the nearest dinghy that lies ashore (INF: there is none).
static func _hull_gap(body: PlayerBody, here: Vector2) -> float:
	var gap: float = INF
	for node: Node in body.get_tree().get_nodes_in_group(SquadLook.GROUP):
		var look := node as SquadLook
		if look.dinghy_visible and look.multiplayer == body.multiplayer and look.lies_ashore():
			var hull := Rect2(DinghyLook.HULL.position + look.dinghy_px, DinghyLook.HULL.size)
			gap = minf(gap, here.distance_to(here.clamp(hull.position, hull.end)))
	return gap


# Beside the hull while the body is in it, and round it to the body once that is out: `step_px` of the way, which is
# twice as far as the body itself has gone, so one who runs off is soon caught up with.
func _go_round(step_px: float, body: PlayerBody, here: Vector2) -> void:
	var keel: Vector2 = out_of.global_position
	var to: Vector2 = out_of.stand_out(here, out_by)
	_beside = _beside.move_toward(keel + DinghyLook.way_round(_beside - keel, to - keel), step_px)
	apart = _beside - here
	if to == here and apart.length() < 1.0 and out_of.is_past(here):
		_leave_hull(body)


# Clear of the hull, or it is gone: pictures open round them again as round anybody.
func _leave_hull(body: PlayerBody) -> void:
	out_of = null
	body.remove_from_group(BoatAfloat.RIDES)


## se-ve-al-preso: the soldier who leads `body` now, as this peer draws them; null with none.
static func leader_of(body: PlayerBody) -> Creature:
	for node: Node in body.get_tree().get_nodes_in_group(FreeHandle.SOLDIER_GROUP):
		var look := node.get_node_or_null(^"SquadLook") as SquadLook
		if look != null and look.leads(body):
			return node as Creature
	return null


## Whether `body` is a captive on their feet: led to the dinghy or sitting in it.
static func is_led(body: PlayerBody) -> bool:
	if body.left_island and not body.led_away:
		return false
	return body.captive and not body.captive_aboard and not body.taken and not body.downed and not (body.meters != null and body.meters.dead)


## The captive `soldier` leads now, while his state says that he may lead one; null with none. te-llevan-preso: a squad
## that leaves says of all its soldiers alike that they go back. hasta-la-lancha: so one captive has one soldier, and one
## soldier one captive, however many come past or walk in one file. The host knows who has whom. A guest is not told: a
## soldier keeps the one it saw him lead, and of the others the pair goes together that is as far apart as one who follows
## is, the best pair first; the two within `reach` tiles of each other.
static func led_by(soldier: Creature, reach: float) -> PlayerBody:
	if not soldier.is_inside_tree() or not _may_lead(soldier):
		return null
	var soldiers: Array[Creature] = []
	for node: Node in soldier.get_tree().get_nodes_in_group(FreeHandle.SOLDIER_GROUP):
		var other := node as Creature
		if other != null and other.multiplayer == soldier.multiplayer and _may_lead(other):
			soldiers.append(other)
	var bodies: Array[PlayerBody] = []
	for node: Node in soldier.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body == null or body.multiplayer != soldier.multiplayer or not is_led(body) or not is_dragged(body):
			continue
		var known: Creature = _known_leader(body)
		var sits: bool = BoatRider.of(body) != null
		if known == soldier:
			return null if sits else body
		soldiers.erase(known)
		if known == null and not sits:
			bodies.append(body)
	while not bodies.is_empty():
		var leads: Creature = null
		var led_one: PlayerBody = null
		var least: float = INF
		for by: Creature in soldiers:
			for body: PlayerBody in bodies:
				var px: float = _unlikely_px(by, body, reach)
				if px < least:
					least = px
					leads = by
					led_one = body
		if leads == null or leads == soldier:
			return led_one
		soldiers.erase(leads)
		bodies.erase(led_one)
	return null


static func _may_lead(soldier: Creature) -> bool:
	return soldier.state_id == SearchCapture.State.ESCORT or soldier.state_id == SearchCapture.State.RETURN


# How little it looks as if `soldier` had `body` on his rope: least for the one he is drawn with, until they are not near
# him any more, else how far they are from where one who follows him is. INF: he cannot have them.
static func _unlikely_px(soldier: Creature, body: PlayerBody, reach: float) -> float:
	var gap: float = body.global_position.distance_to(soldier.global_position)
	var look := soldier.get_node_or_null(^"SquadLook") as SquadLook
	var had: bool = look != null and look.leads(body)
	if had and gap <= LEADS_WITHIN_PX:
		return -1.0
	return absf(gap - MovementModel.DRAG_STOP_DISTANCE * IslandLayout.TILE) if had or gap <= reach * IslandLayout.TILE else INF


## Whether somebody leads `body` now (they do not stand or sit where they were left).
static func is_dragged(body: PlayerBody) -> bool:
	return body.movement_state == MovementStep.Move.DRAGGED


# The soldier who leads `body` by the host's rule; null on a guest.
static func _known_leader(body: PlayerBody) -> Creature:
	if not is_instance_valid(body.drag_handle.dragger):
		return null
	var by := body.drag_handle.dragger as Creature
	return by if by != null and by.is_in_group(FreeHandle.SOLDIER_GROUP) else null


## Where the rope is tied, in absolute pixels.
static func hands_of(captive: PlayerBody) -> Vector2:
	return captive.global_position + captive.drawn_off + apart_of(captive) + TIED_HANDS


## Whether `body` stands where a squad's dinghy lies ashore, as this peer draws it.
static func in_boat(body: PlayerBody) -> bool:
	if not body.is_inside_tree():
		return false
	for node: Node in body.get_tree().get_nodes_in_group(SquadLook.GROUP):
		var look := node as SquadLook
		var boat := look.get_parent() as Creature
		if boat == null or boat.multiplayer != body.multiplayer or boat.squad_state != PatrolRoute.Squad.ASHORE:
			continue
		if look.dinghy_visible and look.dinghy_px.distance_to(body.global_position) <= IN_BOAT_PX:
			return true
	return false


# Two captives in one boat sit side by side: by their order in the group, the same on every peer.
func _apart(body: PlayerBody) -> float:
	var before: int = 0
	var all: int = 0
	for node: Node in body.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var other := node as PlayerBody
		if other == null or other.multiplayer != body.multiplayer or not is_led(other) or other.global_position.distance_to(body.global_position) > IN_BOAT_PX:
			continue
		all += 1
		if String(other.name) < String(body.name):
			before += 1
	return roundf((before - (all - 1) / 2.0) * APART_PX)
