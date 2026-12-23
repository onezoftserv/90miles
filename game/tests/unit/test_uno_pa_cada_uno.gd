extends GutTest
## uno-pa-cada-uno (ui-shell "Each one's row is about their own errand"): with two friends on the ground
## each one on their feet is sent for one of them, the shorter wait first; whoever looks on reads who has the
## missing piece, by name when it is one friend; and a friend who comes back takes their own place again.
## With exactly 1 player, offline, none of it applies: the row is the raft's.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SITE_SCENE: PackedScene = preload("res://scenes/structures/build_site.tscn")
const HERE: Vector2 = Vector2(100.0, 100.0)
const ME: int = CoopSession.HOST_ID
const NAMES: Dictionary[int, String] = {3: "Papo", 7: "Lele", 9: "Ana"}

var text: HudText = HudText.load_default()
var session: CoopSession


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	NetManager.leave()


func _party(extra: Array[int]) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	for peer: int in extra:
		session._add_player(peer)
		session.roster[peer] = NAMES[peer]
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		body.player_input.enabled = false
		body.global_position = HERE
		body.meters.solo = extra.is_empty()


func _site() -> BuildSite:
	var site := SITE_SCENE.instantiate() as BuildSite
	site.name = String(Objective.RAFT_SITE_NAME)
	site.recipe = GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	session.add_child(site)
	return site


func _goal(peer: int) -> Objective.Goal:
	return Objective.from(session, peer, null, text, "es")


func _fall(peer: int, left_s: float) -> void:
	var meters := session.body(peer).meters
	meters.add(DataEnums.Meter.HEALTH, -meters.health)
	meters.downed_time_left_s = left_s


func test_two_on_the_ground_get_a_friend_each() -> void:
	_party([3, 7, 9])
	_fall(3, 80.0)
	_fall(7, 30.0)
	session.body(ME).inventory.add(&"rain_cup", 1)
	assert_eq(_goal(ME).line, "Dale agua a Lele · 30 s", "the drink goes to whoever has the least time")
	assert_eq(_goal(9).line, "Búscale agua a Papo · 80 s", "and the other friend is not forgotten")
	_fall(9, 60.0)
	assert_eq(_goal(ME).line, "Dale agua a Lele · 30 s", "alone on their feet, one at a time")


func test_whoever_looks_on_reads_who_has_the_rest() -> void:
	_party([3, 7])
	var site := _site()
	for id: StringName in site.recipe.inputs:
		session.body(7).inventory.add(id, site.recipe.inputs[id])
	assert_eq(_goal(ME).line, "Otros traen lo que falta")
	session.body(ME).meters.dead = true
	assert_eq(_goal(ME).line, "Otros traen lo que falta", "two are on their feet: no name is guessed")
	session.body(3).meters.dead = true
	assert_eq(_goal(ME).line, "Lele trae lo que falta", "one friend, by name")


func test_a_friend_who_comes_back_keeps_their_place() -> void:
	_party([3, 9])
	var site := _site()
	site.turns.assign([3, ME])
	assert_eq(Objective.seat_of(session, 3), 0)
	session.player_rebound.emit(3, 9, session.body(9))
	assert_eq(site.turns, [9, ME] as Array[int])
	assert_eq(Objective.seat_of(session, 9), 0)


func test_solo_the_row_is_the_raft_s() -> void:
	_party([])
	_site()
	assert_eq(_goal(ME).step, Objective.Step.GATHER)
	assert_eq(Objective.seat_of(session, ME), 0)
