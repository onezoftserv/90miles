extends GutTest
## islas-grandes "A party that has just landed has time to reach cover", with exactly 1 player,
## offline, on the real sandbar: the patrol boat's choice to put a squad ashore. On the first island
## (where the run starts, nobody lands) there is no grace; on an island reached by a crossing a sight,
## water or noise alert lands no squad for `landing_squad_grace_s`, and smoke always does.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
var settings_path: String = UserTmp.path("test_landing_squad_grace_settings.cfg")

var shell: GameShell
var session: CoopSession
var body: PlayerBody
var spawner: CreatureSpawner
var brain: PatrolRoute
var patrol: PatrolData


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	WeatherManager.sky.weather.rolls_enabled = false
	await wait_physics_frames(3)
	spawner = session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.apply_phase(WeatherManager.phase())
	var boat: Creature = spawner.creatures(&"patrol_boat")[0]
	brain = boat.brain as PatrolRoute
	patrol = boat.data.patrol


func test_the_patrol_boat_carries_a_minute_of_grace() -> void:
	var data := load("res://resources/creatures/patrol_boat.tres") as CreatureData
	assert_eq(data.patrol.landing_squad_grace_s, 60.0)


func test_a_hand_built_world_has_no_grace() -> void:
	assert_eq(CreatureWorld.new().island_age_s, INF)


func test_the_first_island_has_no_grace() -> void:
	await _start()
	assert_eq(spawner.island_index(), 1)
	assert_eq(spawner.world.island_age_s, INF, "nobody lands on the island where the run starts")
	assert_true(brain._lands_squad(&"sight", body.global_position), "a sighting on land lands the squad at once")


func test_a_lone_player_just_landed_has_a_minute_before_a_squad_comes() -> void:
	await _start()
	# As on an island reached by a crossing: the spawner's clock starts at the landing.
	spawner.world.island_age_s = 0.0
	assert_false(brain._lands_squad(&"sight", body.global_position), "seen on landing: no squad yet")
	assert_false(brain._lands_squad(&"noise", body.global_position))
	assert_true(brain._lands_squad(&"smoke", body.global_position), "smoke is the player's choice: it always brings them")
	await wait_physics_frames(2)
	assert_gt(spawner.world.island_age_s, 0.0, "the host's clock runs")
	spawner.world.island_age_s = patrol.landing_squad_grace_s + 0.1
	assert_true(brain._lands_squad(&"sight", body.global_position), "after the grace a sighting lands the squad")
