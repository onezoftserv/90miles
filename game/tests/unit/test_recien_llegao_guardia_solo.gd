extends GutTest
## recien-llegao (audio "The sea is heard to open and to shut", "A friend rowed off is no all-clear") with exactly 1
## player, offline, on the real sandbar with its patrol boat, its brain called by hand: the guard drawn away by the
## player's own fire or noise, or by somebody else's, and back again, each moment one sound; then, in the same session
## with no network, a friend rowed out and one hauled aboard. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const GUARDS: GuardSoundTuning = preload("res://resources/guard_sounds.tres")
const RUN_SEED: int = 7
const TILE: float = 16.0
## Two in the afternoon, by day (DayClock: 06:00 at 0 s, 30 s an hour).
const DAY_S: float = 240.0
const STEP_S: float = 0.1
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const PEPE: int = 12
const NONE: Array[StringName] = []
## What this is about; the surf, the thunder and the bag are other tests'.
const NEWS: Array[StringName] = [&"patrol_alert", &"patrol_calm", &"sea_open", &"sea_shut", &"rowed_off"]


## Stands in for the AudioManager: what was asked for of the patrol's news.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var shots: Array[StringName] = []

	func play_sfx(id: StringName, _db: float = 0.0) -> void:
		if NEWS.has(id):
			shots.append(id)

	func play_sfx_at(id: StringName, _db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		play_sfx(id)

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func stop_loops() -> void:
		pass


var settings_path: String = UserTmp.path("test_recien_llegao_guardia.cfg")
var shell: GameShell
var session: CoopSession
var me: PlayerBody
var boat: Creature
var brain: PatrolRoute
var watch: LureWatch
var ear: Ear
var sounds: RunSounds
## Whoever else listens, stepped with it.
var others: Array[RunSounds] = []
var raft_px: Vector2
## Somebody else's signal fire, stepped with the rest once it stands.
var keeper: Humareda = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	me = _hold(HOST)
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DAY_S)
	await wait_physics_frames(3)
	me.set_physics_process(false)
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	boat = spawner.creatures(&"patrol_boat")[0]
	brain = boat.brain as PatrolRoute
	boat.set_physics_process(false)
	watch = shell.hud.lure_watch
	raft_px = Objective.launch_point(session)
	ear = Ear.new()
	add_child_autofree(ear)
	others.clear()
	keeper = null
	sounds = _listen(HOST)


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _hold(peer: int) -> PlayerBody:
	var body := session.body(peer)
	body.player_input.enabled = false
	body.auto_advance = false
	return body


# The run's own reader, wired as the shell wires it, heard by `peer`; `settle_s` as on a guest who has just come.
func _listen(peer: int, settle_s: float = 0.0) -> RunSounds:
	var heard := RunSounds.new()
	heard.audio = ear
	heard.settle_s = settle_s
	add_child_autofree(heard)
	heard.set_process(false)
	heard.bind(session, peer)
	watch.told.connect(heard.guard.told)
	ear.shots.clear()
	return heard


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		if keeper != null:
			keeper.step(STEP_S)
		watch.step()
		sounds.step(STEP_S)
		for other: RunSounds in others:
			other.step(STEP_S)


# What was heard since the last look.
func _heard() -> Array[StringName]:
	var list: Array[StringName] = ear.shots.duplicate()
	ear.shots.clear()
	return list


# A cell where a fire fits near the sea, the farthest from the raft (`far`) or the nearest.
func _fire_cell(far: bool) -> Vector2i:
	var recipe := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	var triggers: PatrolTriggers = PatrolTriggers.build(session.terrain, Vector2i(80, 80), boat.data.patrol)
	var best: Vector2i = Vector2i(-1, -1)
	var best_px: float = 0.0
	for cell: Vector2i in triggers.sea_distance:
		if not triggers.smoke_qualifies(cell, DataEnums.DayPhase.DAY) or not SitePlacer.ground_fits(cell, recipe, session.terrain, [] as Array[Vector2]):
			continue
		var gap: float = IslandLayout.cell_center(cell).distance_to(raft_px)
		if best.x < 0 or (gap > best_px if far else gap < best_px):
			best = cell
			best_px = gap
	return best


