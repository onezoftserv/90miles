extends GutTest
## despues-del-ciclon: what the hurricane left is not told of before it is seen. With exactly 1 player, offline, a find that
## the sea is still drawn over has no name and opens no hole; with a friend, one who walks as a crab sees no find come out
## of nothing either.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const TILE: float = 16.0
const SPOT: Vector2 = Vector2(400.0, 300.0)


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _session() -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.body(1).player_input.enabled = false
	return session


func test_solo_a_find_under_the_sea_has_no_name_and_opens_no_hole() -> void:
	var session := _session()
	var wood: WorldItem = session.spawn_pickup(&"driftwood", 1, SPOT)
	assert_same(PartyMark.thing_near(session, SPOT), wood)
	assert_same(GrowthView.thing_of(wood.interactable), wood)
	wood.under_sea = true
	assert_null(PartyMark.thing_near(session, SPOT), "nothing is there to point at")
	assert_null(GrowthView.thing_of(wood.interactable), "nor for a palm or a sign to open round")
	wood.under_sea = false
	assert_same(PartyMark.thing_near(session, SPOT), wood, "until the water has run off it")
	assert_same(GrowthView.thing_of(wood.interactable), wood)


func test_a_find_is_not_laid_where_a_friend_who_walks_as_a_crab_looks() -> void:
	var session := CrossingRig.make_session(self, 2)
	var finds := StormFinds.new()
	autofree(finds)
	finds._session = session
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		body.set_physics_process(false)
		body.position = SPOT
		body.camera.limit_left = -10000
		body.camera.limit_top = -10000
		body.camera.limit_right = 10000
		body.camera.limit_bottom = 10000
	var south := Vector2i((SPOT / TILE).floor()) + Vector2i(0, 20)
	assert_false(finds.in_view(south), "past the picture of both")
	var crab := CangrejoLook.new()
	autofree(crab)
	crab.position = SPOT + Vector2(0.0, 14.0 * TILE)
	Cangrejos.of(session).looks[2] = crab
	assert_true(finds.in_view(south), "in the middle of what the friend sees")
	Cangrejos.of(session).looks.erase(2)
