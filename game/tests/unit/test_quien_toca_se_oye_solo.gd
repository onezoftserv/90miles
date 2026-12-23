extends GutTest
## quien-toca-se-oye (audio "Whoever cannot come in is heard to knock", "What a friend puts in a build is heard", "A heavy
## find goes in with its weight", "Whoever sleeps is heard", "A volume is heard by what it turns") with exactly 1 player,
## offline, and then in one session with others and no network: each thing once, nothing for what was so already, and
## nothing changed by listening. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const LOBBY_SCENE: PackedScene = preload("res://scenes/shell/lobby_screen.tscn")
const SOUND_SCENE: PackedScene = preload("res://scenes/shell/sound_screen.tscn")
const SETTINGS_SCENE: PackedScene = preload("res://scenes/shell/settings_screen.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
const SITE_SCENE: PackedScene = preload("res://scenes/structures/build_site.tscn")
const MENUS: MenuSoundTuning = preload("res://resources/menu_sounds.tres")
const HANDS: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const COMPANY: CompanySoundTuning = preload("res://resources/company_sounds.tres")
const S := RestKeeper.State
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const PEPE: int = 12
const TILE: float = 16.0
const STEP_S: float = 0.1
const FRAME_S: float = 0.02
const MOTOR: StringName = &"wreck_motor"
const BATTERY: StringName = &"wreck_battery"
const YOYO: StringName = &"yoyo"
## The first island he waits on.
const YOYOS_ISLAND: int = 4
const NONE: Array[StringName] = []


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	## Each one-shot: [id, db, pan, pitch, guard].
	var shots: Array[Array] = []

	func has_loop(_id: StringName) -> bool:
		return false

	func play_ui(id: StringName, pitch: float = 1.0) -> void:
		shots.append([id, 0.0, 0.0, pitch, &""])

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0, 1.0, &""])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, _take: int = -1, guard: StringName = &"") -> void:
		shots.append([id, db, pan, pitch, guard])


var settings_path: String = UserTmp.path("test_quien_toca_se_oye.cfg")
var ear: Ear
var shell: GameShell
var menus: MenuSounds
var session: CoopSession
var raft: Raft
var site: BuildSite
var hands: HandSounds
var company: CompanySounds
var people: PeopleRig = null
var now_s: float = 10.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	now_s = 10.0
	ear = Ear.new()
	add_child_autofree(ear)
	_forget()


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()
	if people != null:
		people.after()
		people = null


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


# --- the data -------------------------------------------------------------------------------------

func test_every_sound_they_name_is_in_the_bank() -> void:
	for tuning: Resource in [MENUS, HANDS, COMPANY]:
		assert_eq(tuning.call(&"problems"), PackedStringArray(), tuning.resource_path)
	for id: StringName in [MENUS.said_id(MenuSoundTuning.Said.KNOCKED), MENUS.refused_id, MENUS.slide_id, HANDS.set_down_id, HANDS.drop_id, COMPANY.snore_id]:
		assert_not_null(ear.bank.entry(id), "%s is in the sound bank" % id)


func test_a_wrong_number_is_told() -> void:
	var menus_wrong := MENUS.duplicate() as MenuSoundTuning
	menus_wrong.knock_gap_s = -1.0
	var hands_wrong := HANDS.duplicate() as HandSoundTuning
	hands_wrong.own_fed_s = hands_wrong.fed_after_s
	var company_wrong := COMPANY.duplicate() as CompanySoundTuning
	company_wrong.eyes_shut_snore_s = RestTuning.standard().close_eyes_s - 0.1
	for tuning: Resource in [menus_wrong, hands_wrong, company_wrong]:
		assert_eq((tuning.call(&"problems") as PackedStringArray).size(), 1)


# --- the lobby's door -----------------------------------------------------------------------------

# The game's own shell, whose menus this listens to.
func _shell() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.port = 0
	add_child_autofree(shell)
	menus = shell.menu_sounds
	menus.audio = ear
	menus.clock = func() -> float: return now_s
	menus.set_process(false)
	_said()


# What the menus said since the last look, a frame later.
func _said() -> Array[StringName]:
	now_s += FRAME_S
	menus.step()
	return _heard()


func _turned_away(reason: NetFailure.Reason = NetFailure.Reason.VERSION_DIFFERS) -> void:
	NetManager.turned_away.emit(reason, "9.9.850")


