extends GutTest
## la-isla-descansa: the creatures of the island left behind stop while everybody is at sea, and go on
## as soon as somebody is on it. A solo shell run launches the raft; a second player is added by hand.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FRIEND: int = 2

var settings_path: String = UserTmp.path("test_la_isla_descansa.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A creature of `id` on the island, with the island's world, as its spawner puts it there.
func _creature(id: StringName) -> Creature:
	var creature := shell.session.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, shell.session.body(1).position + Vector2(64.0, 0.0))
	creature.world = (shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner).world
	return creature


# `peers` set off on the raft, on a sea with nothing in it.
func _launch(peers: Array[int]) -> Crossing:
	shell.call(&"_on_route_started", &"raft", peers)
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(60.0, [] as Array[RefCounted])
	return crossing


func test_solo_the_creatures_stop_when_the_raft_leaves() -> void:
	var hutia := _creature(&"hutia")
	await wait_physics_frames(2)
	assert_true(hutia.can_process(), "someone is here")
	var crossing := _launch([1])
	await wait_physics_frames(2)
	assert_false(hutia.can_process(), "nobody is left on the island")
	assert_true(crossing.can_process())
	var late := _creature(&"hutia")
	await wait_physics_frames(2)
	assert_false(late.can_process(), "nor does one that comes out meanwhile")


func test_what_swims_with_the_raft_goes_on() -> void:
	var crossing := _launch([1])
	var escort := shell.session.spawn_creature(GameState.content.get_entry(&"creatures", &"remora") as CreatureData, crossing.deck_center())
	escort.passing = true
	escort.world = CreatureWorld.for_crossing(crossing)
	await wait_physics_frames(2)
	assert_true(escort.can_process())


func test_the_patrol_goes_on() -> void:
	var boat := _creature(&"patrol_boat")
	_launch([1])
	await wait_physics_frames(2)
	assert_true(boat.can_process())


func test_one_left_behind_keeps_the_island_awake() -> void:
	shell.session.call(&"_add_player", FRIEND)
	var hutia := _creature(&"hutia")
	_launch([1])
	await wait_physics_frames(2)
	assert_true(hutia.can_process(), "the friend is still ashore")
	IslandArrival.hold(shell.session.body(FRIEND))
	await wait_physics_frames(2)
	assert_false(hutia.can_process(), "the friend left too")


func test_a_player_who_joins_wakes_the_island() -> void:
	var hutia := _creature(&"hutia")
	_launch([1])
	await wait_physics_frames(2)
	assert_false(hutia.can_process())
	shell.session.call(&"_add_player", FRIEND)
	await wait_physics_frames(2)
	assert_true(hutia.can_process())
