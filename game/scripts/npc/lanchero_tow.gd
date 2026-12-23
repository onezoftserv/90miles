class_name LancheroTow
extends RefCounted
## el-lanchero (crossing "The tow"): what a fixed motor buys. The boatman tows the vessel over the
## first stretch of the next crossing, so the host's plan for it is cut: its length loses the
## towed share, the beats in the towed stretch never come, and the rest come that much sooner. A
## squall keeps its own time (the sky owns it), and a beat that would now fall inside the squall's
## blow, or before a rider could be warned of it, is dropped; the reef line always stays, as in the
## roll. A share that would leave less than the floor is cut down to the floor
## (lo-que-dice-la-mar: whoever pays for a tow gets one); only a crossing already at the floor loses
## its worst beat instead: the shark pass, else the first debris, else the first rock that is not
## the reef line. Pure but for `applied`, which reads and spends the run's tow flag on the host.
## Clients receive the plan and never roll it.

## The content folder of the NPCs. (Not NpcKeeper's constant: the crossing loads this class, and
## naming the keeper here would load the island's travel in a cycle.)
const NPCS: StringName = &"npcs"

## Host: `plan` with the tow the party earned, if any; the tow flag is spent. Without a tow the
## plan comes back as it is.
static func applied(plan: CrossingPlan, session: CoopSession, tuning: CrossingTuning) -> CrossingPlan:
	if plan == null or session == null or tuning == null or GameState.content == null:
		return plan
	for id: StringName in GameState.content.list_ids(NPCS):
		# los-lancheros: the smugglers' deal tows as the boatman's fixed motor does, further.
		var data: Resource = BoatmanData.of(id)
		if data == null:
			data = SmugglersData.of(id)
		if data == null:
			continue
		var flag: StringName = data.get(&"tow_flag")
		if flag.is_empty() or not session.run_record.has_flag(flag):
			continue
		session.run_record.clear_flag(flag)
		return towed(plan, data.get(&"tow_cut"), data.get(&"tow_min_left_s"), tuning.min_gap_s, tuning.squall_blow_s, tuning.hazard_lead_s)
	return plan


## `plan` towed over the first `cut` share of its length, or as much of it as leaves `min_left_s`
## (see the class comment). `lead_s`: a beat that would now come sooner than this is dropped.
static func towed(plan: CrossingPlan, cut: float, min_left_s: float, min_gap_s: float, blow_s: float, lead_s: float = 0.0) -> CrossingPlan:
	var cut_s: float = minf(plan.length_s * clampf(cut, 0.0, 0.9), plan.length_s - min_left_s)
	if cut_s <= 0.0:
		return without_worst(plan)
	var hit: float = plan.squall_hit_s()
	var reef_s: float = _reef_s(plan)
	var kept: Array[RefCounted] = []
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		if beat.kind == CrossingBeat.Kind.SQUALL_WARN or beat.kind == CrossingBeat.Kind.SQUALL:
			kept.append(CrossingBeat.create(beat.time_s, beat.kind, beat.lane, beat.extra))
			continue
		var at: float = beat.time_s - cut_s
		# A swell is called sooner than the rest (its own lead).
		if at <= 0.0 or at < (maxf(lead_s, SwellTuning.standard().lead_s) if beat.kind == CrossingBeat.Kind.SWELL else lead_s):
			continue
		var reef: bool = beat.kind == CrossingBeat.Kind.ROCK and is_equal_approx(beat.time_s, reef_s)
		if not reef and hit >= 0.0 and at > hit - min_gap_s and at < hit + blow_s:
			continue
		kept.append(CrossingBeat.create(at, beat.kind, beat.lane, beat.extra))
	return CrossingPlan.create(plan.length_s - cut_s, kept)


## `plan` without its worst beat.
static func without_worst(plan: CrossingPlan) -> CrossingPlan:
	var worst: CrossingBeat = _first(plan, CrossingBeat.Kind.SHARK_PASS, -1.0)
	if worst == null:
		worst = _first(plan, CrossingBeat.Kind.DEBRIS, -1.0)
	if worst == null:
		worst = _first(plan, CrossingBeat.Kind.ROCK, _reef_s(plan))
	var kept: Array[RefCounted] = []
	for item: RefCounted in plan.events:
		if item != worst:
			var beat := item as CrossingBeat
			kept.append(CrossingBeat.create(beat.time_s, beat.kind, beat.lane, beat.extra))
	return CrossingPlan.create(plan.length_s, kept)


# The first beat of `kind` that is not at `not_at_s`, or null.
static func _first(plan: CrossingPlan, kind: CrossingBeat.Kind, not_at_s: float) -> CrossingBeat:
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		if beat.kind == kind and not is_equal_approx(beat.time_s, not_at_s):
			return beat
	return null


# The time of the reef line: the plan's last rock.
static func _reef_s(plan: CrossingPlan) -> float:
	var last: float = -1.0
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		if beat.kind == CrossingBeat.Kind.ROCK:
			last = maxf(last, beat.time_s)
	return last
