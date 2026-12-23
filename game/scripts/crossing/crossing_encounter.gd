class_name CrossingEncounter
extends RefCounted
## crossing-encounters (la-balsa-en-apuros, la-tortuga-enredada): the crossing's side of one
## EncounterTuning. Its flotsam beat drifts down a lane and is taken like any piece; taken, every
## rider's Ánimo rises and the rider who took it gets a gift; left to drift past the vessel, every
## rider's Ánimo falls. Nothing else stays after the crossing.
## Its play state is the rider who took it, LOST once it drifted past, or 0, and when that was, so a
## joiner or a rider who comes back reads no old line as new (lo-ya-dicho).

const LOST: int = -1
## por-que-se-puso-triste: how long how it ended may wait for the line row at most.
const WAIT_MAX_S: float = 20.0

var tuning: EncounterTuning
## The rider who took it, LOST, or 0; and when (crossing time).
var state: int = 0
var since_s: float = -1.0
## por-que-se-puso-triste: how long how it ended has waited on this peer's screen while the line row was
## another's (a danger called). Never sent.
var waited_s: float = 0.0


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


## la-balsa-de-al-lao: how it goes in this crossing's run, or null for the encounter's own words.
func mood(crossing: Crossing) -> EncounterMood:
	var session := crossing.session()
	return tuning.mood_in(session.run_record) if session != null else null


## Whether nobody aboard may take or hail it.
func is_closed(crossing: Crossing) -> bool:
	var now := mood(crossing)
	return now != null and now.closed


## Host: `peer` took it: Ánimo for every rider, a gift for `peer`. False when it was settled already or
## is closed to the party.
func take(crossing: Crossing, peer: int) -> bool:
	if state != 0 or is_closed(crossing):
		return false
	_set_state(peer, crossing.elapsed_s)
	var now := mood(crossing)
	_cheer_riders(crossing, now.cheer if now != null else tuning.cheer)
	var body := crossing.body_of(peer)
	var gifts: Array[StringName] = now.gifts if now != null else tuning.gifts
	if body != null and not gifts.is_empty():
		var gift: StringName = gifts[posmod(hash([crossing.elapsed_s, peer, crossing.plan.length_s]), gifts.size())]
		# lo-que-dice-la-mar: with no room for it, it floats beside the deck.
		if body.inventory.add(gift, 1) < 1:
			body.inventory.overflowed.emit(gift, 1, -1, -1.0)
	crossing.touch()
	return true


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
	_set_state(LOST, crossing.elapsed_s)
	var now := mood(crossing)
	_cheer_riders(crossing, -(now.sorrow if now != null else tuning.sorrow))
	crossing.touch()


## The play state's value.
func to_array() -> Array:
	return [state, since_s]


## Clients: the host's state and when it was settled. Malformed values change nothing.
func read(value: Variant, crossing: Crossing) -> void:
	if not value is Array or (value as Array).size() != 2 or state != 0:
		return
	var pair: Array = value
	if not pair[0] is int or pair[0] == 0 or (pair[0] != LOST and not crossing.peers().has(pair[0])):
		return
	if not (pair[1] is float or pair[1] is int) or not is_finite(float(pair[1])):
		return
	_set_state(pair[0], float(pair[1]))


## coop-reconnect.
func rebind(old_peer: int, new_peer: int) -> void:
	if state == old_peer and state != LOST:
		state = new_peer


## The line every rider reads now in `locale`, or "": of its ways, the one this peer's player has not read or
## read longest ago (lo-que-trae-el-mar).
func line_for(crossing: Crossing, locale: String) -> String:
	var now: float = crossing.elapsed_s
	var how := mood(crossing)
	if since_s >= 0.0 and now >= since_s and now < since_s + waited_s + tuning.line_s:
		if state == LOST:
			return _words(crossing, "lost", how.lost_line if how != null else tuning.lost_line, locale)
		return _words(crossing, "taken", how.taken_line if how != null else tuning.taken_line, locale)
	if state != 0 or tuning.sight_line.is_empty() or crossing.plan == null:
		return ""
	# la-balsa-de-al-lao: as it comes into sight.
	var index: int = piece(crossing.tuning)
	var at: int = crossing.plan.find_piece(index) if index >= 0 else -1
	if at < 0:
		return ""
	var shows: float = crossing.plan.beat_at(at).time_s - crossing.tuning.hazard_lead_s
	if now >= shows - Crossing.EPSILON_S and now < shows + tuning.line_s:
		return _words(crossing, "sight", how.sight_line if how != null else tuning.sight_line, locale)
	return ""


## por-que-se-puso-triste: `passed_s` went by with the row saying `said`. While that is not how this one
## ended, the words wait, so a call that comes at the same moment never takes them away for good.
func wait_turn(crossing: Crossing, said: String, locale: String, passed_s: float) -> void:
	if state == 0 or passed_s <= 0.0 or waited_s >= WAIT_MAX_S:
		return
	var words: String = line_for(crossing, locale)
	if not words.is_empty() and words != said:
		waited_s = minf(waited_s + passed_s, WAIT_MAX_S)


# lo-que-trae-el-mar: the way of `pairs` this peer shows for `what`; a mood's lines are remembered apart.
func _words(crossing: Crossing, what: String, pairs: PackedStringArray, locale: String) -> String:
	var how := mood(crossing)
	return crossing.words.line(crossing.session(), "%s_%s" % [tuning.piece_id if how == null else how.flag, what], pairs, locale)


func _cheer_riders(crossing: Crossing, amount: float) -> void:
	for rider: int in crossing.peers():
		var body := crossing.body_of(rider)
		if body != null and body.meters != null:
			body.meters.morale += amount


func _set_state(value: int, at_s: float) -> void:
	state = value
	since_s = at_s
