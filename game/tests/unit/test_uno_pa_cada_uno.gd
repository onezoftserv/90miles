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
	session.watched = session.body(7)
	assert_eq(_goal(ME).line, "Otros traen lo que falta", "two are on their feet: no name is guessed")
	session.body(3).meters.dead = true
	assert_eq(_goal(ME).line, "Lele trae lo que falta", "one friend, by name")


# al-caido-lo-suyo: whoever died is no pair of hands: no share of what is still lacking is theirs.
func test_whoever_died_gets_no_errand() -> void:
	_party([7])
	var site := _site()
	session.body(ME).meters.dead = true
	session.watched = session.body(7)
	for id: StringName in site.stage_missing_items():
		session.body(7).inventory.add(id, site.stage_missing_items()[id])
	assert_eq(_goal(ME).line, "Lele trae lo que falta")
	assert_ne(_goal(7).line, _goal(ME).line)


func test_whoever_died_reads_how_the_friend_they_watch_does() -> void:
	_party([7])
	_site()
	session.body(ME).meters.dead = true
	session.watched = session.body(7)
	assert_eq(_goal(ME).step, Objective.Step.GATHER, "the party's news")
	_fall(7, 41.0)
	assert_eq(_goal(ME).line, "Lele 'tá en el suelo · 41 s")
	session.body(7).meters.downed = false
	_at_sea([7])
	assert_eq(_goal(ME).line, "Falta llegar a tierra", "their friend is at sea")
	session.watched = null
	assert_eq(_goal(ME).line, "", "across, where nobody is watched (SpectateView), and nothing to do but wait")


# The last one alive falls as somebody alone does: `last_stand`, and never `downed`.
func test_whoever_died_reads_that_the_last_one_alive_is_down() -> void:
	_party([7])
	_site()
	session.body(ME).meters.dead = true
	session.watched = session.body(7)
	session.body(7).meters.last_stand = true
	session.body(7).meters.downed_time_left_s = 12.0
	assert_eq(_goal(ME).line, "Lele 'tá en el suelo · 12 s")


func test_whoever_died_at_sea_reads_of_the_friend_who_works_ashore() -> void:
	_party([7])
	_site()
	_at_sea([ME])
	session.body(ME).meters.dead = true
	assert_eq(_goal(ME).line, "", "a moment with nobody in view yet")
	session.watched = session.body(7)
	assert_eq(_goal(ME).step, Objective.Step.GATHER, "the party's news, and not \"hold on till land\"")


# al-caido-lo-suyo: at sea nobody drinks, and the landing is where it is needed.
func test_a_friend_down_at_sea_is_told_to_whoever_stands() -> void:
	_party([3, 7, 9])
	_site()
	_at_sea([ME, 3, 7])
	assert_eq(_goal(ME).line, "Aguanta hasta tierra")
	_fall(3, 80.0)
	_fall(7, 30.0)
	assert_eq(_goal(ME).line, "Al llegar, agua pa' Lele · 30 s", "whoever has the least time left")
	assert_eq(_goal(3).line, "Sin fuerzas: aguanta hasta tierra · 80 s")
	assert_eq(_goal(9).step, Objective.Step.GATHER, "ashore the raft goes on")
	session.body(7).meters.dead = true
	assert_eq(_goal(ME).line, "Al llegar, agua pa' Papo · 80 s")
	session.body(3).left_island = true
	assert_eq(_goal(3).line, "Llegaste, pero no te puedes parar", "across, with the count standing still")
	session.body(3).taken = true
	assert_ne(_goal(3).step, Objective.Step.FALLEN, "the patrol has them: they made it nowhere")


# The peers of `riders` left the island by the raft.
func _at_sea(riders: Array[int]) -> void:
	var routes := IslandRoutes.new()
	routes.name = "Routes"
	session.add_child(routes)
	for peer: int in riders:
		routes.departed[peer] = &"raft"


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


func test_whoever_looks_for_water_keeps_the_errand_as_they_walk_off() -> void:
	_party([3, 7])
	_fall(7, 60.0)
	assert_eq(_goal(ME).line, "Búscale agua a Lele · 60 s")
	session.body(ME).global_position += Vector2(320.0, 0.0)
	assert_eq(_goal(ME).line, "Búscale agua a Lele · 60 s", "twenty tiles away it is still theirs")
	assert_ne(_goal(3).step, Objective.Step.RAISE)
	for peer: int in [ME, 3]:
		session.body(peer).inventory.add(&"rain_cup", 1)
	assert_eq(_goal(3).line, "Dale agua a Lele · 60 s", "both with a drink: the nearer")
	assert_ne(_goal(ME).step, Objective.Step.RAISE)


func test_a_friend_the_deal_never_knew_keeps_their_place_too() -> void:
	_party([7, 9])
	var site := _site()
	assert_true(site.turns.is_empty(), "a raft site laid after the landing")
	session.player_rebound.emit(3, 9, session.body(9))
	assert_eq(site.turns, [ME, 9, 7] as Array[int], "they were 3 and came before 7")
	assert_eq(Objective.seat_of(session, 9), 1)
	assert_eq(Objective.seat_of(session, 7), 2)


# A client who comes back after a crash swaps its first island for the host's: the old site is out of the tree and
# not freed yet when the friend's new number is told.
func test_the_site_of_an_island_taken_down_hears_nothing() -> void:
	_party([9])
	var site := _site()
	site.get_parent().remove_child(site)
	session.player_rebound.emit(3, 9, session.body(9))
	assert_true(site.turns.is_empty())
	site.free()


class Storm:
	extends HurricaneKeeper

	var blows: bool = false

	func is_warned() -> bool:
		return not blows

	func is_blowing() -> bool:
		return blows

	func warned_left_s() -> float:
		return -1.0 if blows else 20.0


# la-cama-de-verdad: a friend on the ground and the hurricane.
func test_a_friend_down_in_the_hurricane() -> void:
	_party([3])
	_site()
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(Vector2i.ZERO, Vector2i(40, 2)))
	session.terrain = ground
	var storm := Storm.new()
	storm.name = HurricaneKeeper.NAME
	storm.tuning = load("res://resources/hurricane_tuning.tres") as HurricaneTuning
	session.add_child(storm)
	var under := Vector2(24.0, 24.0)
	var out := Vector2(24.0, 200.0)
	for peer: int in [ME, 3]:
		session.body(peer).global_position = under
	_fall(3, 50.0)
	assert_true(ground.is_sheltered(session.body(3).cell()))
	assert_eq(_goal(ME).line, "Búscale agua a Papo · 50 s", "only announced: there is time")
	storm.blows = true
	assert_eq(_goal(ME).step, Objective.Step.STORM_HOLD, "nobody goes out into the wind for water")
	session.body(ME).inventory.add(&"rain_cup", 1)
	assert_eq(_goal(ME).line, "Dale agua a Papo · 50 s", "with the drink in the bag and the friend under a roof")
	session.body(3).global_position = out
	assert_eq(_goal(ME).step, Objective.Step.STORM_HOLD, "out in the wind there would be two on the ground")
	# With another friend under the same roof, the one out in the wind takes nobody's cup though they have less time.
	session._add_player(7)
	session.roster[7] = "Cuca"
	session.body(7).player_input.enabled = false
	session.body(7).global_position = under
	_fall(7, 80.0)
	assert_eq(_goal(ME).line, "Dale agua a Cuca · 80 s")
	storm.name = "Gone"
