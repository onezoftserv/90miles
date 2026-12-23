class_name EstrechoPass
extends RefCounted
## el-estrecho (crossing "The Strait"): the run's final crossing as a set piece, built on the rolled
## plan by the host in Crossing.launch (after the cutter, which closes acts, not the run). The plan
## gets a last stretch of `extra_s` put in before the reef line, which moves with it and stays last;
## a squall when the sky brought none, hit near `squall_share` of the rolled plan, warned by the
## sky's own lead and its blow cleared of beats (only when the warning fits); at least
## `min_shark_passes` shark passes, made from the flotsam (else debris, else other hazard) beats
## nearest the rolled plan's middle, or new ones at free times there; and the cutter's last pass,
## wanted at the start of the last stretch. Pure: sides come from a generator seeded from the plan,
## so the crossing's own takes no draw. Clients receive the plan. `strait_route` is the Gulf Stream every peer applies to a vessel on the final crossing
## (la-farera: eased under Caridad's beam).
## el-canal-68 (crossing "The Miami fisherman on the Strait"): when the run met the fisherman, the last
## stretch is `extra_s` less his tow (`EstrechoTuning.tow_s`), no cutter is placed, and his beat stands
## where the last stretch starts; the squall and the sharks are made exactly as without him.

const SALT: int = 0xe57ec0
const SQUALL_ID: StringName = &"squall"
## The sky's warning before a squall, when its data cannot be read.
const DEFAULT_SQUALL_LEAD_S: float = 60.0


## Host: `plan` as the Strait when `final` (the crossing that leaves the journey's last island);
## otherwise `plan` as it is. el-canal-68: `met`, the run met the fisherman (EstrechoTuning.met_by).
static func applied(plan: CrossingPlan, final: bool, tuning: CrossingTuning, estrecho: EstrechoTuning = null, cutter: CutterTuning = null, met: bool = false) -> CrossingPlan:
	if plan == null or tuning == null or not final:
		return plan
	return built(plan, tuning, estrecho if estrecho != null else EstrechoTuning.standard(), cutter if cutter != null else CutterTuning.standard(), met)


## `plan` made the Strait (see the class comment); with the fisherman when `met`.
static func built(plan: CrossingPlan, tuning: CrossingTuning, estrecho: EstrechoTuning, cutter: CutterTuning, met: bool = false) -> CrossingPlan:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(plan.to_array()) ^ SALT
	var extra: float = maxf(estrecho.extra_s, 0.0)
	# el-canal-68: his tow takes that much of the last stretch.
	if met:
		extra -= estrecho.tow_s()
	var rolled_reef: float = plan.length_s - tuning.reef_before_end_s
	var beats: Array[CrossingBeat] = []
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		# lo-que-dice-la-mar: a squall keeps the second the sky brings it, as in the tow.
		var skys: bool = beat.kind == CrossingBeat.Kind.SQUALL_WARN or beat.kind == CrossingBeat.Kind.SQUALL
		var at: float = beat.time_s + (extra if not skys and beat.time_s >= rolled_reef - Crossing.EPSILON_S else 0.0)
		beats.append(CrossingBeat.create(at, beat.kind, beat.lane, beat.extra))
	if estrecho.add_squall and not _has(beats, CrossingBeat.Kind.SQUALL):
		beats = _with_squall(beats, plan.length_s, rolled_reef, tuning, estrecho)
	beats = _with_sharks(beats, plan.length_s * 0.5, rolled_reef, tuning, estrecho, rng)
	# el-canal-68: the fisherman in the last patrol's place, where the last stretch starts.
	if met:
		beats.append(CrossingBeat.create(rolled_reef, CrossingBeat.Kind.FISHERMAN))
		var with_him: Array[RefCounted] = []
		with_him.assign(beats)
		return CrossingPlan.create(plan.length_s + extra, with_him)
	var list: Array[RefCounted] = []
	list.assign(beats)
	var stretched := CrossingPlan.create(plan.length_s + extra, list)
	var placed := CutterPass.placed(stretched, tuning, cutter, rolled_reef + cutter.lead_s)
	# A squall late in the roll can push the last pass back over the fins, whose beats its window
	# clears: the fins are made again outside it.
	var last_pass := CutterPass.beat_of(placed)
	if last_pass == null or last_pass.extra == CrossingBeat.CUTTER_IN_PORT or count_of(placed, CrossingBeat.Kind.SHARK_PASS) >= estrecho.min_shark_passes:
		return placed
	var kept: Array[CrossingBeat] = []
	for item: RefCounted in placed.events:
		kept.append(item as CrossingBeat)
	var busy := Vector2(last_pass.time_s - cutter.lead_s, last_pass.time_s + cutter.window_s() - cutter.lead_s)
	kept = _with_sharks(kept, plan.length_s * 0.5, rolled_reef, tuning, estrecho, rng, busy)
	var refilled: Array[RefCounted] = []
	refilled.assign(kept)
	return CrossingPlan.create(placed.length_s, refilled)


