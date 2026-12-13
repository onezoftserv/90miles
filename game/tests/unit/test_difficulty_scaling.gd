extends GutTest
## la-travesia "Per head" and "The ramp" (2026-12-08), which replace the coop-networking rule this
## file pinned (resources ×0.8 per extra player, patrols +1 per 2 players): nothing read those
## numbers, and a party that paid less per head was the review's finding. Re-pinned to the one rule:
## consumables ×(1 + 1.0 per extra player; 0.6 until tuning-pass-2, 2026-12-10, 0.8 until la-sequia, 2026-12-12), the seep's cups 2, 3, 4, 5, the raft's extra inputs, and
## the thinning by stage. Still counted from the living, connected players; one player gets the base
## numbers.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")


func _session_with(extra_peers: Array[int]) -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	for peer_id: int in extra_peers:
		session._add_player(peer_id)
	return session


func _dead_in(dead_peers: Array[int]) -> Callable:
	return func(body: PlayerBody) -> bool: return not dead_peers.has(int(String(body.name)))


func test_one_player_gets_the_base_numbers() -> void:
	var scaling := DifficultyScaling.for_players(1)
	assert_eq(scaling.consumable_multiplier, 1.0)
	assert_eq(scaling.consumables(5), 5)
	assert_eq(scaling.water_cups(2), 2)
	assert_true(scaling.raft_extra().is_empty(), "the raft asks nothing more of one player")
	var raft := GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	assert_same(scaling.crewed(raft), raft, "solo builds the recipe as written: 6 driftwood, 2 tubes, 3 rope")
	assert_eq(raft.inputs, {&"driftwood": 6, &"inner_tube": 2, &"rope": 3} as Dictionary[StringName, int])


func test_two_three_and_four_players() -> void:
	# 2026-12-12, la-sequia: 0.8 → 1.0 per extra player, a full share a head; it was [1.8, 2.6, 3.4] and
	# [9, 13, 17] (and [1.6, 2.2, 2.8] and [8, 11, 14] before tuning-pass-2, 2026-12-10).
	var multipliers: Array[float] = [2.0, 3.0, 4.0]
	var coconuts: Array[int] = [10, 15, 20]
	var cups: Array[int] = [3, 4, 5]
	for players: int in range(2, 5):
		var scaling := DifficultyScaling.for_players(players)
		assert_almost_eq(scaling.consumable_multiplier, multipliers[players - 2], 0.000001)
		assert_eq(scaling.consumables(5), coconuts[players - 2], "a grove of 5 for %d" % players)
		assert_eq(scaling.water_cups(2), cups[players - 2], "the seep for %d" % players)
		assert_eq(scaling.raft_extra(), {&"driftwood": 2 * (players - 1), &"rope": players - 1} as Dictionary[StringName, int])


func test_the_raft_for_four_asks_twelve_driftwood_and_six_rope_at_the_rail() -> void:
	var raft := GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	var crewed: RecipeData = DifficultyScaling.for_players(4).crewed(raft)
	assert_eq(crewed.inputs, {&"driftwood": 12, &"inner_tube": 2, &"rope": 6} as Dictionary[StringName, int])
	assert_eq(crewed.id, &"raft")
	assert_eq(crewed.stages.size(), raft.stages.size())
	assert_eq(crewed.stages[0].inputs, raft.stages[0].inputs, "the tubes are lashed as for one")
	assert_eq(crewed.stages[1].inputs, raft.stages[1].inputs, "the deck too")
	assert_eq(crewed.stages[2].inputs, {&"driftwood": 8, &"rope": 4} as Dictionary[StringName, int], "the rail carries the extra")
	assert_eq(raft.inputs[&"driftwood"], 6, "the shipped recipe is untouched")
	assert_eq(raft.stages[2].inputs[&"driftwood"], 2)
	var mend := GameState.content.get_entry(&"recipes", &"raft_mend") as RecipeData
	assert_same(DifficultyScaling.for_players(4).crewed(mend), mend, "a mend costs the same for any party")