# The player's own fire on `cell`, seen by the boat.
func _light(cell: Vector2i) -> void:
	session.spawn_structure(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, IslandLayout.cell_center(cell))
	brain.enter(PatrolRoute.State.LAP)
	brain._watch_smoke(PatrolRoute.SMOKE_CHECK_S)
	assert_true(brain.squad_ashore(), "the smoke brought the squad")


# The fire far off that opens the sea, heard to its end.
func _open_the_sea() -> void:
	_light(_fire_cell(true))
	_run(2.0)
	assert_eq(_heard(), [&"patrol_alert", &"sea_open"] as Array[StringName])


func test_every_sound_it_names_is_in_the_bank() -> void:
	assert_eq(GUARDS.problems(), PackedStringArray())
	for id: StringName in [GUARDS.sea_open_id, GUARDS.sea_shut_id, GUARDS.rowed_off_id]:
		var sound: SoundData = ear.bank.entry(id)
		assert_not_null(sound, "%s is in the sound bank" % id)
		assert_false(sound.caption_es.is_empty() or sound.caption_en.is_empty(), "%s is read too" % id)
	for key: StringName in GUARDS.open_lines + ([GUARDS.shut_line, GUARDS.spotted_line] as Array[StringName]):
		assert_false(HudText.load_default().line(key, "es").is_empty(), "%s is a line of the game" % key)
	# Whoever only reads has the same words from the caption and from the line that stands beside it.
	assert_string_contains(HudText.load_default().line(LureWatch.WATCHING_LINE, "es").to_lower(), ear.bank.entry(GUARDS.sea_shut_id).caption_es.to_lower())
	# la-ultima-lectura: what the open sea is good for, and never that nobody watches it.
	var open: SoundData = ear.bank.entry(GUARDS.sea_open_id)
	assert_eq([open.caption_es, open.caption_en], ["Se puede zarpar", "OK to shove off"])
	assert_string_contains(HudText.load_default().line(LureWatch.SMOKE_LINE, "es"), "zarpar")
	assert_string_contains(HudText.load_default().line(LureWatch.SMOKE_LINE, "en"), "shove off")
	assert_true(GUARDS.open_lines.has(LureWatch.SMOKE_LINE) and GUARDS.open_lines.has(LureWatch.NOISE_LINE))
	assert_eq([GUARDS.shut_line, GUARDS.spotted_line], [LureWatch.WATCHING_LINE, LureWatch.SPOTTED_LINE])
	assert_eq(GUARDS.sea_after_s, 1.2)


func test_the_shell_hands_the_lines_to_the_ear() -> void:
	var own := shell.hud.get_node_or_null(^"RunSounds") as RunSounds
	assert_not_null(own)
	assert_true(watch.told.is_connected(own.guard.told))


# --- the sea, alone -------------------------------------------------------------------------------

func test_solo_the_sea_opens_after_the_alarm_and_shuts_in_place_of_the_all_clear() -> void:
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	_light(_fire_cell(true))
	_run(1.0)
	assert_eq(_heard(), [&"patrol_alert"] as Array[StringName], "the alarm that sent them ashore goes first")
	_run(0.5)
	assert_eq(_heard(), [&"sea_open"] as Array[StringName], "then the best news a launch can have")
	assert_null(LaunchSight.seen_in(session, raft_px), "and it is true")
	_run(5.0)
	assert_eq(_heard(), NONE, "once")
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), [&"sea_shut"] as Array[StringName], "no all-clear as the sea stops being open")


func test_solo_a_noise_opens_it_as_smoke_does() -> void:
	var far_px: Vector2 = IslandLayout.cell_center(_fire_cell(true))
	brain.enter(PatrolRoute.State.LAP)
	boat.position = far_px + Vector2(6.0, 0.0) * TILE
	session.events.make_noise(far_px, 12.0, &"maracas")
	_run(2.0)
	assert_eq(watch.said.back(), LureWatch.NOISE_LINE)
	assert_eq(_heard(), [&"patrol_alert", &"sea_open"] as Array[StringName])


