class_name AboardLife
extends RefCounted
## la-gente-tambien (art-pass "Companions aboard live"): what one companion does on a crossing, from what every
## peer has of it (its clock, its plan and where its riders are), so all of them see the same: it sits in its
## seat and breathes, looks out to sea now and then, turns to a swell that is coming and holds on, slides and
## comes back when it lands, gets up and reaches out to a rider in the water, and swims from its seat to the
## others when the deck breaks, and there to keep up with the vessel. A companion does no work aboard, so none is drawn at it.
## It writes nothing: CrossingCompanionsLook asks it for the frame and the place.

## A look out to sea: once in this long, for this long, each companion at its own moment.
const SEA_EVERY_S: float = 6.5
const SEA_S: float = 1.7
## The turn to a swell takes them one after another, and in its last moments they shake with the deck.
const TURN_LATE_S: float = 0.35
const SHAKE_S: float = 0.6
const SHAKES_S: float = 8.0
## What a swell does to one who holds on: slid this far along the planks, held there, and back.
const SLIDE_PX: float = 4.0
const SLIDE_S: float = 0.12
const HELD_S: float = 0.3
const BACK_S: float = 0.5
## The arm out to a rider in the water, and the welcome back.
const REACH_FPS: float = 2.5
const WELCOME_S: float = 1.4
const WELCOME_FPS: float = 6.0
## How fast one swims from the broken deck to the others.
const SWIM_PX_S: float = 34.0
const NOWHERE: Vector2 = Vector2.INF
## Feet stay this far inside the planks.
const RIM_PX: float = 3.0

var life: PersonLife = null
## Where it is drawn now, feet first, before the breath and the drop into the water (absolute px).
var at: Vector2 = NOWHERE
## Whether it went from the planks into the water this frame.
var fell: bool = false
## Whether it is in the water at its place beside the vessel, which goes on: it swims there to keep up.
var keeps_up: bool = false

var _own: int = 0
var _on_deck: bool = false
var _sea_way: float = 1.0
# Whoever it reached out to, till they are aboard again or gone (0: nobody).
var _out_peer: int = 0
var _was_up: bool = false
var _welcome_s: float = 0.0


func _init(id: StringName, frames: SpriteFrames) -> void:
	_own = absi(hash(id))
	life = PersonLife.new(_own, frames)
	life.notices = false


## One frame on `crossing` for the companion in place `index`, whose own spot is `spot`: a seat while
## `on_deck`, else a place in the water.
func step(delta: float, crossing: Crossing, index: int, spot: Vector2, on_deck: bool) -> void:
	fell = _on_deck and not on_deck and at != NOWHERE
	_on_deck = on_deck
	life.afloat = not on_deck
	keeps_up = false
	life.asked = &""
	life.heed = Vector2.ZERO
	if not on_deck:
		_swim(delta, crossing, index, spot)
		return
	var out: Vector2 = _rider_out(crossing, spot)
	if out == NOWHERE and _out_peer != 0:
		# Back on the planks; for one the sea kept nobody throws their arms up.
		if crossing.rider_state(_out_peer) in [Crossing.Rider.ABOARD, Crossing.Rider.TIED]:
			_welcome_s = WELCOME_S
		_out_peer = 0
	_welcome_s = maxf(_welcome_s - delta, 0.0)
	var now: float = crossing.elapsed_s
	var slid: Vector2 = Vector2.ZERO
	var swell: Vector2 = swell_from(crossing, now - index * TURN_LATE_S)
	if swell != Vector2.ZERO:
		life.heed = swell
		slid = slide(crossing, now)
	elif out != NOWHERE:
		life.heed = out - spot
		life.asked = BodyGesture.USE
		life.asked_frame = floori(now * REACH_FPS + index * 0.5) % 2
	elif _welcome_s > 0.0:
		life.asked = BodyGesture.CHEER
		life.asked_frame = floori(now * WELCOME_FPS + index) % 2
	elif looks_out(_own, now):
		life.heed = Vector2(-1.0 if spot.x < crossing.deck_center().x else 1.0, 0.0)
	var up: bool = life.asked != &""
	if up != _was_up:
		life.bounce.kick(life.bounce.tuning.start_kick if up else life.bounce.tuning.stop_kick)
	_was_up = up
	life.rest_in(&"sit_down")
	# Drawn from one place on the vessel: it never walks there.
	life.step(delta, crossing.deck_center())
	var deck: Rect2 = crossing.deck_rect().grow(-RIM_PX)
	at = (spot + slid + Vector2(_shake(crossing, now, index), 0.0)).round().clamp(deck.position, deck.end)


