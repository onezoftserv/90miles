class_name FishermanTow
extends RefCounted
## el-bote-del-68 (crossing "The fisherman's boat"): where the Miami fisherman's boat is on the Strait,
## read from the plan's fisherman beat and the crossing clock, so every peer and a joiner has the same.
## Drawing and sound ask it; it decides nothing. Its tow is in the plan already (EstrechoPass).

enum Phase {
	## No fisherman on this crossing, or not here yet, or gone.
	NONE,
	## He comes across the bow, from the west.
	COMING,
	## His line is on the vessel and he pulls.
	TOWING,
	## He let go and heads east.
	LEAVING,
}


## The phase `now_s` into a crossing whose fisherman beat is at `beat_s`.
static func phase_at(now_s: float, beat_s: float, tuning: EstrechoTuning) -> Phase:
	var since: float = now_s - beat_s
	if since < -tuning.fisherman_lead_s or since >= tuning.fisherman_let_go_s() + tuning.fisherman_leave_s:
		return Phase.NONE
	if since < 0.0:
		return Phase.COMING
	return Phase.TOWING if since < tuning.fisherman_let_go_s() else Phase.LEAVING


static func phase(crossing: Crossing) -> Phase:
	var beat := _beat(crossing)
	return phase_at(crossing.elapsed_s, beat.time_s, EstrechoTuning.standard()) if beat != null else Phase.NONE


## How far across the sea he is: -1 beyond the west edge, 0 at his towing place, +1 beyond the east
## edge; NAN when he is not on the sea.
static func across(crossing: Crossing) -> float:
	var beat := _beat(crossing)
	if beat == null:
		return NAN
	var tuning: EstrechoTuning = EstrechoTuning.standard()
	var since: float = crossing.elapsed_s - beat.time_s
	match phase_at(crossing.elapsed_s, beat.time_s, tuning):
		Phase.COMING:
			# He eases in: quick at the edge, slow alongside.
			var left: float = -since / maxf(tuning.fisherman_lead_s, 0.001)
			return -left * left
		Phase.TOWING:
			return 0.0
		Phase.LEAVING:
			var gone: float = (since - tuning.fisherman_let_go_s()) / maxf(tuning.fisherman_leave_s, 0.001)
			return gone * gone
	return NAN


## The level (0..1) his motor asks for now: it rises as he comes, holds through the tow and dies away
## as he leaves, between the bank's motor levels.
static func motor_level(crossing: Crossing, bank: SoundBank) -> float:
	var at: float = across(crossing)
	if is_nan(at) or bank == null:
		return 0.0
	var near: float = 1.0 - absf(at)
	var level: float = db_to_linear(lerpf(bank.motor_low_db, bank.motor_high_db, near))
	return level * near if phase(crossing) == Phase.LEAVING else level


## The side his motor is heard from (west −, east +).
static func motor_pan(crossing: Crossing, bank: SoundBank) -> float:
	var at: float = across(crossing)
	return 0.0 if is_nan(at) or bank == null else at * clampf(bank.cutter_pan, 0.0, 1.0)


static func _beat(crossing: Crossing) -> CrossingBeat:
	if crossing == null or crossing.finished or crossing.plan == null:
		return null
	return EstrechoPass.fisherman_of(crossing.plan)
