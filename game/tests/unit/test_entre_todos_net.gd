extends GutTest
## entre-todos, ui-shell "The raft is everyone's": the goal row counts what standing teammates on the
## island carry, the same on a host and a client (NetHarness); alone it counts the player's own.

const SITE_SCENE: PackedScene = preload("res://scenes/structures/build_site.tscn")
const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const ROW_PX: float = 216.0

var net: NetHarness
var text: HudText = HudText.load_default()


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var site := SITE_SCENE.instantiate() as BuildSite
	site.name = &"RaftSite"
	site.recipe = GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	site.synced = true
	site.structure_name = &"Raft"
	site.position = IslandLayout.cell_center(Vector2i(10, 6))
	session.add_child(site)


func _goal(session: CoopSession, peer: int, locale: String = "es") -> Objective.Goal:
	return Objective.from(session, peer, null, text, locale)


func test_two_friends_do_not_fetch_the_same_tubes() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	var papo: int = net.peer_id(client)
	assert_eq(_goal(host, 1).line, "Arma la balsa: 0/2 cámaras")
	host.body(papo).inventory.add(&"inner_tube", 1)
	assert_eq(_goal(host, 1).line, "Arma la balsa: 1/2 cámaras", "Papo's tube counts for Yuni")
	host.body(1).inventory.add(&"inner_tube", 1)
	assert_true(await wait_until(func() -> bool: return _goal(client, papo).line == "Arma la balsa: 0/3 sogas", 3.0),
			"and Papo, on his own screen, looks for rope meanwhile: " + _goal(client, papo).line)
	host.body(papo).inventory.add(&"rope", 1)
	assert_eq(_goal(host, 1).step, Objective.Step.DELIVER, "it is all in hand and Yuni has a tube")
	host.body(papo).inventory.add(&"inner_tube", 1)
	host.body(1).inventory.remove_id(&"inner_tube", 1)
	assert_eq(_goal(host, 1).line, "Arma la balsa: 1/3 sogas", "with nothing to bring, Yuni goes for what comes next")
	host.body(papo).inventory.add(&"rope", 2)
	host.body(papo).inventory.add(&"driftwood", 6)
	assert_eq(_goal(host, 1).step, Objective.Step.AWAITED, "Yuni has nothing to bring")
	assert_eq(_goal(host, 1).line, "%s trae lo que falta" % host.player_name(papo), "and with one friend, the row says who does")
	for locale: String in ["es", "en"]:
		assert_lte(HudStyle.text_px(_goal(host, 1, locale).line), ROW_PX)
	# Down, he brings nothing until somebody stands him up.
	host.body(papo).meters.downed_time_left_s = 60.0
	host.body(papo).meters.downed = true
	assert_eq(_goal(host, 1).step, Objective.Step.RAISE, "first things first (de-a-dos)")
	host.body(papo).captive = true
	assert_eq(_goal(host, 1).step, Objective.Step.FREE, "the guard has him: that first (uno-se-apura)")
	host.body(papo).captive_aboard = true
	assert_eq(_goal(host, 1).line, "Arma la balsa: 0/2 cámaras")


func test_each_screen_says_what_the_other_is_sent_for() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	var papo: int = net.peer_id(client)
	assert_eq(Objective.errands(host, 1, text, "es"), {papo: "sogas"} as Dictionary[int, String])
	assert_eq(Objective.errands(client, papo, text, "es"), {1: "cámaras"} as Dictionary[int, String])
	host.body(papo).meters.downed_time_left_s = 60.0
	host.body(papo).meters.downed = true
	assert_eq(Objective.errands(host, 1, text, "es").size(), 0, "not while they are down")


func test_one_player_counts_their_own_bag() -> void:
	var host := net.add_host(_setup)
	assert_eq(Objective.mates_bags(host, 1).size(), 0)
	assert_eq(Objective.errands(host, 1, text, "es").size(), 0)
	host.body(1).inventory.add(&"inner_tube", 2)
	host.body(1).inventory.add(&"rope", 1)
	assert_eq(_goal(host, 1).step, Objective.Step.DELIVER)
