extends GutTest
## la-ultima-lectura (crossing "Who needs help is told until it is read", "A squall that is far waits its turn",
## "Whose words are on the row", "A side called stays called", "The Strait with the course held", "The watch is asked
## for while it is worth it"; npcs-dialogue "Nobody calls a downpour calm") with exactly 1 player, offline (no hosting,
## no port, no second peer).

const K := CrossingBeat.Kind
const CHINO: StringName = &"el_chino"
const WEST: int = CrossingSteer.WEST
const EAST: int = CrossingSteer.EAST
const CUTTERS: Array[String] = ["res://resources/cutter_tuning.tres", "res://resources/cutter_us_tuning.tres"]
## What sends a rider to a dark that is only there at night.
const TO_THE_DARK: PackedStringArray = ["lado oscuro", "lo oscuro", "for the dark", "dark side", "in the dark"]

var text: CrossingText = CrossingText.standard()
var tuning: CrossingTuning = CrossingTuning.standard()
var strait: EstrechoTuning = EstrechoTuning.standard()
var rig: PeopleRig = null
# Each line's ways read so far, in order (`_least_read`).
var remembered: Dictionary[String, Array] = {}


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	CrossingJobs.learned.clear()
	remembered.clear()


func after_each() -> void:
	if rig != null:
		rig.after()
		rig = null
	WeatherManager.stop()
	CrossingJobs.learned.clear()


# The lone rider at sea on a raft, tied down so that no job is named, on a crossing with `beats`.
func _sea(beats: Array[RefCounted] = [], length_s: float = 90.0) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, length_s, beats)
	_hud(crossing).local_peer = 1
	crossing.tie(1)
	return crossing


func _hud(crossing: Crossing) -> CrossingHud:
	return crossing.get_node(^"Hud") as CrossingHud


func _met(id: StringName, at_s: float, lane: int = 3) -> CrossingBeat:
	return CrossingBeat.create(at_s, K.FLOTSAM, lane, tuning.flotsam_items.find(id))


func _of(id: StringName) -> EncounterTuning:
	return EncounterTuning.of(tuning, id)


# The crossing goes on to `at_s` with its HUD drawn each tenth of a second: how long each line was up, in the
# order they came ([line, seconds]).
func _watch(crossing: Crossing, at_s: float) -> Array[Array]:
	var told: Array[Array] = []
	while crossing.elapsed_s < at_s - 0.001:
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		_hud(crossing)._refresh()
		var line: String = _hud(crossing).shown_line
		if told.is_empty() or told[-1][0] != line:
			told.append([line, 0.0])
		told[-1][1] += CrossingRig.STEP_S
	return told


# The longest `line` was up in a row in `told`; 0 when it never was.
func _longest(told: Array[Array], line: String) -> float:
	var longest: float = 0.0
	for entry: Array in told:
		longest = maxf(longest, entry[1]) if entry[0] == line else longest
	return longest


func _times(told: Array[Array], line: String) -> int:
	return told.filter(func(entry: Array) -> bool: return entry[0] == line).size()


# --- the call that somebody needs help ---------------------------------------------------------------------

func test_solo_a_man_in_the_water_is_told_after_the_danger_that_covered_him() -> void:
	for id: StringName in [&"naufrago", &"tortuga_enredada", &"cardumen"]:
		var crossing := _sea([_met(id, 30.0), CrossingBeat.create(28.0, K.SHARK_PASS, 0, CrossingBeat.Side.WEST)])
		assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
		var told := _watch(crossing, 45.0)
		var call: String = _of(id).sight_line[0]
		assert_almost_eq(_longest(told, text.fin_west[0]), tuning.shark_lead_s, 0.21, "the fin has the row until it strikes: %s" % [told])
		assert_gte(_longest(told, call), text.read_s, "%s: and then the call is read: %s" % [id, told])
		assert_eq(_times(told, call), 1, "%s: once: %s" % [id, told])


