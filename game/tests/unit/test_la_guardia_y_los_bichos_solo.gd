extends GutTest
## la-guardia-y-los-bichos (audio "The hunt is heard", "The patrol's call says what it is", "Every animal has a voice
## of its own", "A creature's state can be a loop") with exactly 1 player, offline, in a run started from the shell:
## each thing once and from its place, nothing for what was so already, and nothing changed by listening. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const GUARDS: GuardSoundTuning = preload("res://resources/guard_sounds.tres")
const TILE: float = 16.0
const STEP_S: float = 0.1
const FRAME_S: float = 1.0 / 60.0
const NONE: Array[StringName] = []

## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	## Each one-shot: [id, db, pan].
	var shots: Array[Array] = []
	var loops: Dictionary[StringName, float] = {}
	var pans: Dictionary[StringName, float] = {}

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, _pitch: float = 1.0, _take: int = -1) -> void:
		shots.append([id, db, pan])

	func set_loop_level(id: StringName, level: float) -> void:
		loops[id] = level

	func set_loop_pan(id: StringName, pan: float) -> void:
		pans[id] = pan


var settings_path: String = UserTmp.path("test_la_guardia_y_los_bichos_solo.cfg")
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var ear: Ear
var guards: GuardSounds
var beasts: CreatureSounds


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
	guards = shell.hud.get_node("GuardSounds") as GuardSounds
	guards.set_process(false)
	guards.out.audio = ear
	beasts = shell.hud.get_node("CreatureSounds") as CreatureSounds
	beasts.set_process(false)
	beasts.audio = ear
	_run(GUARDS.settle_s + STEP_S)
	_heard()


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


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		guards.step(STEP_S)
		beasts.step(STEP_S)


# A creature of kind `id`, `tiles` east of the player, held still in the state `named`.
func _creature(id: StringName, named: StringName, tiles: float = 3.0) -> Creature:
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	var creature := session.spawn_creature(data, session.to_local(body.global_position) + Vector2(tiles * TILE, 0.0))
	creature.set_physics_process(false)
	_state(creature, named)
	_run(STEP_S)
	_heard()
	return creature


func _state(creature: Creature, named: StringName) -> void:
	creature.state_id = creature.brain.names().find(named)
	assert_gte(creature.state_id, 0, "%s has the state %s" % [creature.data.id, named])


# --- the data -----------------------------------------------------------------------------------

func test_every_sound_they_name_exists() -> void:
	assert_eq(GUARDS.problems(), PackedStringArray())
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for id: StringName in [GUARDS.eye_id, GUARDS.hidden_id, GUARDS.lost_id, GUARDS.grab_id, GUARDS.free_id, bank.patrol_alert_id, bank.patrol_calm_id]:
		assert_not_null(bank.entry(id), "%s is in the sound bank" % id)
	for thief: StringName in AlarmSoundTuning.standard().robbers:
		assert_not_null(GameState.content.get_entry(&"creatures", thief), "%s is a creature" % thief)
		assert_not_null(bank.entry(AlarmSoundTuning.standard().robbers[thief]))
	var colony := GameState.content.get_entry(&"pois", &"colonia_de_aves") as PoiData
	assert_not_null(colony.voice, "the loudest place in the game")
	assert_eq(colony.voice.problems(), PackedStringArray())


func test_no_animal_is_mute_and_none_rattles_like_a_compass() -> void:
	for id: StringName in [&"pajarito", &"pajaro_bobo", &"manzanillo_arbol", &"shore_soldier", &"perro_jibaro", &"stray_dog", &"pelican"]:
		assert_false((GameState.content.get_entry(&"creatures", id) as CreatureData).state_sound_ids.is_empty(), "%s has a voice" % id)
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		assert_ne(data.give_up_sound_id, &"compass_rattle", id)
		if data.stir != null:
			assert_ne(data.stir.rustle_sound_id, &"compass_rattle", id)
			assert_ne(data.stir.swarm_sound_id, &"compass_rattle", id)


# lo-esquivaste: an animal that lies in wait bites a friend at full tell and only then goes under, once their
# line has had its time. It is seen and heard to bite at once, as it does at somebody with no line, and once.
func test_a_bite_is_seen_and_heard_as_the_jaws_shut_however_long_the_line() -> void:
	for id: StringName in [&"morena", &"serpiente", &"cocodrilo", &"el_viejo"]:
		var alone: Array = _bite_of(id, 0)
		assert_eq((alone[0] as Array).size(), 1, "%s: one snap" % id)
		for wait_frames: int in [6, 12, 21]:
			var at_a_friend: Array = _bite_of(id, wait_frames)
			assert_eq(at_a_friend[0], alone[0], "%s with %d frames of line: heard" % [id, wait_frames])
			assert_eq(at_a_friend[1], alone[1], "%s with %d frames of line: drawn" % [id, wait_frames])


