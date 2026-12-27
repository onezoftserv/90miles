class_name CrossingTroll
extends RefCounted
## pesca-de-arrastre (crossing "Stern line"): a hand line trailed from the stern of a shared deck
## (a raft, the car). A rider aboard who carries something that line-fishes pays it out with a
## short hold; it then trails for the rest of the crossing with nobody at it. The host rolls 1 or 2
## bites a crossing (the tuning's range); a bite on a line that is out waits a few seconds for a
## hand. The fight is reel and ease: the fish rests and runs in turn; holding interact while it
## rests brings it in, holding while it runs loads the line until it parts, letting go eases the
## load while the fish takes a little back. A landed fish goes to the rider who landed it, wears the
## line and bleeds: its blood draws a shark (`draw_shark`) through the crossing's own shark pass,
## fin and shoo. One rider does all of it alone: the line needs no second hand.
## The host owns the state; clients hold what it sent in the play state ("troll") and draw it.

enum State {
	## No stern to fish from (boards, swimmers, a sunk vessel).
	NONE,
	## The line is aboard.
	IN,
	## Paid out and trailing.
	OUT,
	## A fish is on and waits for a hand.
	BITE,
	FIGHT,
}

## What ended the last fight (the HUD's line).
enum Outcome {
	NOTHING,
	LANDED,
	SNAPPED,
	GOT_AWAY,
}

const LINE_CAPABILITY: DataEnums.Capability = DataEnums.Capability.LINE_FISH
const POINT_NAME: StringName = &"TrollLine"
const SALT: int = 0x7e011

var tuning: TrollTuning = TrollTuning.standard()
var state: State = State.NONE
## The fight: how far in the fish is (0 to 1), the line's load (0 to 1) and whether it runs now.
var progress: float = 0.0
var tension: float = 0.0
var running: bool = false
## The rider reeling (holding) now, or 0.
var reeler: int = 0
## a-bordo-con-nombre: whoever reeled last this peer saw since the last bite, or 0: a loss is theirs.
var last_reeler: int = 0
## How the last fight ended, and when (crossing time).
var outcome: Outcome = Outcome.NOTHING
var outcome_at_s: float = -1.0
## When the fish on now bit (crossing time), or −1.
var bite_at_s: float = -1.0
## Host: the crossing times of the bites still to come.
var bites: Array[float] = []
## Host: sharks drawn by blood so far.
var sharks_drawn: int = 0
var point: TrollPoint = null

var _fight_s: float = 0.0
var _send_left_s: float = 0.0
# Host: the rider who pressed the line last (they reel while they keep holding).
var _hand: int = 0


## Every peer: a shared deck gets its stern line (aboard) and its point. The host also rolls the
## bites, with a generator seeded from the plan so the crossing's own takes no draw.
func setup(crossing: Crossing) -> void:
	if crossing.is_board_route() or not crossing.integrity.has_integrity():
		return
	state = State.IN
	point = TrollPoint.new()
	point.name = POINT_NAME
	point.crossing = crossing
	point.troll = self
	point.priority = tuning.priority
	point.position = crossing.deck_center() + tuning.point_offset_tiles * Crossing.TILE_PX
	point.interacted.connect(_on_used)
	crossing.add_child(point)


## Host: rolls this crossing's bites once its plan is known.
func roll_bites(crossing: Crossing) -> void:
	bites.clear()
	if state == State.NONE or crossing.plan == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(crossing.plan.to_array()) ^ SALT
	var from: float = tuning.bite_margin_s
	var to: float = crossing.plan.length_s - tuning.bite_margin_s
	var count: int = rng.randi_range(mini(tuning.bites.x, tuning.bites.y), maxi(tuning.bites.x, tuning.bites.y))
	# equipment: a lure carried by anyone aboard at the launch multiplies the bites (x2), as many as fit.
	count = roundi(count * rate_factor(crossing))
	for attempt: int in count * 8:
		if bites.size() >= count or to <= from:
			break
		var at: float = rng.randf_range(from, to)
		var clear: bool = true
		for other: float in bites:
			clear = clear and absf(other - at) >= tuning.bite_apart_s
		if clear:
			bites.append(at)
	bites.sort()


