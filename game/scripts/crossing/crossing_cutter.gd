class_name CrossingCutter
extends RefCounted
## el-guardacostas (crossing "The cutter's sweep", "The cutter's chase and ram"): the cutter's pass
## over a crossing whose plan holds a cutter beat (CutterPass). It is warned when the crossing starts
## and shows `lead_s` before its sweep, on the side its beat names. For `sweep_s` its beam swings
## from that side to just past the vessel's line and back; the vessel is spotted once it has been lit
## for `spot_s` while it shows (a rider aboard, untied and out of the water: one tied down lies flat,
## a swimmer is only a head in the dark). A spotted vessel is chased for `chase_s`, the beam locked
## on it, and then rammed unless it is on the dark side, past the beam's reach, or in fog: a ram captures every
## living rider and ends the crossing caught (Crossing.catch_all), and the capture rules do the rest.
## Lanes are tiles across the sea frame, as the beats' lanes are (east +); `u` lanes are measured
## toward the cutter's side. The host owns the state; clients hold what it sent in the play state
## ("cutter") and work the beam out from the beat and the crossing clock.

enum Phase {
	## No cutter on this crossing.
	NONE,
	## A cutter that stayed in port (a squall).
	IN_PORT,
	## Not here yet.
	AWAY,
	## Its light and loudhailer before the sweep.
	CALLED,
	SWEEP,
	CHASE,
	## The sweep ended with nobody seen.
	PASSED,
	## The chase lost the vessel in the dark.
	LOST,
	## The ram: everyone was taken.
	CAUGHT,
}

enum Outcome {
	NONE,
	PASSED,
	LOST,
	CAUGHT,
}

var tuning: CutterTuning = CutterTuning.standard()
## Seconds the vessel has been lit while it showed.
var lit_s: float = 0.0
## The crossing time the vessel was spotted, or −1.
var spotted_at_s: float = -1.0
var outcome: Outcome = Outcome.NONE
## The crossing time the outcome came, or −1.
var outcome_at_s: float = -1.0
# a-su-hora: the crossing's time when fog last hid them from a cutter called out, -1.0 before.
var _blind_s: float = -1.0


## The plan's cutter beat, or null. la-avioneta: the numbers and lines follow whose cutter it is, on
## every peer, from the plan alone.
func beat(crossing: Crossing) -> CrossingBeat:
	var at := CutterPass.beat_of(crossing.plan) if crossing != null else null
	if at != null and at.is_american() != tuning.american:
		tuning = CutterTuning.of_beat(at)
	return at


## Where the pass is now, as this peer has it.
func phase(crossing: Crossing) -> Phase:
	var at := beat(crossing)
	if at == null:
		return Phase.NONE
	if at.cutter_side() == CrossingBeat.CUTTER_IN_PORT:
		return Phase.IN_PORT
	match outcome:
		Outcome.PASSED:
			return Phase.PASSED
		Outcome.LOST:
			return Phase.LOST
		Outcome.CAUGHT:
			return Phase.CAUGHT
	if spotted_at_s >= 0.0:
		return Phase.CHASE
	var now: float = crossing.elapsed_s
	if now < at.time_s - tuning.lead_s - Crossing.EPSILON_S:
		return Phase.AWAY
	if now < at.time_s - Crossing.EPSILON_S:
		return Phase.CALLED
	if now < at.time_s + tuning.sweep_s - Crossing.EPSILON_S:
		return Phase.SWEEP
	return Phase.PASSED


## +1 when the cutter is on the east side, −1 on the west.
func side_sign(crossing: Crossing) -> float:
	var at := beat(crossing)
	return 1.0 if at != null and at.cutter_side() == CrossingBeat.Side.EAST else -1.0


## The vessel's centre lane now (the sea frame).
static func vessel_lane(crossing: Crossing) -> float:
	return crossing.steer.position + crossing.vessel_span_tiles().y


## la-neblina: whether the weather takes the cutter's sight now. Every peer reads it from the one sky.
static func fogged() -> bool:
	return not CrossingPlan.sight_works(WeatherManager.sky)


## The beam's centre lane now, or NAN while it does not shine (before the sweep, after the pass, in
## fog).
## In the sweep it swings from the near end to the far end and back, a triangle wave of the period;
## in the chase it holds the vessel, as far as it reaches.
func beam_lane(crossing: Crossing) -> float:
	var at := beat(crossing)
	var sign_value: float = side_sign(crossing)
	# la-neblina: no beam gets through the fog.
	if fogged():
		return NAN
	match phase(crossing):
		Phase.SWEEP:
			var period: float = maxf(tuning.sweep_period_s, 0.001)
			var share: float = fposmod(crossing.elapsed_s - at.time_s, period) / period
			var swing: float = share * 2.0 if share < 0.5 else 2.0 - share * 2.0
			return sign_value * lerpf(tuning.beam_near_lane, tuning.beam_far_lane, swing)
		Phase.CHASE:
			var u: float = clampf(sign_value * vessel_lane(crossing), tuning.beam_far_lane, tuning.beam_near_lane)
			return sign_value * u
	return NAN


