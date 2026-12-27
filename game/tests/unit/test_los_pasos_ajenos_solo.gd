extends GutTest
## los-pasos-ajenos (audio "Whoever walks near is heard", "Whoever sleeps is heard") with exactly 1 player, offline, in
## a run started from the shell: a soldier's boots near and not far, a companion's feet, no step for what is only put
## somewhere, a snore now and then, and nothing changed by listening. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COMPANY: CompanySoundTuning = preload("res://resources/company_sounds.tres")
const TILE: float = 16.0
const STEP_S: float = 0.1
const NONE: Array[StringName] = []

## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	## Each one-shot: [id, db, pan, pitch].
	var shots: Array[Array] = []

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, _take: int = -1, guard: StringName = &"") -> void:
		shots.append([id, db, pan, pitch, guard])


var settings_path: String = UserTmp.path("test_los_pasos_ajenos_solo.cfg")
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var ear: Ear
var company: CompanySounds


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	ear = Ear.new()
	add_child_autofree(ear)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	for node: Node in session.entities.get_children():
		if node is Creature:
			node.free()
	company = shell.hud.get_node("CompanySounds") as CompanySounds
	company.set_process(false)
	company.out.audio = ear
	company.seed_dice(1)
	company.step(STEP_S)
	ear.shots.clear()


func after_each() -> void:
	AudioManager.stop_loops()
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


func _soldier(tiles: float) -> Creature:
	var data := GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData
	var made := session.spawn_creature(data, session.to_local(body.global_position) + Vector2(tiles * TILE, 0.0))
	made.set_physics_process(false)
	company.step(STEP_S)
	return made


# `node` walks `tiles` down the screen, a quarter of a tile a step.
func _walk(node: Node2D, tiles: float) -> void:
	for i: int in roundi(tiles * 4.0):
		node.position.y += 0.25 * TILE
		company.step(STEP_S)


func test_every_sound_they_name_exists() -> void:
	assert_eq(COMPANY.problems(), PackedStringArray())
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for id: StringName in [COMPANY.boot_id, COMPANY.crab_id, COMPANY.snore_id]:
		assert_not_null(bank.entry(id), "%s is in the sound bank" % id)


func test_a_soldiers_boots_are_heard_near_and_from_his_side() -> void:
	var soldier := _soldier(5.0)
	_walk(soldier, 4.0)
	assert_eq(ear.shots.size(), 4, "a step a stride")
	for shot: Array in ear.shots:
		assert_eq(shot[0], &"boot_step")
		assert_gt(float(shot[2]), 0.0, "he is on the right")
	assert_ne(float(ear.shots[0][3]), float(ear.shots[1][3]), "one foot is not the other")
	var near: float = float(ear.shots[0][1])
	_heard()
	soldier.position.x += 6.0 * TILE
	company.step(STEP_S)
	soldier.position.y = session.to_local(body.global_position).y
	company.step(STEP_S)
	_heard()
	_walk(soldier, 2.0)
	assert_lt(float(ear.shots[0][1]), near, "farther is quieter")
	_heard()
	soldier.position.x += COMPANY.boot_tiles * TILE
	company.step(STEP_S)
	_walk(soldier, 4.0)
	assert_eq(_heard(), NONE, "and far off he is not heard at all")


func test_nobody_steps_who_stands_or_is_put_somewhere() -> void:
	var soldier := _soldier(3.0)
	for i: int in 20:
		company.step(STEP_S)
	soldier.position.y += 5.0 * TILE
	company.step(STEP_S)
	assert_eq(_heard(), NONE)


func test_a_friend_aboard_walks_on_the_deck() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 60.0)
	var steps := CompanySounds.new()
	steps.out.audio = ear
	add_child_autofree(steps)
	steps.set_process(false)
	steps.bind(crossing.session(), CoopSession.HOST_ID)
	var friend := crossing.body_of(2)
	for i: int in 16:
		friend.position.x += 2.0 if i % 8 < 4 else -2.0
		steps.step(STEP_S)
	assert_gt(ear.shots.size(), 0)
	for shot: Array in ear.shots:
		assert_eq(shot[0], crossing.route.deck_step_id, "and not on sand")
		assert_eq(shot[4], StringName("others_%s" % crossing.route.deck_step_id), "counted apart from your own")


# camina-parejo: on the host a friend's body takes their steps as a phone's line brings them, eight at once. What
# is heard goes with the figure, which walks evenly.
func test_a_friend_on_a_phone_is_heard_to_walk_evenly() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 60.0)
	var steps := CompanySounds.new()
	steps.out.audio = ear
	add_child_autofree(steps)
	steps.set_process(false)
	steps.bind(crossing.session(), CoopSession.HOST_ID)
	var friend := crossing.body_of(2)
	# From beside the one who hears, for the whole walk to be within earshot.
	friend.position = crossing.body_of(CoopSession.HOST_ID).position + Vector2(8.0, 0.0)
	var heard_at: Array[int] = []
	for i: int in range(1, 65):
		friend.drawn_off.x += 2.0
		if i % 8 == 0:
			friend.position.x += 16.0
			friend.drawn_off.x -= 16.0
		steps.step(STEP_S)
		if _heard() != NONE:
			heard_at.append(i)
	assert_eq(heard_at.size(), floori(64.0 * 2.0 / TILE / COMPANY.stride_tiles))
	for i: int in range(1, heard_at.size()):
		assert_between(heard_at[i] - heard_at[i - 1], 7, 8, "a step a stride, one after the other")


