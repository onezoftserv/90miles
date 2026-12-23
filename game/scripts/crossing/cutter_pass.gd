class_name CutterPass
extends RefCounted
## el-guardacostas (crossing "The cutter closes the coast"): where the cutter goes in a plan. Pure:
## the host calls `applied` in Crossing.launch after the tow and the bottle, and sends the plan it
## returns. The cutter's window runs from its warning (`lead_s` before the sweep) to `after_s` past
## the chase; it starts no earlier than the calm start allows, ends before the reef line, keeps out
## of a squall's span (from `pre_squall_window_s + min_gap_s` before its hit to `min_gap_s` past its
## blow) and takes the start nearest `at_share` of the crossing. Every other beat in the window goes,
## except the squall's own. The side comes from a generator seeded from the plan, so the crossing's
## own takes no draw. No window and a squall to blame: a beat that only says the cutter stayed in
## port. No window with or without the squall (a tow cut the crossing short): no cutter, and nothing said.

const SALT: int = 0xc077e2
## Candidate starts are this far apart.
const STEP_S: float = 0.25


## Host: `plan` with the cutter when the crossing closes an act `cutter` lists (`closes_act`, from
## IslandTravel.closes_act; −1 for none), or when a passing boat's report `radioed` it
## (la-lancha-de-las-seis); otherwise `plan` as it is.
static func applied(plan: CrossingPlan, closes_act: int, tuning: CrossingTuning, cutter: CutterTuning = null, radioed: bool = false) -> CrossingPlan:
	if plan == null or tuning == null:
		return plan
	if cutter == null:
		cutter = CutterTuning.standard()
	if not radioed and (closes_act < 0 or not cutter.acts.has(closes_act)):
		return plan
	return placed(plan, tuning, cutter)


## `plan` with the cutter's beat in its window (see the class comment). el-estrecho: `wanted_s` (0 or
## more) is the sweep's start to come nearest, in place of `at_share` of the crossing.
static func placed(plan: CrossingPlan, tuning: CrossingTuning, cutter: CutterTuning, wanted_s: float = -1.0) -> CrossingPlan:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(plan.to_array()) ^ SALT
	var side: int = rng.randi_range(CrossingBeat.Side.WEST, CrossingBeat.Side.EAST)
	# la-avioneta: whose cutter it is goes in the beat, so every peer reads its lines and its hull.
	var whose: int = CrossingBeat.CUTTER_AMERICAN if cutter.american else 0
	var at: float = start_s(plan, tuning, cutter, wanted_s)
	var kept: Array[RefCounted] = []
	if at < 0.0:
		for item: RefCounted in plan.events:
			kept.append(_copy(item as CrossingBeat))
		if plan.squall_hit_s() >= 0.0 and _has_room(plan, tuning, cutter):
			kept.append(CrossingBeat.create(minf(tuning.calm_start_s, plan.length_s), CrossingBeat.Kind.CUTTER, 0, whose + CrossingBeat.CUTTER_IN_PORT))
		return CrossingPlan.create(plan.length_s, kept)
	var from: float = at - cutter.lead_s
	var to: float = at + cutter.sweep_s + cutter.chase_s + cutter.after_s
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		var squall: bool = beat.kind == CrossingBeat.Kind.SQUALL_WARN or beat.kind == CrossingBeat.Kind.SQUALL
		if not squall and beat.time_s >= from - Crossing.EPSILON_S and beat.time_s < to - Crossing.EPSILON_S:
			continue
		kept.append(_copy(beat))
	kept.append(CrossingBeat.create(at, CrossingBeat.Kind.CUTTER, 0, whose + side))
	return CrossingPlan.create(plan.length_s, kept)


## The sweep's start for `plan` nearest `wanted_s` (or `at_share` of it), or −1 when no window fits.
static func start_s(plan: CrossingPlan, tuning: CrossingTuning, cutter: CutterTuning, wanted_s: float = -1.0) -> float:
	if not _has_room(plan, tuning, cutter):
		return -1.0
	var earliest: float = _earliest_s(tuning, cutter)
	var latest: float = _latest_s(plan, tuning, cutter)
	var hit: float = plan.squall_hit_s()
	var wanted: float = clampf(wanted_s if wanted_s >= 0.0 else plan.length_s * cutter.at_share, earliest, latest)
	var steps: int = ceili((latest - earliest) / STEP_S) + 1
	var best: float = -1.0
	for index: int in steps:
		var at: float = minf(earliest + index * STEP_S, latest)
		if hit >= 0.0 and _meets_squall(at, hit, tuning, cutter):
			continue
		if best < 0.0 or absf(at - wanted) < absf(best - wanted):
			best = at
	return best


static func _earliest_s(tuning: CrossingTuning, cutter: CutterTuning) -> float:
	return tuning.calm_start_s + cutter.lead_s


static func _latest_s(plan: CrossingPlan, tuning: CrossingTuning, cutter: CutterTuning) -> float:
	return plan.length_s - tuning.reef_before_end_s - (cutter.sweep_s + cutter.chase_s + cutter.after_s)


# lo-que-dice-la-mar: whether `plan` is long enough for the cutter's window, squall or no squall.
static func _has_room(plan: CrossingPlan, tuning: CrossingTuning, cutter: CutterTuning) -> bool:
	return _latest_s(plan, tuning, cutter) >= _earliest_s(tuning, cutter) - Crossing.EPSILON_S


static func _meets_squall(at: float, hit: float, tuning: CrossingTuning, cutter: CutterTuning) -> bool:
	var from: float = at - cutter.lead_s
	var to: float = at + cutter.sweep_s + cutter.chase_s + cutter.after_s
	var danger_from: float = hit - tuning.pre_squall_window_s - tuning.min_gap_s
	var danger_to: float = hit + tuning.squall_blow_s + tuning.min_gap_s
	return to > danger_from and from < danger_to


## The plan's cutter beat, or null.
static func beat_of(plan: CrossingPlan) -> CrossingBeat:
	if plan == null:
		return null
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		if beat.kind == CrossingBeat.Kind.CUTTER:
			return beat
	return null


static func _copy(beat: CrossingBeat) -> CrossingBeat:
	return CrossingBeat.create(beat.time_s, beat.kind, beat.lane, beat.extra)
