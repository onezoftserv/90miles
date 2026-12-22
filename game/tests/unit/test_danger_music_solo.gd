extends GutTest
## danger-music end to end with exactly 1 player, offline (specs/danger-music "A real threat starts
## the danger stem", "The patrol layer follows the boat in steps", "The music never changes the
## simulation"): a solo run started from the shell as a player starts it, with the DangerMusic the
## shell attaches. The boat, the body and the added creatures are held still and their synced state
## is set by hand, so each check reads exactly what this peer would be shown. The checks read what
## AudioManager was asked for, never an audio device.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_danger_music_solo.cfg")
var shell: GameShell
var music: DangerMusic
var body: PlayerBody
var boat: Creature
var tuning: DangerMusicTuning


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	AudioManager.stop_loops()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	body = shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	await wait_physics_frames(3)
	WeatherManager.stop()
	body.auto_advance = false
	body.set_physics_process(false)
	music = shell.hud.get_node_or_null(^"DangerMusic") as DangerMusic
	music.set_process(false)
	tuning = music.tuning
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.apply_phase(WeatherManager.phase())
	spawner.set_physics_process(false)
	boat = spawner.creatures(&"patrol_boat")[0]
	boat.set_physics_process(false)
	_calm_island()
	music.state.reset()
	music.step(0.0)


func after_each() -> void:
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# Every creature of the island is held and put in its first, calm state, the boat away.
func _calm_island() -> void:
	for node: Node in shell.session.entities.get_children():
		var creature := node as Creature
		if creature == null:
			continue
		creature.set_physics_process(false)
		creature.state_id = 0
	boat.state_id = PatrolRoute.State.AWAY
	boat.squad_state = PatrolRoute.Squad.NONE


func _run(seconds: float) -> void:
	for i: int in roundi(seconds * 10.0):
		music.step(0.1)


# A held creature of `id` `tiles_east` of the player, in the state named `state_name`.
func _add(id: StringName, tiles_east: float, state_name: StringName) -> Creature:
	var made := Creature.make(GameState.content.get_entry(&"creatures", id) as CreatureData)
	made.position = body.global_position + Vector2(tiles_east * TILE, 0.0)
	shell.session.entities.add_child(made)
	made.set_physics_process(false)
	made.state_id = made.brain.names().find(state_name)
	assert_gt(made.state_id, -1, "%s has the state %s" % [id, state_name])
	return made


# --- the rig ----------------------------------------------------------------------------------------

func test_a_solo_run_has_one_danger_music_and_starts_calm() -> void:
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	assert_true(shell.session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "no hosting, no port")
	assert_not_null(music, "the shell attaches DangerMusic to the HUD")
	assert_eq(music.local_peer, CoopSession.HOST_ID)
	assert_eq(tuning.problems(), PackedStringArray())
	assert_false(music.threat_now())
	assert_false(music.in_danger())
	assert_eq(AudioManager.music_target(tuning.danger_id), 0.0)
	assert_false(AudioManager.loop_playing(tuning.danger_id))


# --- threats ----------------------------------------------------------------------------------------

func test_a_patrol_alert_starts_the_danger_stem_and_it_holds_after_the_boat_gives_up() -> void:
	boat.state_id = PatrolRoute.State.ALERT_SEARCH
	assert_true(music.threat_now(), "a boat on alert is a threat anywhere on the island")
	music.step(0.1)
	assert_false(music.in_danger(), "not on the first frame")
	_run(tuning.enter_after_s + 0.2)
	assert_true(music.in_danger())
	assert_eq(AudioManager.music_target(tuning.danger_id), tuning.danger_level)
	assert_true(AudioManager.loop_playing(tuning.danger_id), "the stem plays")
	boat.state_id = PatrolRoute.State.AWAY
	_run(tuning.calm_after_s - 1.0)
	assert_true(music.in_danger(), "it holds through the quiet wait")
	assert_eq(AudioManager.music_target(tuning.danger_id), tuning.danger_level)
	_run(1.5)
	assert_false(music.in_danger())
	assert_eq(AudioManager.music_target(tuning.danger_id), 0.0, "and then fades")


func test_a_chase_counts_only_near_the_player_and_lets_go_farther_out_than_it_starts() -> void:
	var crab := _add(&"land_crab", tuning.engage_tiles + 1.0, &"CHASE")
	assert_false(music.threat_now(), "a chase out of reach is somebody else's")
	crab.position = body.global_position + Vector2((tuning.engage_tiles - 1.0) * TILE, 0.0)
	assert_true(music.threat_now())
	_run(1.0)
	assert_true(music.in_danger())
	crab.position = body.global_position + Vector2((tuning.engage_tiles + 1.0) * TILE, 0.0)
	assert_true(music.threat_now(), "once in danger the wider reach keeps it")
	crab.position = body.global_position + Vector2((tuning.disengage_tiles + 1.0) * TILE, 0.0)
	assert_false(music.threat_now())
	crab.position = body.global_position + Vector2(TILE, 0.0)
	crab.state_id = crab.brain.names().find(&"WANDER")
	assert_false(music.threat_now(), "a crab wandering next to you is no threat")


