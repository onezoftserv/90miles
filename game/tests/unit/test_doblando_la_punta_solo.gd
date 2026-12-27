extends GutTest
## doblando-la-punta with exactly 1 player, offline (specs/audio "The patrol motor follows the boat in sight"): a solo
## run started from the shell as a player starts it, with the RunSounds the shell attaches. The boats' synced fields are
## set by hand, so each check reads exactly what this peer would be shown, and the checks read what AudioManager was
## asked for, never an audio device.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_doblando_la_punta_solo.cfg")
var shell: GameShell
var sounds: RunSounds
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	AudioManager.stop_loops()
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
	sounds = shell.hud.get_node_or_null(^"RunSounds") as RunSounds
	sounds.set_process(false)
	for node: Node in shell.session.entities.get_children():
		if node is Creature and (node as Creature).is_patrol():
			node.free()


func after_each() -> void:
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _boat(id: StringName, tiles_off: float) -> Creature:
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	var boat := shell.session.spawn_creature(data, shell.session.to_local(body.global_position + Vector2(tiles_off * TILE, 0.0)))
	boat.set_physics_process(false)
	return boat


# What `loop` is asked for with the boat `clock_s` into its round: over the horizon first, and then on its lap.
func _heard(boat: Creature, loop: StringName, clock_s: float) -> float:
	boat.route_t = clock_s
	boat.state_id = PatrolRoute.State.HORIZON if clock_s < boat.data.patrol.horizon_warning_s else PatrolRoute.State.LAP
	sounds.step(0.0)
	return AudioManager.loop_target(loop)


func _goes_down_far_off(id: StringName, loop: StringName) -> void:
	var boat: Creature = _boat(id, 80.0)
	var warning_s: float = boat.data.patrol.horizon_warning_s
	var settles_s: float = sounds.bank.motor_settles_s
	var last: float = _heard(boat, loop, warning_s - 0.1)
	assert_gt(last, 0.9, "%s: as loud as it gets as the warning ends" % id)
	var steepest: float = 0.0
	for tenth: int in range(1, int(settles_s * 10.0) + 1):
		var now: float = _heard(boat, loop, warning_s + tenth / 10.0)
		assert_lte(now, last, "%s: only ever down" % id)
		steepest = maxf(steepest, last - now)
		last = now
	assert_lt(steepest, 0.1, "%s: never cut" % id)
	assert_eq(last, 0.0, "%s: and it is far off" % id)


func test_solo_a_lap_that_begins_far_off_dies_away() -> void:
	_goes_down_far_off(&"patrol_boat", &"patrol_motor")


func test_solo_the_jet_ski_too_on_its_own_loop() -> void:
	_goes_down_far_off(&"jet_ski", &"jetski_motor")


func test_solo_a_lap_that_begins_near_by_stays_loud() -> void:
	var boat: Creature = _boat(&"patrol_boat", 3.0)
	var warning_s: float = boat.data.patrol.horizon_warning_s
	var loudest: float = db_to_linear(sounds.bank.motor_high_db)
	for tenth: int in range(0, 80, 5):
		assert_almost_eq(_heard(boat, &"patrol_motor", warning_s + tenth / 10.0), loudest, 0.001)


func test_solo_a_boat_that_leaves_its_lap_is_heard_from_where_it_is() -> void:
	var boat: Creature = _boat(&"patrol_boat", 80.0)
	assert_gt(_heard(boat, &"patrol_motor", boat.data.patrol.horizon_warning_s + 1.0), 0.3)
	boat.state_id = PatrolRoute.State.CHASE
	sounds.step(0.0)
	assert_eq(AudioManager.loop_target(&"patrol_motor"), 0.0)
