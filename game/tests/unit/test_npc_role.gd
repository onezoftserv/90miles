extends GutTest
## NpcRole: what the base role promises every role that extends it. A role that overrides nothing
## claims nothing, so the NpcKeeper and NpcTalk go on as if it were not there. 1 player, offline.


func _role() -> NpcRole:
	var role := NpcRole.new()
	add_child_autofree(role)
	return role


# A started solo session with its keeper over it (no island: only the session is asked).
func _kept(role: NpcRole) -> CoopSession:
	var session := CrossingRig.make_session(self, 1)
	var keeper := NpcKeeper.new()
	autofree(keeper)
	keeper.session = session
	role.keeper = keeper
	return session


func test_solo_a_bare_role_claims_nothing() -> void:
	var role := _role()
	var body := CrossingRig.make_session(self, 1).body(1)
	assert_false(role.is_gone(&"ramon", 0))
	assert_eq(role.talk(&"ramon", body, null), {}, "the talk is left to NpcTalk")
	assert_eq(role.prompt(&"ramon", body, null, "es", false), "", "the NPC's own words")
	assert_false(role.closes_trade(&"ramon"))
	var lines: Array[StringName] = [&"one", &"two"]
	assert_eq(role.reword(&"ramon", lines, body, null), lines, "the same line ids")
	assert_eq(role.node_name(), &"Role")


func test_solo_a_player_can_act_only_alive_standing_and_on_the_island() -> void:
	var body := CrossingRig.make_session(self, 1).body(1)
	assert_true(NpcRole.can_act(body))
	assert_false(NpcRole.can_act(null))
	body.downed = true
	assert_false(NpcRole.can_act(body), "downed")
	body.downed = false
	body.left_island = true
	assert_false(NpcRole.can_act(body), "off the island")
	body.left_island = false
	body.meters.dead = true
	assert_false(NpcRole.can_act(body), "dead")


func test_solo_the_held_item_is_the_selected_slots() -> void:
	var body := CrossingRig.make_session(self, 1).body(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.held_slot = 0
	assert_null(NpcRole.held_item(body), "empty hand")
	body.inventory.add(&"rope", 1)
	assert_eq(NpcRole.held_item(body).id, &"rope")
	assert_null(NpcRole.held_item(null))


func test_solo_the_lone_player_is_the_host() -> void:
	var role := _role()
	_kept(role)
	assert_true(role.is_host())


func test_a_role_with_no_keeper_or_session_is_no_host() -> void:
	var role := _role()
	assert_false(role.is_host(), "no keeper")
	var keeper := NpcKeeper.new()
	autofree(keeper)
	role.keeper = keeper
	assert_false(role.is_host(), "no session")
	var outside := CoopSession.new()
	autofree(outside)
	keeper.session = outside
	assert_false(role.is_host(), "a session out of the tree")


func test_solo_the_sky_is_the_sessions_or_else_the_weathers() -> void:
	var role := _role()
	var session := _kept(role)
	session.sky = null
	assert_eq(role.sky(), WeatherManager.sky)
	var own := WorldSky.from_catalog(GameState.content)
	session.sky = own
	assert_eq(role.sky(), own)
