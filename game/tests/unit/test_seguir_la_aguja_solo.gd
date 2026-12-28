extends GutTest
## seguir-la-aguja with exactly 1 player, offline, through the game shell (journey "Seguir la aguja",
## secret-cay "The needle at sea"): once the lone player carries both secret pieces the arrow post
## stands with the needle as its first choice, named "seguir la aguja" and never by the cay's name;
## a hold turns the departure away from the needle to the journey's island and back; a crossing that
## leaves holds the choice; a turned-away departure lands on the journey and the needle is offered
## again on the next island; the choice travels in the world state; and at sea the broken compass
## holds still dead ahead only on a crossing bound for the cay.

## A crossing under way for the needle's test: the HUD reads it by name, as it reads a real one.
class FakeCrossing:
	extends Node
	var finished: bool = false
	var plan: RefCounted = RefCounted.new()
	var riders: Array[int] = [1]

	func peers() -> Array[int]:
		return riders


var rig: PeopleRig = PeopleRig.new(self, "test_seguir_la_aguja_solo")
var tuning: SecretTuning = SecretTuning.standard()


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _carry_both(shell: GameShell) -> PlayerBody:
	var body := shell.session.body(1)
	body.inventory.add(tuning.map_item_id, 1)
	body.inventory.add(tuning.compass_item_id, 1)
	return body


# The keeper's post, after the keeper has looked again at the choices ahead.
func _post(shell: GameShell) -> RumboPost:
	var keeper := RumboKeeper.of(shell.session)
	keeper._process(RumboKeeper.CHECK_S)
	return keeper.post()


func test_the_needle_is_a_choice_at_the_post() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var travel: IslandTravel = shell.travel
	var onward: StringName = travel.next_heading()
	var had_fork: bool = travel.fork_ahead()
	assert_false(travel.needle_offered(), "no pieces, no needle")
	var body := _carry_both(shell)
	assert_true(travel.needle_offered())
	var choices: Array[StringName] = travel.departure_choices()
	assert_eq(choices[0], tuning.cay_layout_id, "the needle is the first choice")
	assert_true(choices.has(onward), "the journey's island is a choice")
	assert_true(travel.choice_ahead())
	assert_eq(travel.next_id(), tuning.cay_layout_id, "unchosen, the needle is followed")
	var post := _post(shell)
	assert_not_null(post, "the post stands once both pieces are carried")
	if post == null:
		return
	assert_eq(post.heading, tuning.cay_layout_id)
	var prompt: String = InteractPrompt.head_text(post, body, "E", HudText.load_default(), "es")
	assert_eq(prompt, "[E] Cambiar el rumbo (ahora: seguir la aguja)")
	assert_false(prompt.contains(Journey.island_name(tuning.cay_layout_id)), "the cay is never named")
	assert_eq(InteractPrompt.head_text(post, body, "E", HudText.load_default(), "en"), "[E] Change heading (now: follow the needle)")
	# A hold turns the departure away from the needle, to the journey's island.
	post.use(body)
	assert_false(travel.secret_detour(), "turned away from the needle")
	assert_eq(travel.next_id(), choices[1])
	assert_eq(post.heading, choices[1])
	assert_eq(shell.hud.rumbo_words.last_line, "Rumbo: %s." % Journey.island_name(choices[1]))
	# Every choice in turn, then back to the needle.
	for _k: int in range(choices.size() - 1):
		post.use(body)
	assert_true(travel.secret_detour(), "the turn wraps back to the needle")
	assert_eq(travel.next_id(), tuning.cay_layout_id)
	assert_eq(shell.hud.rumbo_words.last_line, "Rumbo: seguir la aguja.")
	# A crossing leaves: the choice holds.
	shell.island._on_route_started(&"dolphins", [1] as Array[int])
	assert_true(travel.heading_locked())
	assert_false(travel.turn_heading(1), "a turn is refused once a crossing left")
	assert_eq(travel.next_id(), tuning.cay_layout_id)
	travel.travel(travel.next_id())
	await wait_process_frames(2)
	assert_eq(travel.history.current_id(), tuning.cay_layout_id, "the needle led to the cay")
	assert_false(travel.needle_offered(), "never on the cay")
	assert_eq(_post(shell) != null, travel.fork_ahead(), "the cay's post stands only for a fork ahead")
	gut.p("fork ahead of island 3 on the shipped journey: %s" % had_fork)


