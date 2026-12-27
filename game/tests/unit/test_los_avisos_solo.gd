extends GutTest
## los-avisos (audio "Menus are heard", "Trouble is heard before it is read", "What goes right is heard", "Prizes are
## counted out loud", "The menus are heard over the pause") with exactly 1 player, offline: each thing once, nothing
## for what was so already, and nothing changed by listening. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const MENUS: MenuSoundTuning = preload("res://resources/menu_sounds.tres")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const TILE: float = 16.0
const STEP_S: float = 0.1
const NONE: Array[StringName] = []

## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	signal sfx_played(id: StringName)
	## Each one-shot: [id, db, pan, pitch].
	var shots: Array[Array] = []
	var loops: Dictionary[StringName, float] = {}

	func play_ui(id: StringName, pitch: float = 1.0) -> void:
		shots.append([id, 0.0, 0.0, pitch])

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0, 1.0])
		sfx_played.emit(id)

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, _take: int = -1) -> void:
		shots.append([id, db, pan, pitch])

	func set_loop_level(id: StringName, level: float) -> void:
		loops[id] = level


var settings_path: String = UserTmp.path("test_los_avisos_settings.cfg")
var ear: Ear
var session: CoopSession
var body: PlayerBody
var alarms: AlarmSounds
var menus: MenuSounds
var phase: DataEnums.DayPhase = DataEnums.DayPhase.DAY
var now_s: float = 0.0
var net: NetHarness = null


func before_each() -> void:
	now_s = 0.0
	phase = DataEnums.DayPhase.DAY
	ear = Ear.new()
	add_child_autofree(ear)
	# a-tono: a lost run's tune waits for music on its way out, and an earlier script may have left some of its own.
	AudioManager.stop_loops()
	NetManager.start_solo()


func after_each() -> void:
	if net != null:
		net.teardown()
		net = null
	WeatherManager.stop()
	NetManager.leave()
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


# --- a player on a flat beach -------------------------------------------------------------------

