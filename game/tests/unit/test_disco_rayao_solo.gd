extends GutTest
## disco-rayao with exactly 1 player, offline (no hosting, no port, no second peer): the lines that a count of 21
## runs still found most often in two runs running have more ways. The plain one comes first, each way tells the
## same thing, and what was read is not read again until all were.

const K := CrossingBeat.Kind

var text: CrossingText = CrossingText.standard()
var ropes: RopesTuning = RopesTuning.standard()
var overboard: OverboardTuning = OverboardTuning.standard()
var gull: CreatureData = GameState.content.get_entry(&"creatures", &"seagull") as CreatureData
# What this player's game remembers: "<stem>_<place>" -> true (RecuerdosKeeper.turn).
var said: Dictionary[String, bool] = {}


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	said.clear()


func after_each() -> void:
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()


func _turn(stem: String, count: int, from: int = 0) -> int:
	for n: int in count:
		var place: int = (from + n) % count
		if not said.has("%s_%d" % [stem, place]):
			said["%s_%d" % [stem, place]] = true
			return place
	return from % count


# A crossing of one player whose game remembers what it showed.
func _sea(beats: Array[RefCounted] = []) -> Crossing:
	var session := CrossingRig.make_session(self, 1)
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	assert_true(session.multiplayer.get_peers().is_empty(), "no second peer")
	session.next_way = _turn
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 60.0, beats)
	(crossing.get_node(^"Hud") as CrossingHud).local_peer = 1
	return crossing


func _spanish(pairs: PackedStringArray) -> Array[String]:
	var out: Array[String] = []
	for i: int in range(0, pairs.size(), 2):
		out.append(pairs[i])
	return out


func test_there_are_as_many_ways_as_a_run_asks_for() -> void:
	for key: StringName in [&"norte_1", &"norte_2", &"rayo", &"smoke_sign"]:
		assert_gte(OtrosOjos.ways().count(key) + 1, 6, "%s comes more than once a run" % key)
	assert_gte(OtrosOjos.ways().count(&"norte_3") + 1, 5)
	assert_gte(LineWays.count(text.squall_far), 6)
	assert_gte(LineWays.count(Crossing.SARGASSUM_LINE), 5)
	assert_gte(LineWays.count(overboard.sank), 4)
	assert_gte(ropes.held_es.size(), 8)
	assert_eq(ropes.held_es.size(), ropes.held_en.size())
	assert_gte(gull.theft_tip_ways(), 4)


func test_every_way_tells_the_same_thing() -> void:
	for i: int in Crossing.SARGASSUM_LINE.size():
		var words: String = Crossing.SARGASSUM_LINE[i].to_lower()
		for named: Array in [["sargazo", "sargassum"], ["doble", "twice|double"], ["pescao", "fish"]]:
			assert_true(_names(words, named[i % 2]), words)
	for way: int in gull.theft_tip_ways():
		assert_true(_names(gull.theft_tip("es", way).to_lower(), "espántala"), gull.theft_tip("es", way))
		assert_true(_names(gull.theft_tip("es", way), "jaba amarrá"), gull.theft_tip("es", way))
		assert_true(_names(gull.theft_tip("en", way).to_lower(), "shoo it first"), gull.theft_tip("en", way))
		assert_true(_names(gull.theft_tip("en", way), "tied bundle"), gull.theft_tip("en", way))
	for line: DialogueLineData in OtrosOjos.ways().pool(&"rayo"):
		assert_true(_names(line.text_es, "l piso"), line.text_es)
		assert_true(_names(line.text_en, "Get down|get down"), line.text_en)
	for line: DialogueLineData in OtrosOjos.ways().pool(&"smoke_sign"):
		assert_true(_names(line.text_es.to_lower(), "humo"), line.text_es)
		assert_true(_names(line.text_es, "por allá|Por allá|pa'llá"), line.text_es)
	for line: DialogueLineData in OtrosOjos.ways().pool(&"norte_2"):
		assert_true(_names(line.text_es, "agua|destilador"), "no sun, no water: %s" % line.text_es)
		assert_true(_names(line.text_es, "mar"), "and the sea grows: %s" % line.text_es)


