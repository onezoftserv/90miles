extends GutTest
## la-bulla end to end with exactly 1 player, offline (specs/audio "Placed world cues", "The cues never
## change the simulation"): a solo run started from the shell as a player starts it, with the
## CreatureSounds the shell attaches. Creatures are put beside the held player and their synced
## fields set by hand, so each check reads exactly what this peer would be shown. The checks read what
## AudioManager was asked for (sfx_placed), never an audio device; its repeat guard reads the wall
## clock, so it is forgotten before each step.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_creature_sounds_solo.cfg")
var shell: GameShell
var sounds: CreatureSounds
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


func _state(creature: Creature, named: StringName) -> void:
	creature.state_id = creature.brain.names().find(named)
	assert_gte(creature.state_id, 0, "%s has the state %s" % [creature.data.id, named])


func test_the_shell_attaches_the_cues_for_the_one_player() -> void:
	assert_not_null(sounds)
	assert_eq(sounds.local_peer, CoopSession.HOST_ID)


func test_a_creature_first_seen_only_seeds() -> void:
	var moray := _creature(&"morena")
	_state(moray, &"RISE")
	moray.hit_serial = 3
	_step()
	assert_eq(placed, [] as Array[Array], "a joiner hears nothing old")


func test_the_moray_rising_is_heard_from_its_side() -> void:
	var moray := _creature(&"morena", 4.0)
	_step()
	_state(moray, &"RISE")
	_step()
	assert_eq(_ids(), [&"moray_rise"] as Array[StringName])
	assert_gt(float(placed[0][2]), 0.0, "east of the player: from the right")
	assert_almost_eq(float(placed[0][1]), 0.0, 0.001, "four tiles off: no fade")


func test_a_struck_creature_plays_its_hurt_or_the_default() -> void:
	var crab := _creature(&"land_crab")
	var gull := _creature(&"seagull", -3.0)
	var hutia := _creature(&"hutia", 2.0)
	_step()
	crab.hit_serial += 1
	_step()
	assert_eq(_ids(), [&"hit_shell"] as Array[StringName])
	placed.clear()
	hutia.data = hutia.data.duplicate() as CreatureData
	hutia.data.hurt_sound_id = &""
	hutia.hit_serial += 1
	_step()
	assert_eq(_ids(), [&"hit_flesh"] as Array[StringName], "no hurt sound named: the default")
	assert_true(is_instance_valid(gull))


func test_a_windup_clicks_once_as_it_starts() -> void:
	var crab := _creature(&"land_crab")
	_step()
	crab.windup = 0.2
	_step()
	crab.windup = 0.6
	_step()
	assert_eq(_ids(), [&"crab_click"] as Array[StringName])


func test_far_off_creatures_are_not_heard() -> void:
	var shark := _creature(&"reef_shark", sounds.tuning.hear_tiles + 4.0)
	_step()
	_state(shark, &"RETREAT")
	_step()
	assert_eq(placed, [] as Array[Array])


func test_a_swing_and_a_death_puff_with_the_creature_that_died() -> void:
	var shark := _creature(&"reef_shark", 2.0)
	_step()
	var arc := SwingArc.new()
	body.add_child(arc)
	await wait_process_frames(1)
	sounds.step(arc.life_s)
	assert_has(_ids(), &"swing")
	placed.clear()
	var at: Vector2 = shark.global_position
	shark.struck(9999.0, body)
	await wait_process_frames(2)
	_step()
	var ids: Array[StringName] = _ids()
	assert_does_not_have(ids, &"hit_fish", "the killing blow is the puff, not a hit")
	assert_has(ids, &"creature_death", "the puff")
	assert_has(ids, &"big_splash", "the shark's own death sound, matched to the puff at %s" % at)


func test_the_cues_write_nothing() -> void:
	var moray := _creature(&"morena")
	_step()
	var before: Array = [moray.state_id, moray.hit_serial, moray.windup, moray.global_position, body.global_position]
	_state(moray, &"RISE")
	var state: int = moray.state_id
	_step()
	moray.hit_serial += 1
	_step()
	assert_eq([moray.state_id, moray.hit_serial, moray.windup, moray.global_position, body.global_position],
		[state, int(before[1]) + 1, before[2], before[3], before[4]])


func test_the_boss_bar_stings_once_as_it_shows_and_roars_as_the_tiger_rages() -> void:
	var played: Array[StringName] = []
	var on_played := func(id: StringName) -> void: played.append(id)
	AudioManager.sfx_played.connect(on_played)
	var tiger := _creature(&"el_tigre", 30.0)
	var bar := tiger.get_node_or_null(NodePath(String(BossBar.NODE_NAME))) as BossBar
	assert_not_null(bar, "the tiger carries its bar")
	body.player_input.enabled = true
	bar.step()
	_step()
	tiger.global_position = body.global_position + Vector2(5.0 * TILE, 0.0)
	bar.step()
	_step()
	assert_eq(played.count(&"boss_sting"), 1, "the sting as the bar shows")
	bar.step()
	_step()
	assert_eq(played.count(&"boss_sting"), 1, "once")
	tiger.health_left = tiger.data.health * 0.4
	bar.step()
	_step()
	assert_eq(played.count(&"boss_rage"), 1, "the roar under half health")
	body.player_input.enabled = false
	AudioManager.sfx_played.disconnect(on_played)


# ruido-limpio (harsh review 2026-12-12, Broken 14): a swing or puff freed before its deferred cue
# runs is passed over. A freed object never reaches the cue's typed call, which logged "Cannot
# convert argument 1 from Object to Object" 3 times in 50 bot runs.
func test_a_swing_freed_before_its_cue_is_passed_over() -> void:
	var arc := SwingArc.new()
	body.add_child(arc)
	arc.free()
	var puff := DeathPuff.new()
	shell.session.add_child(puff)
	puff.free()
	await wait_process_frames(2)
	_step()
	assert_false(_ids().has(&"swing"), "nothing heard from a swing that is gone")
	assert_false(_ids().has(&"creature_death"), "nor from a puff that is gone")


# coop-party-run: a stove freed between two scans (its raft launched and gone) is passed over, not
# cast while freed.
func test_a_stove_freed_between_scans_is_passed_over() -> void:
	var stove := RaftStove.new()
	shell.session.add_child(stove)
	sounds.tuning = sounds.tuning.duplicate() as CreatureSoundTuning
	sounds.tuning.stove_scan_s = 60.0
	sounds._scan_in_s = 0.0
	_step()
	stove.free()
	_step()
	_step()
	assert_false(_ids().has(sounds.tuning.stove_lit_id), "nothing heard from a stove that is gone")
