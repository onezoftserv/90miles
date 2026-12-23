class_name CrossingSail
extends RefCounted
## The tarp sail of a raft at sea (vela-de-lona, crossing "Tarp sail"). A raft fitted with a sail (a
## fitting that multiplies VESSEL_CROSSING_PACE) leaves with it set: the crossing's clock runs that
## much faster, hazards and all, so the crossing is shorter. From a squall's warning to the end of
## its blow the sail gives nothing, and a sail still set when the blow lands rips: it is gone for
## good (the fitting leaves the raft) and the raft takes `rip_hit` more. A rider furls or sets it at
## the mast; a lone rider also furls it from where they stand, with a longer hold, while it must be
## furled. The host decides the state; clients hold what it sent in the play state. The crossing
## asks `pace` each step and tells it of the squall's hit; nothing else in the crossing knows it.

enum State {
	## No sail on this vessel.
	NONE,
	SET,
	FURLED,
	## Ripped in a blow: gone for the rest of the crossing and off the raft.
	RIPPED,
}

const PACE: ModifierData.Stat = ModifierData.Stat.VESSEL_CROSSING_PACE
const MAST_NAME: StringName = &"SailMast"
const SEAT_NAME: StringName = &"SailSeat"

var state: State = State.NONE
var tuning: SailTuning = SailTuning.standard()
var mast: SailPoint = null
var seat: SailPoint = null


## Whether `fittings` hold a sail.
static func fitted(fittings: Array[StringName]) -> bool:
	return not VesselFittings.with_stat(fittings, PACE).is_empty()


## Every peer: reads the crossing's fittings. A raft with a sail and no state yet leaves with it
## set, and gets its mast point and its lone rider's seat point. Safe to call again (a client hears
## the fittings with the plan).
func refit(crossing: Crossing) -> void:
	if state != State.NONE or not fitted(crossing.fittings) or not crossing.integrity.has_integrity():
		return
	state = State.SET
	mast = _point(crossing, MAST_NAME, false)
	mast.position = crossing.deck_center() + tuning.mast_offset_tiles * Crossing.TILE_PX
	mast.priority = tuning.mast_priority
	seat = _point(crossing, SEAT_NAME, true)
	seat.position = mast.position
	seat.priority = tuning.solo_priority


## How fast the crossing's clock runs now: the sail's factor while it is set outside a squall's
## window, 1 otherwise.
func pace(crossing: Crossing) -> float:
	if state != State.SET or in_squall_window(crossing):
		return 1.0
	return maxf(VesselFittings.factor(crossing.fittings, PACE), 0.0)


## From the squall's warning (the start, for a squall that came with the riders) to the end of its
## blow: the wind is the squall's, and the sail gives nothing.
func in_squall_window(crossing: Crossing) -> bool:
	var plan: CrossingPlan = crossing.plan
	if plan == null:
		return false
	var hit: float = plan.squall_hit_s()
	if hit < 0.0:
		return false
	var from: float = 0.0
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		if beat.kind == CrossingBeat.Kind.SQUALL_WARN:
			from = beat.time_s
			break
	return crossing.elapsed_s >= from - Crossing.EPSILON_S and crossing.elapsed_s < hit + crossing.tuning.squall_blow_s


## A set sail with a squall warned and its blow still to land: furl it or lose it.
func must_furl(crossing: Crossing) -> bool:
	if state != State.SET or crossing.plan == null:
		return false
	return in_squall_window(crossing) and crossing.elapsed_s < crossing.plan.squall_hit_s() - Crossing.EPSILON_S


## Whether there is a sail to work: set or furled, on a vessel still afloat.
func workable(crossing: Crossing) -> bool:
	return (state == State.SET or state == State.FURLED) and crossing.integrity.intact()


## Host: a rider's hold at the mast (or a lone rider's from the seat) furls a set sail or sets a
## furled one. False when there is no sail to work.
func toggle(crossing: Crossing) -> bool:
	if not workable(crossing):
		return false
	state = State.FURLED if state == State.SET else State.SET
	crossing.touch()
	return true


## Host: the squall's blow lands. A sail still set rips: the state says so, the fitting leaves the
## raft (so the next island's raft has none) and the raft takes the rip's hit. True when it ripped.
func on_squall(crossing: Crossing) -> bool:
	if state != State.SET:
		return false
	_rip(crossing)
	# jalen-parejo: past the ropes, which are for the blow itself.
	crossing.integrity.hit(tuning.rip_hit)
	crossing.touch()
	return true


## The state on the wire (the play state's "sail").
func code() -> int:
	return int(state)


## Clients and joiners: the host's state. Anything that is not a state, or a sail where this
## vessel has none, is dropped.
func read(value: Variant, crossing: Crossing) -> void:
	if not value is int or value < 0 or value >= State.size() or state == State.NONE or value == State.NONE:
		return
	if value == State.RIPPED and state != State.RIPPED:
		_rip(crossing)
	elif state != State.RIPPED:
		state = value as State


func _rip(crossing: Crossing) -> void:
	state = State.RIPPED
	for id: StringName in VesselFittings.with_stat(crossing.fittings, PACE):
		crossing.fittings.erase(id)


func _point(crossing: Crossing, point_name: StringName, is_seat: bool) -> SailPoint:
	var point := SailPoint.new()
	point.name = point_name
	point.crossing = crossing
	point.sail = self
	point.is_seat = is_seat
	point.hold_time_s = tuning.furl_hold_s * (tuning.solo_hold_factor if is_seat else 1.0)
	point.interacted.connect(_on_held.bind(point))
	crossing.add_child(point)
	return point


func _on_held(by: Node, point: SailPoint) -> void:
	if is_instance_valid(point) and is_instance_valid(point.crossing) and point.crossing.multiplayer.is_server() and point.usable_by(by):
		toggle(point.crossing)
