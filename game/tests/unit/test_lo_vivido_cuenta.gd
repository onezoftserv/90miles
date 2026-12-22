extends GutTest
## lo-vivido-cuenta (endings-progression "What a run leaves counted"): what a run's end adds to the lifetime
## counts. The reading by itself, then with exactly 1 player, offline, through the shell: a landing nobody
## spoiled, a capture that the run remembers, a feat, and the profile's file. And a client who joins after it all
## happened, who counts what the host does.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TIGER: StringName = &"el_tigre"

var settings_path: String = UserTmp.path("test_lo_vivido_cuenta_settings.cfg")
var harness: NetHarness = null


func before_each() -> void:
	_forget()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	if harness != null:
		harness.teardown()
		harness = null
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _ended(landed: bool, dead: bool = false, flags: Array[StringName] = []) -> RunSummary:
	var summary := RunSummary.new()
	summary.landed = landed
	summary.entries = [{"peer": 1, "dead": dead}, {"peer": 7, "dead": not dead}]
	for flag: StringName in flags:
		summary.flags[flag] = true
	return summary


func _counts(summary: RunSummary, kills: Dictionary[StringName, int] = {}) -> Array[String]:
	return LifetimeCounts.of_run(summary, 1, kills, GameState.content)


# --- the reading ------------------------------------------------------------------------------------

func test_a_landing_is_counted_by_how_it_was_lived() -> void:
	assert_eq(_counts(_ended(true)), ["landed_alive", "landed_free", "landed_clean"] as Array[String])
	assert_eq(_counts(_ended(true, false, [RunRecord.CAUGHT_FLAG])), ["landed_alive", "landed_clean"] as Array[String], "somebody was caught")
	assert_eq(_counts(_ended(true, false, [RunRecord.HUNTED_FLAG])), ["landed_alive", "landed_free"] as Array[String], "an animal was killed, or caught to eat")
	assert_eq(_counts(_ended(true, true)), [] as Array[String], "the party landed, this player did not")
	assert_eq(_counts(_ended(false)), [] as Array[String], "no landing")


func test_a_creature_driven_off_counts_only_when_it_was_spared() -> void:
	var off: StringName = RunRecord.FEAT_FLAG % "drive_off_el_tigre"
	var dead: StringName = RunRecord.FEAT_FLAG % "kill_el_tigre"
	assert_eq(_counts(_ended(false, false, [off]), {&"land_crab": 2}), ["feat_drive_off_el_tigre"] as Array[String], "in a lost run too")
	assert_eq(_counts(_ended(false, false, [off, dead]), {TIGER: 1}), ["feat_kill_el_tigre"] as Array[String])


func test_favours_and_scenes_are_counted_by_name() -> void:
	var flags: Array[StringName] = [NpcTalk.DONE_FLAG % "ramon_la_nasa", SetPieceSites.flag_of(&"the_wedding", &"brindar"),
		SetPieceSites.flag_of(&"la_cola", &"colarse"), SetPieceSites.flag_of(&"radio_contest", &"llamar"), RunRecord.DOMINOES_FLAG]
	var counted: Array[String] = _counts(_ended(false, false, flags))
	counted.sort()
	assert_eq(counted, ["favour_ramon_la_nasa", "scene_dominoes_night", "scene_la_cola_colarse", "scene_radio_contest_llamar", "scene_the_wedding_brindar"] as Array[String])


# A name too long would be dropped by the profile without a word.
func test_every_name_the_game_can_count_fits_the_profile() -> void:
	var summary := _ended(true)
	for key: StringName in FeatLines.standard().lines:
		summary.flags[StringName(RunRecord.FEAT_FLAG % key)] = true
	for id: StringName in GameState.content.list_ids(&"npcs"):
		for favour: QuestData in (GameState.content.get_entry(&"npcs", id) as NpcData).quests:
			summary.flags[StringName(NpcTalk.DONE_FLAG % favour.id)] = true
	for id: StringName in GameState.content.list_ids(SetPieceSites.SET_PIECES):
		for choice: ChoiceData in (GameState.content.get_entry(SetPieceSites.SET_PIECES, id) as SetPieceData).choices:
			summary.flags[SetPieceSites.flag_of(id, choice.id)] = true
	summary.flags[RunRecord.DOMINOES_FLAG] = true
	var counted: Array[String] = _counts(summary)
	assert_eq(counted.size(), 3 + summary.flags.size(), "each counted once")
	for key: String in counted:
		assert_true(key.length() <= Perfil.MAX_COUNT_KEY, key)
	for flag: StringName in summary.flags:
		assert_true(CoopSession.is_flag_name(String(flag)), "%s reaches every peer" % flag)