func test_a_turned_away_departure_stays_on_the_journey() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var travel: IslandTravel = shell.travel
	_carry_both(shell)
	var onward: StringName = travel.departure_choices()[1]
	assert_true(travel.turn_heading(1))
	assert_true(travel.needle_declined.get(3, false), "the departure from island 3 is turned away")
	assert_eq(travel.declined_text(), PackedInt32Array([3]))
	travel.needle_declined[1] = true
	assert_eq(travel.declined_text(), PackedInt32Array([1, 3]), "told in the order of the islands")
	travel.needle_declined.erase(1)
	travel.travel(travel.next_id())
	await wait_process_frames(2)
	assert_eq(travel.history.current_id(), onward, "the journey's island")
	assert_eq(travel.history.current_index(), 4)
	assert_true(travel.needle_offered(), "the cay waits: the needle is offered again")
	assert_true(travel.secret_detour(), "and followed by default")


func test_the_choice_travels_in_the_world_state() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var travel: IslandTravel = shell.travel
	_carry_both(shell)
	var heard: Dictionary = CoopSession.checked_world_state({"needle_declined": PackedInt32Array([3, 0, 99])})
	assert_eq(heard.get("needle_declined"), PackedInt32Array([3]), "a joiner keeps only indexes in range")
	assert_eq(CoopSession.checked_world_state({"needle_declined": [3]}), {}, "of the one type")
	travel._follow_headings({"needle_declined": PackedInt32Array([3]), "heading_locked": 0})
	assert_false(travel.secret_detour(), "a joiner hears the departure was turned away")
	assert_eq(travel.departure_choice(), travel.next_heading())
	travel._follow_headings({"needle_declined": PackedInt32Array(), "heading_locked": 0})
	assert_true(travel.secret_detour())
	assert_eq(travel.departure_choice(), tuning.cay_layout_id)


func test_at_sea_the_needle_holds_on_the_cay() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var travel: IslandTravel = shell.travel
	var body := _carry_both(shell)
	var needle: CompassNeedle = shell.hud.needle
	needle.set_process(false)
	body.left_island = true
	needle.step(0.1)
	assert_false(needle.visible, "off the island and on no crossing, no needle")
	var crossing := FakeCrossing.new()
	crossing.name = "Crossing99"
	shell.session.add_child(crossing)
	for _k: int in 10:
		needle.step(0.1)
	assert_true(needle.visible, "at sea, bound for the cay")
	assert_true(needle.at_sea)
	assert_false(needle.spinning, "it holds still")
	assert_almost_eq(needle.angle_rad, CompassNeedle.AHEAD_RAD, 0.0001, "dead ahead, up the screen")
	assert_eq(needle.needle_look(), &"needle_12")
	travel.turn_heading(1)
	needle.step(0.1)
	assert_false(needle.visible, "a crossing turned away from the needle shows none")
	while not travel.secret_detour():
		travel.turn_heading(1)
	crossing.finished = true
	needle.step(0.1)
	assert_false(needle.visible, "a crossing that ended shows none")
	body.left_island = false
	needle.step(0.1)
	assert_true(needle.visible, "back ashore it points again")
	assert_false(needle.at_sea)
	shell.session.remove_child(crossing)
	crossing.free()


func test_nothing_the_party_reads_names_the_cay() -> void:
	# The secrecy check of what tells a player about islands and ways off, on a run with both pieces in
	# the bag: the journey's deals (what the lighthouse and the libreta read), the fork's line, the
	# libreta's route seen to its end, and the routes Tomás and the Pedazo de mapa find.
	for run_seed: int in range(0, 200):
		for stop: int in range(1, Journey.island_count() + 1):
			assert_false(Journey.offers(stop, run_seed).has(tuning.cay_layout_id), "no stop deals the cay")
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	_carry_both(shell)
	assert_true(shell.travel.secret_detour())
	var read := PackedStringArray()
	var words: RumboWords = shell.hud.rumbo_words
	var ahead: Array[Array] = []
	for stop: int in range(4, Journey.island_count() + 1):
		ahead.append(Journey.offers(stop, shell.travel.run_seed()))
	for locale: String in ["es", "en"]:
		read.append(words.fork_line(shell.travel.departure_choices(), locale))
		read.append(words.lookout_line(ahead, false, locale))
	var page := (load("res://scenes/shell/libreta_page.tscn") as PackedScene).instantiate() as LibretaPage
	add_child_autofree(page)
	page.run_seed = shell.travel.run_seed()
	page.index = 3
	page.seen_to = Journey.island_count()
	page.heading = shell.travel.next_id()
	for mark: Dictionary in page.fork_marks():
		for option: Dictionary in mark["options"]:
			assert_ne(option["id"], tuning.cay_layout_id)
			read.append(option["name"])
	assert_gt(read.size(), 4, "the route marks its forks")
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	var offered: Array[StringName] = []
	for route: RouteData in routes.offered:
		offered.append(route.id)
	for found: StringName in routes.reveal_all():
		assert_has(offered, found, "only the island's own ways off are found")
	for line: String in read:
		for locale: String in ["es", "en"]:
			assert_false(line.contains(Journey.island_name(tuning.cay_layout_id, locale)), line)
