class_name FalseShore
extends RefCounted
## fe-en-la-orilla (crossing "False lights"): on the run's last crossing, for a stretch of it, two
## sets of lights stand on the horizon. The true shore's are dead ahead on the line the vessel
## sails and burn steady; everyone sees them. The false ones stand off to one side and flicker, and
## only a player whose Ánimo is high (hope) or who is seeing things sees them, each on their own
## screen. Nothing pulls the vessel: the riders paddle it. While it sits off the line on the false
## lights' side, the crossing's clock runs slower, so following them costs time and miles until
## somebody steers back.
## Every peer works all of it out from what it already has: whether this is the last crossing (the
## session's island keeper), the plan's length (the window), the run's seed and which of its crossings this
## is (the side), the vessel's lateral position and the clock. Nothing is sent. The crossing asks `pace` each step, as it asks the sail.

const WEST: int = -1
const EAST: int = 1
const SALT: String = "faro"

var tuning: FeTuning = FeTuning.standard()
## Seconds of the crossing's clock lost to the false lights so far, on this peer (the host's is the
## one that counts), and seconds spent off course in a row.
var lost_s: float = 0.0
var off_course_s: float = 0.0

var _final_known: bool = false
var _final: bool = false


## Tests and tools: says outright whether this is the last crossing.
func set_final(value: bool) -> void:
	_final_known = true
	_final = value


## Whether `crossing` is the run's last one: asked once of the session's island keeper (found by
## its method, as the crossing finds it). A session with no keeper has no last crossing.
func is_final(crossing: Crossing) -> bool:
	if _final_known:
		return _final
	var session: CoopSession = crossing.session() if crossing != null else null
	if session == null or not is_instance_valid(session) or crossing.plan == null:
		return false
	_final_known = true
	for child: Node in session.get_children():
		if child.has_method(&"is_final_crossing"):
			_final = bool(child.call(&"is_final_crossing"))
			break
	return _final


## The stretch of the crossing's clock the lights show in: (from, until) seconds.
func window(crossing: Crossing) -> Vector2:
	var length_s: float = crossing.plan.length_s if crossing != null and crossing.plan != null else 0.0
	return Vector2(length_s * tuning.from_share, length_s * tuning.until_share)


## Whether the true shore's lights show now: from the window's start to the end of the last crossing.
func true_shown(crossing: Crossing) -> bool:
	if crossing == null or crossing.plan == null or crossing.finished or not is_final(crossing):
		return false
	return crossing.elapsed_s >= window(crossing).x


## Whether the false lights are out there now: inside the window of the last crossing.
func false_shown(crossing: Crossing) -> bool:
	return true_shown(crossing) and crossing.elapsed_s < window(crossing).y


## The side the false lights stand on (WEST or EAST), the same on every peer: dealt from the run's seed and
## the crossing's number. las-luces-se-ven: not from the plan's length, which is the same for every last
## crossing of a route, so they always stood to the east.
func side(crossing: Crossing) -> int:
	if crossing == null:
		return EAST
	var session: CoopSession = crossing.session()
	var run_seed: Variant = session.world_state.get("run_seed", 0) if is_instance_valid(session) else 0
	return EAST if (hash([run_seed if run_seed is int else 0, crossing.serial, SALT]) & 1) == 0 else WEST


## The lane (tiles from the line, east positive) the false lights stand over.
func false_lane(crossing: Crossing) -> float:
	return float(side(crossing)) * tuning.false_lane_tiles


## Whether the player of `meters` sees the false lights: alive, and hopeful or seeing things.
func believes(meters: SurvivalMeters) -> bool:
	if meters == null or not is_instance_valid(meters) or meters.dead:
		return false
	return meters.morale >= tuning.hope_at or meters.hallucinating


## Where the course hint leans for the player of `meters` now: toward the false lights' side for a
## believer while they show, else 0 (straight on).
func lean(crossing: Crossing, meters: SurvivalMeters) -> int:
	return side(crossing) if false_shown(crossing) and believes(meters) else 0


## Whether the vessel follows the false lights now: they are out there, the riders share a vessel,
## and it sits `off_course_tiles` or more off the line on their side.
func off_course(crossing: Crossing) -> bool:
	if not false_shown(crossing) or not crossing.integrity.has_integrity():
		return false
	return crossing.steer.position * float(side(crossing)) >= tuning.off_course_tiles


## How fast the crossing's clock runs because of the lights: `off_course_pace` while the vessel
## follows the false ones, 1 otherwise.
func pace(crossing: Crossing) -> float:
	return clampf(tuning.off_course_pace, 0.05, 1.0) if off_course(crossing) else 1.0


## One step of `delta` seconds, after the clock moved: counts what the lights cost.
func count(crossing: Crossing, delta: float) -> void:
	if off_course(crossing):
		lost_s += delta * (1.0 - pace(crossing))
		off_course_s += delta
	else:
		off_course_s = 0.0


## Whether the riders get the line that the lights are not getting closer.
func noticed() -> bool:
	return off_course_s >= tuning.notice_after_s


## las-luces-se-ven: what the crossing's line says to rider `peer` of the lights now: that they are not
## getting closer, once the vessel has followed the false ones a while, or "".
func line_for(crossing: Crossing, peer: int, locale: String) -> String:
	if crossing == null or not noticed() or not true_shown(crossing) or not crossing.peers().has(peer):
		return ""
	return tuning.notice(locale)
