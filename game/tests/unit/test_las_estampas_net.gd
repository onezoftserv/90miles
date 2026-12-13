extends GutTest
## las-estampas over ENet on localhost (NetHarness): the ending's picture is drawn on each peer from
## its own summary and never sent. Both peers' summaries carry every player's look slot and pinta
## (from the spawn data every peer has), so the host and the client draw the same people in the same
## places, each in the look that player picked.

const TIMEOUT_S: float = 6.0
const HOST_PINTA: String = "body_woman:2:hair_1"
const CLIENT_PINTA: String = "body_man:1:hair_7"

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	WeatherManager.stop()


# Every player of `session` left by the raft (the summary reads it from the session's routes).
func _left_by_raft(session: CoopSession) -> void:
	var routes := session.get_node_or_null(^"Routes") as IslandRoutes
	if routes == null:
		routes = IslandRoutes.new()
		routes.name = &"Routes"
		session.add_child(routes)
	for peer_id: int in session.peer_ids():
		routes.departed[peer_id] = &"raft"


func test_both_peers_draw_the_same_picture_in_the_players_own_looks() -> void:
	var host := net.add_host(func(session: CoopSession) -> void: session.local_pinta = HOST_PINTA)
	var client := await net.join(func(session: CoopSession) -> void: session.local_pinta = CLIENT_PINTA)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle(), "both peers show both players")
	var client_id: int = net.peer_id(client)
	assert_true(await wait_until(func() -> bool: return client.body(CoopSession.HOST_ID) != null and client.body(CoopSession.HOST_ID).pinta == HOST_PINTA, TIMEOUT_S), "the host's look reached the client")
	var pictures: Array[EndingPicture] = []
	var looks: Array[Dictionary] = []
	for session: CoopSession in [host, client]:
		_left_by_raft(session)
		var made := RunSummary.collect(session, Journey.island_count(), 3, 600.0, DeathLines.from_catalog(GameState.content), GameState.content)
		made.landed = true
		EndingScene.fill(made, false, GameState.content, "es")
		assert_eq(made.ending_id, DataEnums.Ending.LOS_QUE_LLEGAMOS, "two players and no companion")
		looks.append(made.looks)
		var picture := SummaryScreen.picture_for(made)
		assert_not_null(picture)
		if picture == null:
			return
		add_child_autofree(picture)
		pictures.append(picture)
	assert_eq(looks[0], looks[1], "both summaries hold the same looks")
	assert_eq(looks[1].get(CoopSession.HOST_ID, {}).get("pinta"), HOST_PINTA, "the host's pick, on the client too")
	assert_eq(looks[0].get(client_id, {}).get("pinta"), CLIENT_PINTA, "the client's pick, on the host too")
	assert_eq(pictures[0].people, pictures[1].people, "the same people")
	assert_eq(pictures[0].places, pictures[1].places, "in the same places")
	var host_figures: Array[Node2D] = pictures[0].figures()
	var client_figures: Array[Node2D] = pictures[1].figures()
	assert_eq(host_figures.size(), 2)
	assert_eq(client_figures.size(), host_figures.size())
	for index: int in mini(host_figures.size(), client_figures.size()):
		var on_host: Image = (host_figures[index].get_node(^"Sprite") as Sprite2D).texture.get_image()
		var on_client: Image = (client_figures[index].get_node(^"Sprite") as Sprite2D).texture.get_image()
		assert_eq(on_host.get_data(), on_client.get_data(), "figure %d drawn alike on both" % index)
	var first: Image = (host_figures[0].get_node(^"Sprite") as Sprite2D).texture.get_image()
	var second: Image = (host_figures[1].get_node(^"Sprite") as Sprite2D).texture.get_image()
	assert_ne(first.get_data(), second.get_data(), "two players, two looks")
