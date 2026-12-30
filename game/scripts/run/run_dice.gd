class_name RunDice
extends RefCounted
## la-misma-suerte (core-services "Loose rolls belong to the run"): the dice of everything loose somebody does in a
## run: a cast, a bad can, a second in the boa's coils, a snare's dawn. One act has dice of its own, dealt from the
## run's number, the island's place in the journey, the seat of whoever does it, what they do and which time it is
## that they do it there. So the third cast on an island answers the same for everybody with that number and that
## seat, whatever they did in between. An act asks once and draws all it needs from what it gets. Host only: nothing
## rolls on a client and nothing about the next roll is sent. The same with one player offline, who is seat 0.

const SALT: String = "suerte"
## The seat of what nobody does: a trap at dawn, the secret cay's chest.
const NOBODY: String = "-"
const HEX_DIGITS: int = 15
## The run's keeper of islands. By its name and not by its class: naming IslandTravel here would load the island
## from inside the scripts it uses.
const TRAVEL: NodePath = ^"Travel"


## The seed of the `nth` time (from 1) that `seat` does `action` on the island in place `island` of the run.
static func seed_for(run_seed: int, island: int, seat: String, action: String, nth: int) -> int:
	var text: String = "%s|%d|%d|%s|%s|%d" % [SALT, run_seed, island, seat, action, nth]
	return text.sha256_text().substr(0, HEX_DIGITS).hex_to_int()


## Host: the dice of `action`, which `body` does now in `session`; counts it. Asked once an act.
static func next(session: CoopSession, body: PlayerBody, action: StringName) -> RandomNumberGenerator:
	return _dealt(session, seat_of(body), action)


## Host: the dice of `action`, which nobody in particular does; counts it.
static func next_of_nobody(session: CoopSession, action: StringName) -> RandomNumberGenerator:
	return _dealt(session, NOBODY, action)


## Host: a number for `action`, which `body` does now in `session`; counts it. Where it starts on this island is the
## seat's, below `below`, and each time is one more: for what must never be the same twice in a row.
static func step_of(session: CoopSession, body: PlayerBody, action: StringName, below: int) -> int:
	var island: int = island_of(session)
	var seat: String = seat_of(body)
	var nth: int = session.run_record.count_roll(_key(island, seat, action))
	return seed_for(number_of(session), island, seat, String(action), 0) % below + nth


## The run's number of `session`; 0 with none. The game never rolls 0 (GameShell._roll_seed).
static func number_of(session: CoopSession) -> int:
	var value: Variant = session.world_state.get("run_seed", 0) if session != null and is_instance_valid(session) else 0
	return value if value is int else 0


## The place in the journey of the island `session`'s run is on, or left (1 before any).
static func island_of(session: CoopSession) -> int:
	var travel: Node = session.get_node_or_null(TRAVEL) if session != null and is_instance_valid(session) else null
	return maxi(travel.call(&"journey_index"), 1) if travel != null and travel.has_method(&"journey_index") else 1


static func seat_of(body: PlayerBody) -> String:
	return str(body.look_slot) if body != null else NOBODY


static func _dealt(session: CoopSession, seat: String, action: StringName) -> RandomNumberGenerator:
	var dice := RandomNumberGenerator.new()
	var run_seed: int = number_of(session)
	if run_seed == 0:
		# No run (a bare body or session in a test, a dev scene): the machine's own dice.
		dice.seed = randi()
		return dice
	var island: int = island_of(session)
	var nth: int = session.run_record.count_roll(_key(island, seat, action))
	dice.seed = seed_for(run_seed, island, seat, String(action), nth)
	return dice


static func _key(island: int, seat: String, action: StringName) -> String:
	return "%d|%s|%s" % [island, seat, action]