# The bite of `id` whose harm waits `wait_frames` at full tell: what is heard and at which frame of the bite, and the
# picture of each of its first 24 frames.
func _bite_of(id: StringName, wait_frames: int) -> Array:
	var beast := _creature(id, &"RISE")
	var look := beast.get_node(^"Look") as CreatureLook
	look.set_process(false)
	for frame: int in 60:
		beast.windup = float(frame) / 60.0
		look.step(FRAME_S)
		beasts.step(FRAME_S)
	_heard()
	var snaps: Array = []
	var pictures: Array = []
	for frame: int in 60:
		beast.windup = 1.0 if frame < wait_frames else 0.0
		if frame >= wait_frames:
			_state(beast, &"SINK")
		look.step(FRAME_S)
		beasts.step(FRAME_S)
		for sound: StringName in _heard():
			snaps.append([sound, frame])
		if frame < 24:
			pictures.append("%s%d" % [look.sprite.animation, look.sprite.frame])
	beast.free()
	_run(STEP_S)
	_heard()
	return [snaps, pictures]


# --- the hunt -----------------------------------------------------------------------------------

func test_the_eye_over_your_head_is_heard_filling() -> void:
	body.spot_shown = 0.2
	_run(STEP_S)
	var low: float = ear.loops.get(&"eye_fill", 0.0)
	assert_gt(low, 0.0)
	body.spot_shown = 0.9
	_run(STEP_S)
	assert_gt(ear.loops.get(&"eye_fill", 0.0), low, "fuller is louder")
	body.stealth_state = MovementStep.Stealth.HIDDEN
	_run(STEP_S)
	assert_eq(ear.loops.get(&"eye_fill", 0.0), 0.0, "in cover the eye shuts")
	assert_eq(_heard(), NONE, "with no guard about, hiding is nothing to tell")


func test_cover_is_told_while_a_guard_is_about() -> void:
	_creature(&"shore_soldier", &"SEARCH")
	body.stealth_state = MovementStep.Stealth.HIDDEN
	_run(1.0)
	assert_eq(_heard(), [&"hidden"] as Array[StringName])
	body.stealth_state = MovementStep.Stealth.VISIBLE
	_run(STEP_S)
	body.stealth_state = MovementStep.Stealth.HIDDEN
	_run(STEP_S)
	assert_eq(_heard(), NONE, "in and out of a bush says it once")


func test_a_soldier_whistles_and_a_chase_he_loses_is_heard() -> void:
	var soldier := _creature(&"shore_soldier", &"SEARCH")
	_state(soldier, &"CHASE")
	_run(1.0)
	assert_eq(_heard(), [&"guard_whistle"] as Array[StringName])
	_state(soldier, &"SEARCH")
	_run(GUARDS.lost_after_s - 0.5)
	assert_eq(_heard(), NONE, "he may see them again")
	_run(1.0)
	assert_eq(_heard(), [&"lost_them"] as Array[StringName])


func test_caught_and_free_again() -> void:
	var soldier := _creature(&"shore_soldier", &"SEARCH")
	_state(soldier, &"CHASE")
	_run(STEP_S)
	_heard()
	body.set_captive(true)
	_state(soldier, &"ESCORT")
	_run(3.0)
	assert_eq(_heard(), [&"guard_grab"] as Array[StringName], "nobody lost anybody")
	body.set_captive(false)
	_run(STEP_S)
	assert_eq(_heard(), [&"guard_free"] as Array[StringName])


func test_an_arrest_of_the_last_sitting_is_not_heard_again() -> void:
	var late := GuardSounds.new()
	late.out.audio = ear
	add_child_autofree(late)
	late.set_process(false)
	late.bind(session, CoopSession.HOST_ID)
	# RunSaveKeeper.go_on puts it back once the run is on the screen.
	body.set_captive(true)
	late.step(STEP_S)
	assert_eq(_heard(), NONE)
	for i: int in roundi((GUARDS.settle_s + STEP_S) / STEP_S):
		late.step(STEP_S)
	body.set_captive(false)
	late.step(STEP_S)
	assert_eq(_heard(), [&"guard_free"] as Array[StringName], "but its end is")


# --- the animals --------------------------------------------------------------------------------

func test_a_shark_is_heard_as_its_fin_rises_and_as_it_strikes() -> void:
	var shark := _creature(&"reef_shark", &"CIRCLE")
	shark.windup = 0.3
	_run(STEP_S)
	assert_eq(_heard(), [&"fin_rise"] as Array[StringName])
	shark.windup = 0.0
	# 2026-12-27, change cuando-toca-el-agua: its rush is heard as it is drawn and no longer from the state its strike
	# leaves, which is its jaws' own: they are not seen to shut here, so they are heard bite_late_s after.
	(shark.get_node(^"Look") as CreatureLook).swim.lunged.emit(shark.global_position)
	assert_eq(_heard(), [&"shark_lunge"] as Array[StringName], "it goes for them")
	_state(shark, &"RETREAT")
	_run(0.5)
	assert_eq(_heard(), [&"jaws_snap"] as Array[StringName], "alone, the only state a strike leaves to be seen")