## Whether the beam is on the vessel now.
func is_lit(crossing: Crossing) -> bool:
	var lane: float = beam_lane(crossing)
	var span: Vector2 = crossing.vessel_span_tiles()
	if is_nan(lane) or span.x <= 0.0:
		return false
	return absf(lane - vessel_lane(crossing)) < tuning.beam_half_tiles + span.x - Crossing.EPSILON_S


## Whether the vessel shows to a beam: it floats and a living rider aboard is untied and out of the
## water.
static func shows(crossing: Crossing) -> bool:
	if crossing.vessel_span_tiles().x <= 0.0:
		return false
	for peer: int in crossing.peers():
		var body := crossing.body_of(peer)
		if body == null or body.meters.dead or crossing.rider_state(peer) != Crossing.Rider.ABOARD:
			continue
		if crossing.vessel_of(peer).intact():
			return true
	return false


## Whether the vessel is wholly on the dark side, past the beam's reach.
func in_dark(crossing: Crossing) -> bool:
	var u: float = side_sign(crossing) * vessel_lane(crossing)
	return u + crossing.vessel_span_tiles().x <= tuning.beam_far_lane - tuning.beam_half_tiles + Crossing.EPSILON_S


## The lane the vessel's centre must reach (or pass) to be in the dark, in the sea frame.
func dark_lane(crossing: Crossing) -> float:
	var u: float = tuning.beam_far_lane - tuning.beam_half_tiles - crossing.vessel_span_tiles().x
	return side_sign(crossing) * u


## Host: one step of the pass.
func step(crossing: Crossing, delta: float) -> void:
	var at := beat(crossing)
	if at == null or at.cutter_side() == CrossingBeat.CUTTER_IN_PORT or outcome != Outcome.NONE:
		return
	var now: float = crossing.elapsed_s
	if spotted_at_s >= 0.0:
		if now >= spotted_at_s + tuning.chase_s - Crossing.EPSILON_S:
			if in_dark(crossing) or fogged():
				_end(crossing, Outcome.LOST)
			else:
				_end(crossing, Outcome.CAUGHT)
				crossing.catch_all()
		return
	if now < at.time_s - Crossing.EPSILON_S:
		return
	if now >= at.time_s + tuning.sweep_s - Crossing.EPSILON_S:
		_end(crossing, Outcome.PASSED)
		return
	if is_lit(crossing) and shows(crossing):
		lit_s += delta
		# Only the spot goes out at once; the lit seconds ride the next resync.
		if lit_s >= tuning.spot_s - Crossing.EPSILON_S:
			spotted_at_s = now
			crossing.touch()


func _end(crossing: Crossing, how: Outcome) -> void:
	outcome = how
	outcome_at_s = crossing.elapsed_s
	crossing.touch()


## The play state's "cutter": [lit seconds, spotted at, outcome, outcome at].
func to_array() -> Array:
	return [lit_s, spotted_at_s, int(outcome), outcome_at_s]


## Clients: the host's state; malformed data changes nothing.
func read(data: Variant) -> void:
	if not data is Array or (data as Array).size() != 4:
		return
	var raw: Array = data
	for index: int in [0, 1, 3]:
		if not (raw[index] is float or raw[index] is int) or not is_finite(float(raw[index])):
			return
	if not raw[2] is int or raw[2] < 0 or raw[2] >= Outcome.size():
		return
	lit_s = maxf(float(raw[0]), 0.0)
	spotted_at_s = float(raw[1])
	outcome = raw[2] as Outcome
	outcome_at_s = float(raw[3])


## el-aviso-primero: the warning a crossing opens with, `clock_s` into its opening, while the cutter is
## still away; "" after it, and on the final crossing, whose own pages name the last pass (el-estrecho).
## lo-que-dice-la-mar: `peer` reads it in words for what they ride (CrossingCalls).
func opening_line(crossing: Crossing, clock_s: float, locale: String, peer: int = 0) -> String:
	if crossing.in_strait or phase(crossing) != Phase.AWAY or clock_s >= tuning.line_s * 2.0:
		return ""
	# al-caido-lo-suyo: how to keep out of its light asks for hands, so whoever is down is spared it. segunda-lectura:
	# and nothing else: that the plane called them in, or that the fog blinds it, is news to them too.
	if CrossingCalls.cutter_warning_asks(tuning) and CrossingCalls.is_down(crossing, peer):
		return ""
	var words: PackedStringArray = CrossingCalls.cutter_warning(crossing, peer, tuning)
	return _way(crossing, "warn_start", words, locale) if words == tuning.warn_start else CrossingText.pick(words, locale)


