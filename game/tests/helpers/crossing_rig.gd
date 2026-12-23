class_name CrossingRig
extends RefCounted
## Test helper (crossing): a session with 1 to 4 bodies and a Crossing on `route_id` with a plan
## the test writes, advanced by hand in 0.1 s steps so the times are exact.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const STEP_S: float = 0.1


## The crossing, with `players` riders (peer ids 1, 2, ...) and a plan of `length_s` and `beats`.
static func make(test: GutTest, route_id: StringName, players: int, integrity: float, length_s: float, beats: Array[RefCounted] = [], fitted: Array[StringName] = []) -> Crossing:
	var session := make_session(test, players)
	var ids: Array[int] = []
	for id: int in range(1, players + 1):
		ids.append(id)
	return launch_on(session, route_id, ids, integrity, length_s, beats, fitted)


## A started session with `players` idle bodies (peer ids 1, 2, ...) and no crossing yet.
static func make_session(test: GutTest, players: int) -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	test.add_child_autofree(session)
	session.start()
	for id: int in range(2, players + 1):
		var body := CoopSession.PLAYER_SCENE.instantiate() as PlayerBody
		body.name = str(id)
		session.players.add_child(body)
		body.player_input.enabled = false
		session._bodies[id] = body
	session.body(1).player_input.enabled = false
	return session


## A crossing on `route_id` in `session` for the riders `ids`, in that order, on a raft with the
## fittings `fitted` (island-stop) when given.
static func launch_on(session: CoopSession, route_id: StringName, ids: Array[int], integrity: float, length_s: float, beats: Array[RefCounted] = [], fitted: Array[StringName] = []) -> Crossing:
	var route := (GameState.content.get_entry(&"routes", route_id) as RouteData).duplicate() as RouteData
	var crossing := Crossing.SCENE.instantiate() as Crossing
	session.add_child(crossing)
	crossing.setup(session, route, ids, integrity, CrossingPlan.create(length_s, beats), 0, fitted)
	crossing.advance(0.0)
	return crossing


## lo-que-dice-la-mar: the plan the host really rolls for `route_id` leaving the journey's island `left`
## (1 the sandbar; the last one is the final crossing), under the sky as it is now.
static func rolled(route_id: StringName, left: int, seed_value: int, riders: int = 1, band: DataEnums.DistanceBand = DataEnums.DistanceBand.MID) -> CrossingPlan:
	var route := GameState.content.get_entry(&"routes", route_id) as RouteData
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return CrossingPlan.roll(route, band, WeatherManager.sky, rng, CrossingTuning.standard(), riders, Journey.stage(left), Journey.is_last(left), left)


static func beat(at_s: float, kind: CrossingBeat.Kind) -> RefCounted:
	return CrossingBeat.create(at_s, kind)


## Advances the crossing `seconds` with every body idle.
static func run(crossing: Crossing, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		crossing.advance(STEP_S)
		for peer: int in crossing.peers():
			var body := crossing.body_of(peer)
			if body != null:
				body.advance(STEP_S)


## `body` holds interact for `seconds` while the crossing runs.
static func hold(crossing: Crossing, body: PlayerBody, seconds: float) -> void:
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	run(crossing, seconds)


## `body` lets go of interact for one step.
static func release(crossing: Crossing, body: PlayerBody) -> void:
	body.intent = MoveIntent.new()
	run(crossing, STEP_S)


## Puts `body` in the water `gap_px` beyond the deck's right edge.
static func put_beside_deck(crossing: Crossing, body: PlayerBody, gap_px: float) -> void:
	var deck := crossing.deck_rect()
	body.global_position = Vector2(deck.end.x + gap_px, deck.get_center().y)