func test_solo_being_seen_shuts_it_with_the_alarm_alone() -> void:
	_open_the_sea()
	brain.soldier_spotted(boat)
	brain._docked_spot(me, &"sight")
	_run(3.0)
	assert_eq(watch.said.back(), LureWatch.SPOTTED_LINE)
	assert_eq(_heard(), [&"patrol_alert"] as Array[StringName], "the alarm says it all")
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), [&"patrol_calm"] as Array[StringName], "and they leave as they always did")


func test_solo_seen_by_a_soldier_who_only_shouts_the_sea_shuts_a_breath_later() -> void:
	_open_the_sea()
	brain.soldier_spotted(boat)
	_run(1.0)
	assert_eq(_heard(), NONE, "his whistle first")
	_run(1.0)
	assert_eq(_heard(), [&"sea_shut"] as Array[StringName])


func test_solo_over_before_it_was_heard_it_never_opened() -> void:
	_light(_fire_cell(true))
	_run(0.6)
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), [&"patrol_alert", &"patrol_calm"] as Array[StringName])


func test_solo_a_fire_by_the_raft_opens_nothing() -> void:
	_light(_fire_cell(false))
	watch.told.emit(LureWatch.NEAR_LINE)
	_run(3.0)
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), [&"patrol_alert", &"patrol_calm"] as Array[StringName], "too near: the alarm is heard at that instant")


func test_solo_a_line_that_a_screen_covered_opens_nothing_and_so_shuts_nothing() -> void:
	for covered_to_the_end: bool in [true, false]:
		watch.screen_shown = true
		if covered_to_the_end:
			_light(_fire_cell(true))
		else:
			brain._dock(&"smoke", IslandLayout.cell_center(_fire_cell(true)), null)
		_run(3.0)
		assert_eq(_heard(), [&"patrol_alert"] as Array[StringName], "the player was told nothing")
		watch.screen_shown = covered_to_the_end
		brain._squad_gone()
		_run(3.0)
		assert_eq(watch.said.has(LureWatch.WATCHING_LINE), not covered_to_the_end)
		assert_eq(_heard(), [&"patrol_calm"] as Array[StringName], "no door shuts that was not heard to open")


func test_solo_what_was_heard_to_open_is_heard_to_shut_under_a_screen() -> void:
	_open_the_sea()
	watch.screen_shown = true
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), [&"sea_shut"] as Array[StringName], "the eye is on a screen, and the ear still knows")


func test_solo_once_away_from_the_island_the_sea_is_no_news() -> void:
	_open_the_sea()
	me.left_island = true
	assert_true(session.off_island(HOST))
	_run(0.2)
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), [&"patrol_calm"] as Array[StringName])


func test_solo_whoever_leaves_as_a_soldier_shouts_hears_no_door_at_sea() -> void:
	_open_the_sea()
	brain.soldier_spotted(boat)
	_run(0.5)
	me.left_island = true
	_run(3.0)
	assert_eq(_heard(), NONE)


# --- somebody else's signal fire ------------------------------------------------------------------

# Their fire on the far point, burning, with its keeper beside it; no frames of its own.
func _others_fire() -> Humareda:
	var other := Humareda.new()
	other.name = String(Humareda.NAME)
	session.add_child(other)
	other.set_physics_process(false)
	other.setup(session, Vector2i(80, 80), CreatureNav.cell_of(raft_px), 1, RUN_SEED)
	assert_true(other.light_now(), "lit")
	_run(0.1)
	assert_eq(_heard(), NONE)
	return other


# The boat sees their smoke and lands its squad for it.
func _dock_for(other: Humareda) -> void:
	brain.enter(PatrolRoute.State.LAP)
	brain._raise(&"smoke", other.fire.global_position, null)
	assert_true(brain.squad_ashore(), "the smoke brought the squad")
	assert_not_null(LaunchSight.lured_boat(session))


