extends GutTest
## otra-vez-en-la-libreta (libreta "People you already know", npcs-dialogue "The NPC in the libreta") with
## exactly 1 player, offline (no hosting, no port, no second peer), through the real shell: the first run
## writes about Ramón as somebody new; the next ones as somebody known, each in other words; a feat is
## written in other words than the last time; and the pools every run reads from are long enough.

const RAMON: StringName = &"ramon"
const PICUA: StringName = &"break_picua"
## Everybody the libreta writes about.
const PEOPLE: Array[StringName] = [&"alfredo", &"caridad", &"dayana", &"el_chino", &"los_del_motor", &"marisol",
	&"otros_balseros", &"papo", RAMON, &"senora_del_cayo", &"tania", &"tomas", &"turista", &"yamile", &"yunior", &"yusnavy"]
## The libreta card's caps for an island's line (test_libreta.gd).
const LINE_CHARS: int = 125
const LINE_WRAP: int = 5

var rig: PeopleRig
var shell: GameShell


func before_each() -> void:
	rig = PeopleRig.new(self, "test_otra_vez_en_la_libreta_solo")
	rig.before()


func after_each() -> void:
	rig.after()


func _start() -> void:
	shell = rig.shell()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")


# What this run's libreta wrote under the note `key`, or an empty name.
func _noted(key: StringName) -> StringName:
	for entry: Dictionary in LibretaKeeper.of(shell.session).book().entries:
		if entry.get("note", &"") == key:
			return entry["id"]
	return &""


func _end_run() -> void:
	LibretaKeeper.close(shell.session, RunSummary.new())
	shell.free()
	shell = null
	NetManager.leave()
	NetManager.start_solo()


func test_solo_somebody_met_in_an_earlier_run_is_not_written_down_as_new() -> void:
	var written: Array[StringName] = []
	for run: int in 5:
		_start()
		await rig.go_to(shell, 3)
		assert_not_null(NpcKeeper.of(shell.session).body_of(RAMON), "on the first reef")
		PeopleRig.talk(shell, RAMON)
		PeopleRig.talk(shell, RAMON)
		written.append(_noted(&"npc_ramon"))
		_end_run()
	assert_true(String(written[0]).begins_with("ramon_libreta_") and not String(written[0]).contains("known"), "the first run: somebody new, %s" % written[0])
	var known: Dictionary[StringName, bool] = {}
	for run: int in range(1, 4):
		assert_true(String(written[run]).begins_with("ramon_libreta_known_"), "run %d: an old acquaintance, %s" % [run + 1, written[run]])
		known[written[run]] = true
	assert_eq(known.size(), 3, "three runs, three lines: %s" % [written])
	assert_eq(written[4], written[1], "all read: the one read longest ago")


func test_solo_a_feat_is_written_in_other_words_the_next_time() -> void:
	var written: Array[StringName] = []
	for run: int in 4:
		_start()
		shell.session.tell_feat(PICUA)
		shell.session.tell_feat(PICUA)
		written.append(_noted(&"feat_break_picua"))
		assert_true(shell.session.run_record.has_flag(StringName(RunRecord.FEAT_FLAG % PICUA)), "the feat counts the same")
		_end_run()
	assert_eq(written, [PICUA, &"break_picua_2", &"break_picua_3", PICUA] as Array[StringName], "once a run, and each run another way")


func test_everybody_the_libreta_writes_about_has_words_for_somebody_known() -> void:
	for id: StringName in PEOPLE:
		assert_true(Conocidos.remembers(id), "%s remembers" % id)
		var pool := DeathLines.from_catalog(GameState.content, StringName(NpcKeeper.LIBRETA_ID % id))
		assert_eq(pool.count(NpcKeeper.LIBRETA_KNOWN_STATE), 3, "%s: three lines" % id)
		for line: DialogueLineData in pool.pool(NpcKeeper.LIBRETA_KNOWN_STATE):
			for text: String in [line.text_es, line.text_en]:
				assert_false(text.is_empty(), "%s in both languages" % line.id)
				assert_lte(text.length(), LINE_CHARS, "%s: %d characters" % [line.id, text.length()])
				assert_lte(SignNote.wrap_count(text), LINE_WRAP, "%s fits the card" % line.id)
	for id: StringName in GameState.content.list_ids(&"npcs"):
		if GameState.content.get_entry(&"dialogue", StringName(NpcKeeper.LIBRETA_ID % id)) != null:
			assert_true(PEOPLE.has(id), "%s is checked here" % id)


func test_every_feat_has_three_ways_and_each_fits_the_card() -> void:
	var feats := FeatLines.standard()
	for key: StringName in feats.lines:
		assert_eq(feats.ways(key), 3, "%s: three ways" % key)
		for way: int in feats.ways(key):
			var line := feats.line_for(key, way)
			for text: String in [line.text_es, line.text_en]:
				assert_false(text.is_empty(), "%s in both languages" % line.id)
				assert_lte(text.length(), LINE_CHARS, "%s: %d characters" % [line.id, text.length()])
				assert_lte(SignNote.wrap_count(text), LINE_WRAP, "%s fits the card" % line.id)
	assert_eq(feats.ways(&"kill_land_crab"), 0, "a crab is no feat")
	assert_null(feats.line_for(&"kill_land_crab"))


# Eight runs to the same stop read eight lines, and sixteen seeds open on sixteen promises.
func test_solo_eight_runs_read_eight_lines_of_a_stop() -> void:
	var lines := DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID)
	for index: int in range(Libreta.FIRST_STOP, Journey.island_count() + 1):
		var read := PackedStringArray()
		for run: int in 8:
			var book := Libreta.open(run * 31 + 5, 0, lines)
			book.read_before = read.duplicate()
			var id: String = String(book.write_arrival(index, 1)["id"])
			assert_false(read.has(id), "stop %d, run %d: %s was read before" % [index, run + 1, id])
			read.append(id)
	var promises: Dictionary[StringName, bool] = {}
	for run_seed: int in 16:
		promises[Libreta.open(run_seed, 0, lines).promise().id] = true
	assert_eq(promises.size(), 16)
