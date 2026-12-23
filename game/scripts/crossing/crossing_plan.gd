class_name CrossingPlan
extends RefCounted
## The ordered events of one crossing, rolled once on the host (crossing "Threat plan"). Clients
## receive it and never roll it. `events` is typed with the base class (a typed array of a
## class_name type that uses itself leaks at exit).
## The roll is the crossing's director (crossing "Crossing pacing", "The squall's blow in the plan";
## design.md D8): beats spread through the crossing so a rider always has something to decide, a
## squall's blow kept clear, and the reef line last.

var length_s: float = 0.0
var events: Array[RefCounted] = []
## pesca-de-arrastre (crossing "Blood in the water"): how many beats at the end of `events` the host
## added while the crossing ran. They keep their place after the sorted ones on every peer, so the
## indexes the wire names (fins, shooed passes, taken flotsam) never move.
var appended: int = 0
## Host (la-jefa-avisa): the tiger's pass TigerPass added to this plan, or null. Not sent: the
## crossing sends its index in the play state ("boss").
var boss_beat: RefCounted = null


static func create(length: float, list: Array[RefCounted] = []) -> CrossingPlan:
	var plan := CrossingPlan.new()
	plan.length_s = length
	plan.events = list
	plan._sort()
	return plan


## Rolls the plan for `route` in `band` under `sky` for `riders` riders. A squall warned or running
## on entering follows the riders; otherwise a crossing long enough to hold the warning rolls its
## own. The shark pass comes by the band's chance; the other beats are paced (design.md D8).
## la-travesia "The ramp": `stage` (Journey.stage of the island left) makes it longer and shifts the
## beat weights and the shark chance; `final` (the crossing that lands the party) runs the longest.
## Stage 0 rolls exactly as before, with the same draws. `left` (the journey's place of the island left, 1 the
## sandbar) says who may be met on the way (EncounterTuning.from_island).
## la-misma-mar: `rng` gives one number and each part (the length, the squall, the sharks, the beats, what is
## added to them) has its own dice from it (SeaDice.part), so a squall already in the sky or a bigger party
## changes that part and not the whole sea.
static func roll(route: RouteData, band: DataEnums.DistanceBand, sky: WorldSky, rng: RandomNumberGenerator, tuning: CrossingTuning, riders: int = 1, stage: int = 0, final: bool = false, left: int = 1) -> CrossingPlan:
	var plan := CrossingPlan.new()
	var base: int = rng.randi()
	plan.length_s = tuning.length_at(SeaDice.part(base, &"length").randf_range(route.duration_s.x, route.duration_s.y), stage, final, route.duration_s.y)
	var weather := sky.weather
	if weather.pending != null and weather.pending.id == &"squall":
		plan._add(weather.pending_in_s, CrossingBeat.Kind.SQUALL)
	elif weather.current != null and weather.current.id == &"squall" and weather.current_left_s > 0.0:
		plan._add(tuning.running_squall_grace_s, CrossingBeat.Kind.SQUALL)
	elif weather.pending == null:
		plan._roll_own_squall(route, sky, SeaDice.part(base, &"squall"), tuning)
	var shark_chance: float = tuning.shark_chance_at(band, stage) * route.shark_multiplier * route.threat_multiplier
	var has_shark: bool = SeaDice.part(base, &"sharks").randf() < shark_chance
	# la-neblina: a shark that cannot see goes by smell, so none finds a vessel launched in fog by
	# chance; the rest of the plan rolls as it would have.
	if not sight_works(sky):
		has_shark = false
	plan._pace(route, band, SeaDice.part(base, &"beats"), tuning, maxi(riders, 1), has_shark, stage)
	plan._sort()
	plan._roll_extras(route, SeaDice.part(base, &"extras"), tuning, stage, left)
	plan._sort()
	return plan


## la-neblina: whether sight works under `sky`'s weather now (fog takes it from every creature); a sky
## with no weather leaves it working.
static func sight_works(sky: WorldSky) -> bool:
	var weather: WeatherData = sky.weather.current if sky != null and sky.weather != null else null
	return weather == null or SightCone.sight_works(weather.disabled_senses)