func test_solo_a_call_cut_short_comes_back_whole_and_one_read_does_not() -> void:
	for read: bool in [false, true]:
		var crossing := _sea([_met(&"naufrago", 30.0)])
		var call: String = _of(&"naufrago").sight_line[0]
		_watch(crossing, 25.0 + (text.read_s + 0.3 if read else 0.5))
		assert_eq(_hud(crossing).shown_line, call)
		_hud(crossing)._leak_line_until_s = crossing.elapsed_s + 1.0
		var told := _watch(crossing, 34.5)
		assert_eq(_longest(told, call) >= _of(&"naufrago").line_s - 0.2, not read, "read already: %s, %s" % [read, told])
		if read:
			assert_eq(_times(told, call), 0, str(told))


func test_solo_the_call_goes_when_there_is_nobody_left_to_help() -> void:
	var gone := _sea([_met(&"naufrago", 30.0)])
	var call: String = _of(&"naufrago").sight_line[0]
	_hud(gone)._leak_line_until_s = 60.0
	_watch(gone, 30.0)
	assert_eq(gone.sight_call("es"), call, "still due, he is still out there")
	_watch(gone, 41.0)
	assert_eq(gone.sight_call("es"), "", "past the edge of the sea")
	var taken := _sea([_met(&"naufrago", 30.0, 0)])
	_hud(taken)._leak_line_until_s = 29.0
	_watch(taken, 28.0)
	assert_true(taken.encounter_of(&"naufrago").take(taken, 1))
	assert_eq(_times(_watch(taken, 34.0), call), 0, "nobody is told to pull up who is aboard")


# A waterspout is called half a minute ahead, and one a castaway floats by under used to have the row all that time.
func test_solo_a_waterspout_that_is_still_far_lets_somebody_be_seen() -> void:
	var crossing := _sea([_met(&"naufrago", 30.0), CrossingBeat.create(40.0, K.ROCK, 3, CrossingBeat.WATERSPOUT)])
	var told := _watch(crossing, 39.9)
	var call: String = _of(&"naufrago").sight_line[0]
	assert_gte(_longest(told, call), text.read_s, "the castaway's call is read: %s" % [told])
	var spout_lines: Array[Array] = told.filter(func(entry: Array) -> bool: return not entry[0].is_empty() and entry[0] == told[-1][0])
	assert_eq(spout_lines.size(), 2, "the waterspout's before and after: %s" % [told])
	assert_gte(spout_lines[0][1], text.line_s - 0.2, "it was told first")
	assert_gte(spout_lines[-1][1], tuning.hazard_lead_s - 0.2, "and has the row again before it lands")


func test_solo_the_call_comes_before_the_news_and_after_what_hits() -> void:
	# The Strait's first page, the cutter's hails, a mat of sargassum: none of them keeps it off the row.
	var opening := _sea([_met(&"naufrago", 7.0)])
	opening.fe.set_final(true)
	opening.enter_strait()
	var call: String = _of(&"naufrago").sight_line[0]
	var told := _watch(opening, 20.0)
	assert_gte(_longest(told, call), _of(&"naufrago").line_s - 0.2, str(told))
	assert_gte(_longest(told, strait.calm_opening[0]), strait.line_s * 0.5 - 0.2, "and the page it cut comes back whole: %s" % [told])
	var hailed := _sea([CrossingBeat.create(20.0, K.CUTTER, 0, CrossingBeat.Side.EAST), _met(&"naufrago", 22.0)])
	told = _watch(hailed, 17.5)
	assert_eq(told[-1][0], call, "the loudhailer can wait: %s" % [told])
	hailed.cutter.spotted_at_s = hailed.elapsed_s
	_watch(hailed, 21.0)
	assert_true(CutterTuning.standard().chase_hail.has(_bare(_hud(hailed).shown_line)), "not while the cutter is after them: %s" % _hud(hailed).shown_line)
	var mat := _sea([CrossingBeat.create(20.0, K.DEBRIS, 0, CrossingBeat.SARGASSUM), _met(&"naufrago", 24.0)])
	told = _watch(mat, 40.0)
	assert_gte(_longest(told, call), _of(&"naufrago").line_s - 0.2, "nor behind the sargassum: %s" % [told])
	assert_gte(_longest(told, _of(&"naufrago").lost_line[0]), _of(&"naufrago").line_s - 0.2, "nor how it ended: %s" % [told])


