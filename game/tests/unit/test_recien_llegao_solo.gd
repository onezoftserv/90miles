extends GutTest
## recien-llegao (audio "The last seconds of a whole party are heard", "The heavy find is heard going aboard", "A prize
## that completes something is the big one", "People at sea speak with an instrument", "A dead friend's crab is heard
## putting its load down") with exactly 1 player, offline, and then in one session with others and no network: each
## thing once, nothing for what was so already. The patrol's own news is in test_recien_llegao_guardia_solo.gd.
## Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const RECUERDOS_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const COMPANY: CompanySoundTuning = preload("res://resources/company_sounds.tres")
const HANDS: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const MENUS: MenuSoundTuning = preload("res://resources/menu_sounds.tres")
const SEA: SeaSoundTuning = preload("res://resources/sea_sounds.tres")
const K := CrossingBeat.Kind
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const PEPE: int = 12
const HOME: Vector2 = Vector2(200.0, 200.0)
const TILE: float = 16.0
const STEP_S: float = 0.1
const NONE: Array[StringName] = []
const MOTOR: StringName = &"wreck_motor"


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	## Each one-shot: [id, db, pan, pitch, take].
	var shots: Array[Array] = []
	var loops: Dictionary[StringName, float] = {}

	func play_ui(id: StringName, pitch: float = 1.0) -> void:
		shots.append([id, 0.0, 0.0, pitch, -1])

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0, 1.0, -1])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, pan, pitch, take])

	func set_loop_level(id: StringName, level: float) -> void:
		loops[id] = level

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func count(id: StringName) -> int:
		return shots.filter(func(shot: Array) -> bool: return shot[0] == id).size()


var settings_path: String = UserTmp.path("test_recien_llegao.cfg")
var ear: Ear
var session: CoopSession
var alarms: AlarmSounds
var signs: SeaSigns
var hud: CrossingHud


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ear = Ear.new()
	add_child_autofree(ear)
	_forget()


func after_each() -> void:
	Habla.set_locale("es")
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# What was heard since the last look.
func _heard() -> Array[StringName]:
	var list: Array[StringName] = []
	for shot: Array in ear.shots:
		list.append(shot[0])
	ear.shots.clear()
	return list


# The host's player and `others`, side by side on a beach.
func _party(others: Array[int]) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var ground := GridTerrain.new()
	ground.fill_rect(Rect2i(0, 0, 60, 60), DataEnums.Terrain.BEACH)
	for peer: int in others:
		session._add_player(peer)
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		body.player_input.enabled = false
		body.auto_advance = false
		body.set_physics_process(false)
		body.terrain = ground
		body.position = HOME
		body.meters.solo = others.is_empty()


func _alarm(of: CoopSession, peer: int = HOST) -> void:
	alarms = AlarmSounds.new()
	alarms.out.audio = ear
	alarms.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	add_child_autofree(alarms)
	alarms.set_process(false)
	alarms.bind(of, peer)


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		alarms.step(STEP_S)


# Health to 0 as a hit takes it: a last stand alone, on the ground with somebody else in the party.
func _fall(peer: int) -> void:
	var meters := session.body(peer).meters
	meters.add(DataEnums.Meter.HEALTH, -meters.health)


func _seconds_left(peer: int = HOST) -> float:
	alarms.step(STEP_S)
	assert_eq(session.body(peer).meters.downed or session.body(peer).meters.last_stand, true)
	return ear.loops.get(&"last_stand", 0.0)


# --- the data -------------------------------------------------------------------------------------

func test_every_sound_they_name_is_in_the_bank() -> void:
	for tuning: Resource in [ALARMS, COMPANY, HANDS, MENUS, SEA]:
		assert_eq(tuning.call(&"problems"), PackedStringArray(), tuning.resource_path)
	var strait := EstrechoTuning.standard()
	var ids: Array[StringName] = [ALARMS.record_id, COMPANY.laid_id, HANDS.lift_id, MENUS.prize_big_id, strait.fisherman_talk_sound_id]
	for encounter: EncounterTuning in CrossingTuning.standard().encounters:
		if not encounter.talk_sound_id.is_empty():
			ids.append(encounter.talk_sound_id)
	for id: StringName in ids:
		assert_not_null(ear.bank.entry(id), "%s is in the sound bank" % id)
	assert_lt(ALARMS.record_db, 0.0, "softer than a feat")


