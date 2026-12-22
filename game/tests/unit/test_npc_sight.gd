extends GutTest
## NpcSight (comite-del-cayo, el-inspector; el-chivato "The informer"): who a standing person sees,
## read off the host's own bodies. test_comite_del_cayo.gd and test_el_inspector.gd cover a hidden
## player and one out of reach through their keepers; here the whole rule, with 1 player offline
## and then with 4.

const TILES: float = 5.0
const FROM := Vector2(1000.0, 1000.0)


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	NetManager.leave()


# A session of `players` idle bodies, each standing one tile from `FROM`.
func _session(players: int = 1) -> CoopSession:
	var session := CrossingRig.make_session(self, players)
	for peer: int in session.peer_ids():
		session.body(peer).global_position = FROM + Vector2(IslandLayout.TILE, 0.0)
	return session


func _seen(session: CoopSession, tiles: float = TILES) -> Array[PlayerBody]:
	return NpcSight.seen(session, FROM, tiles)


func test_the_lone_player_is_seen_up_to_the_reach_and_not_past_it() -> void:
	var session := _session()
	var body := session.body(1)
	assert_eq(_seen(session), [body] as Array[PlayerBody])
	body.global_position = FROM + Vector2(0.0, TILES * IslandLayout.TILE)
	assert_eq(_seen(session), [body] as Array[PlayerBody], "at the reach itself")
	body.global_position += Vector2(0.0, 1.0)
	assert_eq(_seen(session), [] as Array[PlayerBody], "one pixel past it")


func test_no_session_or_no_reach_sees_nobody() -> void:
	var session := _session()
	session.body(1).global_position = FROM
	assert_eq(NpcSight.seen(null, FROM, TILES), [] as Array[PlayerBody])
	assert_eq(_seen(session, 0.0), [] as Array[PlayerBody], "not even one standing on the spot")
	assert_eq(_seen(session, -1.0), [] as Array[PlayerBody])


func test_hidden_or_under_water_is_not_seen() -> void:
	var session := _session()
	var body := session.body(1)
	for state: MovementStep.Stealth in [MovementStep.Stealth.HIDDEN, MovementStep.Stealth.SUBMERGED]:
		body.stealth_state = state
		assert_eq(_seen(session), [] as Array[PlayerBody], "stealth %d" % state)
	body.stealth_state = MovementStep.Stealth.VISIBLE
	assert_eq(_seen(session).size(), 1)


func test_the_dead_the_departed_and_the_dropped_are_not_seen() -> void:
	var session := _session()
	var body := session.body(1)
	body.meters.dead = true
	assert_eq(_seen(session), [] as Array[PlayerBody], "dead")
	body.meters.dead = false
	body.left_island = true
	assert_eq(_seen(session), [] as Array[PlayerBody], "left the island")
	body.left_island = false
	session._dropped[1] = 30.0
	assert_eq(_seen(session), [] as Array[PlayerBody], "dropped")
	session._dropped.erase(1)
	assert_eq(_seen(session).size(), 1)


func test_a_downed_player_is_still_a_living_one_to_see() -> void:
	var session := _session()
	session.body(1).meters.downed = true
	assert_eq(_seen(session).size(), 1)


func test_of_four_only_those_in_sight_are_named() -> void:
	var session := _session(4)
	session.body(2).stealth_state = MovementStep.Stealth.HIDDEN
	session.body(3).global_position = FROM + Vector2((TILES + 1.0) * IslandLayout.TILE, 0.0)
	assert_eq(_seen(session), [session.body(1), session.body(4)] as Array[PlayerBody], "in peer order")
