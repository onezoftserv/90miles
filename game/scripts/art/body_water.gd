class_name BodyWater
extends RefCounted
## del-agua-a-la-balsa (art-pass "Into the water and out of it", "Wading", "A swimmer keeps up"): a look's
## dealings with the water. It reads what its body is in (`read`, before the pose is drawn), says how the figure
## stands in for its pose, and then puts the drawn figure at its depth and leaves its marks on the water
## (`finish`). Drawing only: it reads the body, the ground and the crossing it rides, and writes nothing back. The
## signals are for the ear: nothing here plays a sound.

## The body went through the water at `at` (world px): `hard` from a deck, a wreck or a cliff.
signal plunged(at: Vector2, hard: bool)
## Its head came up again, after a plunge or a dive.
signal surfaced(at: Vector2)
## It went under by itself.
signal dived(at: Vector2)
## It heaves itself out over an edge.
signal climbed_out(at: Vector2)
## A foot came down in the shallows.
signal waded(at: Vector2)

const FEET: Vector2 = Vector2(0.0, PlayerLook.FEET_PX)
## A stroke that is heard, and a step.
const STROKE: StringName = &"stroke"
const STEPS: Array[StringName] = [&"walk", &"run", &"carry"]
## What the body of one who lies says it does.
const LYING_STATES: Array[MovementStep.Move] = [MovementStep.Move.WALK, MovementStep.Move.DRAGGED]
const CLIMB_PROMPT: StringName = &"climb_aboard"
const PULL_PROMPT: StringName = &"pull"
## Where the water runs off a body, from its feet up.
const WET_FROM: Vector2 = Vector2(-5.0, -17.0)
const WET_TO: Vector2 = Vector2(5.0, -3.0)
## A steady trickle while it hangs on the side of a hull, drops a second.
const HANGING_DRIPS: float = 7.0
## Arms thrown up: frames a second.
const FLAIL_FPS: float = 9.0

var tuning: WaterTuning = null
var passage: WaterPassage = null
## The marks under the figure and over it.
var under: SeaMarks = null
var over: SeaMarks = null
## se-te-ve-en-el-cuerpo: the water round the figure while it lies.
var lying: LyingWater = null
## The crossing the body rides now, or null.
var crossing: Crossing = null
## Seconds it has kept still in the water beside a vessel, and whether it swims to keep up.
var _still_s: float = 0.0
var _now: WaterPassage.Moment = WaterPassage.Moment.new()
var _look: PlayerLook = null
var _ring_in_s: float = 0.0
## From where it swims, the way over the side of its vessel (ZERO: it has none).
var _over: Vector2 = Vector2.ZERO
var _drip: float = 0.0
## Whether the last dry ground it stood on was a cliff's.
var _on_cliff: bool = false
## se-te-ve-en-el-cuerpo: whether it got up in the water and its state, which is still the lying body's, has not said yet
## that it swims.
var _up_in_water: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


## How the drawing of `body` stands with the water, or null for one with no look (a test's, or one not in the tree yet).
static func of(body: PlayerBody) -> BodyWater:
	var look := body.get_node_or_null(^"Look") as PlayerLook if is_instance_valid(body) else null
	return look.water if look != null else null


func _init(look: PlayerLook) -> void:
	# la-misma-suerte: drawn only, and still its dice are seeded, each by itself.
	_rng.seed = get_instance_id()
	_look = look
	tuning = WaterTuning.standard()
	passage = WaterPassage.new(tuning)
	under = SeaMarks.new(tuning, true)
	under.name = &"MarksUnder"
	over = SeaMarks.new(tuning)
	over.name = &"MarksOver"
	lying = LyingWater.new()
	look.add_child(lying)
	look.move_child(lying, 0)
	look.add_child(under)
	look.add_child(over)
	look.gesture_beat.connect(_on_beat)