# --- the seconds left on the ground ---------------------------------------------------------------

func test_solo_the_seconds_a_lone_player_has_left_are_loud_from_the_first() -> void:
	_party([])
	_alarm(session)
	_fall(HOST)
	assert_true(session.body(HOST).meters.last_stand)
	assert_eq(_seconds_left(), 1.0)


func test_a_whole_party_down_hears_its_seconds_and_the_last_ones_louder() -> void:
	_party([TITA, PEPE])
	_alarm(session)
	_fall(HOST)
	_fall(TITA)
	assert_eq(_seconds_left(), 0.0, "Pepe stands: he is the one to come")
	_fall(PEPE)
	var me := session.body(HOST).meters
	assert_gt(me.downed_time_left_s, 60.0)
	assert_eq(_seconds_left(), ALARMS.last_stand_far, "from now on it is up to each")
	me.downed_time_left_s = ALARMS.last_stand_loud_s + 0.5
	assert_eq(_seconds_left(), ALARMS.last_stand_far)
	me.downed_time_left_s = ALARMS.last_stand_loud_s
	assert_eq(_seconds_left(), 1.0, "hurry")
	session.body(TITA).meters.downed = false
	assert_eq(_seconds_left(), 0.0, "she drank hers: there is somebody to ask")


func test_the_seconds_stop_for_whoever_stands_up_or_dies() -> void:
	_party([TITA])
	_alarm(session)
	_fall(HOST)
	_fall(TITA)
	assert_eq(_seconds_left(), ALARMS.last_stand_far)
	session.body(HOST).meters.downed = false
	alarms.step(STEP_S)
	assert_eq(ear.loops[&"last_stand"], 0.0, "up again")
	session.body(HOST).meters.downed = true
	assert_eq(_seconds_left(), ALARMS.last_stand_far)
	session.body(HOST).meters.dead = true
	alarms.step(STEP_S)
	assert_eq(ear.loops[&"last_stand"], 0.0, "whoever only watches is not in a hurry")


func test_each_hears_their_own_seconds() -> void:
	_party([TITA])
	_alarm(session, TITA)
	_fall(HOST)
	_fall(TITA)
	session.body(HOST).meters.downed_time_left_s = 5.0
	session.body(TITA).meters.downed_time_left_s = 60.0
	assert_eq(_seconds_left(TITA), ALARMS.last_stand_far)
	session.body(TITA).captive = true
	alarms.step(STEP_S)
	assert_eq(ear.loops[&"last_stand"], 0.0, "nobody drinks in the guard's hands")


func test_a_party_that_is_caught_has_a_scene_and_no_clock() -> void:
	_party([TITA])
	_alarm(session)
	_fall(HOST)
	alarms.step(STEP_S)
	assert_eq(ear.loops.get(&"last_stand", 0.0), 0.0, "Tita may come")
	session.body(TITA).captive = true
	assert_eq(_seconds_left(), ALARMS.last_stand_far, "nobody is free to come")
	IslandArrival.hold(session.body(HOST))
	alarms.step(STEP_S)
	assert_eq(ear.loops[&"last_stand"], 0.0, "the scene holds everybody out of play, and nobody drinks in it")


# The hand that goes to the cup is heard already, as any slot that is chosen: nothing was added (design.md).
func test_solo_the_hand_that_finds_the_cup_ticks_by_itself() -> void:
	_party([])
	var me := session.body(HOST)
	me.inventory.add(&"driftwood", 1)
	me.inventory.add(&"rain_cup", 1)
	var run_hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(run_hud)
	run_hud.bind(session, HOST, true)
	run_hud.strip._process(0.01)
	AudioManager.reset_guard()
	var ticks: Array[StringName] = []
	var note: Callable = func(id: StringName) -> void: ticks.append(id)
	AudioManager.sfx_played.connect(note)
	_fall(HOST)
	run_hud.strip._process(0.01)
	run_hud.strip._process(0.01)
	AudioManager.sfx_played.disconnect(note)
	assert_eq(run_hud.strip.selected, 1)
	assert_eq(ticks.count(&"ui_tick"), 1)


