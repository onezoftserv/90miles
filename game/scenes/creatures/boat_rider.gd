class_name BoatRider
extends Sprite2D
## te-llevan-preso (art-pass "Whoever is in a guard's boat sits in it"): a player in one of the coast guard's boats,
## as a figure of the boat's own drawing (DinghyLook, the deck of a PatrolLook), in the player's look and colours:
## they come over the side from where they were last drawn, or are lifted out of the water, and sit. The body's place
## is the host's and the boat's drawn way is each peer's own, so the body itself cannot be drawn in a boat that goes:
## its own look rests as long as this one stands in for it, and no hull opens round it (BoatAfloat.RIDES). The boat's
## drawing says each frame where it sits (`sit`). Drawing only.

const GROUP: StringName = &"boat_riders"
## Out of the water: arms up on the way to the rail, on their knees on the deck, then sat.
const LIFT_S: float = 0.6
const KNEES_FROM: float = 0.62
const LIFT_PX: float = 9.0
const FLAIL_FPS: float = 9.0
## In front of the near side until they are over it.
const FRONT_PX: float = 3.0
## Farther from the boat than this, their body went somewhere else meanwhile.
const NEAR_PX: float = 56.0

var body: PlayerBody = null
var life: PersonLife = null
## How far over the ground they are drawn now, and how far they have come, 0 to 1.
var lift_px: float = 0.0
var over: float = 0.0
var _look: PlayerLook = null
var _from: Vector2 = Vector2.ZERO
var _from_lift: float = 0.0
var _age_s: float = 0.0
var _over_s: float = DinghyCrew.OVER_S
var _from_water: bool = false
var _changing: bool = false
var _splashed: bool = false


## Puts `who` into the boat drawn by `boat`, which has them `sit` from now on. `from_water`: they are lifted out of it;
## `there_already`: this peer first sees them when they sit. Null for a body that is not drawn as a person.
static func board(who: PlayerBody, boat: Node2D, from_water: bool = false, there_already: bool = false) -> BoatRider:
	var look := who.get_node_or_null(^"Look") as PlayerLook
	if look == null or look.composed == null or look.composed.frames == null:
		return null
	var made := BoatRider.new()
	made.name = StringName("Rider%s" % who.name)
	made.body = who
	made._look = look
	made._from_water = from_water and not there_already
	made._from = look.acts.captive.stood_at if look.acts.captive.stood_at.is_finite() else who.global_position + who.drawn_off
	if made._from_water:
		made._over_s = LIFT_S
		made._from_lift = -PlayerPose.SWIM_DROP_PX
		if look.acts.wet_at.distance_to(who.global_position) <= NEAR_PX:
			made._from = look.acts.wet_at
	if there_already or made._from.distance_to(who.global_position) > NEAR_PX:
		made._age_s = INF
	made.life = PersonLife.new(hash(who.name), look.composed.frames)
	made.life.notices = false
	made.life.may_run = false
	made.life.rest_in(&"sit_down")
	made.material = look.sprite.material.duplicate() if look.sprite.material != null else null
	if made.material is ShaderMaterial:
		(made.material as ShaderMaterial).set_shader_parameter(&"water_line_on", false)
	who.add_to_group(BoatAfloat.RIDES)
	boat.add_child(made)
	return made


## The figure that stands in for `who`, or null.
static func of(who: PlayerBody) -> BoatRider:
	if who == null or not who.is_inside_tree() or not who.is_in_group(BoatAfloat.RIDES):
		return null
	for node: Node in who.get_tree().get_nodes_in_group(GROUP):
		var rider := node as BoatRider
		if rider != null and rider.body == who:
			return rider
	return null


## Whether `who` is in one of the coast guard's boats, as this peer draws it.
static func sits(who: PlayerBody) -> bool:
	return of(who) != null or CaptiveLook.in_boat(who)


func _init() -> void:
	centered = false
	offset = PlayerPose.OFFSET
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_to_group(&"art_view")
	add_to_group(GROUP)


func _exit_tree() -> void:
	if not _changing:
		_give_back()


## Whether the player it stands in for is still somebody this boat has.
func holds() -> bool:
	return is_instance_valid(body) and body.is_inside_tree() and (body.captive or body.taken or body.led_away)


## One frame in the boat: its seat's ground is at `seat` (absolute px; the row it sorts by), they sit `lift` px over it,
## turned to `faces`.
func sit(delta: float, seat: Vector2, lift: float, faces: Vector2 = Vector2.ZERO) -> void:
	if is_instance_valid(_look):
		_look.visible = false
	_age_s += delta
	over = clampf(_age_s / _over_s, 0.0, 1.0)
	var arc: float = LIFT_PX if _from_water else DinghyCrew.OVER_PX
	var at: Vector2 = _from.lerp(seat, over)
	lift_px = roundf(lerpf(_from_lift, lift, over) + arc * 4.0 * over * (1.0 - over))
	life.heed = faces
	life.asked = &""
	life.rest_in(&"sit_down")
	if over < 1.0:
		if not _from_water:
			life.rest_in(&"idle_down")
		elif over < KNEES_FROM:
			life.asked = BodyGesture.CHEER
			life.asked_frame = floori(_age_s * FLAIL_FPS) % 2
		else:
			life.asked = &"crouch"
	if _from_water:
		# Over the rail and onto the deck: the last of the way they are down on it already.
		at = _from.lerp(seat, clampf(over / KNEES_FROM, 0.0, 1.0))
		_drip(at)
	life.step(delta, Vector2.ZERO)
	if body.downed and over >= 1.0:
		# Their eyes are shut, their head on their chest.
		life.frame = 1
	var ground: float = at.y
	if _from_water:
		# Lifted past the hull whichever side of it they swam on.
		ground = seat.y + (FRONT_PX if over < KNEES_FROM else 0.0)
		lift_px += ground - at.y
	var here: Vector2 = (get_parent() as Node2D).to_local(Vector2(at.x, ground)).round()
	life.draw_on(self, here)
	offset = PlayerPose.OFFSET + Vector2(0.0, -lift_px)


## From this boat to the one drawn by `boat`: over the side again.
func change_to(boat: Node2D) -> void:
	_from = global_position - life.rise
	_from_lift = lift_px
	_from_water = false
	_over_s = DinghyCrew.OVER_S
	_age_s = 0.0
	_changing = true
	reparent(boat)
	_changing = false


## Out of the boat: their own body shows, stepping over the side to where it stands when that is near.
func leave() -> void:
	if is_instance_valid(body) and is_instance_valid(_look):
		var off: Vector2 = global_position - Vector2(0.0, lift_px) - body.global_position
		if off.length() <= NEAR_PX and not body.left_island:
			_look.acts.haul(off, DinghyCrew.OVER_S)
	_give_back()
	visible = false
	queue_free()


# The player's own figure shows again. Whoever is taken is out of sight from then on: nobody else draws them.
func _give_back() -> void:
	if is_instance_valid(_look):
		_look.visible = true
	if is_instance_valid(body):
		body.remove_from_group(BoatAfloat.RIDES)
		if body.taken:
			IslandArrival.out_of_sight(body)


# The water they leave closes with a splash.
func _drip(at: Vector2) -> void:
	if _splashed:
		return
	_splashed = true
	var over_all := body.get_parent() as Node2D
	if over_all != null:
		BeastFx.stamp(body, over_all.to_local(_from), BeastFx.Kind.SPLASH)
