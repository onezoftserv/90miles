class_name PlayerPose
extends RefCounted
## Which pose a player is drawn in (art-pass "Player poses", "Dead is not downed"; design.md D3 as
## amended by C1), picked from the states every peer already has and whether the drawn body
## moves. Static: the look and the head anchor (`BodyLook`) ask the same table.

enum Pose { STANDING, WALK, RUN, CROUCH, CRAWL, SWIM, FLOAT, DIVE, SUBMERGED, DOWNED, DRAGGED, DEAD, SITTING, ASLEEP }

## la-gente-se-mueve D5: whether a body on its feet sits (tied to the raft, at the dominoes) or sleeps where
## it sat down (a nap, the night).
enum Seat { NONE, SITS, SLEEPS }

## design.md C1 D1: frames drawn with centered off at this offset, so frame row 30 ends at +4.
const OFFSET: Vector2 = Vector2(-16.0, -27.0)
## Swimmers and floaters are drawn this much lower, through the sprite's offset (design.md D19).
const SWIM_DROP_PX: float = 12.0
## tendio-en-la-arena: whoever lies is drawn this much lower too: their picture leaves room in its cell for the brim of
## a hat, and what rests on the ground is the head, on the line the feet had.
const LIE_DROP_PX: float = 3.0
## la-gente-se-mueve D6: a step's length is a figure's, so the feet slide little.
const WALK_FPS: float = 10.0
const RUN_FPS: float = 12.0
const CROUCH_FPS: float = 4.0
const CRAWL_FPS: float = 2.0
const SWIM_FPS: float = 5.0
const FLOAT_FPS: float = 1.5
const NAP_FPS: float = 0.7
const DOWNED_FPS: float = 1.0
## se-te-ve-en-el-cuerpo: the pictures a fall is drawn in, and how far the figure has come from over its feet in the
## last of them, falling to the right: there its head lies where the lying picture has it.
const FALL_PICTURES: int = 4
const FALL_SLIDE: Vector2 = Vector2(-11.0, -3.0)
## The speed (tiles/s) each gait's frames are drawn for; a slower body steps slower, down to MIN_PACE of it.
const GAIT_TILES_S: Dictionary[Pose, float] = {Pose.WALK: 4.0, Pose.RUN: 6.0, Pose.CROUCH: 2.0, Pose.CRAWL: 1.0, Pose.SWIM: 3.0}
const MIN_PACE: float = 0.4


## The pose of a body: dead before downed, downed before every movement state, submerged before
## the dive state; a walk or run state that does not move is standing.
static func pick(movement: MovementStep.Move, stealth: MovementStep.Stealth, downed: bool, dead: bool, moving: bool, seat: Seat = Seat.NONE) -> Pose:
	if dead:
		return Pose.DEAD
	if downed:
		return Pose.DRAGGED if movement == MovementStep.Move.DRAGGED else Pose.DOWNED
	# la-gente-tambien: a captive moves as a dragged body does, but on their own feet.
	if movement == MovementStep.Move.DRAGGED:
		return Pose.WALK if moving else Pose.STANDING
	if stealth == MovementStep.Stealth.SUBMERGED:
		return Pose.SUBMERGED
	match movement:
		MovementStep.Move.SWIM:
			return Pose.SWIM
		MovementStep.Move.FLOAT:
			return Pose.FLOAT
		MovementStep.Move.DIVE:
			return Pose.DIVE
	if seat != Seat.NONE:
		return Pose.ASLEEP if seat == Seat.SLEEPS else Pose.SITTING
	match movement:
		MovementStep.Move.CROUCH:
			return Pose.CROUCH
		MovementStep.Move.CRAWL:
			return Pose.CRAWL
		MovementStep.Move.RUN:
			return Pose.RUN if moving else Pose.STANDING
	return Pose.WALK if moving else Pose.STANDING


## The animation a pose plays facing `facing`; none for the dive (only the ripple shows). A swimmer who does
## not move treads water as a floater does.
static func animation(pose: Pose, facing: Facing.Dir, moving: bool = true) -> StringName:
	var row: String = String(Facing.row_name(facing))
	match pose:
		Pose.STANDING:
			return StringName("idle_" + row)
		Pose.WALK:
			return StringName("walk_" + row)
		Pose.RUN:
			return StringName("run_" + row)
		Pose.CROUCH, Pose.CRAWL:
			return StringName("crouch_" + row)
		Pose.SWIM:
			return StringName(("stroke_" if moving else "float_") + row)
		Pose.FLOAT:
			return StringName("float_" + row)
		Pose.SITTING:
			return StringName("sit_" + row)
		Pose.ASLEEP:
			return StringName("nap_" + row)
		Pose.DOWNED, Pose.DRAGGED:
			return &"downed"
		Pose.DEAD:
			return &"dead"
	return &""