func test_the_host_hears_one_knock_while_the_same_friend_tries_again() -> void:
	_shell()
	(shell.screen as TitleScreen).host_requested.emit()
	_said()
	_turned_away()
	assert_eq(_said(), [&"tun_tun"] as Array[StringName])
	assert_true((shell.screen as LobbyScreen).knock.visible, "and it is written")
	assert_gte(MENUS.knock_gap_s, 2.0, "nobody types an address again in less")
	var knocked_s: float = now_s
	while now_s < knocked_s + MENUS.knock_gap_s - 3.0 * FRAME_S:
		_turned_away()
		assert_eq(_said(), NONE)
	now_s += 4.0 * FRAME_S
	_turned_away()
	assert_eq(_said(), [&"tun_tun"] as Array[StringName], "still out there")


func test_whatever_keeps_them_out_they_knock_the_same() -> void:
	_shell()
	(shell.screen as TitleScreen).host_requested.emit()
	for reason: NetFailure.Reason in [NetFailure.Reason.VERSION_DIFFERS, NetFailure.Reason.BUILD_DIFFERS, NetFailure.Reason.FULL]:
		now_s += MENUS.knock_gap_s
		_said()
		_turned_away(reason)
		assert_eq(_said(), [&"tun_tun"] as Array[StringName], NetFailure.Reason.keys()[reason])


# The knock answers to nothing the host does, so it takes the place of none of their own presses.
func test_a_press_in_the_same_moment_is_heard_as_well() -> void:
	_shell()
	(shell.screen as TitleScreen).host_requested.emit()
	var button := Button.new()
	shell.add_child(button)
	_said()
	_turned_away()
	button.pressed.emit()
	assert_eq(_said(), [&"tun_tun", &"ui_press"] as Array[StringName])


func test_in_a_guests_lobby_nobody_knocks() -> void:
	_shell()
	var lobby := LOBBY_SCENE.instantiate() as LobbyScreen
	lobby.is_host = false
	shell.add_child(lobby)
	_said()
	lobby.show_turned_away(NetFailure.Reason.VERSION_DIFFERS, "9.9.850")
	assert_eq(_said(), NONE)


func test_solo_nobody_knocks() -> void:
	_shell()
	_turned_away()
	assert_eq(_said(), NONE, "at the title")
	(shell.screen as TitleScreen).solo_requested.emit()
	_said()
	_turned_away()
	assert_eq(_said(), NONE, "nor in a run")


func test_whoever_knocks_hears_a_no_and_not_an_engaged_tone() -> void:
	_shell()
	shell.show_join()
	_said()
	var join := shell.screen as JoinScreen
	for row: Array in [[NetFailure.Reason.VERSION_DIFFERS, &"refuse"], [NetFailure.Reason.BUILD_DIFFERS, &"refuse"], [NetFailure.Reason.FULL, &"no_answer"], [NetFailure.Reason.TIMED_OUT, &"no_answer"]]:
		join.show_failed("", row[0])
		assert_eq(_said(), [row[1]] as Array[StringName], NetFailure.Reason.keys()[row[0]])
		assert_eq(_said(), NONE, "once")


# --- the volume's bar -----------------------------------------------------------------------------

# The mouse over the middle of `bar`'s cell number `cell`, pressed there or dragged to it.
func _mouse(bar: LevelBar, cell: int, pressed: bool) -> void:
	var event: InputEventMouse = InputEventMouseButton.new() if pressed else InputEventMouseMotion.new()
	if pressed:
		(event as InputEventMouseButton).button_index = MOUSE_BUTTON_LEFT
		(event as InputEventMouseButton).pressed = true
	else:
		(event as InputEventMouseMotion).button_mask = MOUSE_BUTTON_MASK_LEFT
	event.position = Vector2(LevelBar.GAP + (LevelBar.CELL.x + LevelBar.GAP) * (float(cell) - 0.5), 4.0)
	bar._gui_input(event)


func test_solo_each_cell_of_the_effects_ticks_as_it_is_dragged_over() -> void:
	_shell()
	var sound := SOUND_SCENE.instantiate() as SoundScreen
	shell.add_child(sound)
	sound.ask(GameSettings.load_from(settings_path))
	var bar: LevelBar = sound.bars[&"effects"]
	_mouse(bar, 5, true)
	_said()
	assert_eq(bar.level, 5)
	for cell: int in [6, 7, 8]:
		_mouse(bar, cell, false)
		assert_eq(_said(), [&"ui_slide"] as Array[StringName], "cell %d" % cell)
		_mouse(bar, cell, false)
		assert_eq(_said(), NONE, "the hand trembles on the same cell")
	assert_eq(sound.settings.effects, 8)
	_mouse(bar, 8, true)
	assert_eq(_said(), NONE, "it is there already")
	_mouse(bar, 1, false)
	assert_eq(_said(), [&"ui_slide"] as Array[StringName], "seven cells in one frame are one move")