func _start() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var ground := GridTerrain.new()
	ground.default_terrain = DataEnums.Terrain.BEACH
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.spawn_points = [Vector2(TILE / 2.0, TILE / 2.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)


func _listen() -> void:
	alarms = AlarmSounds.new()
	alarms.out.audio = ear
	alarms.phase_source = func() -> DataEnums.DayPhase: return phase
	add_child_autofree(alarms)
	alarms.set_process(false)
	alarms.bind(session, CoopSession.HOST_ID)


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		alarms.step(STEP_S)


func _begin() -> void:
	_start()
	_listen()
	_run(ALARMS.settle_s + STEP_S)
	assert_eq(_heard(), NONE, "a run that has just begun has no news")


# --- the data -----------------------------------------------------------------------------------

func test_every_sound_they_name_exists() -> void:
	assert_eq(MENUS.problems(), PackedStringArray())
	assert_eq(ALARMS.problems(), PackedStringArray())
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	var ids: Array[StringName] = []
	for tuning: Resource in [MENUS, ALARMS]:
		for property: Dictionary in tuning.get_property_list():
			if int(property["type"]) == TYPE_STRING_NAME and String(property["name"]).ends_with("_id"):
				ids.append(tuning.get(property["name"]))
	ids.append_array(ALARMS.status_ids.values())
	ids.append_array(MENUS.spoken_for)
	for id: StringName in MENUS.by_name.values():
		if not id.is_empty():
			ids.append(id)
	var threats := load("res://resources/threat_tuning.tres") as ThreatTuning
	ids.append_array([threats.warning_sound_id, threats.over_sound_id, PartyMarks.CUE])
	ids.append_array([PromesaTuning.standard().made_cue, PromesaTuning.standard().kept_cue])
	for id: StringName in ids:
		assert_not_null(bank.entry(id), "%s is in the sound bank" % id)
		if bank.entry(id) != null:
			assert_eq(bank.entry(id).loop, id == ALARMS.last_stand_id, "%s: only the last stand lasts" % id)


# --- trouble ------------------------------------------------------------------------------------

func test_a_low_meter_is_heard_once_and_again_only_after_it_was_well() -> void:
	_begin()
	body.meters.hunger = 24.0
	_run(1.0)
	assert_eq(_heard(), [&"hunger_low"] as Array[StringName])
	body.meters.hunger = 30.0
	_run(0.5)
	body.meters.hunger = 20.0
	_run(0.5)
	assert_eq(_heard(), NONE, "a bite that did not do much does not ring it again")
	body.meters.hunger = 60.0
	_run(0.5)
	body.meters.hunger = 20.0
	_run(0.5)
	assert_eq(_heard(), [&"hunger_low"] as Array[StringName])


func test_two_warnings_never_fall_on_each_other_and_the_worst_goes_first() -> void:
	_begin()
	body.meters.hunger = 10.0
	body.meters.energy = 10.0
	body.meters.health = 10.0
	alarms.step(STEP_S)
	assert_eq(_heard(), [&"health_low"] as Array[StringName], "health before the belly")
	_run(ALARMS.gap_s - 2.0 * STEP_S)
	assert_eq(_heard(), NONE)
	_run(3.0 * STEP_S)
	assert_eq(_heard(), [&"hunger_low"] as Array[StringName])
	_run(ALARMS.gap_s + STEP_S)
	assert_eq(_heard(), [&"tired_low"] as Array[StringName])


func test_a_run_gone_on_with_already_hungry_says_nothing() -> void:
	_start()
	body.meters.hunger = 10.0
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	_listen()
	_run(5.0)
	assert_eq(_heard(), NONE)


func test_a_wound_is_heard_as_it_starts_and_as_it_is_cured() -> void:
	_begin()
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	_run(0.5)
	assert_eq(_heard(), [&"bleed_start"] as Array[StringName])
	body.meters.set_status(DataEnums.Status.BLEEDING, false)
	_run(0.5)
	assert_eq(_heard(), [&"all_better"] as Array[StringName])
	body.meters.set_status(DataEnums.Status.SOAKED, true)
	_run(0.5)
	body.meters.set_status(DataEnums.Status.SOAKED, false)
	_run(0.5)
	assert_eq(_heard(), NONE, "being wet is no wound")


func test_the_sun_the_breath_and_a_thief() -> void:
	_begin()
	body.meters.sunstroke = true
	_run(2.0)
	assert_eq(_heard(), [&"sun_dizzy"] as Array[StringName])
	body.winded = true
	_run(2.0)
	assert_eq(_heard(), [&"out_of_breath"] as Array[StringName])
	body.robbed.emit(&"coco", &"raid_crab")
	_run(1.0)
	assert_eq(_heard(), [&"robbed"] as Array[StringName])


func test_a_last_stand_beats_until_they_are_up_again() -> void:
	_begin()
	body.meters.last_stand = true
	_run(0.5)
	assert_eq(_heard(), [&"self_down"] as Array[StringName])
	assert_eq(ear.loops.get(&"last_stand", 0.0), 1.0, "the seconds left are heard")
	body.meters.last_stand = false
	_run(0.5)
	assert_eq(_heard(), [&"back_up"] as Array[StringName])
	assert_eq(ear.loops.get(&"last_stand", 0.0), 0.0)


func test_dying_is_heard_and_stops_the_heart() -> void:
	_begin()
	body.meters.last_stand = true
	_run(0.5)
	_heard()
	body.meters.dead = true
	_run(0.5)
	assert_eq(_heard(), [&"died"] as Array[StringName])
	assert_eq(ear.loops.get(&"last_stand", 0.0), 0.0)


func test_a_death_of_the_last_sitting_is_not_mourned_again() -> void:
	_start()
	_listen()
	_run(0.5)
	# PartySaveKeeper puts it back once the run is on the screen.
	body.meters.set_block_signals(true)
	body.meters.dead = true
	body.meters.set_block_signals(false)
	_run(ALARMS.settle_s + 1.0)
	assert_eq(_heard(), NONE)
	body.meters.dead = false
	_run(STEP_S)
	assert_eq(_heard(), [&"back_up"] as Array[StringName], "getting up is news")


func test_a_promise_kept_speaks_for_getting_up() -> void:
	_begin()
	body.meters.last_stand = true
	_run(0.5)
	_heard()
	body.meters.last_stand = false
	body.meters.promise_kept.emit()
	_run(0.5)
	assert_eq(_heard(), NONE, "the notice row plays the promise's own")


func test_night_is_announced_at_dusk_once() -> void:
	_begin()
	phase = DataEnums.DayPhase.DUSK
	_run(1.0)
	assert_eq(_heard(), [&"night_near"] as Array[StringName])
	phase = DataEnums.DayPhase.NIGHT
	_run(1.0)
	assert_eq(_heard(), NONE)


func test_the_raid_gathers_and_goes_home_by_ear() -> void:
	net = NetHarness.new(self)
	var host := net.add_host()
	var spawner := CreatureSpawner.new()
	spawner.stage = 1
	spawner.journey_index = 3
	host.add_child(spawner)
	spawner.setup(host, COAST_CAY)
	spawner.set_physics_process(false)
	spawner.spawn_permanent()
	host.body(1).player_input.enabled = false
	host.body(1).global_position = IslandLayout.cell_center(spawner.built.solo_spawn)
	var notice := preload("res://scenes/ui/hud_notice.tscn").instantiate() as HudNotice
	add_child_autofree(notice)
	var warning := RaidWarning.new()
	warning.audio = ear
	add_child_autofree(warning)
	warning.set_process(false)
	warning.bind(host, notice, 1)
	assert_eq(_heard(), NONE)
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	while spawner.raid.state == RaidDirector.Stage.WAITING:
		spawner.raid.step(0.25)
	warning.step()
	warning.step()
	assert_eq(_heard(), [&"raid_near"] as Array[StringName], "they gather")
	var raiders: Array[Creature] = []
	for node: Node in host.entities.get_children():
		var creature := node as Creature
		if creature != null and creature.brain is NightRaid:
			raiders.append(creature)
			(creature.brain as NightRaid).release()
			creature.advance(0.5)
	warning.step()
	assert_eq(_heard(), [&"raid_near"] as Array[StringName], "they come")
	for creature: Creature in raiders:
		assert_eq(_heard(), NONE, "some are still out")
		creature.free()
		if creature != raiders[-1]:
			warning.step()
	warning.step()
	warning.step()
	assert_eq(_heard(), [&"raid_over"] as Array[StringName], "the last one is gone")


# --- what goes right ----------------------------------------------------------------------------

func test_feats_bosses_and_ways_off() -> void:
	_begin()
	session.tell_feat(&"kill_morena")
	_run(1.0)
	assert_eq(_heard(), [&"feat_done"] as Array[StringName])
	session.tell_feat(&"drive_off_el_tigre")
	_run(1.0)
	assert_eq(_heard(), [&"boss_won"] as Array[StringName], "the giant has a parade")
	session.route_found.emit(&"balsa")
	assert_eq(_heard(), [&"way_found"] as Array[StringName])


func test_a_skill_and_a_recipe() -> void:
	_begin()
	# 2026-12-23, change que-la-musica-respire: a level is told on the next look, once a landing that gave it has begun
	# to draw its screen; ashore that is the frame after.
	Practica.of(body).leveled.emit(DataEnums.Skill.FISHING, 2)
	alarms.step(STEP_S)
	assert_eq(_heard(), [&"skill_up"] as Array[StringName])
	Oficio.of(body).learned.emit(&"botella")
	assert_eq(_heard(), [&"recipe_new"] as Array[StringName])


# --- a whole run in the shell -------------------------------------------------------------------

func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.clock = func() -> float: return now_s
	add_child_autofree(shell)
	menus = shell.menu_sounds
	menus.audio = ear
	menus.clock = func() -> float: return now_s
	menus.set_process(false)
	menus.step()
	menus.played.clear()
	return shell


# What the menus asked for since the last look, a frame later.
func _menus_said() -> Array[StringName]:
	menus.step()
	var list: Array[StringName] = menus.played.duplicate()
	menus.played.clear()
	return list


func test_favours_friends_animals_and_pages_in_a_run() -> void:
	var shell := _shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_eq(_menus_said(), [&"begin_trip"] as Array[StringName], "the trip begins")
	session = shell.session
	alarms = shell.hud.get_node("AlarmSounds") as AlarmSounds
	assert_not_null(alarms, "every run has one")
	alarms.set_process(false)
	alarms.out.audio = ear
	_run(ALARMS.settle_s + 1.0)
	_heard()
	var npcs := NpcKeeper.of(session)
	npcs.quest_changed.emit(&"caridad", false)
	assert_eq(_heard(), NONE, "asked is not done")
	npcs.quest_changed.emit(&"caridad", true)
	assert_eq(_heard(), [&"favour_done"] as Array[StringName])
	AlbumKeeper.of(session).first_seen.emit(&"cangrejo", "")
	assert_eq(_heard(), [&"album_new"] as Array[StringName])
	var card: LibretaCard = LibretaKeeper.of(session).card
	card.page_shown.emit("Día 1", "Llegamos.")
	alarms.step(STEP_S)
	assert_eq(_heard(), NONE, "the page of what was just heard adds nothing")
	_run(1.0)
	card.page_shown.emit("Día 1", "Llegamos.")
	alarms.step(STEP_S)
	assert_eq(_heard(), [&"fresh_page"] as Array[StringName])
	var friend := CompanionKeeper.Member.new()
	npcs.companions.members[&"papo"] = friend
	alarms.step(STEP_S)
	assert_eq(_heard(), [&"party_join"] as Array[StringName])
	friend.fate = EndingRoleData.NpcEndState.DIED
	alarms.step(STEP_S)
	assert_eq(_heard(), [&"party_gone"] as Array[StringName])
	npcs.companions.members.erase(&"papo")


func test_the_death_that_ends_a_run_is_heard_and_the_tune_answers_it() -> void:
	var shell := _shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	alarms = shell.hud.get_node("AlarmSounds") as AlarmSounds
	alarms.set_process(false)
	alarms.out.audio = ear
	_run(ALARMS.settle_s + 1.0)
	_heard()
	watch_signals(AudioManager)
	# The host's meters tick in the physics frame, and the HUD goes in the same call: nobody looks again.
	session.body(CoopSession.HOST_ID).meters.dead = true
	assert_eq(_heard(), [&"died"] as Array[StringName])
	var card := shell.screen as SummaryScreen
	assert_not_null(card, "a lone player's death ends the run")
	# 2026-12-23, change cada-cosa-a-su-hora: the tune is played by MenuSounds, after the level that a lost run raises;
	# before, the summary played it as the bells ended, over whatever else was being told.
	assert_gt(card.summary.experiencia_after, card.summary.experiencia_before)
	var told: Array[StringName] = []
	for prize: RunPrize in card.summary.prizes:
		told.append(MENUS.sound_of(prize))
	told.append_array([MENUS.level_id, &"lost_tune"])
	card.set_process(false)
	shell.fade.fade_in(0.0)
	menus.step()
	card._process(SummaryScreen.BELLS_S - 0.1)
	menus.step()
	assert_eq(_heard(), NONE, "the bells ring alone")
	for i: int in 100:
		card._process(STEP_S)
		now_s += STEP_S
		menus.step()
	assert_eq(_heard(), told, "what was won, the level and the tune, each once")
	assert_signal_not_emitted(AudioManager, "sfx_played", "and nobody else plays anything")


# --- menus --------------------------------------------------------------------------------------

func test_buttons_are_heard_without_the_screen_knowing() -> void:
	var shell := _shell()
	var title := shell.screen as TitleScreen
	var button := title.find_child("Settings", true, false) as Button
	button.pressed.emit()
	assert_eq(_menus_said(), [&"ui_press"] as Array[StringName], "one press, whatever it opened")
	var settings := shell.screen as SettingsScreen
	assert_not_null(settings)
	var back := settings.find_child("Back", true, false) as Button
	back.pressed.emit()
	assert_eq(_menus_said(), [&"ui_back"] as Array[StringName])


func test_the_highlight_ticks_only_when_somebody_moved_it() -> void:
	var shell := _shell()
	var button := (shell.screen as TitleScreen).find_child("Settings", true, false) as Button
	button.focus_entered.emit()
	assert_eq(_menus_said(), NONE, "a screen opening on a button is no move")
	var down := InputEventAction.new()
	down.action = &"ui_down"
	down.pressed = true
	menus._input(down)
	button.focus_entered.emit()
	assert_eq(_menus_said(), [&"ui_move"] as Array[StringName])
	now_s += 1.0
	button.focus_entered.emit()
	assert_eq(_menus_said(), NONE)


func test_a_screen_that_speaks_for_itself_is_left_to_it() -> void:
	var shell := _shell()
	var button := (shell.screen as TitleScreen).find_child("Settings", true, false) as Button
	button.pressed.emit()
	menus._on_played(&"page_turn")
	assert_eq(_menus_said(), NONE)


func test_a_window_of_choices_and_the_map() -> void:
	var shell := _shell()
	var panel := HudHoldPanel.new()
	shell.add_child(panel)
	panel.opened.emit()
	assert_eq(_menus_said(), [&"choice_open"] as Array[StringName])
	panel.moved.emit()
	assert_eq(_menus_said(), [&"ui_move"] as Array[StringName])
	panel.chosen.emit()
	panel.moved.emit()
	assert_eq(_menus_said(), [&"ui_press"] as Array[StringName], "one sound a frame, the one that says most")
	panel.dismissed.emit()
	assert_eq(_menus_said(), [&"ui_back"] as Array[StringName])
	# The key itself: one tick, not the window's old one with it.
	panel._start(panel.get_parent() as Node2D, 100.0)
	_menus_said()
	watch_signals(AudioManager)
	var down := InputEventAction.new()
	down.action = HudHoldPanel.DOWN_ACTION
	down.pressed = true
	panel._input(down)
	assert_eq(_menus_said(), [&"ui_move"] as Array[StringName])
	assert_signal_not_emitted(AudioManager, "sfx_played")
	panel.free()


func test_the_menus_are_heard_while_a_solo_run_is_paused() -> void:
	AudioManager.play_ui(&"ui_press")
	var voice := AudioManager.get_node_or_null("UiVoice0") as AudioStreamPlayer
	assert_not_null(voice)
	assert_eq(voice.process_mode, Node.PROCESS_MODE_ALWAYS)
	assert_eq(menus_mode(), Node.PROCESS_MODE_ALWAYS)


func menus_mode() -> int:
	var sounds := MenuSounds.new()
	var mode: int = sounds.process_mode
	sounds.free()
	return mode


# --- the prizes ---------------------------------------------------------------------------------

func _won(names: Array[StringName]) -> RunSummary:
	var won := RunSummary.new()
	for id: StringName in names:
		won.prizes.append(RunPrize.keepsake(Recuerdos.data(id), false))
	return won


func _summary_of(won: RunSummary) -> SummaryScreen:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	_shell().add_child(screen)
	screen.set_process(false)
	screen.show_summary(won)
	return screen


func test_the_prizes_of_a_run_are_counted_as_they_come_out() -> void:
	var ids: Array[StringName] = [&"cuchillo_abuelo", &"cuchillo_abuelo", &"cuchillo_abuelo"]
	var won: RunSummary = _won(ids)
	won.prizes.insert(0, RunPrize.ending(&"llegaste", "Llegaste", 1, 8))
	won.experiencia_before = 1
	won.experiencia_after = 2
	var screen: SummaryScreen = _summary_of(won)
	menus.step()
	ear.shots.clear()
	var pitches: Array[float] = []
	for i: int in 4:
		screen.step_prizes(SummaryScreen.PRIZE_FIRST_S)
		assert_eq(screen.prizes_shown(), i + 1)
		menus.step()
		menus.step()
		assert_eq(ear.shots.size(), 1, "once with its row")
		pitches.append(float(ear.shots[0][3]))
		assert_eq(_heard(), [&"prize_big" if i == 0 else &"prize"] as Array[StringName])
		now_s += SummaryScreen.PRIZE_FIRST_S
	assert_gt(pitches[3], pitches[2], "each a little higher")
	assert_eq(pitches[0], 1.0)
	menus.step()
	assert_eq(_heard(), NONE, "a breath before the level")
	now_s += MENUS.level_after_s
	# 2026-12-23, change cada-cosa-a-su-hora: the level is one more small prize, a step higher, and no longer
	# `prize_big`: only a lost run raises it, and a fanfare cheered every one of them. The run's tune comes after it.
	menus.step()
	assert_eq(ear.shots.size(), 1)
	assert_gt(float(ear.shots[0][3]), pitches[3], "a step higher than the last prize")
	for i: int in 5:
		menus.step()
		now_s += MENUS.level_after_s
	assert_eq(_heard(), [&"prize", &"lost_tune"] as Array[StringName], "and a higher level, once")


# 2026-12-23, change a-tono: what comes out in one look is strummed, `strum_gap_s` apart and no longer `prize_gap_s`: the
# plucks of a long list ran on for nearly two seconds behind the rows.
func test_prizes_that_come_out_together_are_still_heard_one_by_one() -> void:
	var ids: Array[StringName] = [&"cuchillo_abuelo", &"cuchillo_abuelo"]
	var screen: SummaryScreen = _summary_of(_won(ids))
	# The shell read the player's own settings; now "Reducir destellos" is on.
	HurtCues.reduce_flashes = true
	screen.step_prizes(0.0)
	HurtCues.reduce_flashes = false
	assert_eq(screen.prizes_shown(), 2)
	menus.step()
	menus.step()
	assert_eq(_heard(), [&"prize"] as Array[StringName])
	now_s += MENUS.strum_gap_s
	menus.step()
	assert_eq(_heard(), [&"prize"] as Array[StringName])


func test_a_run_that_won_nothing_adds_no_sound() -> void:
	var lost := RunSummary.new()
	lost.experiencia_before = 3
	lost.experiencia_after = 2
	var screen: SummaryScreen = _summary_of(lost)
	menus.step()
	ear.shots.clear()
	for i: int in 6:
		screen.step_prizes(1.0)
		menus.step()
		now_s += 1.0
	# 2026-12-23, change cada-cosa-a-su-hora: MenuSounds plays the run's tune too, which the summary did before.
	assert_eq(_heard(), [&"lost_tune"] as Array[StringName], "nor does a level that goes down")


# --- nothing changed ----------------------------------------------------------------------------

func test_listening_changes_nothing() -> void:
	_begin()
	body.meters.hunger = 20.0
	body.meters.last_stand = true
	var before: Array = [body.global_position, body.meters.hunger, body.meters.health, body.meters.status_flags, body.meters.downed, session.get_child_count()]
	_run(5.0)
	assert_eq([body.global_position, body.meters.hunger, body.meters.health, body.meters.status_flags, body.meters.downed, session.get_child_count()], before)
