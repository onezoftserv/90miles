class_name CrossingFardo
extends RefCounted
## el-fardo (crossing "The bale adrift", "Taking the bale"): the crossing's side of the bale, set
## piece 10. The bale is a flotsam beat of the plan whose piece is the tuning's item (weight 0 in the
## table, so the paced roll never deals it):
## - Host, as the plan is made (`applied`): on a crossing the set piece's own dice give it (the run
##   seed and the island left; never at run seed 0; GUT holds it off unless a test pins it), not the
##   final crossing, not a swim and not on a run that already met it, one beat in an open gap. The
##   cutter's, the Strait's and the tiger's passes come after and may clear it; `mark` then sets the
##   run's "adrift" flag only when the plan that is sent still carries it.
## - Host, a rider aboard takes it with the grab hold (`take`): into their bag (no room: it keeps
##   floating), the run flag its owners come for (SmugglersData.comes_for_flag), and the taker. A
##   swimmer's touch does not take it (Crossing._touch_flotsam).
## - Every peer: its line as it comes on the sea, and the taken line from the host's take time.
## The play state's "fardo" is [the rider who took it (0 for nobody), the crossing time of the take].

var tuning: FardoTuning = FardoTuning.standard()
## The rider who took it, or 0; and when (crossing time, the host's), or -1.
var taker: int = 0
var taken_at_s: float = -1.0


## The bale's index in `crossing_tuning`'s flotsam table, or −1.
static func piece(crossing_tuning: CrossingTuning, fardo: FardoTuning = null) -> int:
	if crossing_tuning == null:
		return -1
	var own: FardoTuning = fardo if fardo != null else FardoTuning.standard()
	return crossing_tuning.flotsam_items.find(own.item_id)


## The bale's set piece in the game's content, or null.
static func set_piece_of(fardo: FardoTuning = null, catalog: ContentCatalog = null) -> SetPieceData:
	var own: FardoTuning = fardo if fardo != null else FardoTuning.standard()
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if content == null or own.piece_id.is_empty():
		return null
	return content.get_entry(SetPieceSites.SET_PIECES, own.piece_id) as SetPieceData


## Host, before the plan is sent: `plan` with the bale's beat when this crossing meets it (see the
## class comment). `left_index` is the journey index of the island the crossing leaves (1-based).
static func applied(plan: CrossingPlan, session: CoopSession, crossing_tuning: CrossingTuning, route: RouteData, final: bool, run_seed: int, left_index: int, fardo: FardoTuning = null) -> CrossingPlan:
	if plan == null or session == null or crossing_tuning == null or route == null:
		return plan
	if final or route.riders_swim or route.vessel_integrity <= 0:
		return plan
	var own: FardoTuning = fardo if fardo != null else FardoTuning.standard()
	var index: int = piece(crossing_tuning, own)
	if index < 0 or plan.find_piece(index) >= 0 or session.run_record.has_flag(own.adrift_flag):
		return plan
	var data: SetPieceData = set_piece_of(own)
	if data == null or data.context == DataEnums.SceneContext.ISLAND or not SetPieceSites.rolled(data, run_seed, left_index):
		return plan
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([run_seed, left_index, String(own.piece_id), "adrift"])
	plan.add_adrift(index, crossing_tuning, crossing_tuning.hazard_lead_s, dice)
	return plan


## Host, once every pass has run: the run met the bale when the plan to be sent still carries it.
static func mark(plan: CrossingPlan, session: CoopSession, crossing_tuning: CrossingTuning, fardo: FardoTuning = null) -> void:
	if plan == null or session == null:
		return
	var own: FardoTuning = fardo if fardo != null else FardoTuning.standard()
	var index: int = piece(crossing_tuning, own)
	if index >= 0 and plan.find_piece(index) >= 0:
		session.run_record.set_flag(own.adrift_flag)


## Host: `peer` takes the bale from the deck. False, and it keeps floating, when it was taken
## already or their bag has no room for it.
func take(crossing: Crossing, peer: int) -> bool:
	if taker != 0:
		return false
	var body := crossing.body_of(peer)
	if body == null or body.inventory.add(tuning.item_id, 1) < 1:
		return false
	SeaTakes.show_from_piece(crossing, body, tuning.item_id, crossing.plan.find_piece(piece(crossing.tuning, tuning)))
	_set_taker(peer, crossing.elapsed_s)
	var session := crossing.session()
	if session != null and not tuning.taken_flag.is_empty():
		session.run_record.set_flag(tuning.taken_flag)
	crossing.touch()
	return true


## The play state's value.
func to_array() -> Array:
	return [taker, taken_at_s]


## Clients and joiners: the host's taker and take time. Malformed or unknown riders change nothing.
func read(value: Variant, crossing: Crossing) -> void:
	if not value is Array or (value as Array).size() != 2 or taker != 0:
		return
	var pair: Array = value
	if not pair[0] is int or pair[0] == 0 or not crossing.peers().has(pair[0]):
		return
	if not (pair[1] is float or pair[1] is int) or not is_finite(float(pair[1])):
		return
	_set_taker(pair[0], float(pair[1]))


## coop-reconnect.
func rebind(old_peer: int, new_peer: int) -> void:
	if taker == old_peer:
		taker = new_peer


## The line every rider reads now in `locale`, or "": the taken line for `line_s` from the take; the
## sighting line for `line_s` from when the bale comes on the sea, while nobody has taken it. Each of its ways
## the one this peer's player has not read or read longest ago (lo-que-trae-el-mar).
func line_for(crossing: Crossing, locale: String) -> String:
	var now: float = crossing.elapsed_s
	if taken_at_s >= 0.0 and now >= taken_at_s - Crossing.EPSILON_S and now < taken_at_s + tuning.line_s:
		return crossing.words.line(crossing.session(), "fardo_taken", tuning.taken_line, locale)
	if taker != 0 or crossing.plan == null:
		return ""
	var index: int = piece(crossing.tuning, tuning)
	var at: int = crossing.plan.find_piece(index) if index >= 0 else -1
	if at < 0 or crossing.taken.has(at):
		return ""
	var shows: float = crossing.plan.beat_at(at).time_s - crossing.tuning.hazard_lead_s
	if now >= shows - Crossing.EPSILON_S and now < shows + tuning.line_s:
		return crossing.words.line(crossing.session(), "fardo_sight", tuning.sight_line, locale)
	return ""


func _set_taker(peer: int, at_s: float) -> void:
	taker = peer
	taken_at_s = at_s
