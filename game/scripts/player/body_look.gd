class_name BodyLook
extends Node
## Where the player's drawn head is (art-pass "Head anchor"; design.md D20, P2): the head-anchor
## component the name tag, the hidden mark (BodyMarks), the interact prompt and the speech bubble
## place themselves by. The top of the head comes from the pose its states pick (`PlayerPose`), the
## head tops measured on its look slot's composed look (`LookComposer`, cached) and
## balsero_art.tres. It reads only the body's states and that data, never the `Look` node, and is
## not drawing (`art_view`), so it works the same when the art is stripped. It reads the states
## every time it is asked, on every peer: the host's own simulation, a client's prediction of its
## own player, or the states the host replicates for everyone else.

## The pose the body's states pick now, as of the last `refresh()`.
var pose: PlayerPose.Pose = PlayerPose.Pose.STANDING
var _art: BodyArt = null
var _composed: ComposedLook = null
var _composed_slot: int = -1
var _composed_pinta: String = ""
var _wade_at: Vector2 = Vector2.INF
var _wade_ground: GridTerrain = null
var _wade_turned: int = 0
var _wade_px: float = 0.0


func _ready() -> void:
	refresh()


func _process(_delta: float) -> void:
	refresh()


## Follows the body's states now.
func refresh() -> void:
	pose = _pose_now()


## The top of the drawn head in the current pose, in the body's own pixels (negative is above its
## origin).
func head_y() -> float:
	return head_anchor_y() + float(_body_art().head_gap_px)


## The head anchor: 1 px above the drawn head in the current pose, in the body's own pixels.
func head_anchor_y() -> float:
	var drawn: PlayerPose.Pose = _pose_now()
	return float(composed_look().head_anchor(PlayerPose.family(drawn))) - (_wade_rise() if PlayerPose.shows_water_line(drawn) else 0.0)


# del-agua-a-la-balsa: how much higher than a swimmer's the head of a body that wades is, from the ground and its
# place alone, read again only when it has moved or the tide has.
func _wade_rise() -> float:
	var body := get_parent() as PlayerBody
	if body == null:
		return 0.0
	var ground := body.terrain as GridTerrain
	var turned: int = ground.revision if ground != null else 0
	var at: Vector2 = body.global_position + body.drawn_off
	if at != _wade_at or turned != _wade_turned or ground != _wade_ground:
		_wade_at = at
		_wade_ground = ground
		_wade_turned = turned
		var session := CoopSession.of(body)
		# Off a vessel nobody wades: the deck's own cells are no shore.
		var at_sea: bool = session != null and Crossing.ridden_by(session, session.peer_of(body)) != null
		_wade_px = 0.0 if at_sea else float(WaterTuning.SWIM_SINK - WadeDepth.depth_of(body, WaterTuning.standard()))
	return _wade_px


## The composed look of the body's slot and pinta, kept until either changes: the anchor is read every frame
## by the name tag, the speech bubble and the prompt, and composing builds a catalog.
func composed_look() -> ComposedLook:
	var body := get_parent() as PlayerBody
	var slot: int = body.look_slot if body != null else 0
	var pinta: String = body.pinta if body != null else ""
	if _composed == null or slot != _composed_slot or pinta != _composed_pinta:
		_composed = LookComposer.compose(Pinta.apply(_body_art().look_for_slot(slot), pinta))
		_composed_slot = slot
		_composed_pinta = pinta
	return _composed


func _pose_now() -> PlayerPose.Pose:
	var body := get_parent() as PlayerBody
	if body == null:
		return PlayerPose.Pose.STANDING
	var meters := body.get_node_or_null(^"SurvivalMeters") as SurvivalMeters
	var dead: bool = meters != null and meters.dead
	# Whether the body moves does not change the head's family (standing and walking share it).
	return PlayerPose.pick(body.movement_state, body.stealth_state, is_down(body), dead, false, seat_of(body))


## se-te-ve-en-el-cuerpo: whether `body` is down, by its own flag or by its meters'. The two change together, but for one
## who has just joined the meters come with the body and its flag a few frames later.
static func is_down(body: PlayerBody) -> bool:
	var meters := body.get_node_or_null(^"SurvivalMeters") as SurvivalMeters
	return body.downed or (meters != null and (meters.downed or meters.last_stand))


## la-gente-se-mueve D5: whether `body` sits or sleeps where it is, from the states every peer has: tied to
## the raft or at the dominoes it sits, in a nap or asleep out of a bed it sleeps.
static func seat_of(body: PlayerBody) -> PlayerPose.Seat:
	match body.rest_state:
		PlayerBody.REST_SIESTA, PlayerBody.REST_SLEEP, PlayerBody.REST_WAIT:
			return PlayerPose.Seat.SLEEPS
		PlayerBody.REST_TABLE:
			return PlayerPose.Seat.SITS
	return PlayerPose.Seat.SITS if body.pinned and not body.gripped else PlayerPose.Seat.NONE


func _body_art() -> BodyArt:
	if _art == null:
		_art = BodyArt.standard()
	return _art