## One frame: what the body is in now, from what this peer has, and the way it is drawn from there.
func read(body: PlayerBody, delta: float) -> void:
	var session := CoopSession.of(body)
	crossing = Crossing.ridden_by(session, session.peer_of(body)) if session != null else null
	_now.at = body.global_position + body.drawn_off + _look.acts.captive.apart_px + _look.ride_px
	_now.pushing = Vector2.ZERO
	_now.hauling = false
	_now.put = false
	_now.depth = WaterTuning.SWIM_SINK
	var meters := body.get_node_or_null(^"SurvivalMeters") as SurvivalMeters
	var lies: bool = BodyLook.is_down(body) or (meters != null and meters.dead)
	var lay_in_water: bool = lying.wet()
	lying.step(delta, body, crossing, lies)
	_up_in_water = lying.wet() if lies else _up_in_water and crossing == null and body.movement_state in LYING_STATES and TerrainQuery.is_water(body.terrain.terrain_at(body.cell()))
	# te-llevan-preso: a captive goes through the water on their feet, as deep in it as the soldier who leads them.
	var led: bool = body.movement_state == MovementStep.Move.DRAGGED and CaptiveLook.is_led(body)
	if lies or (body.movement_state == MovementStep.Move.DRAGGED and not led and not _up_in_water):
		_now.is_in = WaterPassage.In.NOWHERE
	elif led:
		_read_led(body)
	elif crossing != null:
		_read_sea(body)
	else:
		_read_ground(body)
	passage.step(delta, _now)
	if lay_in_water and not lies:
		passage.come_up()
	var keeps: bool = crossing != null and passage.act == WaterPassage.Act.NONE and _now.is_in == WaterPassage.In.WATER and not _now.hauling and not _look.facing.moving()
	_still_s = _still_s + delta if keeps else 0.0


## Turns the figure to the hull it hangs on or gets over, up the way it swims to keep up, over the edge it leans on: after its
## look has faced it by the way it went.
func face() -> void:
	if _now.hauling or passage.act == WaterPassage.Act.HEAVE:
		_look.facing.turn(_over)
	elif keeps_up():
		_look.facing.turn(Vector2.UP)
	elif passage.figure == WaterPassage.Figure.TOTTER:
		_look.facing.turn(_now.pushing)


## How far from its body the figure is drawn, in whole pixels.
func lag() -> Vector2:
	return passage.lag


## The same, by going somewhere alone: what the figure faces by.
func way() -> Vector2:
	return passage.way()


## The pose drawn for `picked`, the one the body's states pick.
func pose_for(picked: PlayerPose.Pose) -> PlayerPose.Pose:
	if _now.is_in == WaterPassage.In.NOWHERE:
		return picked
	match passage.figure:
		WaterPassage.Figure.UPRIGHT:
			return PlayerPose.Pose.WALK if _look.facing.moving() else PlayerPose.Pose.STANDING
		WaterPassage.Figure.TOTTER, WaterPassage.Figure.FLAIL:
			return PlayerPose.Pose.STANDING
		WaterPassage.Figure.KNEEL:
			return PlayerPose.Pose.CROUCH
		WaterPassage.Figure.SWIM, WaterPassage.Figure.NOTHING:
			return PlayerPose.Pose.SWIM
	# The states of a body lag a frame behind the deck it stands on or the sea it is in.
	var swims: bool = picked == PlayerPose.Pose.SWIM or picked == PlayerPose.Pose.FLOAT
	if swims and _now.is_in == WaterPassage.In.DRY:
		return PlayerPose.Pose.WALK if _look.facing.moving() else PlayerPose.Pose.STANDING
	if (crossing != null or _up_in_water) and _now.is_in == WaterPassage.In.WATER and (picked == PlayerPose.Pose.STANDING or picked == PlayerPose.Pose.WALK or picked == PlayerPose.Pose.RUN):
		return PlayerPose.Pose.SWIM
	return picked


## Whether the figure's own frames stand in for the pose's (its arms are up), and the frame.
func flails() -> bool:
	return passage.figure == WaterPassage.Figure.FLAIL or passage.figure == WaterPassage.Figure.TOTTER