# --- the heavy find ---------------------------------------------------------------------------------

func _hands(peer: int) -> HandSounds:
	var hands := HandSounds.new()
	hands.out.audio = ear
	add_child_autofree(hands)
	hands.set_process(false)
	hands.bind(session, peer)
	for i: int in 25:
		hands.step(STEP_S)
	return hands


# A solo run on the coast cay by night, her raft finished, with `items` lying beside it.
func _by_the_raft(items: Array[StringName]) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	session.body(HOST).player_input.enabled = false
	shell.island.with_creatures = false
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.launched = 100.0
	result.maximum = 100.0
	result.integrity = 90.0
	shell.travel._results.append(result)
	shell.travel.travel(&"coast_cay")
	await wait_process_frames(2)
	var raft := session.get_node(NodePath(SandbarIsland.RAFT_NAME)) as Raft
	session.body(HOST).global_position = raft.work_point.global_position
	for item: StringName in items:
		HeavyLoads.of(session).lay(item, raft.position + Vector2(0.0, 16.0))
	return shell


func test_solo_the_heavy_find_is_lifted_aboard_before_the_raft_goes() -> void:
	for items: Array in [[MOTOR], []]:
		NetManager.start_solo()
		var shell: GameShell = await _by_the_raft(Array(items, TYPE_STRING_NAME, &"", null))
		var hands := _hands(HOST)
		ear.shots.clear()
		var order: Array[StringName] = []
		var gone: Array[bool] = []
		HeavyLoads.of(session).went_aboard.connect(func(find: HeavyLoad) -> void: gone.append(find.consumed))
		var note: Callable = func(id: StringName) -> void: order.append(id)
		AudioManager.sfx_played.connect(note)
		assert_true((session.get_node(^"Routes") as IslandRoutes).start_for(HOST, &"raft"), "to sea")
		AudioManager.sfx_played.disconnect(note)
		assert_eq(ear.count(&"heavy_lift"), items.size(), "%s" % [items])
		assert_eq(gone, [false] as Array[bool] if not items.is_empty() else [] as Array[bool], "told as it still lies there")
		hands.step(STEP_S)
		assert_eq(ear.count(&"heavy_drop"), 0, "and it does not fall")
		shell.free()
		NetManager.leave()


func test_with_others_whoever_is_near_hears_it_and_one_still_carried_is_put_down() -> void:
	await _by_the_raft([MOTOR])
	session._add_player(TITA)
	session.body(TITA).player_input.enabled = false
	session.body(TITA).global_position = session.body(HOST).global_position
	var hands := _hands(TITA)
	var keeper := HeavyLoads.of(session)
	var raft := session.get_node(NodePath(SandbarIsland.RAFT_NAME)) as Raft
	ear.shots.clear()
	keeper.tell_aboard(raft)
	assert_eq(_heard(), [&"heavy_lift"] as Array[StringName], "she hears it too")
	session.body(TITA).global_position += Vector2(80.0 * TILE, 0.0)
	keeper.tell_aboard(raft)
	assert_eq(_heard(), NONE, "from the other end of the island nobody does")
	session.body(TITA).global_position = session.body(HOST).global_position
	keeper.cargo_for(raft)[0].carriers.append(HOST)
	hands.step(STEP_S)
	assert_eq(_heard(), [&"heavy_lift"] as Array[StringName], "the host has it")
	# As the island does it at the launch: told, and loaded at once.
	keeper.tell_aboard(raft)
	keeper.load_cargo(raft)
	hands.step(STEP_S)
	assert_eq(_heard(), [&"heavy_drop"] as Array[StringName], "one in somebody's hands is heard put down, and not lifted as well")


# --- the prizes and what is closed ------------------------------------------------------------------

