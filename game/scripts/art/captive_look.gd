class_name CaptiveLook
extends RefCounted
## la-gente-tambien (art-pass "Captives are led on their feet"): how a player whom a soldier caught is drawn,
## from what every peer has (PlayerBody.captive, the soldiers' states and places, the squad's dinghy): caught,
## they start; led, they walk with their hands before them on a rope from the soldier's own; brought to the
## dinghy, they sit in it. A captive who was already down is dragged as before. Drawing only.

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

## Whether they are led now, whether they sit in the boat, and whether they were caught this frame.
var led: bool = false
var seated: bool = false
var caught: bool = false
## How far the figure is drawn from its place while it sits in the boat.
var seat_px: Vector2 = Vector2.ZERO
var _was: int = -1
var _look_in_s: float = 0.0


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
	seat_px = Vector2(_apart(body), -SEAT_LIFT_PX) if seated else Vector2.ZERO


## Whether `body` is a captive on their feet: led to the dinghy or sitting in it.
static func is_led(body: PlayerBody) -> bool:
	return body.captive and not body.captive_aboard and not body.taken and not body.downed and not body.left_island and not (body.meters != null and body.meters.dead)


## The captive `soldier` leads now: the nearest one within `reach` tiles while its state says it leads one;
## null with none.
static func led_by(soldier: Creature, reach: float) -> PlayerBody:
	if soldier.state_id != SearchCapture.State.ESCORT or not soldier.is_inside_tree():
		return null
	var best: PlayerBody = null
	var best_px: float = reach * IslandLayout.TILE
	for node: Node in soldier.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body == null or body.multiplayer != soldier.multiplayer or not is_led(body):
			continue
		var gap: float = body.global_position.distance_to(soldier.global_position)
		if gap <= best_px:
			best = body
			best_px = gap
	return best


## Where the rope is tied, in absolute pixels.
static func hands_of(captive: PlayerBody) -> Vector2:
	return captive.global_position + captive.drawn_off + TIED_HANDS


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