func flail_frame() -> int:
	return floori(passage.act_s * FLAIL_FPS) % 2


## Whether it swims on the spot to keep up with the vessel: its arms go, and the sea parts behind it.
func keeps_up() -> bool:
	return _still_s > tuning.keep_after_s


## Whether the figure stands in water or over it, so nothing of the dry ground (its spring, its shadow) shows.
func holds() -> bool:
	return passage.wet() or passage.aloft()


## Whether it is in the water by its drawing: a deck south of it hides it.
func in_water() -> bool:
	return lying.floats() or (passage.wet() and not passage.boarding())


## After the pose is drawn: the figure at its depth, the water line, what is hidden meanwhile, and the marks.
func finish(delta: float, material: ShaderMaterial, on_tube: bool) -> void:
	if _now.is_in != WaterPassage.In.NOWHERE:
		_place_figure(material)
	lying.place(_look, material)
	under.drift = Vector2(0.0, over.throws.drift_px) if crossing != null else Vector2.ZERO
	over.drift = under.drift
	# Rings lie on the sea, under the planks beside them.
	under.z_index = PlayerLook.UNDER_DECK_Z - _look.z_index if crossing != null else 0
	_leave_marks(delta, on_tube)
	under.wake_on = keeps_up() and not on_tube
	under.legs_on = passage.wading()
	under.wake_at = _look.global_position + FEET + Vector2(0.0, -1.0)
	under.step(delta)
	over.step(delta)


func _place_figure(material: ShaderMaterial) -> void:
	var sprite: AnimatedSprite2D = _look.sprite
	if passage.figure == WaterPassage.Figure.NOTHING:
		sprite.visible = false
	if not sprite.visible:
		if passage.act != WaterPassage.Act.NONE:
			_look.shadow.visible = passage.aloft()
			_look.swim_ring.visible = false
		return
	var wet: bool = passage.wet()
	if wet or passage.aloft() or PlayerPose.shows_water_line(_look.pose):
		sprite.offset.y = PlayerPose.OFFSET.y + passage.sink_px()
	if material != null:
		material.set_shader_parameter(&"water_line_on", wet)
	if wet:
		_look.shadow.visible = false
	var floats: bool = wet and passage.act != WaterPassage.Act.PLUNGE and not passage.boarding() and passage.sink >= WaterPassage.CLIMBS_FROM
	if not floats:
		_look.swim_ring.visible = false
		_look.tube_back.visible = false
		_look.tube_front.visible = false


# What is in the sea off a vessel, and what holds on to its side.
func _read_sea(body: PlayerBody) -> void:
	var peer: int = crossing.peer_of(body)
	var state: Crossing.Rider = crossing.rider_state(peer)
	var afloat: bool = crossing.vessel_of(peer).intact()
	_now.by = WaterPassage.By.HULL if afloat else WaterPassage.By.WRECK
	if state == Crossing.Rider.DEAD:
		_now.is_in = WaterPassage.In.NOWHERE
		return
	var deck: Rect2 = crossing.deck_rect_of(peer)
	# por-donde-viene-la-ola: aboard by their place, whatever their state still says, they come over the side they hung on.
	if crossing.has_come_aboard(peer) or state != Crossing.Rider.IN_WATER:
		# The edge is asked for only as it comes out over it: aboard, frame after frame, nobody reads it.
		if _now.is_in != WaterPassage.In.DRY:
			_now.edge = _edge_of(deck, passage.drawn())
		_now.is_in = WaterPassage.In.DRY
		if state == Crossing.Rider.ABOARD and crossing.paddling_side(peer) == 0:
			_now.pushing = DeckEdge.pushes_off(deck, body)
		return
	_now.is_in = WaterPassage.In.UNDER if body.movement_state == MovementStep.Move.DIVE or body.stealth_state == MovementStep.Stealth.SUBMERGED else WaterPassage.In.WATER
	_now.edge = _edge_of(deck, _now.at)
	_over = DeckEdge.inward(deck, _now.at)
	_now.hauling = afloat and _hauls(body, peer)