func test_solo_the_last_of_a_kind_is_the_big_prize() -> void:
	var one: Array[Sight] = [LoVisto.isles()[0]]
	for made: Callable in [RunPrize.sights, RunPrize.ways]:
		assert_eq(MENUS.sound_of(made.call(one, Vector2i(14, 15))), &"prize")
		assert_eq(MENUS.sound_of(made.call(one, Vector2i(15, 15))), &"prize_big", "every one of them")
	var oficio := GameState.content.get_entry(&"backgrounds", GameState.content.list_ids(&"backgrounds")[0]) as BackgroundData
	assert_eq(MENUS.sound_of(RunPrize.landed_as(oficio, 1)), &"prize")
	assert_eq(MENUS.sound_of(RunPrize.landed_as(oficio, 0)), &"prize_big")
	assert_eq(MENUS.sound_of(RunPrize.landed_as(oficio, 0, true)), &"prize", "a landing they did not live to see")


func test_solo_what_nobody_has_read_or_seen_says_no() -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.runs = 4
	perfil.add_count(LoVisto.isles()[0].keys[0])
	perfil.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	var menus: MenuSounds = shell.menu_sounds
	menus.audio = ear
	menus.set_process(false)
	var page := RECUERDOS_SCENE.instantiate() as RecuerdosScreen
	shell.add_child(page)
	page.show_profile(perfil)
	page.show_side(RecuerdosScreen.PageSide.ENDINGS)
	# The page that turns speaks for its own frame, when the last one turned over a tenth of a second ago.
	menus.step()
	menus.played.clear()
	page.ending_buttons()[0].pressed.emit()
	menus.step()
	assert_eq(menus.played.back(), &"refuse", "no ending read yet")
	page.show_side(RecuerdosScreen.PageSide.SEEN)
	menus.step()
	for at: int in 2:
		menus.played.clear()
		page.seen_page.buttons()[at].pressed.emit()
		menus.step()
		assert_eq(menus.played.back(), [&"ui_press", &"refuse"][at], "a cay seen is open, one not seen is not")
	# On a phone a tap is how a row is read.
	TouchNames.on = true
	menus.played.clear()
	page.seen_page.buttons()[1].pressed.emit()
	menus.step()
	TouchNames.on = false
	assert_does_not_have(menus.played, &"refuse")


# --- the record of a keepsake ------------------------------------------------------------------------

# A solo run of a profile with `runs` behind it, two crossings by raft of the three the Nudo asks for.
func _third_crossing(runs: int = 3) -> void:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.save()
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.keepsakes = PackedStringArray(["foto_familia"])
	perfil.runs = runs
	perfil.best_island = 2
	perfil.add_count("route_raft", 2)
	perfil.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	session.body(HOST).player_input.enabled = false
	shell.island.with_creatures = false
	_alarm(session)
	_run(ALARMS.settle_s + 1.0)
	assert_eq(ear.count(&"feat_done"), 0)
	ear.shots.clear()


func test_solo_a_record_completed_is_heard_once_after_the_deed() -> void:
	_third_crossing()
	RecuerdosKeeper.of(session).count("route_raft")
	assert_eq(RecuerdosKeeper.of(session).completed().size(), 1)
	_run(1.5)
	assert_eq(ear.count(&"feat_done"), 0, "the deed has a sound of its own")
	_run(1.5)
	assert_eq(ear.count(&"feat_done"), 1)
	assert_eq(ear.shots[-1][1], ALARMS.record_db, "softly")
	RecuerdosKeeper.of(session).count("route_raft")
	_run(5.0)
	assert_eq(ear.count(&"feat_done"), 1, "once")


func test_solo_a_feat_that_completes_it_says_it_for_both() -> void:
	_third_crossing()
	RecuerdosKeeper.of(session).count("route_raft")
	session.feat_heard.emit(&"drive_off_el_tigre")
	_run(5.0)
	assert_eq(ear.count(&"boss_won") + ear.count(&"feat_done"), 1)


func test_solo_on_a_first_run_there_is_no_record_to_complete() -> void:
	_third_crossing(0)
	RecuerdosKeeper.of(session).count("route_raft")
	_run(5.0)
	assert_eq(ear.count(&"feat_done"), 0)


