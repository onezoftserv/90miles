extends GutTest
## la-misma-piedra (endings-progression "What to do next time", "One-liner picked by the run seed"): a player who
## ends one run after another the same way reads something new each time. Exactly one player, offline, unless a
## test says otherwise.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const LEAD: String = "Pa' que no te pase otra vez: "
const LEAD_AGAIN: String = "Otra vez la misma piedra. A ver si con esto: "

var settings_path: String = UserTmp.path("test_la_misma_piedra_settings.cfg")


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# One run through the whole shell with the same seed, ended by `cause`: its summary's tip line and entry.
func _run(cause: StringName) -> Dictionary:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.meters.solo = true
	# A keepsake the runs before won may stand them up, or keep them lying longer.
	for again: int in 4:
		if not body.meters.dead:
			body.meters.harm(body.meters.health + 1.0, cause)
			body.meters.tick(60.0, MeterContext.new())
	await wait_process_frames(2)
	assert_eq(shell.flow, GameShell.Flow.SUMMARY)
	var screen := shell.screen as SummaryScreen
	var entry: Dictionary = screen.summary.entries[0].duplicate()
	entry["shown"] = screen.tips()[0]
	shell.back_to_title()
	shell.free()
	return entry


func _texts(cause: StringName) -> Array[String]:
	var found: Array[String] = []
	for line: DialogueLineData in DeathLines.tips_of(cause, GameState.content):
		found.append(line.text_es)
	return found


func _made_of(entries: Array[Dictionary]) -> RunSummary:
	var made := RunSummary.new()
	made.entries = entries
	return made


func _dead(cause: StringName, peer: int) -> Dictionary:
	return {"name": "Balsero", "dead": true, "cause": cause, "cause_label": DeathCause.label(cause, GameState.content), "line": "", "line_id": &"death_thirst_1", "peer": peer, "tip": "la de la semilla"}


func test_six_thirsts_in_a_row_say_six_things() -> void:
	var tips: Array[String] = []
	var lines: PackedStringArray = []
	for run: int in 6:
		var entry: Dictionary = await _run(&"thirst")
		tips.append(entry["tip"])
		assert_false(lines.has(String(entry["line_id"])), "run %d has a joke of its own" % (run + 1))
		lines.append(String(entry["line_id"]))
		assert_eq(entry["shown"], (LEAD_AGAIN if run > 0 else LEAD) + entry["tip"])
	assert_eq(tips, _texts(&"thirst"), "from the first thing to know on")
	assert_eq((await _run(&"thirst"))["tip"], tips[0], "and then the one read longest ago")


func test_another_way_to_end_is_another_stone() -> void:
	await _run(&"thirst")
	var entry: Dictionary = await _run(&"drowning")
	assert_eq(entry["shown"], LEAD + _texts(&"drowning")[0])
	assert_eq((await _run(&"thirst"))["shown"], LEAD + _texts(&"thirst")[1], "what was read of it is still remembered")


func test_a_first_run_reads_as_before() -> void:
	var entry: Dictionary = await _run(&"thirst")
	assert_false(entry.has("again"))
	assert_eq(entry["line_id"], DeathLines.from_catalog(GameState.content).line_for(&"thirst", 3, 0).id, "the run seed's")
	assert_eq(entry["shown"], LEAD + _texts(&"thirst")[0])


func test_a_creature_with_only_its_counter_text_keeps_it() -> void:
	var made := _made_of([_dead(&"raya", 1)] as Array[Dictionary])
	var said: PackedStringArray = made.speak_anew(1, [], made.entries[0]["cause_label"], GameState.content, "es")
	assert_eq(made.entries[0]["tip"], "la de la semilla")
	assert_true(made.entries[0]["again"])
	assert_eq(said, PackedStringArray(["death_thirst_1", "hint_raya"]), "its joke, and the text of its own card")


func test_the_way_off_has_another_line_each_time() -> void:
	var arrivals := DeathLines.from_catalog(GameState.content, DeathLines.SURVIVOR_ID)
	var read: PackedStringArray = []
	for run: int in arrivals.count(&"raft"):
		var made := RunSummary.new()
		made._told = read.duplicate()
		made.add_survivor("Balsero", 1, &"raft", 5, arrivals, GameState.content, "es")
		var said: PackedStringArray = made.speak_anew(1, read, "", GameState.content, "es")
		assert_eq(said.size(), 1)
		assert_false(read.has(said[0]), said[0])
		assert_eq(made.entries[0]["line_id"], StringName(said[0]))
		assert_false(made.entries[0].has("tip"))
		read.append_array(said)


# con-los-brazos: whoever swam in, because the raft broke under them, reads the next line of the swimmers.
func test_who_swam_in_keeps_the_swimmers_lines() -> void:
	var arrivals := DeathLines.from_catalog(GameState.content, DeathLines.SURVIVOR_ID)
	var made := RunSummary.new()
	made._told = ["arrival_wrecked_1"]
	made.add_survivor("Balsero", 1, &"raft", 0, arrivals, GameState.content, "es", true)
	assert_eq(made.entries[0]["line_id"], &"arrival_wrecked_2")
	assert_eq(made.speak_anew(1, ["arrival_wrecked_1"], "", GameState.content, "es"), PackedStringArray(["arrival_wrecked_2"]))