# The place on the side of the vessel on `deck`, as it is drawn, nearest to `from`.
func _edge_of(deck: Rect2, from: Vector2) -> Vector2:
	var hull: Rect2 = CrossingRide.sides(crossing, deck)
	var edge: Vector2 = from.clamp(hull.position, hull.end)
	return edge + CrossingRide.at(crossing, edge)


# Whether the body holds on to climb aboard, or somebody aboard pulls it out.
func _hauls(body: PlayerBody, peer: int) -> bool:
	if _works_on(body, CLIMB_PROMPT, body, peer):
		return true
	for other: int in crossing.peers():
		var mate := crossing.body_of(other)
		if other != peer and mate != null and _works_on(mate, PULL_PROMPT, body, peer):
			return true
	return false


# Whether `worker` holds a point of the kind `prompt` that belongs to `swimmer` (played by `peer`), by its own
# hold or by what this peer is shown of it: the point lies on the one pulled, and others may swim half a place off.
static func _works_on(worker: PlayerBody, prompt: StringName, swimmer: PlayerBody, peer: int) -> bool:
	if WorkShown.hold_under_way(worker.interaction_hold, worker):
		var point := worker.interaction_hold.target as RescuePoint
		return point != null and point.swimmer == peer and point.prompt_id_for(worker) == prompt
	return worker.work_shown.active() and worker.work_shown.prompt_id == prompt and (prompt == CLIMB_PROMPT or worker.work_shown.at.distance_to(swimmer.global_position) < Crossing.SPACING_PX * 0.5)


# On an island: the state says whether it is in the water, the ground how deep it stands.
func _read_ground(body: PlayerBody) -> void:
	_over = Vector2.ZERO
	var was: WaterPassage.In = _now.is_in
	if body.stealth_state == MovementStep.Stealth.SUBMERGED or body.movement_state == MovementStep.Move.DIVE:
		_now.is_in = WaterPassage.In.UNDER
		if was == WaterPassage.In.DRY and _on_cliff:
			# cuando-toca-el-agua: whoever goes over with crouch held is under from the first instant, and falls all the same.
			_now.by = WaterPassage.By.CLIFF
	elif _up_in_water:
		# Where it lay it swims or stands, and has come from nowhere.
		_now.is_in = WaterPassage.In.WATER
		_now.by = WaterPassage.By.GROUND
		_now.depth = WadeDepth.depth_of(body, tuning)
	elif body.movement_state == MovementStep.Move.SWIM or body.movement_state == MovementStep.Move.FLOAT:
		if was == WaterPassage.In.DRY and WadeDepth.by_water(body) and not TerrainQuery.is_water(body.terrain.terrain_at(body.cell())):
			# Its body stepped back onto the sand before its state did: no way into the water.
			_now.is_in = WaterPassage.In.DRY
			return
		_now.is_in = WaterPassage.In.WATER
		if was != WaterPassage.In.WATER:
			_now.by = WaterPassage.By.CLIFF if _on_cliff else WaterPassage.By.GROUND
		_now.depth = WadeDepth.depth_of(body, tuning)
	else:
		_now.is_in = WaterPassage.In.DRY
		_now.by = WaterPassage.By.GROUND
		_now.edge = _now.at
		var ground: DataEnums.Terrain = body.terrain.terrain_at(body.cell())
		if not TerrainQuery.is_water(ground):
			_on_cliff = ground == DataEnums.Terrain.CLIFF
	# With no water about, nothing is known of how it got in or out.
	_now.put = _now.is_in != was and not WadeDepth.by_water(body)


