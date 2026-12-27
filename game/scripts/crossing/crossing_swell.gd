class_name CrossingSwell
extends RefCounted
## golpe-de-mar (crossing "Golpe de mar"): a swell is a beat of the plan (CrossingBeat.Kind.SWELL)
## that names the side it comes from. It is called and drawn `lead_s` before it lands (a lookout
## sees it the vigía's lead earlier). While it is coming, a rider aboard holds interact at the
## lashings (the deck's centre; a board's own centre) to hold on, and must still be holding when it
## lands. When it lands the vessel is shoved off its line, away from the swell; every rider aboard
## who is neither holding on nor tied down goes into the water; and a shared vessel loses integrity
## only when nobody aboard held on or was tied (a board loses it under a rider who did not hold
## on). So one rider alone saves both themselves and the raft with one hold, and in a party one
## hand at the lashings saves the raft while each rider still saves themselves.
## The host decides who holds on; clients hold what it sent in the play state ("swell").

var tuning: SwellTuning = SwellTuning.standard()
## Host: peer -> the crossing time they started holding on (while they hold).
var holders: Dictionary[int, float] = {}
## The swells that landed: beat index -> the peers it swept off.
var landed: Dictionary[int, Array] = {}

var _points: Array[BracePoint] = []


## Every peer: the hold-on points: one at the shared deck's centre, or one on each board.
func setup(crossing: Crossing) -> void:
	if crossing.is_board_route():
		for peer: int in crossing.peers():
			_points.append(_point(crossing, peer))
	elif crossing.integrity.has_integrity():
		_points.append(_point(crossing, 0))


## The swell on its way now (called, not yet landed), or null.
func coming(crossing: Crossing) -> CrossingBeat:
	if crossing.plan == null:
		return null
	var now: float = crossing.elapsed_s
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		if beat.kind == CrossingBeat.Kind.SWELL and now >= beat.time_s - lead_s(crossing) - Crossing.EPSILON_S and now < beat.time_s - Crossing.EPSILON_S:
			return beat
	return null


## Seconds before it lands that a swell is called now: the tuning's lead plus a lookout's.
func lead_s(crossing: Crossing) -> float:
	return tuning.lead_s + crossing.early_lead_s()


## How far `beat` has come, 0 (just called) to 1 (landing).
func approach(crossing: Crossing, beat: CrossingBeat) -> float:
	var lead: float = lead_s(crossing)
	return clampf(1.0 - (beat.time_s - crossing.elapsed_s) / lead, 0.0, 1.0) if lead > 0.0 else 1.0


## Host: `peer` starts holding on (the hold-on point's press).
func hold(crossing: Crossing, peer: int) -> void:
	if coming(crossing) != null and crossing.rider_state(peer) == Crossing.Rider.ABOARD and not holders.has(peer):
		holders[peer] = crossing.elapsed_s
		crossing.touch()


## Host: `peer` lets go.
func let_go(crossing: Crossing, peer: int) -> void:
	if holders.has(peer):
		holders.erase(peer)
		crossing.touch()


## Whether `peer` is holding on now, as this peer has it.
func is_holding(peer: int) -> bool:
	return holders.has(peer)


## Whether `peer` is safe from a swell landing now: tied down, or holding on for long enough.
func is_braced(crossing: Crossing, peer: int) -> bool:
	if crossing.rider_state(peer) == Crossing.Rider.TIED:
		return true
	return holders.has(peer) and crossing.elapsed_s - holders[peer] >= tuning.brace_min_s - Crossing.EPSILON_S


