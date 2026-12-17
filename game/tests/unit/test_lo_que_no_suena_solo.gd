extends GutTest
## lo-que-no-suena with exactly 1 player, offline (specs/audio "What was silent is heard"): a solo
## run started from the shell as a player starts it, with the CreatureSounds, RunSounds and
## WorldSounds the shell attaches. Creatures are put beside the held player and their synced fields
## set by hand, so each check reads exactly what this peer would be shown. The checks read what
## AudioManager was asked for (sfx_placed, loop targets), never an audio device; its repeat guard
## reads the wall clock, so it is forgotten before each step.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TILE: float = 16.0
const NEW_ONE_SHOTS: Array[StringName] = [&"whale_blow", &"remora_suck", &"snake_hiss", &"dog_growl",
		&"mosquito_whine", &"gofast_motor", &"line_bite", &"line_snap"]

var settings_path: String = UserTmp.path("test_lo_que_no_suena_solo.cfg")
var shell: GameShell
var sounds: CreatureSounds
var run_sounds: RunSounds
var body: PlayerBody
# Each placed sound: [id, db_offset, pan].
var placed: Array[Array] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	AudioManager.stop_loops()
	AudioManager.reset_guard()
	placed.clear()
	AudioManager.sfx_placed.connect(_on_placed)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	body = shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	sounds = shell.hud.get_node_or_null(^"CreatureSounds") as CreatureSounds
	sounds.set_process(false)
	run_sounds = shell.hud.get_node_or_null(^"RunSounds") as RunSounds
	run_sounds.set_process(false)
	_step()
	placed.clear()


func after_each() -> void:
	if AudioManager.sfx_placed.is_connected(_on_placed):
		AudioManager.sfx_placed.disconnect(_on_placed)
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _on_placed(id: StringName, db_offset: float, pan: float, _pitch: float) -> void:
	placed.append([id, db_offset, pan])


func _ids() -> Array[StringName]:
	var found: Array[StringName] = []
	for entry: Array in placed:
		found.append(entry[0])
	return found


func _step(delta: float = 0.1) -> void:
	AudioManager.reset_guard()
	sounds.step(delta)


# A creature of kind `id`, `tiles` east of the player, held still.
func _creature(id: StringName, tiles: float = 3.0) -> Creature:
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	var creature := shell.session.spawn_creature(data, shell.session.to_local(body.global_position) + Vector2(tiles * TILE, 0.0))
	creature.set_physics_process(false)
	return creature


# `id`'s creature, seen once, then turned to its state `named`: what this peer plays for it.
func _heard_turning(id: StringName, named: StringName) -> Array[StringName]:
	var creature := _creature(id)
	_step()
	placed.clear()
	creature.state_id = creature.brain.names().find(named)
	assert_gte(creature.state_id, 0, "%s has the state %s" % [id, named])
	_step()
	var found := _ids()
	creature.queue_free()
	return found


func test_the_new_sounds_are_one_shots_of_the_bank_and_the_jet_ski_has_its_own_loop() -> void:
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for id: StringName in NEW_ONE_SHOTS:
		var entry: SoundData = bank.entry(id)
		assert_not_null(entry, "%s is in the bank" % id)
		if entry != null:
			assert_false(entry.loop, "%s plays once" % id)
	var whine: SoundData = bank.entry(&"jetski_motor")
	assert_not_null(whine)
	if whine != null:
		assert_true(whine.loop, "the jet-ski's motor is a loop")
		assert_eq(whine.bus, SoundData.Bus.SFX, "on the effects bus like the patrol's, so it warns")
	var jet := GameState.content.get_entry(&"creatures", &"jet_ski") as CreatureData
	assert_eq(jet.patrol.motor_sound_id, &"jetski_motor")
	var boat := GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData
	assert_eq(boat.patrol.motor_sound_id, &"patrol_motor", "the boats still chug")


func test_solo_creatures_that_were_silent_are_heard() -> void:
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	assert_eq(_heard_turning(&"cachalote", &"BREATHE"), [&"whale_blow"] as Array[StringName], "the whale blows")
	assert_eq(_heard_turning(&"remora", &"CLING"), [&"remora_suck"] as Array[StringName], "the remora clamps on")
	assert_eq(_heard_turning(&"boa", &"RISE"), [&"snake_hiss"] as Array[StringName], "the boa hisses as it rears")
	assert_eq(_heard_turning(&"perro_jibaro", &"GROWL"), [&"dog_growl"] as Array[StringName], "the feral dog growls")
	assert_eq(_heard_turning(&"perro_jibaro", &"DART"), [&"dog_bark"] as Array[StringName], "and barks as it darts")
	assert_eq(_heard_turning(&"mosquitos", &"BITE"), [&"mosquito_whine"] as Array[StringName], "the mosquitoes whine")
	assert_eq(_heard_turning(&"jejenes", &"BITE"), [&"mosquito_whine"] as Array[StringName], "and the jejenes")


func test_solo_the_iguana_hisses_as_its_bite_winds_up() -> void:
	var iguana := _creature(&"iguana")
	_step()
	placed.clear()
	iguana.windup = 0.3
	_step()
	assert_eq(_ids(), [&"snake_hiss"] as Array[StringName])


func test_solo_the_jet_ski_whines_on_its_own_loop() -> void:
	var data := GameState.content.get_entry(&"creatures", &"jet_ski") as CreatureData
	var jet := shell.session.spawn_creature(data, shell.session.to_local(body.global_position))
	jet.set_physics_process(false)
	var warning_s: float = data.patrol.horizon_warning_s
	# Its synced fields as the host sends them while it comes over the horizon, near the end of the warning.
	jet.state_id = PatrolRoute.State.HORIZON
	jet.route_t = warning_s - 0.5
	var before: float = AudioManager.loop_target(&"patrol_motor")
	run_sounds.step(0.0)
	var level: float = PatrolSwell.level(jet.state_id, jet.route_t, warning_s, 0.0, run_sounds.bank)
	assert_gt(level, 0.0, "the jet-ski is heard as it comes")
	assert_almost_eq(AudioManager.loop_target(&"jetski_motor"), level, 0.001, "on its own loop")
	assert_lte(AudioManager.loop_target(&"patrol_motor"), maxf(before, 0.0) + 0.001, "not on the boats' motor")
	jet.free()
	run_sounds.step(0.0)
	assert_eq(AudioManager.loop_target(&"jetski_motor"), 0.0, "it falls silent once gone")