## equipment: what the line's bites are multiplied by: the best LINE_FISH_RATE among the riders
## aboard (the lure's x2), 1 with none.
static func rate_factor(crossing: Crossing) -> float:
	var best: float = 1.0
	for peer: int in crossing.peers():
		var body := crossing.body_of(peer)
		if body != null and not body.meters.dead:
			best = maxf(best, Equipo.factor(body, ModifierData.Stat.LINE_FISH_RATE, ModifierData.Context.ABOARD_VESSEL))
	return best


## Whether `by` may work the line: aboard, untied, carrying something that line-fishes.
func can_fish(crossing: Crossing, by: PlayerBody) -> bool:
	if state == State.NONE or by == null or not crossing.integrity.intact():
		return false
	return crossing.rider_state(crossing.peer_of(by)) == Crossing.Rider.ABOARD and by.inventory.capability_slot(LINE_CAPABILITY) >= 0


## las-letras-en-su-sitio: whether the line is in the water, with a fish on it or none.
func is_out() -> bool:
	return state == State.OUT or state == State.BITE or state == State.FIGHT


## bota-algo: whether a fish is on and `by` could take the line from where they stand.
func fish_in_reach(by: PlayerBody) -> bool:
	if (state != State.BITE and state != State.FIGHT) or not is_instance_valid(point) or not point.usable_by(by):
		return false
	return point.distance_from(by.global_position) <= InteractionPicker.REACH_PX


## Host: `peer` completed the cast hold: the line goes out.
func cast(crossing: Crossing) -> bool:
	if state != State.IN:
		return false
	state = State.OUT
	crossing.touch()
	return true


## Host: `peer` takes the line with a fish on: the fight starts, or goes on in their hands.
func take_line(crossing: Crossing, peer: int) -> bool:
	if state != State.BITE and state != State.FIGHT:
		return false
	if state == State.BITE:
		state = State.FIGHT
		progress = 0.0
		tension = 0.0
		running = false
		_fight_s = 0.0
	_hand = peer
	crossing.touch()
	return true


## Host: `peer` lets the line go (eases).
func ease(crossing: Crossing, peer: int) -> void:
	if _hand == peer:
		_hand = 0
		crossing.touch()


## Host: one step of `delta` crossing seconds.
func step(crossing: Crossing, delta: float) -> void:
	if state == State.NONE:
		return
	if not crossing.integrity.intact():
		state = State.NONE
		reeler = 0
		crossing.touch()
		return
	var now: float = crossing.elapsed_s
	while not bites.is_empty() and bites[0] <= now + Crossing.EPSILON_S:
		bites.pop_front()
		if state == State.OUT:
			state = State.BITE
			last_reeler = 0
			bite_at_s = now
			crossing.touch()
	match state:
		State.BITE:
			if now - bite_at_s >= tuning.bite_window_s - Crossing.EPSILON_S:
				_end(crossing, Outcome.GOT_AWAY, State.OUT)
		State.FIGHT:
			_fight(crossing, delta)


## Host: the blood of a landed fish draws a shark. A pass the plan still held, not yet warned, is
## called off and one comes `blood_delay_s` from now instead (so: sooner); with none to come, one
## comes anyway. Nothing while a fin already circles, past the tuning's count (la-neblina: one more
## in fog), or too near the crossing's end. Returns the new pass's index in the plan, or −1.
func draw_shark(crossing: Crossing) -> int:
	var plan: CrossingPlan = crossing.plan
	if plan == null or sharks_drawn >= tuning.most_blood_sharks(not CrossingPlan.sight_works(WeatherManager.sky)):
		return -1
	var now: float = crossing.elapsed_s
	var at: float = now + maxf(tuning.blood_delay_s, crossing.tuning.shark_lead_s)
	if at >= plan.length_s - Crossing.EPSILON_S:
		return -1
	var later: Array[int] = []
	for index: int in plan.events.size():
		var beat := plan.events[index] as CrossingBeat
		if beat.kind != CrossingBeat.Kind.SHARK_PASS or crossing.shooed.has(index) or beat.time_s <= now:
			continue
		if crossing.fins.has(index) or beat.time_s <= at:
			return -1
		later.append(index)
	for index: int in later:
		crossing.shooed[index] = true
	sharks_drawn += 1
	var side: int = CrossingBeat.Side.EAST if (plan.events.size() + sharks_drawn) % 2 == 0 else CrossingBeat.Side.WEST
	var drawn: int = plan.append_late(CrossingBeat.create(at, CrossingBeat.Kind.SHARK_PASS, 0, side))
	crossing.touch()
	return drawn