## Host: one step. A rider holds on only while aboard, with interact still held, within reach of
## their hold-on point and connected; with no swell coming nobody holds.
func step(crossing: Crossing) -> void:
	if holders.is_empty():
		return
	var swell_coming: bool = _about_to_land(crossing)
	for peer: int in holders.keys():
		var body := crossing.body_of(peer)
		var session := crossing.session()
		var still: bool = swell_coming and body != null and crossing.rider_state(peer) == Crossing.Rider.ABOARD \
			and body.intent.interact_held and not (session != null and session.is_dropped(peer)) \
			and body.global_position.distance_to(spot_of(crossing, peer)) <= PlayerBody.HOLD_REACH_PX
		if not still:
			holders.erase(peer)
			crossing.touch()


# Host: a swell is called and has not landed yet (true on the very step it lands, before it does).
func _about_to_land(crossing: Crossing) -> bool:
	var now: float = crossing.elapsed_s
	for index: int in crossing.plan.events.size():
		var beat := crossing.plan.events[index] as CrossingBeat
		if beat.kind == CrossingBeat.Kind.SWELL and not landed.has(index) and now >= beat.time_s - lead_s(crossing) - Crossing.EPSILON_S and now <= beat.time_s + 1.0:
			return true
	return false


## Host: the swell `beat` lands (see the class comment). Returns the peers it swept off.
func land(crossing: Crossing, beat: CrossingBeat) -> Array[int]:
	var swept: Array[int] = []
	var index: int = crossing.plan.index_of(beat)
	if landed.has(index):
		return swept
	var push: float = tuning.shove_tiles * (-1.0 if beat.side() == CrossingBeat.Side.EAST else 1.0)
	var limit: float = crossing.tuning.max_offset_tiles
	crossing.steer.position = clampf(crossing.steer.position + push, -limit, limit)
	var anyone_braced: bool = false
	for peer: int in crossing.peers():
		var state: Crossing.Rider = crossing.rider_state(peer)
		if state != Crossing.Rider.ABOARD and state != Crossing.Rider.TIED:
			continue
		if is_braced(crossing, peer):
			anyone_braced = true
			continue
		swept.append(peer)
	if crossing.is_board_route():
		for peer: int in swept:
			var board := crossing.boards.get(peer) as VesselIntegrity
			if board != null and board.intact():
				board.hit(tuning.board_hit)
	elif not anyone_braced and crossing.integrity.intact():
		crossing.integrity.hit(tuning.hit * crossing.eased_hit())
	for peer: int in swept:
		crossing.throw_in(peer)
	holders.clear()
	landed[index] = swept
	crossing.touch()
	return swept


## Where `peer` holds on: the shared deck's centre, or their own board's.
func spot_of(crossing: Crossing, peer: int) -> Vector2:
	return crossing.deck_rect_of(peer).get_center() if crossing.is_board_route() else crossing.deck_center()


## Every peer: the hold-on points are on only while a swell is coming and their deck floats.
func refresh(crossing: Crossing) -> void:
	var on: bool = coming(crossing) != null and not crossing.finished
	for point: BracePoint in _points:
		if not is_instance_valid(point):
			continue
		var vessel: VesselIntegrity = crossing.vessel_of(point.rider) if point.rider != 0 else crossing.integrity
		point.enabled = on and vessel.intact()
		point.global_position = spot_of(crossing, point.rider)


## The play state's "swell": who holds on (peer -> since), and each landed swell's swept riders.
func to_array() -> Array:
	var holding: Dictionary = {}
	holding.merge(holders)
	var done: Dictionary = {}
	for index: int in landed:
		done[index] = landed[index].duplicate()
	return [holding, done]


## Clients: the host's state; malformed data changes nothing.
func read(data: Variant, crossing: Crossing) -> void:
	if not data is Array or (data as Array).size() != 2 or not data[0] is Dictionary or not data[1] is Dictionary:
		return
	var holding: Dictionary[int, float] = {}
	for peer: Variant in data[0]:
		var since: Variant = data[0][peer]
		if not peer is int or not crossing.peers().has(peer) or not (since is float or since is int) or not is_finite(float(since)):
			return
		holding[peer] = float(since)
	var count: int = crossing.plan.events.size() if crossing.plan != null else 0
	var done: Dictionary[int, Array] = {}
	for index: Variant in data[1]:
		var list: Variant = data[1][index]
		if not index is int or index < 0 or index >= count or not list is Array or (list as Array).size() > NetPeers.MAX_PLAYERS:
			return
		var swept: Array[int] = []
		for peer: Variant in list:
			if peer is int:
				swept.append(peer)
		done[index] = swept
	holders = holding
	landed = done