# --- exactly 1 player, offline, through the shell -----------------------------------------------------

func _solo() -> GameShell:
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func _close(shell: GameShell) -> Perfil:
	shell.travel.set(LibretaKeeper.LANDED_FLAG, true)
	var summary := RunSummary.collect(shell.session, 6, 9, 60.0, null, GameState.content)
	LibretaKeeper.of(shell.session).close_run(summary)
	return Perfil.load_from(Perfil.path_beside(settings_path))


func test_solo_a_quiet_landing_reaches_the_profile() -> void:
	var read := _close(_solo())
	assert_eq(read.landings, 1)
	for key: String in [LifetimeCounts.LANDED_ALIVE, LifetimeCounts.LANDED_FREE, LifetimeCounts.LANDED_CLEAN]:
		assert_eq(read.count_of(key), 1, key)


func test_solo_a_capture_a_feat_and_a_kill_are_remembered_to_the_end() -> void:
	var shell := _solo()
	var body: PlayerBody = shell.session.body(1)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	CaptureRules.capture(body, body, (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol)
	CaptureScene.of(shell.session).on_captured(body, null)
	assert_true(shell.session.run_record.has_flag(RunRecord.CAUGHT_FLAG))
	CaptureRules.release(body)
	shell.session.tell_feat(&"drive_off_el_tigre")
	shell.session.tell_feat(&"kill_land_crab")
	shell.session.run_record.set_flag(RunRecord.HUNTED_FLAG)
	var read := _close(shell)
	assert_eq(read.count_of(LifetimeCounts.LANDED_ALIVE), 1)
	assert_eq(read.count_of(LifetimeCounts.LANDED_FREE), 0, "caught once, however it ended")
	assert_eq(read.count_of(LifetimeCounts.LANDED_CLEAN), 0)
	assert_eq(read.count_of("feat_drive_off_el_tigre"), 1)
	assert_eq(read.count_of("feat_kill_land_crab"), 0, "a crab is no feat")


# By a blow, by hand and by a kick: what is eaten was an animal, whether it is a kill for the album or not.
func test_solo_every_way_to_an_animals_meat_is_remembered() -> void:
	var session := _solo().session
	var body: PlayerBody = session.body(1)
	for id: StringName in [&"land_crab", &"hutia", &"iguana", &"crab_nest"]:
		session.run_record.clear_flag(RunRecord.HUNTED_FLAG)
		var animal: Creature = session.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, body.position)
		animal.set_physics_process(false)
		animal.world = CreatureWorld.new()
		animal.world.record = session.run_record
		assert_false(session.run_record.has_flag(RunRecord.HUNTED_FLAG), "%s met, and left alone" % id)
		if id == &"land_crab":
			assert_true(animal.struck(100.0, body))
		else:
			assert_true(animal.brain.shoo(animal, body), id)
		assert_true(session.run_record.has_flag(RunRecord.HUNTED_FLAG), id)


# --- two players -------------------------------------------------------------------------------------

func test_a_client_who_joins_afterwards_counts_what_the_host_does() -> void:
	harness = NetHarness.new(self)
	var host := harness.add_host()
	host.run_record.set_flag(RunRecord.CAUGHT_FLAG)
	host.run_record.set_flag(RunRecord.HUNTED_FLAG)
	host.run_record.count_kill(TIGER)
	host.tell_feat(&"drive_off_el_viejo")
	host.tell_feat(&"drive_off_el_tigre")
	var client: CoopSession = await harness.join()
	assert_not_null(client)
	if client == null:
		return
	var known := func() -> bool: return client.run_record.has_flag(RunRecord.CAUGHT_FLAG) and client.run_record.kill_count(TIGER) == 1
	assert_true(await wait_until(known, NetHarness.TIMEOUT_S))
	var read: Array = []
	for session: CoopSession in [host, client]:
		var summary := RunSummary.new()
		summary.landed = true
		summary.entries = [{"peer": session.multiplayer.get_unique_id(), "dead": false}]
		summary.flags = session.run_record.flags.duplicate()
		read.append(LifetimeCounts.of_run(summary, session.multiplayer.get_unique_id(), session.run_record.kills, GameState.content))
	assert_eq(read[0], ["landed_alive", "feat_drive_off_el_viejo"] as Array[String])
	assert_eq(read[1], read[0])