func test_solo_somebody_elses_fire_has_the_same_two_sounds() -> void:
	keeper = _others_fire()
	_dock_for(keeper)
	_run(2.0)
	assert_eq(_heard(), [&"patrol_alert", &"sea_open"] as Array[StringName])
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), [&"patrol_calm"] as Array[StringName], "the boat's own all-clear: nobody watches the sea yet")
	_run(keeper.tuning.back_after_s)
	assert_eq(_heard(), [&"sea_shut"] as Array[StringName], "and the sea shuts with its line")


# The guard is busy at that fire until its squad has been back aboard for a while, whoever is seen meanwhile.
func test_solo_at_somebody_elses_fire_the_sea_stays_open_though_somebody_is_seen() -> void:
	keeper = _others_fire()
	_dock_for(keeper)
	_run(2.0)
	_heard()
	brain.soldier_spotted(boat)
	_run(3.0)
	assert_null(LaunchSight.lured_boat(session))
	assert_null(LaunchSight.seen_in(session, raft_px), "still nobody watches the sea")
	assert_eq(_heard(), NONE, "so nothing shuts")
	brain._docked_spot(me, &"sight")
	_run(3.0)
	assert_null(LaunchSight.seen_in(session, raft_px))
	assert_eq(_heard(), [&"patrol_alert"] as Array[StringName], "the boat's alarm is the alarm")
	brain._squad_gone()
	_run(3.0)
	assert_null(LaunchSight.seen_in(session, raft_px), "aboard, and not at sea yet")
	assert_eq(_heard(), [&"patrol_calm"] as Array[StringName])
	_run(keeper.tuning.back_after_s)
	assert_not_null(LaunchSight.seen_in(session, raft_px), "now they do")
	assert_eq(_heard(), [&"sea_shut"] as Array[StringName], "once, and only at the end")


# Its line stands on the note, which waits under a sign and is read when that is put away.
func test_solo_the_note_of_somebody_elses_fire_waits_under_a_sign_and_is_heard_at_once() -> void:
	keeper = _others_fire()
	shell.hud.note_label.cover(true)
	_dock_for(keeper)
	_run(2.0)
	assert_eq(_heard(), [&"patrol_alert", &"sea_open"] as Array[StringName], "it is so now")
	shell.hud.note_label.step(60.0)
	shell.hud.note_label.cover(false)
	assert_string_ends_with(shell.hud.note_label.shown_text(), HudText.load_default().line(Humareda.LIT_BUSY_LINE, "es").trim_prefix("%s"), "and its words are still there")


# A guest has the line from the keeper and the boat's state from its own packet, in either order.
func test_a_line_and_its_boat_by_two_ways_are_one_moment() -> void:
	var tita := _friend(TITA)
	var other := _others_fire()
	for friend: bool in [false, true]:
		for line_first: bool in [true, false]:
			_dock_for(other)
			other.set_busy(true)
			_run(2.0)
			if friend:
				_row_off(tita)
			assert_eq(_heard(), [&"patrol_alert", &"sea_open"] as Array[StringName])
			if line_first:
				other.set_busy(false)
			else:
				brain._squad_gone()
			_run(0.2)
			if line_first:
				brain._squad_gone()
			else:
				other.set_busy(false)
			_run(3.0)
			# un-texto-a-la-vez: with the guard still busy at the fire the boat's call is its own all-clear.
			var words: Array[StringName] = [&"rowed_off" if friend else &"sea_shut"]
			if not friend and not line_first:
				words.push_front(&"patrol_calm")
			assert_eq(_heard(), words, "the line first: %s" % line_first)
			_set_free(tita)


# The line alone, with a boat whose word never comes.
func test_a_line_with_no_word_of_its_boat_is_heard_by_itself() -> void:
	var other := _others_fire()
	_dock_for(other)
	other.set_busy(true)
	_run(2.0)
	_heard()
	other.set_busy(false)
	_run(3.0)
	assert_eq(_heard(), [&"sea_shut"] as Array[StringName])