## Host, before the plan is sent (el-fardo): adds one flotsam beat of `piece` (an index of the
## crossing tuning's table) in the middle of an open gap, the extras' rule (`_open_slots`: the pacing's
## minimum gap on both sides, outside the calm start and `lead_s`, a squall's blow and the reef line),
## on a flotsam lane either side, the gap and the lane both from `dice`. Returns the beat, or null and
## nothing added when no gap is open, or once late beats were added (the plan was sent).
func add_adrift(piece: int, tuning: CrossingTuning, lead_s: float, dice: RandomNumberGenerator) -> CrossingBeat:
	var slots: Array[float] = _open_slots(tuning, lead_s)
	if slots.is_empty() or appended > 0:
		return null
	var at: float = slots[dice.randi_range(0, slots.size() - 1)]
	var sign_value: int = 1 if dice.randf() < 0.5 else -1
	var beat: CrossingBeat = _add(at, CrossingBeat.Kind.FLOTSAM, sign_value * dice.randi_range(tuning.flotsam_lanes.x, tuning.flotsam_lanes.y), piece)
	_sort()
	return beat


## Host: adds `beat` after every other beat, whatever its time, and returns its index (a shark the
## blood of a landed fish drew). The sorted beats before it keep their indexes.
func append_late(beat: CrossingBeat) -> int:
	events.append(beat)
	appended += 1
	return events.size() - 1


## The beats added late, in the order they were added, as plain values (the play state's "late").
func late_array() -> Array:
	var list: Array = []
	for index: int in range(events.size() - appended, events.size()):
		list.append((events[index] as CrossingBeat).to_array())
	return list


## Clients: the host's late beats. The ones this plan does not have yet are added; a malformed
## list, or one that is not shark passes, changes nothing. True when a beat was added.
func read_late(data: Variant, max_late: int) -> bool:
	if not data is Array or (data as Array).size() > max_late or (data as Array).size() <= appended:
		return false
	var list: Array = data
	var fresh: Array[CrossingBeat] = []
	for index: int in range(appended, list.size()):
		var beat := CrossingBeat.from_array(list[index], 0)
		if beat == null or beat.kind != CrossingBeat.Kind.SHARK_PASS or beat.time_s < 0.0 or beat.time_s > length_s:
			return false
		fresh.append(beat)
	for beat: CrossingBeat in fresh:
		append_late(beat)
	return true


## The first flotsam beat whose piece is `piece` (an index of the crossing tuning's table), or −1.
func find_piece(piece: int) -> int:
	for index: int in events.size():
		var beat := events[index] as CrossingBeat
		if beat.kind == CrossingBeat.Kind.FLOTSAM and beat.extra == piece:
			return index
	return -1


## Host, before the plan is sent: the plan without its flotsam beats of `piece` (a bottle on a run
## that already found one).
func without_piece(piece: int) -> CrossingPlan:
	var kept: Array[RefCounted] = []
	for item: RefCounted in events:
		var beat := item as CrossingBeat
		if beat.kind != CrossingBeat.Kind.FLOTSAM or beat.extra != piece:
			kept.append(beat)
	return CrossingPlan.create(length_s, kept)


## The time of the plan's squall hit, or −1 with none.
func squall_hit_s() -> float:
	for item: RefCounted in events:
		var event := item as CrossingBeat
		if event.kind == CrossingBeat.Kind.SQUALL:
			return event.time_s
	return -1.0


## Events with from_s < time <= to_s, in time order.
func due(from_s: float, to_s: float) -> Array[RefCounted]:
	var list: Array[RefCounted] = []
	for item: RefCounted in events:
		var event := item as CrossingBeat
		if event.time_s > from_s and event.time_s <= to_s:
			list.append(event)
	return list


## The index of `beat` in `events`, or −1: how a beat is named on the wire (taken flotsam, shooed passes).
func index_of(beat: CrossingBeat) -> int:
	return events.find(beat)


## The beat at `index`, or null.
func beat_at(index: int) -> CrossingBeat:
	return events[index] as CrossingBeat if index >= 0 and index < events.size() else null


## [length, beats], or [length, beats, appended] once the host has added late beats.
func to_array() -> Array:
	var list: Array = []
	for item: RefCounted in events:
		list.append((item as CrossingBeat).to_array())
	if appended > 0:
		return [length_s, list, appended]
	return [length_s, list]


