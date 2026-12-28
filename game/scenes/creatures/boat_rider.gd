class_name BoatRider
extends Sprite2D
## te-llevan-preso (art-pass "Whoever is in a guard's boat sits in it"): a player in one of the coast guard's boats,
## as a figure of the boat's own drawing (DinghyLook, the deck of a PatrolLook), in the player's look and colours:
## they come over the side from where they were last drawn, or are lifted out of the water, and sit. The body's place
## is the host's and the boat's drawn way is each peer's own, so the body itself cannot be drawn in a boat that goes:
## its own look rests as long as this one stands in for it, and no hull opens round it (BoatAfloat.RIDES). The boat's
## drawing says each frame where it sits (`sit`). Drawing only.
## se-ve-al-preso: freed ashore, they get out over the side as they got in (`get_out`), and their own figure goes on
## from there, beside the hull (CaptiveLook).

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
## se-ve-al-preso: from one boat to the other they go no faster than this: the dinghy can lie past the launch's end.
const ACROSS_PX_S: float = 170.0
## And from the far side of the launch they are on its deck this far on their way, and go along it from there.
const ON_DECK_FROM: float = 0.45

var body: PlayerBody = null
var life: PersonLife = null
## How far over the ground they are drawn now, and how far they have come, 0 to 1.
var lift_px: float = 0.0
var over: float = 0.0
## se-ve-al-preso: the side of the hull they get out over (ZERO: they do not), and the number of their place in the boat,
## theirs for as long as they are in it, whoever else leaves it.
var out_by: Vector2i = Vector2i.ZERO
var place: int = 0
var _look: PlayerLook = null
var _from: Vector2 = Vector2.ZERO
var _from_lift: float = 0.0
var _age_s: float = 0.0
var _over_s: float = DinghyCrew.OVER_S
var _from_water: bool = false
var _changing: bool = false
var _changed: bool = false
var _along: bool = false
var _given_back: bool = false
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
		var own := made.material as ShaderMaterial
		own.set_shader_parameter(&"water_line_on", false)
		# hasta-la-lancha: nor do they keep the blink of a blow they had just had, which only their own look goes on with.
		own.set_shader_parameter(&"hurt_white", false)
		own.set_shader_parameter(&"hurt_hidden", false)
		own.set_shader_parameter(&"hurt_tint", Color(0.0, 0.0, 0.0, 0.0))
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


## se-ve-al-preso: the first place that none of `riders` has.
static func free_place(riders: Array[BoatRider]) -> int:
	for number: int in riders.size():
		# Untyped: a freed rider cannot be given to a typed parameter.
		if not riders.any(func(rider: Variant) -> bool: return is_instance_valid(rider) and (rider as BoatRider).place == number):
			return number
	return riders.size()


## hasta-la-lancha: whether `who` is where the squad of `boat` sets down whoever it caught: their body waits there for as
## long as the boat has them.
static func was_set_down(who: PlayerBody, boat: Creature) -> bool:
	return boat.landing.x >= 0 and IslandLayout.cell_center(boat.landing).distance_to(who.global_position) <= CaptiveLook.IN_BOAT_PX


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
	if out_by != Vector2i.ZERO:
		# Caught again on the way out: in again from there.
		out_by = Vector2i.ZERO
		_start_over()
	if _changed:
		_changed = false
		_over_s = maxf(_over_s, _from.distance_to(seat) / ACROSS_PX_S)
		_along = _from.y < seat.y
	_age_s += delta
	over = clampf(_age_s / _over_s, 0.0, 1.0)
	var arc: float = LIFT_PX if _from_water else DinghyCrew.OVER_PX
	var up: float = clampf(over / ON_DECK_FROM, 0.0, 1.0) if _along else over
	var at := Vector2(lerpf(_from.x, seat.x, over), lerpf(_from.y, seat.y, up))
	lift_px = roundf(lerpf(_from_lift, lift, up) + arc * 4.0 * up * (1.0 - up))
	life.heed = faces
	life.asked = &""
	life.rest_in(&"sit_down")
	if over < 1.0:
		if not _from_water:
			life.rest_in(&"sit_down" if body.downed else &"idle_down")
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
	if body.downed and (over >= 1.0 or not _from_water):
		_nod()
	var ground: float = at.y
	if _from_water:
		# Lifted past the hull whichever side of it they swam on.
		ground = seat.y + (FRONT_PX if over < KNEES_FROM else 0.0)
		lift_px += ground - at.y
	elif _along:
		# Before the hull all the way, never behind its wheelhouse.
		ground = seat.y
		lift_px += ground - at.y
	elif over >= 0.5 and at.y < seat.y:
		# se-ve-al-preso: from behind the hull they are in it from half way on, and not from the last step.
		ground = seat.y
		lift_px += ground - at.y
	lift_px = roundf(lift_px)
	var here: Vector2 = (get_parent() as Node2D).to_local(Vector2(at.x, ground)).round()
	life.draw_on(self, here)
	offset = PlayerPose.OFFSET + Vector2(0.0, -lift_px)