func test_solo_a_run_gone_on_with_had_its_record_already() -> void:
	_third_crossing()
	RecuerdosKeeper.of(session).count("route_raft")
	_alarm(session)
	_run(6.0)
	assert_eq(ear.count(&"feat_done"), 0)


# The same run with Tita in it, and nothing heard yet.
func _third_crossing_with_a_friend() -> void:
	_third_crossing()
	session._add_player(TITA)
	session.body(TITA).player_input.enabled = false
	_run(ALARMS.settle_s + 1.0)
	ear.shots.clear()


func test_the_record_waits_for_whoever_lies_on_the_ground() -> void:
	_third_crossing_with_a_friend()
	session.body(TITA).meters.downed = true
	RecuerdosKeeper.of(session).count("route_raft")
	_run(6.0)
	assert_eq(ear.count(&"feat_done"), 0, "nobody cheers over a friend who is down")
	session.body(TITA).meters.downed = false
	_run(1.5)
	assert_eq([ear.count(&"back_up"), ear.count(&"feat_done")], [1, 0], "her getting up is heard first")
	_run(1.0)
	assert_eq(ear.count(&"feat_done"), 1)
	_run(5.0)
	assert_eq(ear.count(&"feat_done"), 1)


# The Pluma's record is the scene itself: it is counted as the scene starts, and the scene's end has sounds of its own.
func test_solo_the_record_waits_a_breath_after_the_guards_scene() -> void:
	_third_crossing()
	var scene := CaptureScene.of(session)
	scene.playing = true
	RecuerdosKeeper.of(session).count("route_raft")
	_run(8.0)
	assert_eq(ear.count(&"feat_done"), 0)
	scene.playing = false
	_run(1.5)
	assert_eq(ear.count(&"feat_done"), 0, "free again first")
	_run(1.0)
	assert_eq(ear.count(&"feat_done"), 1)


func test_nobody_cheers_over_a_death() -> void:
	_third_crossing_with_a_friend()
	session.body(TITA).meters.downed = true
	RecuerdosKeeper.of(session).count("route_raft")
	_run(3.0)
	session.body(TITA).meters._die(DeathCause.OTHER)
	_run(ALARMS.mourn_s + 5.0)
	assert_eq([ear.count(&"died"), ear.count(&"feat_done")], [1, 0], "the record that waited for her is let go")


func test_a_record_completed_just_after_a_death_is_not_cheered_and_a_later_one_is() -> void:
	for after_s: float in [1.0, ALARMS.mourn_s + 1.0]:
		_forget()
		NetManager.start_solo()
		_third_crossing_with_a_friend()
		session.body(TITA).meters._die(DeathCause.OTHER)
		_run(after_s)
		RecuerdosKeeper.of(session).count("route_raft")
		_run(6.0)
		assert_eq(ear.count(&"feat_done"), 1 if after_s > ALARMS.mourn_s else 0, "%.0f s after" % after_s)
		alarms.free()
		NetManager.leave()


# --- people at sea ---------------------------------------------------------------------------------

# A crossing with `beats`, its own strip read by `viewer`, and whoever is out there heard.
func _sea(beats: Array[RefCounted], players: int = 1, viewer: int = HOST, length_s: float = 60.0) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", players, 400.0, length_s, beats)
	hud = crossing.get_node(^"Hud") as CrossingHud
	hud.local_peer = viewer
	signs = _signs(crossing.session(), viewer)
	return crossing


func _signs(of: CoopSession, viewer: int) -> SeaSigns:
	var made := SeaSigns.new()
	made.out.audio = ear
	add_child_autofree(made)
	made.set_process(false)
	made.bind(of, viewer)
	return made


func _ride(crossing: Crossing, seconds: float) -> void:
	for i: int in roundi(seconds / CrossingRig.STEP_S):
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		hud._refresh()
		signs.step(CrossingRig.STEP_S)


func _encounter(id: StringName, lane: int = 3, at_s: float = 10.0) -> CrossingBeat:
	return CrossingBeat.create(at_s, K.FLOTSAM, lane, CrossingTuning.standard().flotsam_items.find(id))