## Every peer: the point is on while there is a line to work.
func refresh(crossing: Crossing) -> void:
	if is_instance_valid(point):
		point.enabled = state != State.NONE and crossing.integrity.intact() and not crossing.finished


## The play state's "troll".
func to_array() -> Array:
	return [int(state), progress, tension, running, reeler, int(outcome), outcome_at_s, bite_at_s]


## Clients: the host's line; malformed data changes nothing.
func read(data: Variant, crossing: Crossing) -> void:
	if not data is Array or (data as Array).size() != 8 or state == State.NONE and not crossing.integrity.has_integrity():
		return
	var row: Array = data
	if not row[0] is int or row[0] < 0 or row[0] >= State.size() or not row[3] is bool or not row[4] is int or not row[5] is int or row[5] < 0 or row[5] >= Outcome.size():
		return
	for index: int in [1, 2, 6, 7]:
		if not (row[index] is float or row[index] is int) or not is_finite(float(row[index])):
			return
	if point == null and row[0] != State.NONE:
		return
	state = row[0] as State
	progress = clampf(float(row[1]), 0.0, 1.0)
	tension = clampf(float(row[2]), 0.0, 1.0)
	running = row[3]
	reeler = row[4] if crossing.peers().has(row[4]) else 0
	outcome = row[5] as Outcome
	outcome_at_s = float(row[6])
	bite_at_s = float(row[7])
	if state == State.BITE:
		last_reeler = 0
	elif reeler != 0:
		last_reeler = reeler


## coop-reconnect: the line follows a rejoined rider's hands.
func rebind(old_peer: int, new_peer: int) -> void:
	if reeler == old_peer:
		reeler = new_peer
	if last_reeler == old_peer:
		last_reeler = new_peer
	if _hand == old_peer:
		_hand = new_peer


## The line every rider reads now in `locale`, or "": a bite as it comes, then how the fight ended.
## a-bordo-con-nombre: as rider `viewer` reads it (0: whoever has the line). One with friends aboard and no line of
## their own is not sent to the stern, and a fish somebody else lost is told as theirs.
func line_for(crossing: Crossing, locale: String, viewer: int = 0) -> String:
	var now: float = crossing.elapsed_s
	if state == State.BITE and bite_at_s >= 0.0 and now < bite_at_s + tuning.line_s:
		return CrossingText.pick(tuning.bite_seen if _only_watches(crossing, viewer) else tuning.bite, locale)
	if outcome_at_s >= 0.0 and now >= outcome_at_s and now < outcome_at_s + tuning.line_s:
		match outcome:
			Outcome.LANDED:
				return CrossingText.pick(tuning.landed_over if _is_astern(crossing) else tuning.landed, locale)
			Outcome.SNAPPED:
				return _lost_line(crossing, tuning.snapped, tuning.snapped_friend, locale, viewer)
			Outcome.GOT_AWAY:
				return _lost_line(crossing, tuning.got_away, tuning.got_away_friend, locale, viewer)
	return ""


# a-bordo-con-nombre: whether `viewer` has friends aboard and nothing in the bag to take the line with, or no strength.
func _only_watches(crossing: Crossing, viewer: int) -> bool:
	var body := crossing.body_of(viewer) if viewer != 0 and crossing.peers().size() > 1 else null
	return CrossingCalls.is_down(crossing, viewer) or (body != null and body.inventory.capability_slot(LINE_CAPABILITY) < 0)


# a-bordo-con-nombre: `own` to whoever had the line, or with nobody known; `friends`, with the name, to the others.
func _lost_line(crossing: Crossing, own: PackedStringArray, friends: PackedStringArray, locale: String, viewer: int) -> String:
	var session := crossing.session()
	if viewer == 0 or last_reeler == 0 or last_reeler == viewer or session == null:
		return CrossingText.pick(own, locale)
	return CrossingText.pick(friends, locale) % session.player_name(last_reeler)


# con-el-oido-puesto: whether some of the fish just landed had no room and floats astern, until it is fished out. Every
# peer holds both times.
func _is_astern(crossing: Crossing) -> bool:
	return crossing.overboard.adrift.any(func(thing: Dictionary) -> bool:
		return thing["item"] == tuning.landed_item and not thing["thrown"] and is_equal_approx(float(thing["from_s"]), outcome_at_s))