## Where Look/Sprite draws its frame: swimmers and whoever lies lower, through the offset, never the node's position.
static func sprite_offset(pose: Pose) -> Vector2:
	if _lying(pose):
		return OFFSET + Vector2(0.0, LIE_DROP_PX)
	return OFFSET + Vector2(0.0, SWIM_DROP_PX) if _wet(pose) else OFFSET


static func shows_body(pose: Pose) -> bool:
	return not _under(pose)


static func shows_water_line(pose: Pose) -> bool:
	return _wet(pose)


static func shows_shadow(pose: Pose) -> bool:
	return not _wet(pose) and not _under(pose)


static func shows_ripple(pose: Pose) -> bool:
	return _under(pose)


## art-sprite-polish D8: a downed, dragged or dead body lies along the ground, on the lying shadow.
static func lies(pose: Pose) -> bool:
	return _lying(pose)


## art-sprite-polish D1: the ripple ring round a swimmer or a floater, at the water line.
static func shows_swim_ring(pose: Pose) -> bool:
	return _wet(pose)


## The pose's speed in frames per second; 0 holds `still_frame(pose)`. `tiles_s` is how fast the body moves
## (-1: at the gait's own speed).
static func fps(pose: Pose, moving: bool, tiles_s: float = -1.0) -> float:
	var pace: float = 1.0
	if tiles_s >= 0.0 and GAIT_TILES_S.has(pose):
		pace = clampf(tiles_s / GAIT_TILES_S[pose], MIN_PACE, 1.0)
	match pose:
		Pose.WALK:
			return WALK_FPS * pace if moving else 0.0
		Pose.RUN:
			return RUN_FPS * pace if moving else 0.0
		Pose.CROUCH:
			return CROUCH_FPS * pace if moving else 0.0
		Pose.CRAWL:
			return CRAWL_FPS * pace if moving else 0.0
		Pose.SWIM:
			return SWIM_FPS * pace if moving else FLOAT_FPS
		Pose.FLOAT:
			return FLOAT_FPS
		Pose.ASLEEP:
			return NAP_FPS
		Pose.DOWNED, Pose.DRAGGED:
			return DOWNED_FPS
	return 0.0


## The frame a pose holds while it does not play.
static func still_frame(_pose: Pose) -> int:
	return 0


## Whether the frame is mirrored: left is the side frames mirrored; a lying pose facing up or down
## keeps the last side.
static func flip_h(pose: Pose, facing: Facing.Dir, last_side: Facing.Dir) -> bool:
	if _lying(pose) and facing != Facing.Dir.LEFT and facing != Facing.Dir.RIGHT:
		return last_side == Facing.Dir.LEFT
	return facing == Facing.Dir.LEFT


## se-te-ve-en-el-cuerpo: how far over a figure is that has done `share` of its fall, 0 upright to 1 flat: picture by
## picture, faster and faster, and flat in the last.
static func fall_turn(share: float) -> float:
	var picture: float = minf(floorf(clampf(share, 0.0, 1.0) * FALL_PICTURES) + 1.0, FALL_PICTURES) / FALL_PICTURES
	return picture * picture


## How far that figure is drawn from its place, in whole pixels, falling to `side` (-1 left, 1 right).
static func fall_slide(turned: float, side: float) -> Vector2:
	return (Vector2(FALL_SLIDE.x * side, FALL_SLIDE.y) * turned).round()


## The head-anchor family a pose's head top is measured over.
static func family(pose: Pose) -> StringName:
	match pose:
		Pose.CROUCH, Pose.CRAWL, Pose.SITTING, Pose.ASLEEP:
			return &"crouch"
		Pose.SWIM, Pose.FLOAT:
			return &"swim"
		Pose.DIVE, Pose.SUBMERGED:
			return &"dive"
		Pose.DOWNED, Pose.DRAGGED:
			return &"downed"
		Pose.DEAD:
			return &"dead"
	return &"walk"


static func _wet(pose: Pose) -> bool:
	return pose == Pose.SWIM or pose == Pose.FLOAT


static func _under(pose: Pose) -> bool:
	return pose == Pose.DIVE or pose == Pose.SUBMERGED


static func _lying(pose: Pose) -> bool:
	return pose == Pose.DOWNED or pose == Pose.DRAGGED or pose == Pose.DEAD