# lo-esquivaste: at a friend its jaws are out for as long as their line takes, and they are heard once.
# 2026-12-27, change cuando-toca-el-agua: it is the jaws that the strike says (see above), and the rush its drawing.
func test_a_sharks_bite_at_a_friend_is_heard_once() -> void:
	for id: StringName in [&"reef_shark", &"tiburon_toro", &"el_tigre"]:
		for after: StringName in [&"RETREAT", &"GIVE_UP"]:
			var shark := _creature(id, &"CIRCLE")
			_state(shark, &"STRIKE")
			_run(0.5)
			assert_eq(_heard(), [&"jaws_snap"] as Array[StringName], "%s: with its jaws" % id)
			_state(shark, after)
			_run(0.5)
			assert_eq(_heard(), NONE, "%s: and not again as it turns to %s" % [id, after])


func test_a_crocodile_rises_snaps_and_squeezes() -> void:
	var croc := _creature(&"cocodrilo", &"HIDDEN")
	_state(croc, &"RISE")
	_run(STEP_S)
	_state(croc, &"HOLD")
	_run(STEP_S)
	assert_eq(_heard(), [&"croc_rise", &"croc_snap"] as Array[StringName], "its jaws close on somebody")
	assert_gt(ear.loops.get(&"squeeze", 0.0), 0.0, "its grip lasts")
	assert_gt(ear.pans.get(&"squeeze", 0.0), 0.0, "from its side")
	_state(croc, &"SINK")
	_run(STEP_S)
	assert_eq(_heard(), [&"big_splash"] as Array[StringName], "it lets go and is gone: no second bite")
	assert_eq(ear.loops.get(&"squeeze", 0.0), 0.0)
	_state(croc, &"RISE")
	_run(STEP_S)
	_heard()
	_state(croc, &"SINK")
	_run(STEP_S)
	assert_eq(_heard(), [&"croc_snap"] as Array[StringName], "and on nobody, when they were quick")


func test_the_raid_marches_nearer() -> void:
	var far := _creature(&"raid_crab", &"MARCH", 18.0)
	var from_afar: float = ear.loops.get(&"crabs_march", 0.0)
	assert_gt(from_afar, 0.0)
	var near := _creature(&"raid_crab", &"MARCH", 2.0)
	assert_gt(ear.loops.get(&"crabs_march", 0.0), from_afar, "the nearest is the one heard")
	far.free()
	near.free()
	_run(STEP_S)
	assert_eq(ear.loops.get(&"crabs_march", 0.0), 0.0)


func test_a_stray_wags_when_it_takes_to_you_and_not_after_each_bark() -> void:
	var dog := _creature(&"stray_dog", &"WANDER")
	_state(dog, &"FOLLOW")
	_run(STEP_S)
	assert_eq(_heard(), [&"dog_wag"] as Array[StringName])
	_state(dog, &"BARK")
	_run(STEP_S)
	_heard()
	_state(dog, &"FOLLOW")
	_run(STEP_S)
	assert_eq(_heard(), NONE)


func test_the_small_birds_and_the_tree() -> void:
	var expect: Dictionary = {
		&"pajarito": [&"STAY", &"LEAVE", &"bird_chirp"],
		&"pajaro_bobo": [&"ARRIVE", &"STAY", &"booby_honk"],
		&"manzanillo_arbol": [&"HOVER", &"BITE", &"manchineel"],
		&"perro_jibaro": [&"DEN", &"PROWL", &"pack_howl"],
	}
	for id: StringName in expect:
		var creature := _creature(id, expect[id][0])
		_state(creature, expect[id][1])
		_run(STEP_S)
		assert_eq(_heard(), [expect[id][2]] as Array[StringName], id)
		creature.free()
		_run(STEP_S)
		_heard()


func test_a_gull_laughs_at_the_one_it_robbed() -> void:
	var alarms := shell.hud.get_node("AlarmSounds") as AlarmSounds
	alarms.set_process(false)
	alarms.out.audio = ear
	body.robbed.emit(&"coco", &"seagull")
	assert_eq(_heard(), [&"gull_laugh"] as Array[StringName])
	body.robbed.emit(&"coco", &"rata")
	assert_eq(_heard(), [&"robbed"] as Array[StringName])


func test_the_ones_who_watch_are_heard_telling() -> void:
	var at: Vector2 = body.global_position + Vector2(4.0 * TILE, 0.0)
	session.events.make_noise(at, 12.0, InformerKeeper.NOISE_SOURCE)
	assert_eq(_heard(), [&"informer_call"] as Array[StringName])
	session.events.make_noise(at, 12.0, InspectorKeeper.NOISE_SOURCE)
	assert_eq(_heard(), [&"guard_whistle"] as Array[StringName])


# --- nothing changed ----------------------------------------------------------------------------

func test_listening_changes_nothing() -> void:
	var soldier := _creature(&"shore_soldier", &"CHASE")
	body.spot_shown = 0.5
	var before: Array = [body.global_position, body.spot_shown, body.captive, soldier.position, soldier.state_id, session.get_child_count()]
	_run(3.0)
	assert_eq([body.global_position, body.spot_shown, body.captive, soldier.position, soldier.state_id, session.get_child_count()], before)