## Whether the companion with the hash `own` looks out to sea at `now` on the crossing's clock.
static func looks_out(own: int, now: float) -> bool:
	return fposmod(now + float(own % 89) / 89.0 * SEA_EVERY_S, SEA_EVERY_S) < SEA_S


## The way to the swell that is coming or has just landed at `now`, or Vector2.ZERO with none.
static func swell_from(crossing: Crossing, now: float) -> Vector2:
	var beat := _swell_at(crossing, now)
	if beat == null:
		return Vector2.ZERO
	return Vector2(-1.0 if beat.side() == CrossingBeat.Side.WEST else 1.0, 0.0)


## How far the swell that has just landed at `now` slides them along the planks, away from it.
static func slide(crossing: Crossing, now: float) -> Vector2:
	var beat := _swell_at(crossing, now)
	if beat == null or now < beat.time_s:
		return Vector2.ZERO
	var since: float = now - beat.time_s
	var share: float = 1.0
	if since < SLIDE_S:
		share = since / SLIDE_S
	elif since > SLIDE_S + HELD_S:
		share = 1.0 - (since - SLIDE_S - HELD_S) / BACK_S
	return Vector2(roundf(SLIDE_PX * clampf(share, 0.0, 1.0)) * (1.0 if beat.side() == CrossingBeat.Side.WEST else -1.0), 0.0)


# The swell called and not over at `now`, or null.
static func _swell_at(crossing: Crossing, now: float) -> CrossingBeat:
	if crossing.plan == null or crossing.swell == null:
		return null
	var lead_s: float = crossing.swell.lead_s(crossing)
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		if beat.kind == CrossingBeat.Kind.SWELL and now >= beat.time_s - lead_s and now < beat.time_s + SLIDE_S + HELD_S + BACK_S:
			return beat
	return null


# In the last moments before it lands the deck shakes under them, a pixel to either side.
func _shake(crossing: Crossing, now: float, index: int) -> float:
	var beat := _swell_at(crossing, now)
	if beat == null or HurtCues.reduce_flashes or now >= beat.time_s or now < beat.time_s - SHAKE_S:
		return 0.0
	return 1.0 if (floori(now * SHAKES_S) + index) % 2 == 0 else 0.0


# The nearest rider in the water to `spot`, or NOWHERE.
func _rider_out(crossing: Crossing, spot: Vector2) -> Vector2:
	var best: Vector2 = NOWHERE
	for peer: int in crossing.peers():
		if crossing.rider_state(peer) != Crossing.Rider.IN_WATER:
			continue
		var body := crossing.body_of(peer)
		if body != null and (best == NOWHERE or body.global_position.distance_to(spot) < best.distance_to(spot)):
			best = body.global_position
			_out_peer = peer
	return best


# In the water: it swims to its spot, or is there from the start; then it swims on the spot, the way they go.
func _swim(delta: float, crossing: Crossing, index: int, spot: Vector2) -> void:
	if at == NOWHERE:
		at = spot
	else:
		at = at.move_toward(spot, SWIM_PX_S * delta)
	keeps_up = at == spot
	life.heed = Vector2.UP if keeps_up else Vector2.ZERO
	life.rest_in(&"idle_up")
	life.step(delta, at)
	if keeps_up and fmod(crossing.elapsed_s + index * 0.25, 1.0) < 0.5:
		life.rise.y -= 1.0