## coop-reconnect: a rejoined rider's hold and marks follow them.
func rebind(old_peer: int, new_peer: int) -> void:
	if holders.has(old_peer):
		holders[new_peer] = holders[old_peer]
		holders.erase(old_peer)
	for index: int in landed:
		var at: int = landed[index].find(old_peer)
		if at >= 0:
			landed[index][at] = new_peer
	for point: BracePoint in _points:
		if is_instance_valid(point) and point.rider == old_peer:
			point.rider = new_peer


## Whether `peer` held or was swept, for `line_s` after a swell lands, or "".
func outcome_line(crossing: Crossing, peer: int, locale: String) -> String:
	if crossing.plan == null:
		return ""
	var now: float = crossing.elapsed_s
	for index: int in crossing.plan.events.size():
		var beat := crossing.plan.events[index] as CrossingBeat
		if beat.kind == CrossingBeat.Kind.SWELL and landed.has(index) and now >= beat.time_s and now < beat.time_s + tuning.line_s:
			var state: Crossing.Rider = crossing.rider_state(peer)
			if landed[index].has(peer):
				return crossing.words.line(crossing.session(), "golpe_barrio", tuning.swept, locale, _place_of(crossing, beat))
			# a-bordo-con-nombre: whoever held while it swept a friend off the same deck reads of the friend (CrossingHud).
			var with_all: bool = landed[index].is_empty() or crossing.is_board_route()
			if with_all and (state == Crossing.Rider.ABOARD or state == Crossing.Rider.TIED):
				return crossing.words.line(crossing.session(), "golpe_aguanto", tuning.held, locale, _place_of(crossing, beat))
	return ""


## The call of the swell `beat` as `peer` reads it: the side it comes from and what to do; once they
## hold on, to keep holding; tied down, that they are safe as they are (aguanta-ahi).
func call_line(crossing: Crossing, beat: CrossingBeat, peer: int, locale: String) -> String:
	if crossing.rider_state(peer) == Crossing.Rider.TIED:
		return CrossingText.pick(tuning.tied, locale)
	if is_holding(peer):
		return crossing.words.line(crossing.session(), "golpe_agarrate", tuning.holding, locale, _place_of(crossing, beat))
	return CrossingText.pick(tuning.from_east if beat.side() == CrossingBeat.Side.EAST else tuning.from_west, locale)


# con-mas-cuento: how many swells come before `beat` on this crossing, so each has a way of its own.
func _place_of(crossing: Crossing, beat: CrossingBeat) -> int:
	var before: int = 0
	for event: RefCounted in crossing.plan.events:
		var other := event as CrossingBeat
		if other.kind == CrossingBeat.Kind.SWELL and other.time_s < beat.time_s:
			before += 1
	return before


func _point(crossing: Crossing, rider: int) -> BracePoint:
	var point := BracePoint.new()
	point.crossing = crossing
	point.swell = self
	point.rider = rider
	point.hold_time_s = 0.0
	point.priority = tuning.brace_priority
	point.enabled = false
	point.position = spot_of(crossing, rider)
	point.interacted.connect(_on_pressed.bind(point))
	crossing.add_child(point)
	return point


func _on_pressed(by: Node, point: BracePoint) -> void:
	if not is_instance_valid(point) or not is_instance_valid(point.crossing) or not point.crossing.multiplayer.is_server():
		return
	if point.usable_by(by):
		hold(point.crossing, point.crossing.peer_of(by as PlayerBody))