func test_a_raid_wave_out_of_its_nest_is_a_threat_and_a_gathered_one_is_not() -> void:
	var raider := _add(&"raid_crab", 25.0, &"GATHER")
	assert_false(music.threat_now(), "gathered at the nest is the warning, with its own cue")
	raider.state_id = NightRaid.State.MARCH
	assert_true(music.threat_now(), "the wave marching, however far")
	raider.state_id = NightRaid.State.RETREAT
	assert_false(music.threat_now())


func test_soldiers_ashore_are_a_threat() -> void:
	var soldier := _add(&"shore_soldier", 25.0, &"SEARCH")
	assert_true(music.threat_now())
	soldier.state_id = SearchCapture.State.RETURN
	assert_false(music.threat_now(), "walking back to the dinghy")


func test_a_creature_with_no_brain_is_no_threat_and_no_error() -> void:
	var data := (GameState.content.get_entry(&"creatures", &"reef_shark") as CreatureData).duplicate() as CreatureData
	var drawn := Creature.make(data)
	drawn.brain = null
	drawn.state_id = 3
	drawn.position = body.global_position
	shell.session.entities.add_child(drawn)
	drawn.set_physics_process(false)
	assert_eq(DangerMusic.key_of(drawn), &"PATROL_CIRCLE_STRIKE.NONE")
	assert_false(music.threat_now())


func test_a_dead_player_hears_no_danger() -> void:
	boat.state_id = PatrolRoute.State.CHASE
	assert_true(music.threat_now())
	body.meters.dead = true
	assert_false(music.threat_now())
	assert_eq(music.patrol_raw(), 0.0)
	body.meters.dead = false


# --- the patrol layer -------------------------------------------------------------------------------

func test_the_patrol_layer_rises_as_the_boat_nears_and_drops_under_the_danger_stem() -> void:
	boat.state_id = PatrolRoute.State.LAP
	boat.position = body.global_position + Vector2((tuning.patrol_far_tiles + 5.0) * TILE, 0.0)
	music.step(0.1)
	assert_eq(AudioManager.music_target(tuning.patrol_id), 0.0, "out of earshot")
	var last: float = 0.0
	var levels: Array[float] = []
	for tiles: float in [26.0, 20.0, 14.0, 9.0, 4.0]:
		boat.position = body.global_position + Vector2(tiles * TILE, 0.0)
		music.step(0.1)
		var level: float = AudioManager.music_target(tuning.patrol_id)
		assert_true(level >= last, "no quieter at %d tiles" % int(tiles))
		last = level
		if not levels.has(level):
			levels.append(level)
	assert_eq(last, 1.0, "full when the boat is on top of you")
	assert_gt(levels.size(), 2, "in steps on the way")
	assert_true(AudioManager.loop_playing(tuning.patrol_id))
	assert_false(music.in_danger(), "a boat on its lap is not the danger stem")
	boat.state_id = PatrolRoute.State.ALERT_LOCK
	_run(1.0)
	assert_true(music.in_danger())
	assert_almost_eq(AudioManager.music_target(tuning.patrol_id), tuning.patrol_level_in_danger, 0.0001)


## la-banda: the march, the conga and the night's song are whole pieces, each in its own key.
func test_one_score_plays_at_a_time() -> void:
	music.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.NIGHT
	music.step(0.1)
	assert_eq(AudioManager.music_target(tuning.calm_id), tuning.calm_level, "a calm night has its song")
	boat.state_id = PatrolRoute.State.LAP
	boat.position = body.global_position + Vector2(4.0 * TILE, 0.0)
	music.step(0.1)
	assert_eq(AudioManager.music_target(tuning.patrol_id), 1.0)
	assert_eq(AudioManager.music_target(tuning.calm_id), 0.0, "the march silences it")
	boat.state_id = PatrolRoute.State.CHASE
	_run(1.0)
	assert_eq(AudioManager.music_target(tuning.danger_id), tuning.danger_level)
	assert_eq(AudioManager.music_target(tuning.patrol_id), 0.0, "and the conga silences the march")
	assert_eq(AudioManager.music_target(tuning.calm_id), 0.0)
	boat.state_id = PatrolRoute.State.AWAY
	_run(tuning.calm_after_s + 1.0)
	assert_eq(AudioManager.music_target(tuning.calm_id), tuning.calm_level, "with the boat gone the song comes back")


# --- no simulation change ---------------------------------------------------------------------------

func test_the_music_writes_nothing_to_the_boat_the_creatures_or_the_body() -> void:
	var crab := _add(&"land_crab", 2.0, &"CHASE")
	boat.state_id = PatrolRoute.State.ALERT_SEARCH
	var before: Array = [boat.state_id, boat.squad_state, boat.position, boat.route_t, boat.alert_serial, crab.state_id, crab.position, body.global_position, body.meters.health, body.meters.morale, body.meters.energy, shell.session.entities.get_child_count()]
	_run(30.0)
	var after: Array = [boat.state_id, boat.squad_state, boat.position, boat.route_t, boat.alert_serial, crab.state_id, crab.position, body.global_position, body.meters.health, body.meters.morale, body.meters.energy, shell.session.entities.get_child_count()]
	assert_eq(after, before)
	assert_true(music.in_danger())


func test_the_stems_stop_with_the_hud() -> void:
	boat.state_id = PatrolRoute.State.CHASE
	_run(1.0)
	assert_true(AudioManager.loop_playing(tuning.danger_id))
	music.free()
	assert_eq(AudioManager.music_target(tuning.danger_id), 0.0, "asked down as it leaves")