# A man picked up while the danger of the moment has the row: half a minute later it is still news of somebody.
func test_solo_how_it_ended_waits_longer_than_a_warning_does() -> void:
	for held_s: float in [30.0, CrossingEncounter.ENDING_WAIT_S + 5.0]:
		var crossing := _sea([_met(&"naufrago", 10.0, 0)], 120.0)
		_watch(crossing, 9.0)
		assert_true(crossing.encounter_of(&"naufrago").take(crossing, 1))
		_hud(crossing)._leak_line_until_s = crossing.elapsed_s + held_s
		var told := _watch(crossing, 70.0)
		var ended: String = _of(&"naufrago").taken_line[0]
		assert_eq(_times(told, ended), 1 if held_s < CrossingEncounter.ENDING_WAIT_S else 0, "%d s: %s" % [held_s, told])
	assert_lt(LineTurn.new().wait_max_s, CrossingEncounter.ENDING_WAIT_S)


func test_who_is_aboard_is_not_asked_to_be_pulled_up() -> void:
	var lines: PackedStringArray = _of(&"naufrago").taken_line
	for word: String in ["Súbelo", "Pull him"]:
		for line: String in lines:
			assert_false(line.contains(word), line)


# --- the squall and the cutter -----------------------------------------------------------------------------

func test_solo_a_far_squall_waits_for_the_cutter_and_names_itself() -> void:
	assert_eq(text.squall_far[0], "Raya negra en el horizonte: turbonada, y viene pa'cá.")
	assert_eq(text.squall_far[1], "Black line on the horizon: that's a squall, and it's coming our way.")
	for way: int in LineWays.count(text.squall_far):
		assert_string_contains(LineWays.way(text.squall_far, way, "es").to_lower(), "turbonada")
		assert_string_contains(LineWays.way(text.squall_far, way, "en").to_lower(), "squall")
	# Its far call is due at 34 s, with the cutter sweeping from 30 to 40 and gone by 46.
	var crossing := _sea([CrossingBeat.create(30.0, K.CUTTER, 0, CrossingBeat.Side.EAST), CrossingBeat.create(64.0, K.SQUALL)])
	var told := _watch(crossing, 40.0)
	assert_eq(_times(told, text.squall_far[0]), 0, "not over the loudhailer: %s" % [told])
	told = _watch(crossing, 53.0)
	assert_almost_eq(_longest(told, text.squall_far[0]), text.line_s, 0.21, "after it, whole: %s" % [told])
	assert_almost_eq(_longest(told, CutterTuning.standard().passed[0]), CutterTuning.standard().line_s * 2.0, 0.21, "and after how it went by")


# A watch at the bow brings the calls 2 s forward: with the first moment not kept, one taken or left in the middle of
# the far call showed it twice, or for half its time.
func test_solo_the_watch_at_the_bow_does_not_tell_a_far_squall_twice() -> void:
	for watch: Array in [[29.0, true], [31.0, true], [31.4, false]]:
		var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingBeat.create(60.0, K.SQUALL)] as Array[RefCounted])
		_hud(crossing).local_peer = 1
		CrossingJobs.learned = {1: true, 2: true, 3: true, 4: true}
		var rider := crossing.body_of(1)
		var away: Vector2 = crossing.deck_center() + Vector2(0.0, 20.0)
		rider.global_position = away if watch[1] else crossing.bow_spot(1)
		var told := _watch(crossing, watch[0])
		rider.global_position = crossing.bow_spot(1) if watch[1] else away
		told += _watch(crossing, 45.0)
		var up_s: float = 0.0
		for entry: Array in told:
			up_s += entry[1] if text.squall_far.has(entry[0]) else 0.0
		assert_almost_eq(up_s, text.line_s, 0.35, "%s: once, whole: %s" % [watch, told])


func test_solo_a_squall_that_is_near_waits_for_nobody() -> void:
	# Its far call would be due at 24 s and its near one at 44, the cutter leaving at 46.
	var crossing := _sea([CrossingBeat.create(30.0, K.CUTTER, 0, CrossingBeat.Side.EAST), CrossingBeat.create(54.0, K.SQUALL)])
	var told := _watch(crossing, 53.0)
	assert_eq(_times(told, text.squall_far[0]), 0, "stale once the near one speaks: %s" % [told])
	assert_eq(_longest(told, text.squall_near_tied[0]) >= text.line_s - 0.2, true, str(told))


# --- who is speaking ---------------------------------------------------------------------------------------