func test_the_ramp_thins_consumables_and_cups_from_stage_1() -> void:
	var solo := DifficultyScaling.for_players(1)
	var coconuts: Array[int] = []
	var cups: Array[int] = []
	for stage: int in 5:
		coconuts.append(solo.consumables(5, stage))
		cups.append(solo.water_cups(2, stage))
	# el-recorte (2026-12-13): 0.3 a stage from stage 1, never under a fifth, which holds from stage 3.
	# la-sequia (2026-12-12) had 0.2 a stage from stage 1 ([5, 4, 3, 2, 1] and [2, 2, 1, 1, 1], and 8
	# coconuts for four at stage 3); before it, 0.2 a stage past stage 1 ([5, 5, 4, 3, 2] and
	# [2, 2, 2, 1, 1], and 7 coconuts and 2 cups for four at stage 4 with 0.8 a head).
	assert_eq(coconuts, [5, 4, 2, 1, 1] as Array[int], "5 × 1, 0.7, 0.4, then the fifth twice")
	assert_eq(cups, [2, 1, 1, 1, 1] as Array[int], "2, 1.4, 0.8, 0.4, 0.4 rounded half up, never below one")
	var four := DifficultyScaling.for_players(4)
	assert_eq(four.consumables(5, 4), 4, "20 × the fifth")
	assert_eq(four.consumables(5, 2), 8, "20 × 0.4")
	assert_eq(four.consumables(5, 3), 4, "the fifth holds from stage 3 (20 × 0.1 would leave 2)")
	assert_eq(four.consumables(5, 5), 4, "and every stage after it (20 × -0.5 would leave the unit floor's 1)")
	assert_eq(four.water_cups(2, 4), 1, "5 × the fifth")
	assert_eq(solo.water_cups(2, 40), 1, "never below one cup")
	assert_eq(solo.consumables(5, 40), 1, "never below one")
	assert_eq(solo.consumables(10, 40), 2, "a big grove keeps its fifth however late")
	assert_eq(solo.consumables(0, 0), 0, "an island with none gets none")


func test_the_thinning_stops_at_the_floor_share() -> void:
	var solo := DifficultyScaling.for_players(1)
	assert_almost_eq(solo.thin(0), 1.0, 0.000001, "the first two islands keep it all")
	assert_almost_eq(solo.thin(1), 0.7, 0.000001)
	assert_almost_eq(solo.thin(2), 0.4, 0.000001)
	assert_almost_eq(solo.thin(3), 0.2, 0.000001, "1 - 0.9 would be a tenth: island 5 keeps the fifth")
	assert_almost_eq(solo.thin(4), 0.2, 0.000001, "island 6 too")
	assert_almost_eq(solo.thin(5), 0.2, 0.000001, "1 - 1.5 would be under nothing: the floor share holds")
	assert_almost_eq(solo.thin(40), 0.2, 0.000001)
	var tuning := PartyTuning.standard().duplicate() as PartyTuning
	tuning.thin_floor_share = 0.0
	assert_almost_eq(DifficultyScaling.for_players(1, tuning).thin(40), 0.0, 0.000001, "no floor share, no floor")


func test_no_players_counts_as_one() -> void:
	assert_eq(DifficultyScaling.for_players(0).players, 1)
	assert_eq(DifficultyScaling.for_players(-3).consumable_multiplier, 1.0)


func test_solo_island() -> void:
	var scaling := _session_with([] as Array[int]).island_difficulty()
	assert_eq(scaling.players, 1)
	assert_eq(scaling.consumable_multiplier, 1.0)
	assert_eq(scaling.extra_players, 0)


func test_three_players() -> void:
	var scaling := _session_with([7, 8] as Array[int]).island_difficulty()
	assert_eq(scaling.players, 3)
	assert_almost_eq(scaling.consumable_multiplier, 3.0, 0.000001)
	assert_eq(scaling.extra_players, 2)


func test_a_four_player_run_with_three_dead() -> void:
	var session := _session_with([7, 8, 9] as Array[int])
	var scaling := session.island_difficulty(_dead_in([7, 8, 9] as Array[int]))
	assert_eq(scaling.players, 1, "the last survivor plays the base numbers")
	assert_eq(scaling.consumable_multiplier, 1.0)
	assert_true(scaling.raft_extra().is_empty())


func test_dropped_players_do_not_count() -> void:
	var session := _session_with([7, 8, 9] as Array[int])
	session._dropped[9] = CoopSession.DISCONNECT_DOWNED_S
	assert_eq(session.island_difficulty().players, 3)


func test_every_player_counts_as_alive_until_meters_say_otherwise() -> void:
	var session := _session_with([7] as Array[int])
	assert_true(CoopSession.is_alive(session.body(7)))
	assert_eq(session.island_difficulty().players, 2)