func test_solo_a_volume_with_a_voice_of_its_own_says_only_that() -> void:
	_shell()
	var sound := SOUND_SCENE.instantiate() as SoundScreen
	shell.add_child(sound)
	sound.ask(GameSettings.load_from(settings_path))
	_said()
	var with_sample: int = 0
	for part: StringName in SoundScreen.ROWS:
		_mouse(sound.bars[part], 4, true)
		var said: Array[StringName] = _said()
		if part == &"voices":
			assert_does_not_have(said, &"ui_slide", "the voices")
			assert_lte(said.size(), 1)
		elif part != &"music" and MENUS.samples.has(part):
			with_sample += 1
			assert_eq(said, [MENUS.samples[part]] as Array[StringName], part)
		else:
			assert_eq(said, [&"ui_slide"] as Array[StringName], "%s (the music: the title's tune is there to judge by)" % part)
	assert_gt(with_sample, 0)
	get_tree().paused = true
	_mouse(sound.bars[&"music"], 5, false)
	assert_eq(_said(), [&"sample_music"] as Array[StringName], "a paused run's is not")
	get_tree().paused = false


func test_solo_the_general_volume_in_the_settings() -> void:
	_shell()
	var screen := SETTINGS_SCENE.instantiate() as SettingsScreen
	shell.add_child(screen)
	screen.bind(GameSettings.load_from(settings_path))
	_said()
	_mouse(screen.volume_bar, 3, true)
	assert_eq(_said(), [&"ui_slide"] as Array[StringName])
	assert_eq(screen.settings.volume, 3)
	_mouse(screen.volume_bar, 4, false)
	assert_eq(_said(), [&"ui_slide"] as Array[StringName])


# A bar beside a row of Recuerdos shows how far somebody is: the mouse goes past it, as the window sends it.
func test_a_bar_that_only_shows_a_level_does_not_tick() -> void:
	_shell()
	for only_shows: bool in [false, true]:
		var bar: LevelBar = LevelBar.small(10, 3) if only_shows else LevelBar.new()
		var layer := CanvasLayer.new()
		layer.layer = 200
		add_child_autofree(layer)
		# What goes past the bar is stopped here, and presses nothing of the title under it.
		var paper := ColorRect.new()
		paper.set_anchors_preset(Control.PRESET_FULL_RECT)
		layer.add_child(paper)
		layer.add_child(bar)
		bar.position = Vector2(300.0, 200.0)
		bar.size = bar.custom_minimum_size
		watch_signals(bar)
		await wait_process_frames(2)
		_said()
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = true
		press.position = bar.get_global_rect().get_center()
		press.global_position = press.position
		get_viewport().push_input(press, true)
		var up := press.duplicate() as InputEventMouseButton
		up.pressed = false
		get_viewport().push_input(up, true)
		assert_signal_emit_count(bar, "picked", 0 if only_shows else 1)
		assert_eq(_said(), NONE if only_shows else [&"ui_slide"] as Array[StringName])
		layer.hide()


# --- the raft and what goes in her -----------------------------------------------------------------

# A bare beach for the host's player and `others`, with a raft at `integrity` as an island beaches her, or (0) the site
# she is built on. `peer` listens.
func _ashore(integrity: float, others: Array[int] = [], peer: int = HOST) -> void:
	_beach(others)
	var at: Vector2 = IslandLayout.cell_center(Vector2i(20, 20))
	raft = null
	site = null
	if integrity > 0.0:
		raft = RAFT_SCENE.instantiate() as Raft
		raft.name = SandbarIsland.RAFT_NAME
		raft.position = at
		session.add_child(raft)
		raft.on_built(_recipe(&"raft"))
		raft.integrity = integrity
	else:
		site = SITE_SCENE.instantiate() as BuildSite
		site.name = SandbarIsland.RAFT_SITE_NAME
		site.recipe = _recipe(&"raft")
		site.party_scaled = true
		site.synced = true
		site.position = at
		session.add_child(site)
		site.set_party(session.peer_ids().size())
	var keeper := HeavyLoads.new()
	keeper.name = HeavyLoads.NAME
	session.add_child(keeper)
	keeper.setup(session, null, 0, false)
	for id: int in session.peer_ids():
		session.body(id).global_position = raft.work_point.global_position if raft != null else site.global_position
	_listen(peer)
	_run(HANDS.settle_s + 0.5)
	ear.shots.clear()