# te-llevan-preso: nothing of a led captive's state says that they are in the water: the ground they are led over does.
# se-ve-al-preso: the ground under their figure, a step off their place.
func _read_led(body: PlayerBody) -> void:
	_over = Vector2.ZERO
	var at: Vector2 = body.position + body.drawn_off + _look.acts.captive.apart_px
	_now.is_in = WaterPassage.In.WATER if TerrainQuery.is_water(body.terrain.terrain_at(Vector2i((at / WadeDepth.TILE_PX).floor()))) else WaterPassage.In.DRY
	_now.by = WaterPassage.By.GROUND
	_now.edge = _now.at
	_now.depth = WadeDepth.sink_at(body.terrain, at, tuning)


func _on_beat(gesture: StringName, _frame: int) -> void:
	var at: Vector2 = _look.global_position + FEET
	if passage.wading() and STEPS.has(gesture):
		under.ring(at + Vector2(_rng.randi_range(-3, 3), 0.0), 0.0, _ring_reach())
		over.crown(at, 2, 0.0, _rng)
		_ring_in_s = tuning.ring_every_s
		waded.emit(at)
	elif gesture == STROKE and passage.act == WaterPassage.Act.NONE and passage.wet():
		var way: Vector2 = _look.facing_way()
		under.foam(at - way * 9.0)
		over.crown(at + way * 6.0, 2, 0.0, _rng)


# Near the shore the ring has no room to open.
func _ring_reach() -> int:
	return clampi(1 + floori(passage.sink / 4.0), 1, SeaMarks.RING_FRAMES)


func _leave_marks(delta: float, on_tube: bool) -> void:
	var at: Vector2 = _look.global_position + FEET
	if lying.splashed:
		var there: Vector2 = at + _look.acts.aside
		over.throws.splash(there, true)
		over.crown(there, 5, 0.0, _rng)
		under.ring(there)
		under.ring(there, 0.25)
		plunged.emit(there, false)
	if passage.plunged:
		over.throws.splash(at, not passage.hard)
		over.crown(at, 9 if passage.hard else 5, 0.0, _rng)
		under.ring(at, 0.2)
		under.ring(at, 0.42)
		if passage.hard:
			under.foam(at + Vector2(-7.0, 1.0))
			under.foam(at + Vector2(7.0, 2.0))
		plunged.emit(at, passage.hard)
	if passage.surfaced:
		under.ring(at)
		over.crown(at, 5, 0.0, _rng)
		surfaced.emit(at)
	if passage.ducked:
		under.ring(at)
		under.ring(at, 0.25)
		over.throws.splash(at, true)
		dived.emit(at)
	if passage.swam_off:
		under.ring(at)
		over.crown(at, 4, 0.0, _rng)
	if passage.climbed:
		under.ring(at)
		over.crown(at, 6, 0.0, _rng)
		climbed_out.emit(at)
	_ring_in_s -= delta
	if _ring_in_s <= 0.0:
		_ring_in_s = tuning.ring_every_s
		if passage.wading():
			under.ring(at, 0.0, _ring_reach())
		elif on_tube and crossing != null and passage.act == WaterPassage.Act.NONE and passage.wet():
			under.foam(at + Vector2(0.0, 7.0))
	_drip_on(delta, at)


# The water runs off a body that has come out of it, less and less, and off one that hangs on a hull's side.
func _drip_on(delta: float, at: Vector2) -> void:
	var rate: float = 0.0
	if passage.dry_s < tuning.drip_s and not passage.wet():
		rate = tuning.drips_per_s * (1.0 - passage.dry_s / tuning.drip_s)
	elif passage.hauling() or passage.act == WaterPassage.Act.HEAVE:
		rate = HANGING_DRIPS
	_drip += rate * delta
	while _drip >= 1.0:
		_drip -= 1.0
		var from := Vector2(_rng.randi_range(int(WET_FROM.x), int(WET_TO.x)), _rng.randi_range(int(WET_FROM.y), int(WET_TO.y)))
		over.drop(at + from, Vector2(0.0, 8.0), at.y + _rng.randf_range(-1.0, 1.0))