func test_a_companion_walks_on_the_ground_under_them_and_softer_than_you() -> void:
	var friend := (load(CompanionBody.SCENE_PATH) as PackedScene).instantiate() as CompanionBody
	session.entities.add_child(friend)
	friend.set_process(false)
	friend.set_physics_process(false)
	friend.global_position = body.global_position + Vector2(2.0 * TILE, 0.0)
	company.step(STEP_S)
	_heard()
	_walk(friend, 3.0)
	assert_gte(ear.shots.size(), 3)
	var ground := load(PatrolCueTuning.STANDARD_PATH) as PatrolCueTuning
	for shot: Array in ear.shots:
		assert_true(shot[0] == ground.land_cue_id or ground.ground_cue_ids.values().has(shot[0]), "%s is a step" % shot[0])
		assert_lt(float(shot[1]), ground.walk_db, "softer than the listener's own")


func test_a_friends_step_never_takes_the_place_of_your_own() -> void:
	var manager: Node = (load("res://scripts/autoload/audio_manager.gd") as Script).new()
	var now_s: Array[float] = [10.0]
	manager.clock = func() -> float: return now_s[0]
	add_child_autofree(manager)
	watch_signals(manager)
	var out := CueOut.new()
	out.audio = manager
	out.play(&"footstep", -20.0, 0.5, 1.0, &"others_footstep")
	now_s[0] += 0.05
	manager.play_sfx(&"footstep")
	assert_signal_emit_count(manager, "sfx_played", 2, "both feet are heard")
	out.play(&"footstep", -20.0, -0.5, 1.0, &"others_footstep")
	assert_signal_emit_count(manager, "sfx_played", 2, "a crowd's are one at a time")


func test_whoever_sleeps_snores_now_and_then() -> void:
	body.rest_state = PlayerBody.REST_SLEEP
	for i: int in roundi((COMPANY.snore_after_s - 0.5) / STEP_S):
		company.step(STEP_S)
	assert_eq(_heard(), NONE, "nobody snores as they lie down")
	for i: int in roundi(40.0 / STEP_S):
		company.step(STEP_S)
	var snores: int = _heard().size()
	assert_between(snores, 4, 8, "and then again and again")
	body.rest_state = 0
	for i: int in 200:
		company.step(STEP_S)
	assert_eq(_heard(), NONE, "awake")


# Alone there is never a dead friend: the crab is put there as every peer of a party has it.
func test_the_friend_who_came_back_as_a_crab_scuttles_and_talks_higher() -> void:
	var crabs: Cangrejos = Cangrejos.of(session)
	crabs.set_physics_process(false)
	var crab := CangrejoLook.make(crabs.tuning, "Papo", body.position + Vector2(-2.0 * TILE, 0.0))
	crab.set_process(false)
	crab.look_slot = 1
	crabs.add_child(crab)
	crabs.looks[99] = crab
	company.step(STEP_S)
	_heard()
	_walk(crab, 3.0)
	assert_between(ear.shots.size(), 4, 5, "short legs")
	for shot: Array in ear.shots:
		assert_eq(shot[0], &"crab_feet")
		assert_lt(float(shot[2]), 0.0, "on the left")
	var own: HablaVoice = HablaVoice.of_player(1)
	assert_eq(HablaVoice.of(crab).id, own.id, "the same person")
	assert_gt(HablaVoice.of(crab).pitch, own.pitch, "out of a smaller throat")
	_heard()
	crabs.looks[CoopSession.HOST_ID] = crab
	crab.position.x += 40.0 * TILE
	company.step(STEP_S)
	_walk(crab, 3.0)
	assert_gt(ear.shots.size(), 0, "their own crab is where its player listens from")
	assert_almost_eq(float(ear.shots[0][2]), 0.0, 0.01)
	crabs.looks.clear()


func test_listening_changes_nothing() -> void:
	var soldier := _soldier(3.0)
	body.rest_state = PlayerBody.REST_SLEEP
	var before: Array = [body.global_position, body.rest_state, soldier.state_id, session.get_child_count(), session.entities.get_child_count()]
	_walk(soldier, 20.0)
	assert_gt(ear.shots.size(), 0)
	assert_eq([body.global_position, body.rest_state, soldier.state_id, session.get_child_count(), session.entities.get_child_count()], before)