# `line` without the marks of somebody's own words.
func _bare(line: String) -> String:
	return line.trim_prefix("«").trim_suffix("»").trim_prefix("\"").trim_suffix("\"")


func test_solo_what_the_loudhailer_says_is_in_quotes_and_what_we_say_is_not() -> void:
	for american: bool in [false, true]:
		var cutter := CutterTuning.of_americans() if american else CutterTuning.standard()
		var beat := CrossingBeat.create(24.0, K.CUTTER, 0, CrossingBeat.Side.EAST + (CrossingBeat.CUTTER_AMERICAN if american else 0))
		var crossing := _sea([beat])
		var hails: int = 0
		var spotted: bool = false
		for i: int in 440:
			CrossingRig.run(crossing, CrossingRig.STEP_S)
			if crossing.elapsed_s > 32.0 and not spotted:
				spotted = true
				crossing.cutter.spotted_at_s = crossing.elapsed_s
			for locale: String in ["es", "en"]:
				var line: String = crossing.cutter.line_for(crossing, locale, 1)
				var ours: bool = not (cutter.loudhailer + cutter.chase_hail + cutter.caught).has(_bare(line))
				if ours:
					assert_false(line.contains("«") or line.contains("\""), line)
					continue
				hails += 1
				assert_eq(line, ("«%s»" if locale == "es" else "\"%s\"") % _bare(line))
		assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.CAUGHT, "through the sweep, the chase and the arrest")
		assert_gt(hails, 100)


func test_every_hail_fits_the_row_in_its_quotes_and_so_do_the_new_lines() -> void:
	var lines: PackedStringArray = strait.held_opening + text.squall_far + text.stream_opening_yours + text.cutter_swim_spotted
	for path: String in CUTTERS:
		var cutter := load(path) as CutterTuning
		for pairs: PackedStringArray in [cutter.warn_start, cutter.warn_start_board, cutter.warn_start_swim, cutter.called_board_west, cutter.called_board_east, cutter.spotted, cutter.lost]:
			lines.append_array(pairs)
		for pairs: PackedStringArray in [cutter.loudhailer, cutter.chase_hail, cutter.caught]:
			for way: int in LineWays.count(pairs):
				for locale: String in ["es", "en"]:
					lines.append(CrossingCutter.aloud(LineWays.way(pairs, way, locale), locale))
	for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
		Letra.size = size
		for line: String in lines:
			assert_lte(Letra.wrap(line, CrossingHud.line_width()).size(), CrossingHud.most_rows(), line)
	assert_eq(CrossingCutter.aloud("", "es"), "", "nothing said, nothing quoted")


# --- left, right, left -------------------------------------------------------------------------------------

func test_solo_the_side_of_a_waterspout_does_not_change_its_mind() -> void:
	for first: float in [0.1, -0.1]:
		var crossing := _sea([CrossingBeat.create(30.0, K.ROCK, 0, CrossingBeat.WATERSPOUT)])
		CrossingRig.run(crossing, 12.0)
		var hud := _hud(crossing)
		crossing.steer.position = first
		var said: String = hud.current_line("es")
		assert_eq(said, Crossing.WATERSPOUT_WEST[0] if first > 0.0 else Crossing.WATERSPOUT_EAST[0])
		crossing.steer.position = -first
		assert_eq(hud.current_line("es"), said, "a hair the other way is not another way")
		crossing.steer.position = -first * 13.0
		assert_ne(hud.current_line("es"), said, "gone the other way for good: that one")


func test_solo_a_swimmer_is_told_one_side_until_the_other_is_shorter() -> void:
	for spout: bool in [true, false]:
		var crossing := CrossingRig.make(self, &"raft", 1, 1.0, 90.0, [CrossingBeat.create(30.0, K.ROCK, 0, CrossingBeat.WATERSPOUT if spout else 0)])
		var hud := _hud(crossing)
		hud.local_peer = 1
		crossing.integrity.hit(5.0)
		CrossingRig.run(crossing, 27.0)
		var east: String = (text.spout_swim_east if spout else text.rock_swim_east)[0]
		var west: String = (text.spout_swim_west if spout else text.rock_swim_west)[0]
		_swim_at(crossing, 0.2)
		assert_eq(hud.danger_line("es"), east)
		_swim_at(crossing, -0.2)
		assert_eq(hud.danger_line("es"), east, "one stroke back is not the other way")
		_swim_at(crossing, 6.0)
		assert_eq(hud.danger_line("es"), "", "out of its lane")
		_swim_at(crossing, -0.2)
		assert_eq(hud.danger_line("es"), west, "back in it: asked anew")


