class_name TigerPass
extends RefCounted
## la-jefa-avisa (escape-routes "The tiger follows a launching raft"): a raft that leaves island 5
## while el tigre hunts within earshot of its launch carries one pass of hers. It is a shark pass at
## the crossing tuning's `boss_pass_at_s` (moved past a squall's blow when the two would meet),
## warned like any fin (its fin circles off one side for the shark's lead) and shooed the same way,
## by a rider's hold on it before the strike; unshooed it takes her vessel damage instead of a reef
## shark's. Her wake clears the lanes for `boss_pass_clear_s` either side, so a lone rider can answer
## her without a rock coming at the same time. Pure, like CutterPass: the host calls `applied` in
## Crossing.launch, the side comes from a generator seeded from the plan (the crossing's own takes no
## draw), and the returned plan keeps her beat in `boss_beat` for the crossing to turn into the index
## every peer reads (Crossing.boss_pass, the play state's "boss").
##
## Borrowed (la-jefa-avisa design.md): Shattered Pixel Dungeon's Goo (`Goo.java`, `pumpedUp`): the
## boss's big hit is announced a turn ahead and the answer is visible; Don't Starve Together's sea
## threats that come at a boat (wiki "Cookie Cutter"): told before they hit, beaten by acting.

const SALT: int = 0x7163e5


## Host: `plan` with her pass added (and the lanes near it cleared) when `hit` is above 0, else
## `plan` as it is.
static func applied(plan: CrossingPlan, hit: float, tuning: CrossingTuning) -> CrossingPlan:
	if plan == null or hit <= 0.0 or tuning == null:
		return plan
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(plan.to_array()) ^ SALT
	var side: int = rng.randi_range(CrossingBeat.Side.WEST, CrossingBeat.Side.EAST)
	var at: float = time_s(plan, tuning)
	var kept: Array[RefCounted] = []
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		if beat.is_lane_beat() and absf(beat.time_s - at) <= tuning.boss_pass_clear_s + Crossing.EPSILON_S:
			continue
		kept.append(CrossingBeat.create(beat.time_s, beat.kind, beat.lane, beat.extra))
	var hers := CrossingBeat.create(at, CrossingBeat.Kind.SHARK_PASS, 0, side)
	kept.append(hers)
	var placed := CrossingPlan.create(plan.length_s, kept)
	placed.boss_beat = hers
	return placed


## When her pass comes in `plan`: `boss_pass_at_s`, or just after a squall's blow or the cutter's
## window it would meet (letra-chica: her fin shows only once the cutter is done, so nobody has to
## leave hiding to shoo her); never past a second before the end.
static func time_s(plan: CrossingPlan, tuning: CrossingTuning) -> float:
	var closed: Array[Vector2] = []
	var hit: float = plan.squall_hit_s()
	if hit >= 0.0:
		closed.append(Vector2(hit - tuning.pre_squall_window_s, hit + tuning.squall_blow_s + tuning.min_gap_s))
	var cutter := CutterPass.beat_of(plan)
	if cutter != null and cutter.cutter_side() != CrossingBeat.CUTTER_IN_PORT:
		var numbers := CutterTuning.of_beat(cutter)
		closed.append(Vector2(cutter.time_s - numbers.lead_s, cutter.time_s + numbers.sweep_s + numbers.chase_s + numbers.after_s + tuning.shark_lead_s))
	closed.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var at: float = tuning.boss_pass_at_s
	for window: Vector2 in closed:
		if at > window.x and at < window.y:
			at = window.y
	return clampf(at, 0.0, maxf(plan.length_s - 1.0, 0.0))