## From this boat to the one drawn by `boat`: over the side again.
func change_to(boat: Node2D) -> void:
	_start_over()
	_changed = true
	_changing = true
	reparent(boat)
	_changing = false


# Whoever is down in it: their eyes are shut, their head on their chest.
func _nod() -> void:
	life.frame = 1


# Over a side from where they are drawn now.
func _start_over() -> void:
	_from = global_position - life.rise
	_from_lift = lift_px
	_from_water = false
	_along = false
	_over_s = DinghyCrew.OVER_S
	_age_s = 0.0


## se-ve-al-preso: one frame on the way out over the side `by`, to `to` beside the hull (absolute px), on their feet
## there. hasta-la-lancha: whoever is down is lifted over it as they sat. True once they are out.
func get_out(delta: float, by: Vector2i, to: Vector2) -> bool:
	if out_by == Vector2i.ZERO:
		_start_over()
	out_by = by
	_age_s += delta
	over = clampf(_age_s / _over_s, 0.0, 1.0)
	var at: Vector2 = _from.lerp(to, over)
	lift_px = roundf(lerpf(_from_lift, 0.0, over) + DinghyCrew.OVER_PX * 4.0 * over * (1.0 - over))
	life.heed = Vector2.ZERO
	life.asked = &""
	life.rest_in(&"sit_down" if body.downed else &"idle_down")
	life.step(delta, Vector2.ZERO)
	if body.downed:
		_nod()
	# In the hull they are before its far side, and past half way behind it.
	var ground: float = maxf(at.y, _from.y) if over < 0.5 else at.y
	lift_px = roundf(lift_px + ground - at.y)
	life.draw_on(self, (get_parent() as Node2D).to_local(Vector2(at.x, ground)).round())
	offset = PlayerPose.OFFSET + Vector2(0.0, -lift_px)
	return over >= 1.0


## se-ve-al-preso: how far from the place of their body the figure is drawn, and as much higher or lower as its head is
## than what is written over their body reckons with (hasta-la-lancha: a body that lies, wades or is worn out has it lower
## than one that stands): that goes along.
func off() -> Vector2:
	var lower: float = 0.0
	var head := body.get_node_or_null(^"BodyLook") as BodyLook
	if is_instance_valid(_look) and head != null:
		var low: bool = String(life.animation).begins_with("sit") or String(life.animation).begins_with("crouch")
		lower = float(_look.composed.head_anchor(&"crouch" if low else &"walk")) - head.head_anchor_y()
	return global_position - Vector2(0.0, lift_px - lower) - body.global_position


## Out of the boat: their own body shows, stepping over the side to where it stands when that is near. se-ve-al-preso:
## one who got out of `hull` stands beside it already, and stays there until their body is out of it too.
func leave(hull: DinghyLook = null) -> void:
	var stays: bool = hull != null and out_by != Vector2i.ZERO and is_instance_valid(body) and not body.left_island
	if is_instance_valid(body) and is_instance_valid(_look) and not stays:
		var off: Vector2 = global_position - Vector2(0.0, lift_px) - body.global_position
		if off.length() <= NEAR_PX and not body.left_island:
			_look.acts.haul(off, DinghyCrew.OVER_S)
	_give_back()
	if stays and is_instance_valid(_look):
		_look.acts.captive.get_out(body, hull, out_by, global_position - life.rise)
	remove_from_group(GROUP)
	visible = false
	queue_free()


# The player's own figure shows again. Whoever is taken is out of sight from then on: nobody else draws them.
func _give_back() -> void:
	if _given_back:
		return
	_given_back = true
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