func _swim_at(crossing: Crossing, tiles_east: float) -> void:
	crossing.body_of(1).global_position = crossing.deck_center() + Vector2(tiles_east * Crossing.TILE_PX, 0.0)


# --- the Strait with a navigator ---------------------------------------------------------------------------

# The last crossing, Caridad's lamp lit behind it, with a navigator's compass and charts aboard or not.
func _strait(navigator: bool, met: bool = false) -> Crossing:
	var session := CrossingRig.make_session(self, 1)
	session.run_record.set_flag(strait.beam_flag)
	if met:
		session.run_record.set_flag(strait.fisherman_flags[0])
	if navigator:
		for id: StringName in [&"compass", &"charts"]:
			session.body(1).inventory.add(id, 1)
	var beats: Array[RefCounted] = []
	if met:
		beats.append(CrossingBeat.create(100.0, K.FISHERMAN))
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 120.0, beats)
	_hud(crossing).local_peer = 1
	crossing.fe.set_final(true)
	crossing.enter_strait()
	return crossing


func test_solo_a_held_course_is_not_dragged_east_by_the_straits_opening() -> void:
	assert_eq(LineWays.count(strait.held_opening), strait.opening_ways(), "a first page for each way of the opening")
	for met: bool in [false, true]:
		var adrift := _strait(false, met)
		var told := _watch(adrift, strait.line_s * 1.5)
		assert_eq(told[0][0], strait.calm_opening[0], "it drags whoever has nobody to hold it")
		assert_gt(_longest(told, strait.beam_opening[0]), 0.0, "and her light eases it")
		var held := _strait(true, met)
		told = _watch(held, strait.line_s * 1.5)
		assert_eq(held.drift.mode, CrossingDrift.Mode.HELD)
		assert_eq(told[0][0], strait.calm_held_opening[0], str(told))
		assert_almost_eq(_longest(told, strait.calm_held_opening[0]), strait.line_s * 0.5, 0.21)
		assert_eq(told[1][0], (strait.fisherman_opening if met else strait.opening)[2], "the second page as ever")
		assert_eq(_times(told, strait.beam_opening[0]), 0, "what does not pull cannot pull less: %s" % [told])


func test_the_held_openings_say_what_is_left() -> void:
	for way: int in LineWays.count(strait.held_opening):
		for locale: String in ["es", "en"]:
			var line: String = LineWays.way(strait.held_opening, way, locale)
			for word: String in (["Estrecho", "corriente", "tiburones", "turbonada"] if locale == "es" else ["Straits", "current", "sharks", "squall"]):
				assert_string_contains(line, word)
			for wrong: String in ["tira pa'l este", "drags you", "eastbound"]:
				assert_false(line.contains(wrong), line)


# --- the words ---------------------------------------------------------------------------------------------