# Host: the fight's step. The fish rests then runs, over and over; the rider reels while they hold.
func _fight(crossing: Crossing, delta: float) -> void:
	_fight_s += delta
	var cycle: float = tuning.rest_s + tuning.run_s
	var was_running: bool = running
	running = cycle > 0.0 and fposmod(_fight_s, cycle) >= tuning.rest_s
	var holding: int = _hand if _holds(crossing, _hand) else 0
	if holding == 0:
		_hand = 0
	var changed: bool = running != was_running or holding != reeler
	reeler = holding
	if reeler != 0:
		last_reeler = reeler
	if reeler != 0 and running:
		tension += tuning.run_tension_per_s * delta
	else:
		tension = maxf(tension - tuning.ease_per_s * delta, 0.0)
	if reeler != 0 and not running:
		# la-practica: each level of Pesca reels that much faster, as it fishes ashore.
		progress += tuning.reel_per_s * Practica.fishing_factor(crossing.body_of(reeler)) * delta
	elif running:
		progress = maxf(progress - tuning.slip_per_s * delta, 0.0)
	if tension >= 1.0 - Crossing.EPSILON_S:
		_wear(crossing, reeler, tuning.snap_wear)
		_end(crossing, Outcome.SNAPPED, State.IN)
		return
	if progress >= 1.0 - Crossing.EPSILON_S:
		_land(crossing, reeler)
		return
	if _fight_s >= tuning.fight_max_s:
		_end(crossing, Outcome.GOT_AWAY, State.OUT)
		return
	_send_left_s -= delta
	if changed or _send_left_s <= 0.0:
		_send_left_s = tuning.send_s
		crossing.touch()


# Host: whether `peer` is reeling now: aboard, untied, interact held, in reach of the line, connected.
func _holds(crossing: Crossing, peer: int) -> bool:
	if peer == 0 or crossing.rider_state(peer) != Crossing.Rider.ABOARD or not is_instance_valid(point):
		return false
	var body := crossing.body_of(peer)
	var session := crossing.session()
	if body == null or not body.intent.interact_held or (session != null and session.is_dropped(peer)):
		return false
	return body.global_position.distance_to(point.global_position) <= PlayerBody.HOLD_REACH_PX


func _land(crossing: Crossing, peer: int) -> void:
	var body := crossing.body_of(peer)
	if body != null:
		var short: int = tuning.landed_count - body.inventory.add(tuning.landed_item, tuning.landed_count)
		if short < tuning.landed_count and is_instance_valid(point):
			SeaTakes.show(crossing, body, tuning.landed_item, point.hook_at())
		if short > 0:
			body.inventory.overflowed.emit(tuning.landed_item, short, -1, -1.0)
		# la-practica: a fish landed on the stern line is Pesca practice.
		Practica.award(body, DataEnums.Skill.FISHING, PracticaTuning.LINE_CATCH)
	_wear(crossing, peer, tuning.land_wear)
	_end(crossing, Outcome.LANDED, State.OUT)
	draw_shark(crossing)


# The line item loses `uses`; a line worn through is gone (the inventory's own rule).
func _wear(crossing: Crossing, peer: int, uses: int) -> void:
	var body := crossing.body_of(peer)
	if body == null:
		return
	for use: int in uses:
		var slot: int = body.inventory.capability_slot(LINE_CAPABILITY)
		if slot < 0 or body.inventory.slots[slot].uses_left <= 0:
			return
		body.inventory.spend_use(slot)


func _end(crossing: Crossing, how: Outcome, next: State) -> void:
	state = next
	outcome = how
	outcome_at_s = crossing.elapsed_s
	progress = 0.0
	tension = 0.0
	running = false
	reeler = 0
	_hand = 0
	bite_at_s = -1.0
	crossing.touch()


func _on_used(by: Node) -> void:
	if not is_instance_valid(point) or not is_instance_valid(point.crossing) or not point.crossing.multiplayer.is_server():
		return
	if not point.usable_by(by):
		return
	var crossing: Crossing = point.crossing
	if state == State.IN:
		cast(crossing)
	else:
		take_line(crossing, crossing.peer_of(by as PlayerBody))
