class_name CrossingEncounter
extends RefCounted
## crossing-encounters (la-balsa-en-apuros, la-tortuga-enredada): the crossing's side of one
## EncounterTuning. Its flotsam beat drifts down a lane and is taken like any piece; taken, every
## rider's Ánimo rises and the rider who took it gets a gift; left to drift past the vessel, every
## rider's Ánimo falls. Nothing else stays after the crossing.
## Its play state is the rider who took it, LOST once it drifted past, or 0.

const LOST: int = -1

var tuning: EncounterTuning
## The rider who took it, LOST, or 0; and when (crossing time).
var state: int = 0
var since_s: float = -1.0


func _init(from: EncounterTuning) -> void:
	tuning = from


## The crossing's encounters, one for each of `tuning`'s, in its order.
static func all_for(tuning: CrossingTuning) -> Array[CrossingEncounter]:
	var list: Array[CrossingEncounter] = []
	for encounter: EncounterTuning in tuning.encounters:
		if encounter != null:
			list.append(CrossingEncounter.new(encounter))
	return list


## This encounter's index in `crossing_tuning`'s flotsam table, or −1.
func piece(crossing_tuning: CrossingTuning) -> int:
	return crossing_tuning.flotsam_items.find(tuning.piece_id)


## Host: `peer` took it: Ánimo for every rider, a gift for `peer`.
func take(crossing: Crossing, peer: int) -> void:
	if state != 0:
		return
	_set_state(crossing, peer)
	_cheer_riders(crossing, tuning.cheer)
	var body := crossing.body_of(peer)
	if body != null and not tuning.gifts.is_empty():
		var gift: StringName = tuning.gifts[posmod(hash([crossing.elapsed_s, peer, crossing.plan.length_s]), tuning.gifts.size())]
		body.inventory.add(gift, 1)
	crossing.touch()


## Host, each step: its piece went past the vessel untaken.
func step(crossing: Crossing) -> void:
	if state != 0 or crossing.plan == null:
		return
	var index: int = piece(crossing.tuning)
	if index < 0:
		return
	var at: int = crossing.plan.find_piece(index)
	if at < 0 or crossing.taken.has(at):
		return
	var beat := crossing.plan.beat_at(at)
	if crossing.elapsed_s <= beat.time_s or crossing.beat_on_sea(beat):
		return
	_set_state(crossing, LOST)
	_cheer_riders(crossing, -tuning.sorrow)
	crossing.touch()


## Clients: the host's state.
func read(value: Variant, crossing: Crossing) -> void:
	if not value is int or value == 0 or state != 0:
		return
	if value != LOST and not crossing.peers().has(value):
		return
	_set_state(crossing, value)


## coop-reconnect.
func rebind(old_peer: int, new_peer: int) -> void:
	if state == old_peer and state != LOST:
		state = new_peer


## The line every rider reads now in `locale`, or "".
func line_for(crossing: Crossing, locale: String) -> String:
	var now: float = crossing.elapsed_s
	if since_s < 0.0 or now < since_s or now >= since_s + tuning.line_s:
		return ""
	return CrossingText.pick(tuning.lost_line if state == LOST else tuning.taken_line, locale)


func _cheer_riders(crossing: Crossing, amount: float) -> void:
	for rider: int in crossing.peers():
		var body := crossing.body_of(rider)
		if body != null and body.meters != null:
			body.meters.morale += amount


func _set_state(crossing: Crossing, value: int) -> void:
	state = value
	since_s = crossing.elapsed_s