func _names(words: String, any_of: String) -> bool:
	for one: String in any_of.split("|"):
		if words.contains(one):
			return true
	return false


func test_the_gulls_tip_fits_the_notice_whatever_it_took() -> void:
	for locale: String in ["es", "en"]:
		var longest: String = ""
		for id: StringName in GameState.content.list_ids(&"items"):
			var item := GameState.content.get_entry(&"items", id) as ItemData
			var stolen: bool = gull.steal_item_tags.any(func(tag: DataEnums.ItemTag) -> bool: return item.tags.has(tag))
			if stolen and HudStyle.text_px(item.get_display_name(locale)) > HudStyle.text_px(longest):
				longest = item.get_display_name(locale)
		assert_false(longest.is_empty(), "a gull takes food")
		for way: int in gull.theft_tip_ways():
			var told: String = HudText.load_default().line(&"stolen", locale) % [gull.get_display_name(locale), longest]
			assert_lte(Letra.wrap("%s %s" % [told, gull.theft_tip(locale, way)], HudNotice.TEXT_PX).size(), HudNotice.ROWS_MAX, gull.theft_tip(locale, way))


func test_solo_each_crossing_speaks_of_the_sargassum_in_other_words() -> void:
	var ways: Array[String] = _spanish(Crossing.SARGASSUM_LINE)
	for run: int in ways.size() + 1:
		var crossing := _sea([CrossingBeat.create(20.0, K.DEBRIS, 0, CrossingBeat.SARGASSUM)])
		CrossingRig.run(crossing, 20.0 - crossing.tuning.hazard_lead_s + 0.2)
		assert_eq(crossing.sargassum_line("es"), ways[run % ways.size()], "crossing %d" % (run + 1))
		assert_eq(crossing.sargassum_line("es"), ways[run % ways.size()], "the same words while they show")


func test_solo_what_sank_is_told_in_other_words() -> void:
	var ways: Array[String] = _spanish(overboard.sank)
	for run: int in ways.size():
		var crossing := _sea()
		crossing.overboard.sank_at[1] = crossing.elapsed_s
		assert_eq(crossing.overboard.line_for(crossing, 1, "es"), ways[run], "crossing %d" % (run + 1))


func test_solo_the_ropes_hold_and_no_crossing_begins_with_the_last_ones_words() -> void:
	var read: Array[String] = []
	for run: int in 3:
		var crossing := _sea()
		for hit: int in 2:
			crossing.ropes.pulled.fill(1.0)
			crossing.ropes.take(crossing, 5.0)
			var line: String = crossing.ropes.line_for(crossing, "es")
			assert_false(read.has(line), "crossing %d, hit %d: %s" % [run + 1, hit + 1, line])
			assert_eq(crossing.ropes.line_for(crossing, "en"), ropes.held_en[ropes.held_es.find(line)], "the same in English")
			read.append(line)
	assert_eq(read[0], ropes.held_es[0], "the plain one first")


func test_solo_without_a_memory_the_ropes_take_turns() -> void:
	var session := CrossingRig.make_session(self, 1)
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 60.0, [])
	for hit: int in ropes.held_es.size() + 1:
		crossing.ropes.pulled.fill(1.0)
		crossing.ropes.take(crossing, 0.1)
		assert_eq(crossing.ropes.line_for(crossing, "es"), ropes.held_es[hit % ropes.held_es.size()], "hit %d" % (hit + 1))


func test_solo_the_gull_robs_a_returning_player() -> void:
	var rig := PeopleRig.new(self, "test_disco_rayao_solo")
	rig.before()
	var told: Array[String] = []
	for run: int in 3:
		var shell: GameShell = rig.shell()
		assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
		var body: PlayerBody = shell.session.body(1)
		body.inventory.add(&"coco", 1)
		shell.hud.notice.clear()
		assert_eq(CreatureWorld.new().take_held(body, &"seagull"), &"coco")
		told.append(shell.hud.notice.shown_text())
		assert_string_ends_with(told[run], gull.theft_tip("es", run), "run %d" % (run + 1))
		RecuerdosKeeper.of(shell.session).close_run(RunSummary.new())
		shell.free()
	rig.after()