# The host's player and `others` on a bare beach, moved by nobody.
func _beach(others: Array[int]) -> void:
	var ground := GridTerrain.new()
	ground.default_terrain = DataEnums.Terrain.BEACH
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	add_child_autofree(session)
	session.start()
	for id: int in others:
		session._add_player(id)
	for id: int in session.peer_ids():
		var body: PlayerBody = session.body(id)
		body.player_input.enabled = false
		body.auto_advance = false
		body.set_physics_process(false)
		body.terrain = ground
		body.global_position = Vector2(200.0, 200.0)


func _listen(peer: int) -> void:
	hands = HandSounds.new()
	hands.out.audio = ear
	add_child_autofree(hands)
	hands.set_process(false)
	hands.bind(session, peer)


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		hands.step(STEP_S)


# `peer` puts `count` of `id` in `where` with a press, out of the bag.
func _feed(peer: int, id: StringName, count: int, where: BuildSite) -> void:
	var body: PlayerBody = session.body(peer)
	body.inventory.add(id, count)
	assert_gt(where.feed(body), 0, "it goes in")


func _recipe(id: StringName) -> RecipeData:
	return GameState.content.get_entry(&"recipes", id) as RecipeData


func test_solo_ones_own_wood_is_heard_once() -> void:
	_ashore(0.0)
	_feed(HOST, &"driftwood", 4, site)
	_run(1.0)
	assert_eq(ear.shots, [[HANDS.set_down_id, 0.0, 0.0, 1.0, &""]] as Array[Array], "in one's own hands, and nobody else's")


func test_solo_a_motor_in_hands_goes_in_with_its_weight_once() -> void:
	_ashore(40.0)
	var me: PlayerBody = session.body(HOST)
	var keeper := HeavyLoads.of(session)
	assert_true(raft.open_job_for(me, _recipe(&"raft_fuera_borda")))
	var motor := keeper.lay(MOTOR, me.position + Vector2(10.0 * TILE, 0.0))
	_run(0.5)
	assert_true(keeper.take(motor, me))
	hands.step(STEP_S)
	assert_eq(_heard(), [&"heavy_lift"] as Array[StringName])
	motor.position = me.position
	_run(1.0)
	ear.shots.clear()
	keeper._deliver(motor)
	assert_true(motor.consumed)
	_run(1.0)
	assert_eq(_heard(), [&"heavy_drop"] as Array[StringName], "no pat beside the thud")


func test_solo_a_motor_on_the_ground_goes_in_with_its_weight() -> void:
	_ashore(40.0)
	var me: PlayerBody = session.body(HOST)
	assert_true(raft.open_job_for(me, _recipe(&"raft_fuera_borda")))
	var motor := HeavyLoads.of(session).lay(MOTOR, me.position + Vector2(8.0, 0.0))
	_run(0.5)
	ear.shots.clear()
	me.inventory.add(&"rope", 2)
	assert_gt(raft.job.feed(me), 0)
	assert_true(motor.consumed)
	_run(1.0)
	assert_eq(_heard(), [&"heavy_drop"] as Array[StringName], "the ropes that go in with it are not heard beside it")


func test_solo_a_heavy_thing_put_down_is_heard_as_ever() -> void:
	_ashore(40.0)
	var me: PlayerBody = session.body(HOST)
	var keeper := HeavyLoads.of(session)
	var motor := keeper.lay(MOTOR, me.position + Vector2(TILE, 0.0))
	_run(0.5)
	keeper.take(motor, me)
	hands.step(STEP_S)
	keeper.let_go(motor, me)
	_run(1.0)
	assert_eq(_heard(), [&"heavy_lift", &"heavy_drop"] as Array[StringName])


func test_a_friends_logs_are_one_pat_and_softer_than_ones_own() -> void:
	_ashore(0.0, [TITA])
	for log: int in 3:
		_feed(TITA, &"driftwood", 1, site)
	hands.step(STEP_S)
	assert_eq(ear.shots.size(), 1, "three in one frame are one")
	assert_eq([ear.shots[0][0], ear.shots[0][1], ear.shots[0][4]], [HANDS.set_down_id, HANDS.mate_db, CueOut.others(HANDS.set_down_id)], "beside one's own, never in its place")
	_run(1.0)
	assert_eq(ear.shots.size(), 1)
	ear.shots.clear()
	# A bag emptied press by press: no more often than the gap.
	var presses: int = 0
	for id: StringName in [&"driftwood", &"rope", &"inner_tube", &"inner_tube"]:
		_feed(TITA, id, 1, site)
		presses += 1
		hands.step(STEP_S)
	assert_eq(_heard(), [HANDS.set_down_id] as Array[StringName], "%d presses in %.1f s" % [presses, presses * STEP_S])