## Null for malformed data (a client never trusts what arrives). Flotsam indexes are checked
## against `pieces` (the crossing tuning's table by default).
static func from_array(data: Variant, pieces: int = -1) -> CrossingPlan:
	if not data is Array or ((data as Array).size() != 2 and (data as Array).size() != 3):
		return null
	var pair: Array = data
	if not (pair[0] is float or pair[0] is int) or not pair[1] is Array or not is_finite(float(pair[0])):
		return null
	var late: int = 0
	if pair.size() == 3:
		if not pair[2] is int or pair[2] < 0 or pair[2] > (pair[1] as Array).size():
			return null
		late = pair[2]
	if pieces < 0:
		pieces = CrossingTuning.standard().flotsam_items.size()
	var plan := CrossingPlan.new()
	plan.length_s = float(pair[0])
	for raw: Variant in pair[1]:
		var event := CrossingBeat.from_array(raw, pieces)
		if event == null:
			return null
		plan.events.append(event)
	plan.appended = late
	plan._sort()
	return plan


func _add(time_s: float, kind: CrossingBeat.Kind, lane: int = 0, extra: int = 0) -> CrossingBeat:
	var beat := CrossingBeat.create(time_s, kind, lane, extra)
	events.append(beat)
	return beat


func _roll_own_squall(route: RouteData, sky: WorldSky, rng: RandomNumberGenerator, tuning: CrossingTuning) -> void:
	var squall := GameState.content.get_entry(WorldSky.WEATHER_TYPE, &"squall") as WeatherData
	if squall == null:
		return
	var latest_warn: float = length_s - squall.warning_lead_s - tuning.event_margin_s
	if latest_warn < 0.0:
		return
	var states: Array[WeatherData] = []
	for id: StringName in GameState.content.list_ids(WorldSky.WEATHER_TYPE):
		states.append(GameState.content.get_entry(WorldSky.WEATHER_TYPE, id) as WeatherData)
	var chance: float = WeatherCycle.chance_of(states, &"squall", sky.clock.phase()) * route.threat_multiplier
	if rng.randf() >= chance:
		return
	var warn_at: float = rng.randf_range(0.0, latest_warn)
	_add(warn_at, CrossingBeat.Kind.SQUALL_WARN)
	_add(warn_at + squall.warning_lead_s, CrossingBeat.Kind.SQUALL)