## A copy of `route` riding the Strait's current, for a vessel with less of its own; swimmers' routes
## and routes with as much or more come back as they are (CrossingDrift.with_current, which the Gulf
## Stream on mid and far crossings shares). la-farera: under Caridad's beam (`lit`) the current it
## rides, the Strait's or its own (the sail's, the Gulf Stream's: lo-que-dice-la-mar), is
## `beam_current_factor` of it, in a copy; a route with no current has nothing to ease.
static func strait_route(route: RouteData, estrecho: EstrechoTuning = null, lit: bool = false) -> RouteData:
	if estrecho == null:
		estrecho = EstrechoTuning.standard()
	var dark: RouteData = CrossingDrift.with_current(route, maxf(estrecho.current_tiles_per_s, 0.0))
	if not lit or dark == null or dark.current_tiles_per_s <= 0.0:
		return dark
	var eased := dark.duplicate() as RouteData
	eased.current_tiles_per_s = dark.current_tiles_per_s * clampf(estrecho.beam_current_factor, 0.0, 1.0)
	return eased


## el-canal-68: the fisherman's beat in `plan`, or null.
static func fisherman_of(plan: CrossingPlan) -> CrossingBeat:
	if plan == null:
		return null
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		if beat != null and beat.kind == CrossingBeat.Kind.FISHERMAN:
			return beat
	return null


## How many beats of `kind` `plan` holds.
static func count_of(plan: CrossingPlan, kind: CrossingBeat.Kind) -> int:
	var count: int = 0
	if plan != null:
		for item: RefCounted in plan.events:
			if (item as CrossingBeat).kind == kind:
				count += 1
	return count


static func _has(beats: Array[CrossingBeat], kind: CrossingBeat.Kind) -> bool:
	for beat: CrossingBeat in beats:
		if beat.kind == kind:
			return true
	return false


# The squall's warning and hit, its blow (and the gap before it) cleared of every other beat.
static func _with_squall(beats: Array[CrossingBeat], length_s: float, rolled_reef: float, tuning: CrossingTuning, estrecho: EstrechoTuning) -> Array[CrossingBeat]:
	var lead: float = DEFAULT_SQUALL_LEAD_S
	var squall: WeatherData = null
	if GameState.content != null:
		squall = GameState.content.get_entry(WorldSky.WEATHER_TYPE, SQUALL_ID) as WeatherData
	if squall != null:
		lead = squall.warning_lead_s
	var earliest: float = lead
	var latest: float = rolled_reef - tuning.squall_blow_s - tuning.min_gap_s
	if latest < earliest:
		return beats
	var hit: float = clampf(length_s * estrecho.squall_share, earliest, latest)
	var kept: Array[CrossingBeat] = []
	for beat: CrossingBeat in beats:
		if beat.time_s > hit - tuning.min_gap_s and beat.time_s < hit + tuning.squall_blow_s:
			continue
		kept.append(beat)
	kept.append(CrossingBeat.create(hit - lead, CrossingBeat.Kind.SQUALL_WARN))
	kept.append(CrossingBeat.create(hit, CrossingBeat.Kind.SQUALL))
	return kept


