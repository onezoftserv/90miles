extends GutTest
## IslandRest's two questions, past what test_la_isla_descansa plays through the shell: who counts as
## still on the island, and which creatures may rest.


func test_solo_the_lone_player_ashore_is_no_desert_and_gone_is() -> void:
	var session := CrossingRig.make_session(self, 1)
	assert_false(IslandRest.is_deserted(session))
	IslandArrival.hold(session.body(1))
	assert_true(IslandRest.is_deserted(session))


func test_solo_a_death_on_the_island_leaves_nobody_who_has_left() -> void:
	var session := CrossingRig.make_session(self, 1)
	session.body(1).meters.dead = true
	assert_false(IslandRest.is_deserted(session))


func test_a_dead_friend_ashore_does_not_keep_the_island_awake() -> void:
	var session := CrossingRig.make_session(self, 2)
	IslandArrival.hold(session.body(1))
	assert_false(IslandRest.is_deserted(session), "the friend is alive ashore")
	session.body(2).meters.dead = true
	assert_true(IslandRest.is_deserted(session))


func test_solo_the_islands_creatures_may_rest_and_the_rest_may_not() -> void:
	var rig := CreatureRig.make(self)
	var hutia := rig.creature(&"hutia", Vector2i(2, 2))
	assert_true(IslandRest.may_rest(hutia))
	assert_false(IslandRest.may_rest(rig.creature(&"patrol_boat", Vector2i(20, 2))), "the patrol")
	hutia.passing = true
	assert_false(IslandRest.may_rest(hutia), "passing by")
	hutia.passing = false
	var tagged := hutia.data.duplicate() as CreatureData
	tagged.creature_tags = [DataEnums.CreatureTag.PATROL]
	assert_false(IslandRest.may_rest(rig.creature(&"hutia", Vector2i(3, 2), tagged)), "tagged as patrol")
	var searcher := hutia.data.duplicate() as CreatureData
	searcher.behavior = CreatureData.Behavior.SEARCH_CAPTURE
	assert_false(IslandRest.may_rest(rig.creature(&"hutia", Vector2i(4, 2), searcher)), "searches to capture")
	hutia.world = null
	assert_false(IslandRest.may_rest(hutia), "nowhere")