# The notes somebody's instrument played since the last look.
func _notes() -> Array[Array]:
	var found: Array[Array] = ear.shots.filter(func(shot: Array) -> bool: return String(shot[0]).begins_with("habla_"))
	ear.shots.clear()
	return found


func test_somebodys_own_words_stand_in_quotes() -> void:
	assert_eq(SeaSigns.own_words("¡Una lancha! Es el del 68: «¡Tiren el cabo!»"), "¡Tiren el cabo!")
	assert_eq(SeaSigns.own_words("«¡Aguantó, familia!» Y tiran algo pa'cá."), "¡Aguantó, familia!")
	assert_eq(SeaSigns.own_words("A boat! It's channel 68: \"Throw me the line!\""), "Throw me the line!")
	for line: String in ["", "Otra balsa. Otra gente.", "«sin cerrar", "\""]:
		assert_eq(SeaSigns.own_words(line), "", line)


func test_solo_the_fisherman_plays_his_harmonica_a_phrase_a_page() -> void:
	var strait := EstrechoTuning.standard()
	var crossing := _sea([CrossingRig.beat(100.0, K.FISHERMAN)], 1, HOST, 140.0)
	crossing.fe.set_final(true)
	crossing.enter_strait()
	_ride(crossing, 99.5)
	assert_eq(_notes(), [] as Array[Array], "not before he comes")
	_ride(crossing, 4.0)
	assert_true(hud.shown_line.contains("«"), hud.shown_line)
	var first: Array[Array] = _notes()
	assert_between(first.size(), 2, HabladeraTuning.standard().call_notes + 2, "a phrase, not the whole page")
	for note: Array in first:
		assert_eq(note[0], &"habla_armonica")
		assert_lt(float(note[1]), 0.0, "under the calls of the sea")
		assert_eq(float(note[2]), 0.0, "straight ahead, where he tows")
	var pans: Array[float] = []
	for i: int in 40:
		_ride(crossing, CrossingRig.STEP_S)
		for note: Array in _notes():
			pans.append(note[2])
			assert_almost_eq(float(note[2]), FishermanTow.motor_pan(crossing, ear.bank), 0.0001, "from his boat")
	assert_true(hud.shown_line.contains("«"), hud.shown_line)
	assert_between(pans.size(), 2, HabladeraTuning.standard().call_notes + 2, "and again for what he says as he lets go")
	assert_gt(pans.back(), 0.0, "already on his way east")
	_ride(crossing, 6.0)
	assert_eq(_notes(), [] as Array[Array], "then he is gone")


func test_solo_the_other_raft_answers_with_its_own_instrument_from_its_side() -> void:
	var crossing := _sea([_encounter(&"otra_balsa", 6)])
	_ride(crossing, 8.0)
	assert_eq(_notes(), [] as Array[Array], "what the riders remark is nobody's voice")
	assert_true(crossing.take_flotsam(0, 1))
	_ride(crossing, 1.0)
	assert_eq(_notes(), [] as Array[Array], "their horn is heard first")
	_ride(crossing, 2.4)
	var notes: Array[Array] = _notes()
	assert_gt(notes.size(), 1)
	var crew := GameState.content.get_entry(&"npcs", &"otros_balseros") as NpcData
	for note: Array in notes:
		assert_eq(note[0], HablaVoice.of_npc(crew).id, "as on their cay")
		assert_gt(float(note[2]), 0.0, "from the east")
	_ride(crossing, 5.0)
	assert_eq(_notes(), [] as Array[Array], "once")


func test_solo_a_castaway_talks_once_he_has_words_of_his_own() -> void:
	for words: String in ["¡Súbelo! Y él: «¡Con calma, sin apuro!»", "¡Súbelo, súbelo!"]:
		var crossing := _sea([_encounter(&"naufrago")])
		for encounter: CrossingEncounter in crossing.encounters:
			encounter.tuning = encounter.tuning.duplicate() as EncounterTuning
			encounter.tuning.taken_line = PackedStringArray([words, words])
		_ride(crossing, 8.0)
		assert_true(crossing.take_flotsam(0, 1))
		_ride(crossing, 3.0)
		var notes: Array[Array] = _notes()
		assert_eq(not notes.is_empty(), words.contains("«"), words)
		if not notes.is_empty():
			assert_eq(notes[0][0], &"habla_ocarina")
		signs.free()