# The paced beats (design.md D8): times spread evenly from the first beat to the reef line with a
# little jitter, the squall's blow cleared and a hazard put before its hit, gaps repaired to the
# limits, then a kind and a lane for each.
func _pace(route: RouteData, band: DataEnums.DistanceBand, rng: RandomNumberGenerator, tuning: CrossingTuning, riders: int, has_shark: bool, stage: int = 0) -> void:
	var factor: float = pow(tuning.rider_gap_factor, riders - 1)
	var max_gap: float = tuning.max_gap_s * factor
	var target: float = tuning.target_gap_s * factor
	var jitter: float = tuning.gap_jitter_s * factor * 0.5
	var reef_at: float = length_s - tuning.reef_before_end_s
	var first: float = tuning.calm_start_s + rng.randf() * tuning.first_beat_spread_s
	var times: Array[float] = []
	if reef_at - first >= tuning.min_gap_s:
		var gaps: int = ceili((reef_at - first) / target)
		var step: float = (reef_at - first) / gaps
		for index: int in gaps:
			var shift: float = 0.0 if index == 0 else rng.randf_range(-jitter, jitter)
			times.append(first + index * step + shift)
	# A squall that hits behind the reef line paces nothing: the reef's own rocks are the hazard before it, and one more
	# came on top of them.
	var hit: float = squall_hit_s()
	if hit > reef_at:
		hit = -1.0
	var blow_end: float = hit + tuning.squall_blow_s if hit >= 0.0 else -1.0
	var pre_squall: float = -1.0
	if hit >= 0.0:
		var kept: Array[float] = []
		for at: float in times:
			if at <= hit - tuning.min_gap_s or at >= blow_end:
				kept.append(at)
		times = kept
		if hit >= tuning.pre_squall_min_hit_s:
			var inside: Array[float] = []
			for at: float in times:
				if at >= hit - tuning.pre_squall_window_s and at <= hit - tuning.min_gap_s:
					inside.append(at)
			if inside.is_empty():
				pre_squall = maxf(hit - rng.randf_range(tuning.pre_squall_s.x, tuning.pre_squall_s.y), tuning.calm_start_s)
				var spaced: Array[float] = []
				for at: float in times:
					if absf(at - pre_squall) >= tuning.min_gap_s:
						spaced.append(at)
				times = spaced
				times.append(pre_squall)
			else:
				pre_squall = inside[rng.randi_range(0, inside.size() - 1)]
	times = _repaired(times, tuning, max_gap, hit, blow_end, reef_at, pre_squall)
	var shark_index: int = -1
	if has_shark and not times.is_empty():
		var candidates: Array[int] = []
		for index: int in times.size():
			if times[index] != pre_squall:
				candidates.append(index)
		if not candidates.is_empty():
			shark_index = candidates[rng.randi_range(0, candidates.size() - 1)]
	for index: int in times.size():
		var at: float = times[index]
		if index == shark_index:
			_add(at, CrossingBeat.Kind.SHARK_PASS, 0, rng.randi_range(0, 1))
			continue
		var kind: CrossingBeat.Kind = _rolled_kind(route, band, rng, tuning, at == pre_squall, stage)
		if kind == CrossingBeat.Kind.FLOTSAM:
			var sign_value: int = 1 if rng.randf() < 0.5 else -1
			_add(at, kind, sign_value * rng.randi_range(tuning.flotsam_lanes.x, tuning.flotsam_lanes.y), _rolled_piece(rng, tuning))
		else:
			_add(at, kind, rng.randi_range(-tuning.hazard_lane_max, tuning.hazard_lane_max))
	if reef_at > 0.0:
		var gap_lane: int = rng.randi_range(-tuning.reef_gap_lane_max, tuning.reef_gap_lane_max)
		_add(reef_at, CrossingBeat.Kind.ROCK, gap_lane - tuning.reef_half_gap_tiles)
		_add(reef_at, CrossingBeat.Kind.ROCK, gap_lane + tuning.reef_half_gap_tiles)


# Sorted times with every gap between neighbours at most `max_gap` (a gap is split at its middle)
# and every gap at least the minimum (a rolled time goes, never the pre-squall hazard). The squall
# hit and the reef line are fixed points that count; the gap across the blow is exempt, but the
# first time after it comes within `max_gap` of its end.
static func _repaired(times: Array[float], tuning: CrossingTuning, max_gap: float, hit: float, blow_end: float, reef_at: float, pre_squall: float) -> Array[float]:
	const EPS: float = 0.0001
	var rolled: Array[float] = times.duplicate()
	for pass_index: int in 64:
		rolled.sort()
		var marks: Array[float] = rolled.duplicate()
		if hit >= 0.0:
			marks.append(hit)
		marks.append(reef_at)
		marks.sort()
		var changed: bool = false
		for index: int in range(1, marks.size()):
			var before: float = marks[index - 1]
			var after: float = marks[index]
			if after - before < tuning.min_gap_s - EPS:
				var victim: float = -1.0
				if rolled.has(after) and after != pre_squall:
					victim = after
				elif rolled.has(before) and before != pre_squall:
					victim = before
				if victim >= 0.0:
					rolled.erase(victim)
					changed = true
					break
				continue
			if hit >= 0.0 and before >= hit - EPS and before < blow_end:
				if after > blow_end + max_gap + EPS:
					rolled.append(blow_end + max_gap * 0.5)
					changed = true
					break
				continue
			if after - before > max_gap + EPS:
				rolled.append((before + after) * 0.5)
				changed = true
				break
		if not changed:
			break
	rolled.sort()
	return rolled


