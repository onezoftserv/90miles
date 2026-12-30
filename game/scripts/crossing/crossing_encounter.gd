class_name CrossingEncounter
extends RefCounted
## crossing-encounters (la-balsa-en-apuros, la-tortuga-enredada): the crossing's side of one
## EncounterTuning. Its flotsam beat drifts down a lane and is taken like any piece; taken, every
## rider's Ánimo rises and the rider who took it gets a gift; left to drift past the vessel, every
## rider's Ánimo falls. Nothing else stays after the crossing.
## Its play state is the rider who took it, LOST once it drifted past, or 0, and when that was, so a
## joiner or a rider who comes back reads no old line as new (lo-ya-dicho).

const LOST: int = -1
## la-ultima-lectura: how long how it ended may wait for the row. It is news of somebody, as true half a minute later.
const ENDING_WAIT_S: float = 45.0
## la-misma-suerte: the part of the crossing's dice (SeaDice) its gift comes from.
const GIFT_PART: String = "gift_%s"

var tuning: EncounterTuning
## The rider who took it, LOST, or 0; and when (crossing time).
var state: int = 0
var since_s: float = -1.0
## la-ultima-lectura: the call that it is out there waits for this peer's row, as how it ended does
## (por-que-se-puso-triste).
var sight: LineTurn = LineTurn.new()
var ending: LineTurn = LineTurn.new()
# al-pasar-la-ola: this peer's row has said that it is out there.
var _sighted: bool = false


func _init(from: EncounterTuning) -> void:
	tuning = from
	ending.wait_max_s = ENDING_WAIT_S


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
		var gift: StringName = gifts[SeaDice.part(crossing.sea_seed, StringName(GIFT_PART % tuning.piece_id)).randi_range(0, gifts.size() - 1)]
		# lo-que-dice-la-mar: with no room for it, it floats beside the deck.
		if body.inventory.add(gift, 1) < 1:
			body.inventory.overflowed.emit(gift, 1, -1, -1.0)
		else:
			SeaTakes.show_from_piece(crossing, body, gift, crossing.plan.find_piece(piece(crossing.tuning)))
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
	if state == 0:
		return sight_for(crossing, locale)
	if since_s < 0.0 or not ending.is_due(crossing.elapsed_s, since_s, tuning.line_s) or _left_unseen(crossing):
		return ""
	var how := mood(crossing)
	if state == LOST:
		return _words(crossing, "lost", how.lost_line if how != null else tuning.lost_line, locale)
	return _words(crossing, "taken", how.taken_line if how != null else tuning.taken_line, locale)


## la-ultima-lectura: whether this is what everybody aboard has their eyes on: its piece is on the sea, or how it ended is
## still to be read.
func is_met_now(crossing: Crossing) -> bool:
	if state != 0:
		return since_s >= 0.0 and ending.is_due(crossing.elapsed_s, since_s, tuning.line_s) and not _left_unseen(crossing)
	var beat := _beat(crossing)
	return beat != null and crossing.beat_on_sea(beat)


# al-pasar-la-ola: whether it went by while dangers kept the row, so this player never read that it was there. Who left
# is no news then, unless it needed help or its going took Ánimo from them.
func _left_unseen(crossing: Crossing) -> bool:
	if state != LOST or _sighted or tuning.needs_help:
		return false
	var how := mood(crossing)
	return (how.sorrow if how != null else tuning.sorrow) <= 0.0


# Its beat in the plan of `crossing`, or null.
func _beat(crossing: Crossing) -> CrossingBeat:
	var index: int = piece(crossing.tuning) if crossing.plan != null else -1
	var at: int = crossing.plan.find_piece(index) if index >= 0 else -1
	return crossing.plan.beat_at(at) if at >= 0 else null


## la-balsa-de-al-lao: the call as it comes into sight, or "" with none. la-ultima-lectura: it waits for the row while
## the piece is still on the sea.
func sight_for(crossing: Crossing, locale: String) -> String:
	if state != 0 or tuning.sight_line.is_empty():
		return ""
	var beat := _beat(crossing)
	if beat == null or not sight.is_due(crossing.elapsed_s, beat.time_s - crossing.tuning.hazard_lead_s, tuning.line_s) or not crossing.beat_on_sea(beat):
		return ""
	var how := mood(crossing)
	return _words(crossing, "sight", how.sight_line if how != null else tuning.sight_line, locale)


## por-que-se-puso-triste: `passed_s` went by with the row saying `said`. While that is not this one's line, the
## words wait, so a call that comes at the same moment never takes them away for good (LineTurn). `before` is what
## the row said until now.
func wait_turn(crossing: Crossing, said: String, locale: String, passed_s: float, before: String) -> void:
	var words: String = line_for(crossing, locale)
	if not words.is_empty():
		_sighted = _sighted or (state == 0 and words == said)
		(sight if state == 0 else ending).step(words == said, words == before, passed_s)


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