func test_nobody_is_sent_to_the_dark_at_noon() -> void:
	var lines: PackedStringArray = []
	for path: String in CUTTERS + ["res://resources/crossing_text.tres"] as Array[String]:
		var words := load(path) as Resource
		for property: Dictionary in words.get_property_list():
			if property.type == TYPE_PACKED_STRING_ARRAY and (property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0:
				lines.append_array(words.get(property.name))
	for line: DialogueLineData in DeathLines.from_catalog(GameState.content, &"death_tips").pool(&"devuelto"):
		lines.append_array([line.text_es, line.text_en])
	for path: String in ["res://resources/islands/coast_cay.tres", "res://resources/islands/variants/coast_cay_caserio.tres"]:
		for row: String in FileAccess.get_file_as_string(path).split("\n"):
			if row.contains("guardacostas") or row.contains("cutter"):
				lines.append(row)
	assert_gt(lines.size(), 200)
	for line: String in lines:
		for dark: String in TO_THE_DARK:
			assert_false(line.contains(dark), line)


func test_the_first_warning_tells_of_another_boat() -> void:
	var cutter := CutterTuning.standard()
	for ways: PackedStringArray in [cutter.warn_start, cutter.warn_start_board, cutter.warn_start_swim]:
		assert_string_contains(ways[0], "más afuera anda el guardacostas")
		assert_string_contains(ways[1], "a cutter farther out")


func test_solo_the_stream_opens_the_next_run_in_other_words_for_whoever_holds_the_course() -> void:
	assert_eq(LineWays.count(text.stream_opening_yours), 5, "a run has three crossings in it: the next one begins with another")
	for way: int in LineWays.count(text.stream_opening_yours):
		assert_string_contains(LineWays.way(text.stream_opening_yours, way, "es"), "corriente del Golfo")
		assert_true(LineWays.way(text.stream_opening_yours, way, "es").contains("arriba"), "staying aboard is what holds it")
	var opened: PackedStringArray = []
	for i: int in 6:
		var session := CrossingRig.make_session(self, 1)
		session.next_way = _least_read
		for id: StringName in [&"compass", &"charts"]:
			session.body(1).inventory.add(id, 1)
		var crossing := CrossingRig.launch_on(session, &"tarp_sail", [1] as Array[int], 100.0, 60.0)
		crossing.in_stream = true
		_hud(crossing).local_peer = 1
		_watch(crossing, 0.5)
		opened.append(_hud(crossing).shown_line)
	assert_false(opened.slice(0, 3).has(opened[3]), "the second run begins with none of the first one's: %s" % [opened])
	assert_ne(opened.slice(3), opened.slice(0, 3))


# A player's memory, as their profile keeps it: the way never read, or else the one read longest ago.
func _least_read(stem: String, count: int, _from: int = 0) -> int:
	var read: Array = remembered.get_or_add(stem, [])
	var next: int = 0
	for place: int in count:
		if not read.has(place):
			next = place
			break
		next = place if read.rfind(place) < read.rfind(next) else next
	read.append(next)
	return next


func test_the_gull_is_named_when_it_lands_and_greeted_whenever_it_is_seen() -> void:
	var gull := GameState.content.get_entry(&"creatures", &"galleguito") as CreatureData
	assert_eq(gull.perch_rider_line.text_es, "Una gaviota se me sentó en la cabeza como si tuviera visa.")
	assert_eq(gull.sight_line_es, "Un galleguito, y sin maleta. Paga el pasaje la cabeza que le guste.")
	assert_eq(gull.sight_line_en, "A laughing gull, no suitcase. The fare's on whatever head it picks.")


# --- in the water, and with somebody else on the sea ------------------------------------------------------

# The ropes hold and whoever was not tied goes in, on the same frame.
func test_solo_whoever_the_squall_threw_in_reads_that_and_not_that_the_ropes_held() -> void:
	for tied: bool in [true, false]:
		var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingBeat.create(12.0, K.SQUALL)] as Array[RefCounted])
		_hud(crossing).local_peer = 1
		crossing.ropes.pulled.fill(1.0)
		if tied:
			crossing.tie(1)
		var told := _watch(crossing, 13.5)
		var held: String = RopesTuning.standard().held_es[0]
		assert_eq(_hud(crossing).viewer_swims(), not tied)
		assert_gt(crossing.ropes.held, 0, "they took their share")
		assert_eq(_times(told, held), 1 if tied else 0, "tied: %s: %s" % [tied, told])
		assert_eq(_times(told, text.fell_in[0]), 0 if tied else 1, "tied: %s: %s" % [tied, told])


func test_solo_nobody_jokes_about_what_floats_by_with_a_man_in_the_water() -> void:
	for id: StringName in [&"", &"naufrago", &"otra_balsa"]:
		var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 70.0)
		var sights := crossing.get_node(^"Sights") as CrossingSights
		sights.set_process(false)
		sights._process(0.0)
		var at_s: float = sights.passing[0]["time_s"]
		if not id.is_empty():
			assert_gt(tuning.flotsam_items.find(id), -1, String(id))
			crossing.plan.events.append(_met(id, at_s + 1.0))
		CrossingRig.run(crossing, at_s - 2.5)
		sights._process(0.0)
		assert_eq(crossing.body_of(1).has_node(NodePath(CoopSession.BUBBLE_NAME)), id.is_empty(), "%s on the sea" % id)
	# And while how it ended is still to be read.
	var after := CrossingRig.make(self, &"raft", 1, 100.0, 70.0, [_met(&"naufrago", 10.0, 0)])
	CrossingRig.run(after, 9.0)
	var met: CrossingEncounter = after.encounter_of(&"naufrago")
	assert_true(met.is_met_now(after))
	met.take(after, 1)
	assert_true(met.is_met_now(after), "just pulled up")
	CrossingRig.run(after, _of(&"naufrago").line_s + 0.2)
	assert_false(met.is_met_now(after))