static func _rolled_kind(route: RouteData, band: DataEnums.DistanceBand, rng: RandomNumberGenerator, tuning: CrossingTuning, hazard_only: bool, stage: int = 0) -> CrossingBeat.Kind:
	var rock: float = tuning.beat_weight(CrossingBeat.Kind.ROCK, band, stage) * route.threat_multiplier
	var debris: float = tuning.beat_weight(CrossingBeat.Kind.DEBRIS, band, stage) * route.threat_multiplier
	var flotsam: float = 0.0 if hazard_only else tuning.beat_weight(CrossingBeat.Kind.FLOTSAM, band, stage)
	var total: float = rock + debris + flotsam
	if total <= 0.0:
		return CrossingBeat.Kind.ROCK if hazard_only else CrossingBeat.Kind.FLOTSAM
	var pick: float = rng.randf() * total
	if pick < rock:
		return CrossingBeat.Kind.ROCK
	if pick < rock + debris:
		return CrossingBeat.Kind.DEBRIS
	return CrossingBeat.Kind.FLOTSAM


static func _rolled_piece(rng: RandomNumberGenerator, tuning: CrossingTuning) -> int:
	var total: float = 0.0
	for weight: float in tuning.flotsam_weights:
		total += weight
	var pick: float = rng.randf() * total
	for index: int in tuning.flotsam_weights.size():
		pick -= tuning.flotsam_weights[index]
		if pick < 0.0:
			return index
	# Reached only by rounding.
	return last_dealt(tuning)


## The paced roll's fallback (reached only by rounding): the last row of the flotsam table with a
## weight above 0 (el-fardo: the table's last row, the bale, has weight 0 and is never dealt); the
## last row when none has.
static func last_dealt(tuning: CrossingTuning) -> int:
	for index: int in range(tuning.flotsam_weights.size() - 1, -1, -1):
		if tuning.flotsam_weights[index] > 0.0:
			return index
	return maxi(tuning.flotsam_weights.size() - 1, 0)


# By time, then kind, lane and extra, so beats at the same time (the reef line's two rocks) keep
# one order on every peer and their indexes match.
# Beats the host added late keep their place at the end, in the order they were added.
func _sort() -> void:
	var by_time := func(a: RefCounted, b: RefCounted) -> bool: return CrossingPlan._before(a as CrossingBeat, b as CrossingBeat)
	if appended <= 0:
		events.sort_custom(by_time)
		return
	var head: Array[RefCounted] = events.slice(0, events.size() - appended)
	var tail: Array[RefCounted] = events.slice(events.size() - appended)
	head.sort_custom(by_time)
	head.append_array(tail)
	events = head