func test_solo_whoever_does_not_speak_has_no_voice() -> void:
	for id: StringName in [&"tortuga_enredada", &"cardumen"]:
		var crossing := _sea([_encounter(id)])
		_ride(crossing, 8.0)
		crossing.take_flotsam(0, 1)
		_ride(crossing, 5.0)
		assert_eq(_notes(), [] as Array[Array], String(id))
		signs.free()


func test_solo_a_danger_called_hushes_whoever_was_talking() -> void:
	var crossing := _sea([_encounter(&"otra_balsa", 6), CrossingBeat.create(16.0, K.ROCK, 0)])
	_ride(crossing, 8.5)
	assert_true(crossing.take_flotsam(0, 1))
	var his: String = ""
	var after: int = 0
	for i: int in 60:
		_ride(crossing, 0.1)
		if hud.shown_line.contains("«"):
			his = hud.shown_line
			ear.shots.clear()
		else:
			after += _notes().size()
	assert_eq(after, 0, "not a note under a call")
	assert_false(his.is_empty())


func test_solo_the_loudhailer_covers_everybody_and_has_no_other_voice() -> void:
	# The other raft's hail is still heard as the cutter is called out, and their words are due right after it.
	var crossing := _sea([CrossingBeat.create(20.0, K.CUTTER, 0, CrossingBeat.Side.EAST), _encounter(&"otra_balsa", 6, 13.0)])
	_ride(crossing, 11.0)
	assert_true(crossing.take_flotsam(0, 1))
	_ride(crossing, 0.5)
	assert_true(hud.shown_line.contains("«"), "their words are up")
	assert_false(hud.cutter_bears_down())
	assert_eq(_notes(), [] as Array[Array])
	var steps: int = 0
	for i: int in 200:
		_ride(crossing, CrossingRig.STEP_S)
		if not hud.cutter_bears_down():
			continue
		steps += 1
		assert_eq(_notes(), [] as Array[Array], "%.1f s" % crossing.elapsed_s)
		assert_eq(hud.shown_line, crossing.cutter.line_for(crossing, Habla.locale, 1), "the strip is the cutter's")
	assert_gt(steps, 100, "from its call to the end of its pass")


# lo-que-trae-el-mar gives a castaway nobody reached words to shout as he drifts off.
func test_solo_whoever_is_left_behind_has_no_voice() -> void:
	var crossing := _sea([_encounter(&"naufrago")])
	for encounter: CrossingEncounter in crossing.encounters:
		encounter.tuning = encounter.tuning.duplicate() as EncounterTuning
		encounter.tuning.lost_line = PackedStringArray(["Se fue quedando lejos, gritando «¡sin apuro!».", "He drifted out of reach, yelling \"no rush!\""])
	var up: int = 0
	for i: int in 250:
		_ride(crossing, CrossingRig.STEP_S)
		up += 1 if hud.shown_line.contains("«¡sin apuro!»") else 0
	assert_gt(up, 20, "nobody pulled him up")
	assert_eq(_notes(), [] as Array[Array], "too far off by then, and no tune for that")


func test_whoever_joins_under_way_hears_no_old_words_and_each_rider_hears_the_new() -> void:
	var crossing := _sea([_encounter(&"otra_balsa", 6)], 2, 2)
	_ride(crossing, 8.0)
	assert_true(crossing.take_flotsam(0, 1), "the host raises a hand")
	_ride(crossing, 3.4)
	assert_gt(_notes().size(), 1, "and the guest hears the answer")
	signs.free()
	crossing = _sea([_encounter(&"otra_balsa", 6)], 2, 2)
	CrossingRig.run(crossing, 8.0)
	crossing.take_flotsam(0, 1)
	CrossingRig.run(crossing, 0.5)
	hud._refresh()
	assert_true(hud.shown_line.contains("«"))
	signs.free()
	signs = _signs(crossing.session(), 2)
	_ride(crossing, 3.0)
	assert_eq(_notes(), [] as Array[Array], "it was said before they came")


# --- the crab ----------------------------------------------------------------------------------------