func test_ones_own_and_a_friends_in_the_same_breath_are_one() -> void:
	_ashore(0.0, [TITA])
	_feed(HOST, &"driftwood", 1, site)
	_feed(TITA, &"driftwood", 1, site)
	_run(1.0)
	assert_eq(_heard(), [HANDS.set_down_id] as Array[StringName])
	_feed(TITA, &"driftwood", 1, site)
	_run(1.0)
	assert_eq(_heard(), [HANDS.set_down_id] as Array[StringName], "and the next is theirs")


# The host's word on a full build may come a frame before its word on whose it was.
func test_a_guest_waits_to_know_whose_it_was() -> void:
	_ashore(0.0, [TITA], TITA)
	var tita: PlayerBody = session.body(TITA)
	tita.inventory.add(&"driftwood", 2)
	assert_eq(site.deposit(tita), 2)
	hands.step(STEP_S / 2.0)
	assert_eq(_heard(), NONE, "somebody's")
	site.tell_put_in(tita)
	_run(1.0)
	assert_eq(ear.shots, [[HANDS.set_down_id, 0.0, 0.0, 1.0, &""]] as Array[Array], "their own, once")
	ear.shots.clear()
	_feed(HOST, &"driftwood", 1, site)
	_run(1.0)
	assert_eq(_heard(), [HANDS.set_down_id] as Array[StringName], "and a friend's comes all the same")


func test_from_the_other_end_of_the_island_nobody_hears_it() -> void:
	_ashore(0.0, [TITA])
	session.body(HOST).global_position += Vector2(80.0 * TILE, 0.0)
	_run(0.5)
	ear.shots.clear()
	_feed(TITA, &"driftwood", 1, site)
	_run(1.0)
	assert_eq(_heard(), NONE)


# A mend is mostly opened with all it needs in hand: the job and what is in it come in the same frame.
func test_a_friend_who_opens_a_job_with_the_wood_in_hand_is_heard() -> void:
	_ashore(40.0, [TITA])
	var tita: PlayerBody = session.body(TITA)
	tita.inventory.add(&"driftwood", 1)
	tita.inventory.add(&"rope", 1)
	assert_true(raft.open_job_for(tita, _recipe(&"raft_mend")))
	_run(1.0)
	assert_eq(_heard(), [HANDS.set_down_id] as Array[StringName])
	# The job is given up, and somebody opens another.
	raft.end_job()
	_run(1.0)
	assert_eq(_heard(), NONE, "what goes back to their bag is theirs")
	assert_true(raft.open_job_for(tita, _recipe(&"raft_mend")))
	_run(1.0)
	assert_eq(_heard(), [HANDS.set_down_id] as Array[StringName], "a new one starts from nothing")


func test_a_friends_motor_falls_once_for_whoever_is_near() -> void:
	for carried: bool in [true, false]:
		NetManager.start_solo()
		_ashore(40.0, [TITA, PEPE])
		var tita: PlayerBody = session.body(TITA)
		var keeper := HeavyLoads.of(session)
		assert_true(raft.open_job_for(tita, _recipe(&"raft_fuera_borda")))
		var motor := keeper.lay(MOTOR, tita.position + Vector2(8.0, 0.0))
		_run(0.5)
		if carried:
			keeper.take(motor, tita)
			hands.step(STEP_S)
			ear.shots.clear()
			keeper._deliver(motor)
		else:
			ear.shots.clear()
			assert_gt(raft.job.feed(tita), 0)
		assert_true(motor.consumed)
		_run(1.0)
		# As loud as one's own, for it weighs the same in any hands, and never in the place of one's own.
		assert_eq(ear.shots, [[HANDS.drop_id, 0.0, 0.0, 1.0, CueOut.others(HANDS.drop_id)]] as Array[Array], "carried: %s" % carried)
		ear.shots.clear()
		hands.free()
		session.free()


