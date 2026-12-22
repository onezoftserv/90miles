class_name CutterSwell
extends RefCounted
## el-megafono (audio "The cutter's engine", "The cutter's loudhailer", "The cutter's siren"): what the
## coast guard cutter of a crossing asks of the sound, read from the pass as this peer holds it
## (CrossingCutter: the plan's cutter beat, the crossing clock, the spot and the outcome). Pure: no
## state, no random number, nothing written.
## - level: the patrol_motor loop's level (0 to 1, on top of its bank level). Silent until the
##   cutter is called; through the call (lead_s) it rises steadily in dB from motor_low_db to
##   motor_high_db, as a patrol boat's horizon warning does (PatrolSwell); it stays high through the
##   sweep and the chase, and after a pass or a loss it fades to silence over cutter_fade_s. A ram
##   holds it high (the crossing ends there).
## - hails: how many of the loudhailer's lines have started, the same lines CrossingCutter.line_for
##   shows: one each line_s through the call and the sweep after the riders' own call, until the
##   spot or the sweep's end, and the chase's hail line_s after the spot while the chase still runs.
##   It only grows while the pass runs, so a new count is a new line. The arrest line comes with the
##   ram, which ends the crossing in the same step: RunSounds plays it from the crossing's result.
##   The riders' own lines (the start, the call, the spot, a pass, a loss) are never the loudhailer.
## - pan: the side the cutter is heard from (bank.cutter_pan toward its beat's side: west left).


## The motor level the cutter of `crossing` asks for now, as this peer has its pass.
static func level(crossing: Crossing, bank: SoundBank) -> float:
	if crossing == null or crossing.plan == null or bank == null:
		return 0.0
	var cutter: CrossingCutter = crossing.cutter
	var at := cutter.beat(crossing)
	if at == null:
		return 0.0
	var tuning: CutterTuning = cutter.tuning
	var now: float = crossing.elapsed_s
	match cutter.phase(crossing):
		CrossingCutter.Phase.CALLED:
			var called_at: float = at.time_s - tuning.lead_s
			var progress: float = clampf((now - called_at) / tuning.lead_s, 0.0, 1.0) if tuning.lead_s > 0.0 else 1.0
			return db_to_linear(lerpf(bank.motor_low_db, bank.motor_high_db, progress))
		CrossingCutter.Phase.SWEEP, CrossingCutter.Phase.CHASE, CrossingCutter.Phase.CAUGHT:
			return db_to_linear(bank.motor_high_db)
		CrossingCutter.Phase.PASSED, CrossingCutter.Phase.LOST:
			var since: float = cutter.outcome_at_s if cutter.outcome_at_s >= 0.0 else at.time_s + tuning.sweep_s
			if bank.cutter_fade_s <= 0.0:
				return 0.0
			var left: float = 1.0 - clampf((now - since) / bank.cutter_fade_s, 0.0, 1.0)
			return db_to_linear(bank.motor_high_db) * left
	return 0.0


## How many loudhailer lines of the cutter of `crossing` have started by now (see the class comment).
static func hails(crossing: Crossing) -> int:
	if crossing == null or crossing.plan == null:
		return 0
	var cutter: CrossingCutter = crossing.cutter
	var at := cutter.beat(crossing)
	if at == null or at.cutter_side() == CrossingBeat.CUTTER_IN_PORT:
		return 0
	var tuning: CutterTuning = cutter.tuning
	var now: float = crossing.elapsed_s
	var hold: float = tuning.line_s
	var called_at: float = at.time_s - tuning.lead_s
	# The call and the sweep end at the spot, or at the sweep's end, whichever comes first; their
	# last moment shows the line line_for shows just before. The index is worked out as line_for
	# works it out, so the two never disagree on a line's first step.
	var stop: float = at.time_s + tuning.sweep_s
	if cutter.spotted_at_s >= 0.0:
		stop = minf(stop, cutter.spotted_at_s)
	var last: float = minf(now, stop - Crossing.EPSILON_S)
	var count: int = 0
	if not last < called_at + hold:
		count = floori((last - called_at - hold) / maxf(hold, 0.1)) + 1
	# The chase's hail: line_s after the spot, while the chase still runs.
	if cutter.spotted_at_s >= 0.0:
		var hail_at: float = cutter.spotted_at_s + hold
		var chase_over: float = cutter.outcome_at_s if cutter.outcome_at_s >= 0.0 else INF
		if now >= hail_at and hail_at < chase_over:
			count += 1
	return count


## Whether the cutter of `crossing` has spotted the vessel (the chase began; the siren's moment).
static func spotted(crossing: Crossing) -> bool:
	return crossing != null and crossing.plan != null and crossing.cutter.beat(crossing) != null and crossing.cutter.spotted_at_s >= 0.0


## The side the cutter of `crossing` is heard from: bank.cutter_pan toward its side (west −, east +),
## 0 with no cutter.
static func pan(crossing: Crossing, bank: SoundBank) -> float:
	if crossing == null or crossing.plan == null or bank == null or crossing.cutter.beat(crossing) == null:
		return 0.0
	return clampf(bank.cutter_pan, 0.0, 1.0) * crossing.cutter.side_sign(crossing)
