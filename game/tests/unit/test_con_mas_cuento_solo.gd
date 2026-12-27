extends GutTest
## con-mas-cuento with exactly 1 player, offline (no hosting, no port, no second peer): what a returning player
## still read on every run (the loudhailer, how a crossing opens, the jobs at sea, a rock, a swell, the course
## taken up again) has other ways, the plain one first; the second rock or swell of one crossing has another
## than the first; and the Strait's two pages are always of one way.

const K := CrossingBeat.Kind
const WEST: int = CrossingBeat.Side.WEST

var text: CrossingText = CrossingText.standard()
var swell: SwellTuning = SwellTuning.standard()
var strait: EstrechoTuning = EstrechoTuning.standard()
# What this player's game remembers: "<stem>_<place>" -> true (RecuerdosKeeper.turn).
var said: Dictionary[String, bool] = {}


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	CrossingJobs.learned.clear()
	said.clear()


func after_each() -> void:
	CrossingJobs.learned.clear()
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()


# A crossing of one player, whose game remembers what it showed when it `remembers`.
func _sea(beats: Array[RefCounted] = [], length_s: float = 60.0, remembers: bool = true) -> Crossing:
	var session := CrossingRig.make_session(self, 1)
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	assert_true(session.multiplayer.get_peers().is_empty(), "no second peer")
	if remembers:
		session.next_way = _turn
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, length_s, beats)
	(crossing.get_node(^"Hud") as CrossingHud).local_peer = 1
	return crossing


func _turn(stem: String, count: int, from: int = 0) -> int:
	for n: int in count:
		var place: int = (from + n) % count
		if not said.has("%s_%d" % [stem, place]):
			said["%s_%d" % [stem, place]] = true
			return place
	return from % count


# Runs `seconds` with the HUD drawn every tenth, and returns its line.
func _line_after(crossing: Crossing, seconds: float) -> String:
	var hud := crossing.get_node(^"Hud") as CrossingHud
	for i: int in roundi(seconds * 10.0):
		CrossingRig.run(crossing, 0.1)
		hud._process(0.0)
	return hud.current_line("es")


func test_every_way_is_there_in_both_languages_and_none_twice() -> void:
	var lists: Dictionary[String, PackedStringArray] = {
		"loudhailer": CutterTuning.standard().loudhailer,
		"warn_start": CutterTuning.standard().warn_start,
		"squall_far": text.squall_far,
		"stream_opening": text.stream_opening,
		"rock_struck": text.rock_struck,
		"job_paddle": text.job_paddle,
		"job_bow": text.job_bow,
		"job_stern": text.job_stern,
		"job_rope": text.job_rope,
		"drift_held": text.drift_held,
		"holding": swell.holding,
		"held": swell.held,
		"swept": swell.swept,
	}
	for key: String in lists:
		var ways: PackedStringArray = lists[key]
		assert_eq(ways.size() % 2, 0, "%s: Spanish, then English" % key)
		assert_gte(LineWays.count(ways), 3, "%s has three ways" % key)
		var seen: Dictionary[String, bool] = {}
		for words: String in ways:
			assert_false(words.strip_edges().is_empty(), key)
			assert_false(seen.has(words), "%s, twice: %s" % [key, words])
			seen[words] = true
	# A run hits several rocks and meets several swells: three ways of these all came in one run.
	assert_gte(LineWays.count(text.rock_struck), 9)
	for ways: PackedStringArray in [text.stream_opening, text.job_bow, swell.holding, swell.held]:
		assert_gte(LineWays.count(ways), 6, ways[0])
	# Three hails a pass and up to three passes a run: a player reads three runs of them before one comes back.
	assert_gte(LineWays.count(CutterTuning.standard().loudhailer), 27)