# A friend's motor in their hands at its job, the listener's player `tiles` away, and nothing heard yet.
func _a_friend_holds_a_motor(tiles: float = 0.0) -> HeavyLoad:
	_ashore(40.0, [TITA])
	var tita: PlayerBody = session.body(TITA)
	assert_true(raft.open_job_for(tita, _recipe(&"raft_fuera_borda")))
	var motor := HeavyLoads.of(session).lay(MOTOR, tita.position + Vector2(8.0, 0.0))
	assert_true(HeavyLoads.of(session).take(motor, tita))
	session.body(HOST).global_position += Vector2(tiles * TILE, 0.0)
	_run(0.5)
	ear.shots.clear()
	return motor


func test_a_friends_motor_is_not_heard_from_the_other_end_of_the_island() -> void:
	var motor := _a_friend_holds_a_motor(80.0)
	HeavyLoads.of(session)._deliver(motor)
	assert_true(motor.consumed)
	_run(1.0)
	assert_eq(_heard(), NONE)


# One's own rope a moment before hides a friend's rope, and not their motor.
func test_a_friends_motor_is_heard_right_after_ones_own_rope() -> void:
	var motor := _a_friend_holds_a_motor()
	_feed(HOST, &"rope", 1, raft.job)
	hands.step(STEP_S)
	HeavyLoads.of(session)._deliver(motor)
	_run(1.0)
	assert_eq(_heard(), [HANDS.set_down_id, HANDS.drop_id] as Array[StringName])


# Two at one motor: the build is told whose it was by the first name only, and each hears it fall once.
func test_the_second_at_the_same_motor_hears_it_too() -> void:
	_ashore(40.0, [TITA])
	var tita: PlayerBody = session.body(TITA)
	var me: PlayerBody = session.body(HOST)
	var keeper := HeavyLoads.of(session)
	assert_true(raft.open_job_for(tita, _recipe(&"raft_fuera_borda")))
	var motor := keeper.lay(MOTOR, tita.position)
	keeper.take(motor, tita)
	keeper.take(motor, me)
	assert_eq(motor.carriers.size(), 2)
	_run(0.5)
	ear.shots.clear()
	keeper._deliver(motor)
	_run(1.0)
	assert_eq(_heard(), [HANDS.drop_id] as Array[StringName])


# --- a boatman's motor -----------------------------------------------------------------------------

# A run of the host's player, and `others`, on Yoyo's island: the host has met him, and listens.
func _by_yoyo(others: Array[int] = []) -> void:
	people = PeopleRig.new(self, "test_quien_toca_se_oye_yoyo")
	people.before()
	shell = people.shell()
	await people.go_to(shell, YOYOS_ISLAND)
	session = shell.session
	for id: int in others:
		session._add_player(id)
		session.body(id).player_input.enabled = false
	PeopleRig.talk(shell, YOYO)
	_listen(HOST)
	_run(HANDS.settle_s + 0.5)


# A heavy find of `id` a tile from Yoyo's feet, seen there for a while.
func _beside_yoyo(id: StringName) -> HeavyLoad:
	var find := HeavyLoads.of(session).lay(id, NpcKeeper.of(session).body_of(YOYO).position + Vector2(TILE, 0.0))
	_run(HANDS.settle_s + 0.5)
	ear.shots.clear()
	return find


func test_solo_a_motor_yoyo_takes_off_the_ground_is_heard_to_go() -> void:
	await _by_yoyo()
	var motor := _beside_yoyo(MOTOR)
	assert_eq(PeopleRig.talk(shell, YOYO), [&"yoyo_part_1"] as Array[StringName])
	assert_true(motor.consumed, "he has it")
	_run(1.0)
	assert_eq(_heard(), [HANDS.drop_id] as Array[StringName], "once, with its weight")
	# It is worth two parts of three: with the next his motor runs, and that is what is heard then.
	var battery := _beside_yoyo(BATTERY)
	assert_eq(PeopleRig.talk(shell, YOYO)[0], &"yoyo_fixed_1")
	assert_true(battery.consumed)
	_run(1.0)
	assert_eq(_heard(), NONE, "WorldSounds plays the motor")


func test_a_motor_yoyo_takes_out_of_a_friends_hands_is_heard_once() -> void:
	await _by_yoyo([TITA])
	var motor := _beside_yoyo(MOTOR)
	session.body(TITA).global_position = motor.global_position
	assert_true(HeavyLoads.of(session).take(motor, session.body(TITA)))
	_run(0.5)
	assert_eq(_heard(), [HANDS.lift_id] as Array[StringName])
	PeopleRig.talk(shell, YOYO)
	assert_true(motor.consumed)
	assert_true(motor.carriers.is_empty(), "out of her hands")
	_run(1.0)
	assert_eq(_heard(), [HANDS.drop_id] as Array[StringName])