func test_solo_the_light_that_missed_us_explains_the_shouting() -> void:
	assert_string_contains(CutterTuning.standard().passed[0], "regañan al mar entero")
	assert_string_contains(CutterTuning.standard().passed[1], "scold the whole sea")


# --- the watch at the bow ----------------------------------------------------------------------------------

# The jobs the row named to a rider with free hands, on a crossing whose last rock comes at `last_s`.
func _jobs(last_s: float) -> Array[Array]:
	CrossingJobs.learned.clear()
	CrossingJobs.learned[CrossingJobs.Job.PADDLE] = true
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingBeat.create(last_s, K.ROCK, 9)])
	_hud(crossing).local_peer = 1
	return _watch(crossing, 60.0)


func test_solo_nobody_is_sent_to_the_bow_with_nothing_left_to_see() -> void:
	assert_eq(_times(_jobs(70.0), text.job_bow[0]), 1, "a rock is still to come: worth it")
	assert_eq(_times(_jobs(14.0), text.job_bow[0]), 0, "the last one is already on the sea")


func test_solo_what_floats_by_needs_no_lookout() -> void:
	CrossingJobs.learned[CrossingJobs.Job.PADDLE] = true
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [_met(&"cardumen", 70.0)])
	_hud(crossing).local_peer = 1
	assert_eq(_times(_watch(crossing, 60.0), text.job_bow[0]), 0, "a watch calls nothing of it any sooner")


# No fish bites in the last seconds, so nobody is sent to the stern with the beach in sight.
func test_solo_nobody_is_sent_to_fish_with_no_time_left_for_a_bite() -> void:
	for length_s: float in [90.0, 26.0]:
		CrossingJobs.learned = {CrossingJobs.Job.PADDLE: true, CrossingJobs.Job.BOW: true, CrossingJobs.Job.ROPE: true} as Dictionary[int, bool]
		var session := CrossingRig.make_session(self, 1)
		session.body(1).inventory.add(&"fishing_line", 1)
		var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, length_s)
		_hud(crossing).local_peer = 1
		assert_true(crossing.troll.can_fish(crossing, crossing.body_of(1)))
		var told := _watch(crossing, length_s - 1.0)
		assert_eq(_times(told, text.job_stern[0]), 1 if length_s > 60.0 else 0, "%d s: %s" % [length_s, told])


# --- a calm in the rain ------------------------------------------------------------------------------------

func test_solo_nobody_calls_a_downpour_calm() -> void:
	for wet: bool in [false, true]:
		rig = PeopleRig.new(self, "test_la_ultima_lectura_mar_solo")
		rig.before()
		var shell := rig.shell()
		var people := NpcKeeper.of(shell.session)
		people.talk_of(CHINO)
		people.companions._join(CHINO, shell.session.body(1).global_position)
		var member: CompanionKeeper.Member = people.companions.members[CHINO]
		member.where = CompanionKeeper.Where.ABOARD
		member.route_id = &"raft"
		member.riders = [1] as Array[int]
		member.body.queue_free()
		shell.session.body(1).left_island = true
		var crossing := CrossingRig.launch_on(shell.session, &"raft", [1] as Array[int], 100.0, 80.0)
		crossing.name = Crossing.node_name_for(crossing.serial)
		crossing.set_physics_process(false)
		(crossing.get_node(^"Companions") as CrossingCompanionsLook).step()
		var calm: bool = false
		for i: int in 600:
			CrossingRig.run(crossing, CrossingRig.STEP_S)
			_hud(crossing)._refresh()
			shell.session.climate.rain = wet
			calm = calm or String(people.sea_talk.look(crossing)).contains("_mar_calma")
		assert_eq(calm, not wet, "raining: %s" % wet)
		rig.after()
		rig = null
		shell.queue_free()
		await wait_process_frames(2)