func test_the_straits_other_ways_have_all_its_pages() -> void:
	assert_eq(strait.opening_ways(), 3)
	assert_eq(strait.fisherman_opening_more.size(), strait.opening_more.size(), "with the fisherman, as many")
	for way: int in strait.opening_more.size():
		assert_eq(strait.opening_more[way].size(), strait.opening.size(), "way %d" % (way + 2))
		assert_eq(strait.fisherman_opening_more[way].size(), strait.fisherman_opening.size(), "way %d with him" % (way + 2))
		assert_eq(strait.fisherman_opening_more[way].slice(0, 2), strait.opening_more[way].slice(0, 2), "one first page")
	var page_s: float = strait.line_s / 2.0
	assert_eq(strait.opening_line(page_s * 0.5, "es", false, false, 1), strait.opening_more[0][0])
	assert_eq(strait.opening_line(page_s * 1.5, "en", false, false, 1), strait.opening_more[0][3])
	assert_eq(strait.opening_line(page_s * 1.5, "es", false, true, 2), strait.fisherman_opening_more[1][2])
	assert_eq(strait.opening_line(page_s * 2.5, "es", true, true, 2), strait.beam_opening[0], "Caridad's beam after them")
	assert_eq(strait.opening_line(page_s * 0.5, "es", false, false, 9), strait.opening[0], "a way it has not: the plain one")
	# al-pasar-la-ola: and of each its first page for a crossing with no squall to come.
	for pages: PackedStringArray in [strait.calm_opening, strait.calm_held_opening, strait.held_opening]:
		assert_eq(LineWays.count(pages), strait.opening_ways())
	for way: int in strait.opening_ways():
		for held: bool in [false, true]:
			for locale: String in ["es", "en"]:
				var calm: String = strait.opening_line(page_s * 0.5, locale, false, false, way, held, false)
				assert_false(calm.contains("turbonada") or calm.contains("squall"), calm)
				var wet: String = strait.opening_line(page_s * 0.5, locale, false, true, way, held)
				assert_true(wet.contains("turbonada") or wet.contains("squall"), wet)


func test_solo_the_strait_opens_in_another_way_on_the_next_run() -> void:
	var page_s: float = strait.line_s / 2.0
	for run: int in 3:
		var crossing := _sea()
		crossing.fe.set_final(true)
		crossing.enter_strait()
		var pages: PackedStringArray = strait.opening if run == 0 else strait.opening_more[run - 1]
		assert_eq(_line_after(crossing, 0.1), strait.calm_opening[run * 2], "run %d, with no squall in its plan" % (run + 1))
		assert_eq(_line_after(crossing, page_s), pages[2], "run %d, its second page of the same way" % (run + 1))


func test_solo_the_warning_the_jobs_and_the_squall_change_from_crossing_to_crossing() -> void:
	var tuning := CutterTuning.standard()
	for run: int in 3:
		var out := _sea([CrossingBeat.create(50.0, K.CUTTER, 0, WEST)])
		assert_eq(_line_after(out, 0.2), tuning.warn_start[run * 2], "the cutter, crossing %d" % (run + 1))
	for run: int in 3:
		CrossingJobs.learned.clear()
		var quiet := _sea()
		assert_eq(_line_after(quiet, text.job_quiet_s + 1.0), text.job_paddle[run * 2], "the paddle, crossing %d" % (run + 1))
	for run: int in 3:
		var squall := _sea([CrossingBeat.create(50.0, K.SQUALL)])
		assert_eq(_line_after(squall, 50.0 - text.squall_far_s - squall.early_lead_s() + 0.2), text.squall_far[run * 2], "the squall, crossing %d" % (run + 1))


func test_solo_the_second_rock_and_the_second_swell_have_another_word() -> void:
	var rocks := _sea([CrossingBeat.create(6.0, K.ROCK, 0), CrossingBeat.create(20.0, K.ROCK, 0)])
	assert_eq(_line_after(rocks, 6.3), text.rock_struck[0])
	assert_eq(_line_after(rocks, 1.0), text.rock_struck[0], "the same words while they show")
	rocks.steer.position = 0.0
	assert_eq(_line_after(rocks, 13.0), text.rock_struck[2], "the second rock")
	var swells := _sea([CrossingBeat.create(10.0, K.SWELL, 0, WEST), CrossingBeat.create(26.0, K.SWELL, 0, WEST)])
	assert_eq(_line_after(swells, 10.2), swell.swept[0])
	CrossingRig.put_beside_deck(swells, swells.body_of(1), -8.0)
	assert_eq(_line_after(swells, 0.1), swell.swept[0], "the same words while they show")
	assert_eq(swells.words.line(swells.session(), "golpe_barrio", swell.swept, "es", 1), swell.swept[2], "the second swell")


func test_solo_the_first_line_ever_read_is_the_plain_one() -> void:
	var swells := _sea([CrossingBeat.create(10.0, K.SWELL, 0, WEST), CrossingBeat.create(26.0, K.SWELL, 0, WEST)])
	assert_eq(swells.words.line(swells.session(), "golpe_barrio", swell.swept, "es", 1), swell.swept[0], "held through the first and swept by the second")
	assert_eq(swells.words.line(swells.session(), "golpe_barrio", swell.swept, "es", 2), swell.swept[2], "and then the next way")


func test_without_a_memory_the_plain_way_comes_first() -> void:
	var crossing := _sea([CrossingBeat.create(6.0, K.ROCK, 0)], 60.0, false)
	assert_eq(_line_after(crossing, 6.3), text.rock_struck[0])