# What the host tells a player who has just come: the find they see lying there is used up, and Yoyo has two parts.
func test_whoever_has_just_come_hears_nothing_of_what_yoyo_took() -> void:
	await _by_yoyo()
	var motor := _beside_yoyo(MOTOR)
	hands.free()
	_listen(HOST)
	hands.step(STEP_S)
	PeopleRig.talk(shell, YOYO)
	assert_true(motor.consumed)
	_run(1.0)
	assert_eq(_heard(), NONE)
	# And a part out of a bag has no weight.
	_run(HANDS.settle_s)
	NpcKeeper.of(session).boatmen.job_of(YOYO).given = 0
	session.body(HOST).inventory.add(&"spark_plug", 1)
	PeopleRig.talk(shell, YOYO)
	assert_eq(NpcKeeper.of(session).boatmen.given_of(YOYO), 1)
	_run(1.0)
	assert_does_not_have(_heard(), HANDS.drop_id)


func test_what_was_in_it_before_is_no_news() -> void:
	_ashore(0.0, [TITA])
	_feed(TITA, &"driftwood", 2, site)
	hands.free()
	_listen(HOST)
	_run(4.0)
	assert_eq(_heard(), NONE, "whoever goes on with a kept run")
	# Another player comes: the raft asks for more, and nobody put anything in.
	site.set_party(3)
	assert_eq(site.party, 3)
	_run(1.0)
	assert_eq(_heard(), NONE)
	_feed(TITA, &"driftwood", 1, site)
	_run(1.0)
	assert_eq(_heard(), [HANDS.set_down_id] as Array[StringName])


func test_solo_listening_changes_nothing() -> void:
	var ends: Array[Array] = []
	for listening: bool in [true, false]:
		NetManager.start_solo()
		WeatherManager.sky.start_at(0.0)
		seed(7)
		_ashore(0.0)
		if not listening:
			hands.free()
		var me: PlayerBody = session.body(HOST)
		me.inventory.add(&"driftwood", 6)
		me.inventory.add(&"rope", 3)
		site.feed(me)
		if listening:
			_run(1.0)
		ends.append([site.deposited.duplicate(), site.tags_deposited.duplicate(), me.inventory.count_id(&"driftwood"), me.inventory.count_id(&"rope"), session.get_child_count() > 0, randi()])
		if listening:
			hands.free()
		session.free()
	assert_eq(ends[0], ends[1])


# --- one eye open ------------------------------------------------------------------------------------

# The host's player and `others` by a fire at night, all of them near; `peer` listens.
func _by_the_fire(others: Array[int], peer: int = HOST) -> RestKeeper:
	_beach(others)
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	session.add_child(keeper)
	keeper.setup(session)
	keeper.set_physics_process(false)
	keeper.set_process(false)
	company = CompanySounds.new()
	company.out.audio = ear
	add_child_autofree(company)
	company.set_process(false)
	company.bind(session, peer)
	company.step(STEP_S)
	return keeper


# `peer`'s player dies, and the keeper counts who is left as it does on each of its steps.
func _dies(keeper: RestKeeper, peer: int) -> void:
	session.body(peer).meters.dead = true
	keeper._share()


# What the keeper tells every peer: how each of the party lies.
func _lie(keeper: RestKeeper, states: Dictionary[int, int]) -> void:
	var bytes := PackedByteArray()
	var asleep: int = 0
	for peer: int in states:
		bytes.append(states[peer])
		asleep += int(states[peer] != S.AWAKE)
	keeper.apply_rest(PackedInt32Array(states.keys()), bytes, asleep, session.peer_ids().size())


# The seconds in which a snore came, over the next `seconds`.
func _snores(seconds: float) -> Array[float]:
	var at: Array[float] = []
	for i: int in roundi(seconds / STEP_S):
		company.step(STEP_S)
		if _heard().has(COMPANY.snore_id):
			at.append((i + 1) * STEP_S)
	return at


func test_solo_a_lone_sleeper_snores_as_ever() -> void:
	for state: int in [S.SLEEP, S.SIESTA]:
		NetManager.start_solo()
		var keeper := _by_the_fire([])
		_lie(keeper, {HOST: state} as Dictionary[int, int])
		assert_false(keeper.waits_for_friends())
		var at: Array[float] = _snores(40.0)
		assert_between(at.size(), 4, 8, "%s" % [at])
		assert_gt(at[0], COMPANY.snore_after_s - STEP_S, "nobody snores as they lie down")
		company.free()
		session.free()