func _company(peer: int = HOST) -> CompanySounds:
	var company := CompanySounds.new()
	company.out.audio = ear
	add_child_autofree(company)
	company.set_process(false)
	company.bind(session, peer)
	ear.shots.clear()
	return company


func _crab_step(crabs: Cangrejos, company: CompanySounds, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		crabs.step(STEP_S)
		company.step(STEP_S)


func test_what_a_dead_friends_crab_brings_is_heard_put_down() -> void:
	_party([TITA])
	var crabs := Cangrejos.of(session)
	crabs.set_physics_process(false)
	session.body(TITA).meters._die(DeathCause.OTHER)
	assert_true(crabs.answer(TITA, Cangrejos.Ask.COME, HOST))
	var company := _company()
	_crab_step(crabs, company, 0.3)
	session.spawn_pickup(&"rope", 1, crabs._crabs[TITA].at)
	assert_true(crabs.answer(TITA, Cangrejos.Ask.CARRY))
	_crab_step(crabs, company, 0.5)
	assert_eq(ear.count(&"put_down"), 0, "on its back")
	assert_true(crabs.answer(TITA, Cangrejos.Ask.CARRY))
	_crab_step(crabs, company, 1.0)
	assert_eq(ear.count(&"put_down"), 1, "at your feet")
	assert_true(crabs.answer(TITA, Cangrejos.Ask.CARRY))
	_crab_step(crabs, company, 0.5)
	crabs.leave_loads()
	_crab_step(crabs, company, 1.0)
	assert_eq(ear.count(&"put_down"), 1, "what stayed on the last island is put down nowhere")


func test_a_crab_that_goes_away_loaded_is_heard_putting_it_down() -> void:
	_party([TITA])
	var crabs := Cangrejos.of(session)
	crabs.set_physics_process(false)
	var tita := session.body(TITA).meters
	var company := _company()
	for how: String in ["goes back to watching", "is alive again", "had nothing", "left it on the last island"]:
		tita._die(DeathCause.OTHER)
		assert_true(crabs.answer(TITA, Cangrejos.Ask.COME, HOST))
		_crab_step(crabs, company, 0.3)
		if how != "had nothing":
			session.spawn_pickup(&"rope", 1, crabs._crabs[TITA].at)
			assert_true(crabs.answer(TITA, Cangrejos.Ask.CARRY))
		_crab_step(crabs, company, 0.5)
		ear.shots.clear()
		if how == "left it on the last island":
			crabs.leave_loads()
		if how == "is alive again":
			tita.dead = false
		else:
			assert_true(crabs.answer(TITA, Cangrejos.Ask.GO))
		_crab_step(crabs, company, 1.0)
		assert_false(crabs.has(TITA), "gone")
		var laid: bool = how == "goes back to watching" or how == "is alive again"
		assert_eq(ear.count(&"put_down"), 1 if laid else 0, how)
		for node: Node in session.pickups.get_children():
			node.free()


func test_solo_there_is_never_a_crab() -> void:
	_party([])
	session.spawn_pickup(&"rope", 1, HOME)
	var company := _company()
	assert_false(Cangrejos.of(session).may_come(HOST))
	for i: int in 10:
		company.step(STEP_S)
	assert_eq(_heard(), NONE, "what lies there was put down by nobody")


# --- the host's phone --------------------------------------------------------------------------------

func test_in_the_lobby_the_hosts_phone_is_a_call_nobody_answers() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var menus: MenuSounds = shell.menu_sounds
	menus.audio = ear
	menus.set_process(false)
	for flow: GameShell.Flow in [GameShell.Flow.LOBBY, GameShell.Flow.RUN]:
		shell.flow = flow
		for away: bool in [true, false]:
			menus.step()
			menus.played.clear()
			shell.session.host_away = away
			shell._on_host_away()
			shell._on_host_away()
			menus.step()
			var want: Array[StringName] = []
			if flow == GameShell.Flow.LOBBY:
				want.append(MENUS.no_answer_id if away else MENUS.done_id)
			assert_eq(menus.played, want, "in a run the signal itself is heard (AlarmSounds)")