func test_solo_the_whole_party_caught_is_a_scene_and_nobody_is_rowed_off() -> void:
	_open_the_sea()
	var scene := CaptureScene.of(session)
	scene.playing = true
	boat.squad_state = PatrolRoute.Squad.ROWING_OUT
	me.captive = true
	_run(0.2)
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), NONE)
	scene.playing = false
	me.captive = false
	_run(3.0)
	assert_eq(_heard(), NONE, "nor afterwards")


# --- with others ----------------------------------------------------------------------------------

# A friend beside the player, on the same island.
func _friend(peer: int) -> PlayerBody:
	session._add_player(peer)
	var body := _hold(peer)
	body.set_physics_process(false)
	body.position = me.position + Vector2(TILE, 0.0)
	return body


# The squad has `body`, and rows out with them: the friend is taken as the game does it.
func _row_off(body: PlayerBody) -> void:
	brain.capture(body, boat)
	assert_true(body.captive)
	brain.seat(body)
	_run(0.3)
	brain._row_out()
	assert_true(body.taken, "gone with them")
	_run(1.0)


# The next island: whoever was taken lands with the rest.
func _set_free(body: PlayerBody) -> void:
	body.captive = false
	body.taken = false
	body.left_island = false
	_run(0.2)


func test_a_friend_rowed_off_is_no_all_clear() -> void:
	var tita := _friend(TITA)
	_light(_fire_cell(false))
	_run(2.0)
	assert_eq(_heard(), [&"patrol_alert"] as Array[StringName])
	_row_off(tita)
	assert_eq(_heard(), NONE, "still at the oars")
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), [&"rowed_off"] as Array[StringName], "in place of the all-clear")
	# The boat comes again for somebody else's fire, with nobody new aboard.
	brain._dock(&"smoke", raft_px, null)
	_run(1.0)
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), [&"patrol_alert", &"patrol_calm"] as Array[StringName], "once for each friend")


func test_with_the_sea_open_the_friend_is_what_counts() -> void:
	var tita := _friend(TITA)
	_open_the_sea()
	_row_off(tita)
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), [&"rowed_off"] as Array[StringName], "one sound for one moment")


func test_two_friends_go_in_one_boat_and_whoever_is_aboard_hears_it_too() -> void:
	var tita := _friend(TITA)
	var pepe := _friend(PEPE)
	others.append(_listen(TITA))
	_light(_fire_cell(false))
	_run(1.0)
	brain.capture(pepe, boat)
	brain.seat(pepe)
	_row_off(tita)
	assert_true(pepe.taken)
	_heard()
	brain._squad_gone()
	_run(1.0)
	assert_eq(_heard(), [&"rowed_off", &"rowed_off"] as Array[StringName], "one boat, one sound for each who listens, and one of them is aboard")


func test_a_friend_hauled_out_of_the_water_goes_the_same_way() -> void:
	var tita := _friend(TITA)
	tita.global_position = boat.global_position
	brain._haul(tita)
	assert_true(tita.captive_aboard)
	_run(1.0)
	_heard()
	# It looks round for more, finds nobody, and goes on.
	brain.enter(PatrolRoute.State.LAP)
	boat.state_id = brain.state
	boat.alert_serial += 1
	_run(1.0)
	assert_eq(_heard(), [&"rowed_off"] as Array[StringName])
	brain._leave_with_aboard()
	assert_true(tita.taken)
	boat.alert_serial += 1
	_run(1.0)
	assert_eq(_heard(), [&"patrol_calm"] as Array[StringName], "told already")


func test_a_friend_set_free_can_be_taken_again() -> void:
	var tita := _friend(TITA)
	for i: int in 2:
		_light(_fire_cell(false)) if i == 0 else brain._dock(&"smoke", raft_px, null)
		_run(1.0)
		_row_off(tita)
		brain._squad_gone()
		_run(1.0)
		assert_eq(_heard(), [&"patrol_alert", &"rowed_off"] as Array[StringName], "time %d" % (i + 1))
		_set_free(tita)