# golpe-de-mar and botella-al-mar: the beats added once the paced ones stand. A vessel's crossing
# may meet swells (the swell tuning's chance, more with the ramp), rarely a bottle, and from the
# coast cay on the encounters (crossing-encounters), each by its own chance. Each takes
# the middle of a gap between two beats that leaves the pacing's minimum on both sides, outside the
# calm start, a squall's blow and the reef line, so the pacing's limits still hold. Rolled with
# `extra`, a generator of their own: the paced beats' takes no draw.
func _roll_extras(route: RouteData, extra: RandomNumberGenerator, tuning: CrossingTuning, stage: int, left: int) -> void:
	if route == null or route.riders_swim or route.vessel_integrity <= 0:
		return
	var swell := SwellTuning.standard()
	var bottle := BottleTuning.standard()
	var slots: Array[float] = _open_slots(tuning, swell.lead_s)
	var steps: int = maxi(stage, 0)
	for count: int in swell.max_per_crossing:
		if slots.is_empty():
			break
		if extra.randf() >= clampf(swell.chance + swell.stage_chance * steps, 0.0, 1.0):
			continue
		var at: float = slots.pop_at(extra.randi_range(0, slots.size() - 1))
		_add(at, CrossingBeat.Kind.SWELL, 0, extra.randi_range(0, 1))
	var piece: int = tuning.flotsam_items.find(BottleTuning.PIECE_ID)
	if piece >= 0 and not slots.is_empty() and extra.randf() < clampf(bottle.chance + bottle.stage_chance * steps, 0.0, 1.0):
		var at: float = slots.pop_at(extra.randi_range(0, slots.size() - 1))
		var sign_value: int = 1 if extra.randf() < 0.5 else -1
		_add(at, CrossingBeat.Kind.FLOTSAM, sign_value * extra.randi_range(tuning.flotsam_lanes.x, tuning.flotsam_lanes.y), piece)
	# crossing-encounters: rolled after the bottle, so the bottle's draws stay as they were.
	for encounter: EncounterTuning in tuning.encounters:
		var adrift: int = tuning.flotsam_items.find(encounter.piece_id) if encounter != null else -1
		if encounter != null and encounter.own_dice:
			continue
		if adrift < 0 or slots.is_empty() or extra.randf() >= encounter.chance_at(steps, left):
			continue
		var at: float = slots.pop_at(extra.randi_range(0, slots.size() - 1))
		var sign_value: int = 1 if extra.randf() < 0.5 else -1
		_add(at, CrossingBeat.Kind.FLOTSAM, sign_value * extra.randi_range(tuning.flotsam_lanes.x, tuning.flotsam_lanes.y), adrift)
	# la-tromba: a waterspout only comes with a squall, rolled last so every draw above stays as it was.
	var squally: bool = false
	for item: RefCounted in events:
		squally = squally or (item as CrossingBeat).kind == CrossingBeat.Kind.SQUALL
	if squally and not slots.is_empty() and extra.randf() < clampf(tuning.waterspout_chance + tuning.waterspout_stage_chance * steps, 0.0, 1.0):
		var at: float = slots.pop_at(extra.randi_range(0, slots.size() - 1))
		_add(at, CrossingBeat.Kind.ROCK, extra.randi_range(-2, 2), CrossingBeat.WATERSPOUT)
	# el-sargazo: a sargassum mat, rolled after the waterspout for the same reason.
	if not slots.is_empty() and extra.randf() < tuning.sargassum_chance:
		var at: float = slots.pop_at(extra.randi_range(0, slots.size() - 1))
		_add(at, CrossingBeat.Kind.DEBRIS, extra.randi_range(-3, 3), CrossingBeat.SARGASSUM)
	# la-balsa-de-al-lao: the encounters on dice of their own, last, for the same reason.
	for encounter: EncounterTuning in tuning.encounters:
		var piece_at: int = tuning.flotsam_items.find(encounter.piece_id) if encounter != null and encounter.own_dice else -1
		if piece_at < 0 or slots.is_empty():
			continue
		var dice := RandomNumberGenerator.new()
		dice.seed = hash([extra.seed, String(encounter.piece_id)])
		if dice.randf() >= encounter.chance_at(steps, left):
			continue
		var at: float = slots.pop_at(dice.randi_range(0, slots.size() - 1))
		var sign_value: int = 1 if dice.randf() < 0.5 else -1
		var lanes: Vector2i = encounter.lanes if encounter.lanes != Vector2i.ZERO else tuning.flotsam_lanes
		_add(at, CrossingBeat.Kind.FLOTSAM, sign_value * dice.randi_range(lanes.x, lanes.y), piece_at)


# The middles of the gaps a beat may still take: between two neighbours at least twice the minimum
# gap apart, after the calm start and `lead_s`, and not from a squall's warning-side margin to the
# end of its blow.
func _open_slots(tuning: CrossingTuning, lead_s: float) -> Array[float]:
	var marks: Array[float] = []
	for item: RefCounted in events:
		var beat := item as CrossingBeat
		if beat.kind != CrossingBeat.Kind.SQUALL_WARN and not marks.has(beat.time_s):
			marks.append(beat.time_s)
	marks.sort()
	var hit: float = squall_hit_s()
	var slots: Array[float] = []
	for index: int in range(1, marks.size()):
		var before: float = marks[index - 1]
		var after: float = marks[index]
		if after - before < tuning.min_gap_s * 2.0:
			continue
		var at: float = (before + after) * 0.5
		if at < tuning.calm_start_s + lead_s or at > length_s - tuning.reef_before_end_s:
			continue
		if hit >= 0.0 and at > hit - tuning.min_gap_s and at < hit + tuning.squall_blow_s + tuning.min_gap_s:
			continue
		slots.append(at)
	return slots


static func _before(a: CrossingBeat, b: CrossingBeat) -> bool:
	if a.time_s != b.time_s:
		return a.time_s < b.time_s
	if a.kind != b.kind:
		return a.kind < b.kind
	if a.lane != b.lane:
		return a.lane < b.lane
	return a.extra < b.extra