# Flotsam (else debris, else any other lane hazard) beats nearest `middle_s` before the reef line
# become shark passes until the plan holds `min_shark_passes`; a plan with none of them left gets new
# passes at the free times nearest `middle_s` (clear of the squall's blow and `min_gap_s` from every
# beat). Nothing in `busy` (from x to y, the cutter's window) is touched. Sides come from `rng`.
static func _with_sharks(beats: Array[CrossingBeat], middle_s: float, rolled_reef: float, tuning: CrossingTuning, estrecho: EstrechoTuning, rng: RandomNumberGenerator, busy: Vector2 = Vector2(-1.0, -1.0)) -> Array[CrossingBeat]:
	var sharks: int = 0
	for beat: CrossingBeat in beats:
		if beat.kind == CrossingBeat.Kind.SHARK_PASS:
			sharks += 1
	var bottle: int = tuning.flotsam_items.find(BottleTuning.PIECE_ID)
	var passes: Array = [[CrossingBeat.Kind.FLOTSAM], [CrossingBeat.Kind.DEBRIS], [CrossingBeat.Kind.ROCK, CrossingBeat.Kind.SWELL]]
	for kinds: Array in passes:
		while sharks < estrecho.min_shark_passes:
			var best: int = -1
			for index: int in beats.size():
				var beat := beats[index]
				if not kinds.has(beat.kind) or beat.time_s >= rolled_reef - Crossing.EPSILON_S or beat.time_s < tuning.shark_lead_s:
					continue
				if beat.kind == CrossingBeat.Kind.FLOTSAM and (beat.extra == bottle or EncounterTuning.of(tuning, tuning.flotsam_piece(beat.extra)) != null):
					continue
				if _in(beat.time_s, busy):
					continue
				if best < 0 or absf(beat.time_s - middle_s) < absf(beats[best].time_s - middle_s):
					best = index
			if best < 0:
				break
			beats[best] = CrossingBeat.create(beats[best].time_s, CrossingBeat.Kind.SHARK_PASS, 0, rng.randi_range(CrossingBeat.Side.WEST, CrossingBeat.Side.EAST))
			sharks += 1
	while sharks < estrecho.min_shark_passes:
		var at: float = _free_time(beats, middle_s, rolled_reef, tuning, busy)
		if at < 0.0:
			break
		beats.append(CrossingBeat.create(at, CrossingBeat.Kind.SHARK_PASS, 0, rng.randi_range(CrossingBeat.Side.WEST, CrossingBeat.Side.EAST)))
		sharks += 1
	return beats


static func _in(at: float, busy: Vector2) -> bool:
	return busy.y > busy.x and at >= busy.x - Crossing.EPSILON_S and at < busy.y + Crossing.EPSILON_S


# The time nearest `middle_s` in [shark_lead_s, rolled_reef) that is `min_gap_s` from every beat and
# outside the squall's blow and `busy`, or −1 when none is.
static func _free_time(beats: Array[CrossingBeat], middle_s: float, rolled_reef: float, tuning: CrossingTuning, busy: Vector2 = Vector2(-1.0, -1.0)) -> float:
	var gap: float = maxf(tuning.min_gap_s, 0.5)
	var best: float = -1.0
	var at: float = maxf(tuning.shark_lead_s, 0.0)
	while at < rolled_reef - gap:
		var free: bool = not _in(at, busy)
		for beat: CrossingBeat in beats:
			if absf(beat.time_s - at) < gap - Crossing.EPSILON_S:
				free = false
				break
			if beat.kind == CrossingBeat.Kind.SQUALL and at >= beat.time_s - Crossing.EPSILON_S and at < beat.time_s + tuning.squall_blow_s + gap:
				free = false
				break
		if free and (best < 0.0 or absf(at - middle_s) < absf(best - middle_s)):
			best = at
		at += 0.5
	return best