func test_with_a_friend_up_nobody_hears_their_own_snore() -> void:
	var keeper := _by_the_fire([TITA])
	_lie(keeper, {HOST: S.SLEEP, TITA: S.AWAKE} as Dictionary[int, int])
	assert_true(keeper.waits_for_friends())
	assert_eq(_snores(60.0), [] as Array[float], "a minute with one eye open")
	# She lies down across the island: the eyes close, and the first snore says so.
	session.body(TITA).position += Vector2(60.0 * TILE, 0.0)
	_lie(keeper, {HOST: S.SLEEP, TITA: S.SLEEP} as Dictionary[int, int])
	assert_false(keeper.waits_for_friends())
	var at: Array[float] = _snores(4.0)
	assert_eq(at.size(), 1, "one's own, and hers is out of hearing")
	assert_between(at[0], RestTuning.standard().close_eyes_s, 2.0, "as the dark closes")
	# And up she gets again: one eye open, and quiet.
	_lie(keeper, {HOST: S.SLEEP, TITA: S.AWAKE} as Dictionary[int, int])
	assert_eq(_snores(20.0), [] as Array[float])


func test_whoever_is_up_hears_the_friend_who_sleeps() -> void:
	var keeper := _by_the_fire([TITA], TITA)
	_lie(keeper, {HOST: S.SLEEP, TITA: S.AWAKE} as Dictionary[int, int])
	assert_between(_snores(40.0).size(), 4, 8, "the 'z z' over their head says the same")


func test_the_one_lying_beside_a_sleeper_hears_the_other() -> void:
	var keeper := _by_the_fire([TITA, PEPE])
	_lie(keeper, {HOST: S.SLEEP, TITA: S.SLEEP, PEPE: S.AWAKE} as Dictionary[int, int])
	assert_true(keeper.waits_for_friends())
	assert_between(_snores(40.0).size(), 4, 8, "hers alone")


# The bells of a death carry over the whole island, and nobody laughs over them.
func _bells_s() -> float:
	return maxf((load(ear.bank.entry(AlarmSoundTuning.standard().died_id).file) as AudioStream).get_length(), SummaryScreen.BELLS_S)


func test_a_friend_who_dies_is_not_followed_by_a_snore() -> void:
	var keeper := _by_the_fire([TITA])
	session.body(TITA).position += Vector2(60.0 * TILE, 0.0)
	_lie(keeper, {HOST: S.SLEEP, TITA: S.AWAKE} as Dictionary[int, int])
	assert_eq(_snores(20.0), [] as Array[float])
	_dies(keeper, TITA)
	assert_eq(keeper.needed, 1)
	assert_false(keeper.waits_for_friends(), "nobody else is up: the eyes close")
	var at: Array[float] = _snores(20.0)
	assert_between(at.size(), 2, 4, "the night goes on")
	assert_gt(at[0], _bells_s(), "after the bells")
	assert_gte(at[0], COMPANY.snore_after_s, "as if they had just lain down")


func test_nor_by_one_as_the_last_friend_lies_down_right_after() -> void:
	var keeper := _by_the_fire([TITA, PEPE])
	for peer: int in [TITA, PEPE]:
		session.body(peer).position += Vector2(60.0 * TILE, 0.0)
	_lie(keeper, {HOST: S.SLEEP, TITA: S.AWAKE, PEPE: S.AWAKE} as Dictionary[int, int])
	assert_eq(_snores(20.0), [] as Array[float])
	_dies(keeper, TITA)
	assert_true(keeper.waits_for_friends(), "Pepe is still up")
	assert_eq(_snores(0.5), [] as Array[float])
	keeper._states[PEPE] = S.SLEEP
	keeper._share()
	assert_false(keeper.waits_for_friends())
	var at: Array[float] = _snores(20.0)
	assert_gt(at[0] + 0.5, _bells_s())


func test_whoever_sleeps_already_holds_it_over_the_bells() -> void:
	var keeper := _by_the_fire([TITA, PEPE])
	session.body(TITA).position += Vector2(60.0 * TILE, 0.0)
	_lie(keeper, {HOST: S.SLEEP, TITA: S.SLEEP, PEPE: S.SLEEP} as Dictionary[int, int])
	# Whatever is left of each one's pause.
	for left_s: float in [1.0, 3.0, 5.0]:
		session.body(TITA).meters.dead = false
		keeper._share()
		_snores(left_s)
		_dies(keeper, TITA)
		var at: Array[float] = _snores(20.0)
		assert_gt(at[0], _bells_s(), "neither one's own nor Pepe's beside them")