# a-su-hora: when the riders call the cutter out: as it shows, and again as fog that hid them clears over it, for then
# they were told that it sees nothing.
func _call_from_s(crossing: Crossing) -> float:
	var from_s: float = beat(crossing).time_s - tuning.lead_s
	if fogged():
		_blind_s = crossing.elapsed_s
		return from_s
	return maxf(from_s, _blind_s)


## el-aviso-primero: when the riders last called the cutter out: its light on one side, or that it has
## seen them; -1.0 while neither is so.
func called_at_s(crossing: Crossing) -> float:
	match phase(crossing):
		Phase.CALLED, Phase.SWEEP:
			return _call_from_s(crossing)
		Phase.CHASE:
			return spotted_at_s
	return -1.0


## al-pasar-la-ola: that the weather keeps it in port, in this crossing's way of saying it.
func in_port_line(crossing: Crossing, locale: String) -> String:
	return _way(crossing, "in_port", tuning.in_port, locale)


## The line rider `peer` reads now in `locale`, or "" (`peer` 0: whoever stands aboard).
## atencion-atencion: the loudhailer's words and how the pass ends are, of their ways, the ones this peer's
## player never read or read longest ago, chosen as each first shows.
func line_for(crossing: Crossing, locale: String, peer: int = 0) -> String:
	var at := beat(crossing)
	if at == null:
		return ""
	var now: float = crossing.elapsed_s
	var hold: float = tuning.line_s
	if at.cutter_side() == CrossingBeat.CUTTER_IN_PORT:
		return in_port_line(crossing, locale) if now >= at.time_s - Crossing.EPSILON_S and now < at.time_s + hold * 2.0 else ""
	match phase(crossing):
		Phase.AWAY:
			# un-texto-a-la-vez: the warning as they put to sea is the HUD's, with its own clock (CrossingHud._opening_line).
			return ""
		Phase.CALLED, Phase.SWEEP:
			var called_at: float = _call_from_s(crossing)
			if now < called_at + hold:
				return CrossingText.pick(CrossingCalls.cutter_called(crossing, peer, tuning, at.cutter_side() == CrossingBeat.Side.EAST), locale)
			return _hail(crossing, locale, floori((now - called_at - hold) / maxf(hold, 0.1)))
		Phase.CHASE:
			if now < spotted_at_s + hold:
				return CrossingText.pick(CrossingCalls.cutter_spotted(crossing, peer, tuning), locale)
			return aloud(_way(crossing, "chase_hail", tuning.chase_hail, locale), locale)
		Phase.PASSED, Phase.LOST, Phase.CAUGHT:
			var since: float = outcome_at_s if outcome_at_s >= 0.0 else at.time_s + tuning.sweep_s
			if now >= since + hold * 2.0:
				return ""
			if outcome == Outcome.LOST:
				return _way(crossing, "lost", tuning.lost, locale)
			if outcome == Outcome.CAUGHT:
				return aloud(_way(crossing, "caught", tuning.caught, locale), locale)
			return _way(crossing, "passed", tuning.passed, locale)
	return ""


## la-ultima-lectura: `words` as the row shows what comes out of a cutter's loudhailer, in `locale`'s quotation marks:
## the riders' own words share that row, so whose they are has to show. "" stays "".
static func aloud(words: String, locale: String) -> String:
	return "" if words.is_empty() else Habla.both("«%s»", "\"%s\"", locale) % words


# habla-claro: the loudhailer's hail number `turn` of a pass. The first is always the plain one, which says who
# they are; after it this peer's player reads the others by turns.
func _hail(crossing: Crossing, locale: String, turn: int) -> String:
	if turn <= 0 or tuning.loudhailer.size() <= 2:
		return aloud(LineWays.way(tuning.loudhailer, 0, locale), locale)
	return aloud(_way(crossing, "hail", tuning.loudhailer.slice(2), locale, turn - 1), locale)


# atencion-atencion: the way of `pairs` this peer shows for `line` (its number `from`, for the loudhailer's
# turns) on this crossing.
func _way(crossing: Crossing, line: String, pairs: PackedStringArray, locale: String, from: int = 0) -> String:
	return crossing.words.line(crossing.session(), "%s_%s" % ["guardacostas_us" if tuning.american else "guardacostas", line], pairs, locale, from)