func test_whoever_comes_later_is_told_nothing_old() -> void:
	var tita := _friend(TITA)
	_light(_fire_cell(false))
	_run(1.0)
	_row_off(tita)
	sounds = _listen(HOST, RunSounds.CLIENT_SETTLE_S)
	_run(RunSounds.CLIENT_SETTLE_S - 0.5)
	_run(1.5)
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), [&"patrol_calm"] as Array[StringName], "she was gone before they came")


func test_whoever_comes_while_a_friend_is_still_ashore_hears_her_go() -> void:
	var tita := _friend(TITA)
	_light(_fire_cell(false))
	_run(1.0)
	brain.capture(tita, boat)
	assert_true(tita.captive and not tita.taken, "in their hands, on the sand")
	sounds = _listen(HOST, RunSounds.CLIENT_SETTLE_S)
	_run(RunSounds.CLIENT_SETTLE_S + 0.5)
	assert_eq(_heard(), NONE)
	_row_off(tita)
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), [&"rowed_off"] as Array[StringName], "they saw her go, and that is no all-clear")


# The coast cay may have two boats, and a big party more.
func _second_boat() -> Creature:
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var second := spawner.spawn_at(boat.data, boat.position)
	spawner.watch.boats.append(second)
	second.set_physics_process(false)
	second.advance(0.0)
	second.brain.enter(PatrolRoute.State.LAP)
	second.state_id = second.brain.state
	second.position = boat.position + Vector2(-20.0 * TILE, 0.0)
	_run(0.2)
	assert_eq(LaunchSight.boats_of(session).size(), 2)
	return second


func test_solo_another_boats_all_clear_does_not_shut_the_sea() -> void:
	var second := _second_boat()
	_open_the_sea()
	second.alert_serial += 1
	_run(2.0)
	assert_eq(_heard(), [&"patrol_calm"] as Array[StringName], "she has nothing to report, and the sea is still open")
	assert_null(LaunchSight.seen_in(session, raft_px))
	brain._squad_gone()
	_run(3.0)
	assert_eq(_heard(), [&"sea_shut"] as Array[StringName])


func test_with_two_boats_a_friend_is_heard_to_go_with_the_one_that_took_them() -> void:
	var second := _second_boat()
	var tita := _friend(TITA)
	var pepe := _friend(PEPE)
	_light(_fire_cell(false))
	_run(1.0)
	_row_off(tita)
	_heard()
	second.alert_serial += 1
	_run(1.0)
	assert_eq(_heard(), [&"patrol_calm"] as Array[StringName], "she is not aboard this one")
	pepe.global_position = second.global_position
	(second.brain as PatrolRoute)._haul(pepe)
	_run(1.0)
	brain._squad_gone()
	_run(1.0)
	assert_eq(_heard(), [&"rowed_off"] as Array[StringName], "Tita, with the first")
	second.brain.enter(PatrolRoute.State.LAP)
	second.state_id = second.brain.state
	second.alert_serial += 1
	_run(1.0)
	assert_eq(_heard(), [&"rowed_off"] as Array[StringName], "and Pepe, with the other")


func test_listening_changes_nothing() -> void:
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	_open_the_sea()
	var seen: Callable = func() -> Array:
		return [boat.alert_serial, boat.squad_state, boat.called_to, boat.position, session.run_record.flags.duplicate(),
			spawner.world.rng.state, spawner._patrol_dice().state]
	var before: Array = seen.call()
	# The engine's own dice, which much of the game throws.
	seed(RUN_SEED)
	var next: int = randi()
	seed(RUN_SEED)
	sounds.guard.told(LureWatch.SPOTTED_LINE)
	for i: int in 30:
		sounds.step(STEP_S)
	assert_eq(_heard(), [&"sea_shut"] as Array[StringName], "it had something to say")
	assert_eq(seen.call(), before)
	assert_eq(randi(), next, "and threw no dice")