# Two players: nobody's own reading changes a one-liner, which every screen shows, and each reads a tip of their own.
func test_with_a_friend_the_joke_is_the_same_on_every_screen() -> void:
	var made := _made_of([_dead(&"thirst", 1), _dead(&"thirst", 7)] as Array[Dictionary])
	made.speak_anew(7, ["death_thirst_1", "tip_thirst_1"], "", GameState.content, "es")
	assert_eq(made.entries[1]["line_id"], &"death_thirst_1")
	assert_eq(made.entries[1]["tip"], _texts(&"thirst")[1])


func test_nobody_to_speak_to_changes_nothing() -> void:
	var made := _made_of([_dead(&"thirst", 0)] as Array[Dictionary])
	assert_eq(made.speak_anew(0, [], "", GameState.content, "es"), PackedStringArray(["death_thirst_1"]), "the joke is read all the same")
	assert_eq(made.entries[0]["tip"], "la de la semilla")


func test_a_run_cut_at_sea_reads_nothing_of_the_way_off() -> void:
	var made := RunSummary.new()
	made.add_survivor("Balsero", 5, &"raft", 0, DeathLines.from_catalog(GameState.content, DeathLines.SURVIVOR_ID), GameState.content, "es")
	made.cut_short()
	assert_eq(made.speak_anew(5, [], "", GameState.content, "es"), PackedStringArray())
	assert_eq(made.entries[0]["line"], "")


# A cutter sent them home at the end: the ending takes the way off from their row, so nobody reads its line.
func test_a_run_sent_back_reads_nothing_of_the_way_off() -> void:
	var made := RunSummary.new()
	made.add_survivor("Balsero", 1, &"raft", 0, DeathLines.from_catalog(GameState.content, DeathLines.SURVIVOR_ID), GameState.content, "es")
	assert_eq(made.speak_anew(1, [], "", GameState.content, "es", true), PackedStringArray(["tip_devuelto_1"]), "only how not to be taken home (lo-prometido-es-deuda)")
	assert_eq(made.speak_anew(1, [], "", GameState.content, "es"), PackedStringArray(["arrival_raft_1"]))


func test_the_common_ends_have_more_than_one_thing_to_say() -> void:
	assert_gte(_texts(&"thirst").size(), 6)
	assert_gte(_texts(&"drowning").size(), 6)
	assert_gte(_texts(&"hunger").size(), 3)
	for cause: StringName in [&"thirst", &"drowning", &"hunger"]:
		for line: DialogueLineData in DeathLines.tips_of(cause, GameState.content):
			assert_lte(maxi(line.text_es.length(), line.text_en.length()), 160, line.id)


func test_the_profile_remembers_every_line_that_takes_turns() -> void:
	var turning: int = 0
	for id: StringName in [Libreta.CONTENT_ID, DeathLines.CONTENT_ID, DeathLines.SURVIVOR_ID, DeathLines.TIPS_ID]:
		for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", id) as DialogueData).states:
			if not [Libreta.PROMISE_KEPT, Libreta.PROMISE_OWED, Libreta.CAPTURED, Libreta.CAPTURED_US, Libreta.LANDED_AGAIN, Libreta.LANDED_OFTEN, Libreta.LEFT_NOTE, Libreta.LEFT_DEFAULT].has(state.state):
				turning += state.lines.size()
	turning += Nombretes.standard().ids().size()
	assert_lte(turning, Perfil.MAX_READ)


# A tip that names a number is only as good as the number: whoever changes one of these rereads the tip.
func test_what_the_tips_say_is_true() -> void:
	var survival := load("res://resources/survival_tuning.tres") as SurvivalTuning
	assert_eq(survival.thirst_sun_factor, 2.0, "tip_thirst_3")
	assert_eq(survival.thirst_swim_factor, 3.0, "tip_thirst_3")
	assert_eq(survival.hunger_work_factor, 2.0, "tip_hunger_2")
	var crafting := load("res://resources/crafting_tuning.tres") as CraftingTuning
	assert_eq(crafting.rain_max_cups, 3, "tip_thirst_4")
	assert_eq(crafting.nailon_from_island, 3, "tip_thirst_5")
	var revives: Array[ItemUseData] = (GameState.content.get_entry(&"items", &"coco") as ItemData).uses.filter(func(use: ItemUseData) -> bool:
		return use.effects.any(func(effect: EffectData) -> bool: return effect.kind == EffectData.Kind.REVIVE))
	assert_eq(revives.size(), 1, "tip_thirst_6")
	assert_true(revives[0].conditions.any(func(needs: ConditionData) -> bool: return needs.capability == DataEnums.Capability.OPEN_COCONUT), "tip_thirst_6 names the knife")
	var sea := load("res://resources/crossing_tuning.tres") as CrossingTuning
	assert_eq(sea.refloat_item, &"driftwood", "tip_drowning_3")
	assert_eq(sea.refloat_count, 2, "tip_drowning_3")
	assert_eq(FloatTable.standard().row_for(&"inner_tube").sea_drain_factor, 0.5, "tip_drowning_7")
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	assert_true(raft.dump_triggers.has(RouteData.DumpTrigger.SQUALL), "tip_drowning_4")
