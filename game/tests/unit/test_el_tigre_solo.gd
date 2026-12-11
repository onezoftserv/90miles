extends GutTest
## el-tigre on the real reef, with exactly 1 player, offline: island 5 of the reef chain has the
## tiger and island 3 does not; a raft launch from its island is rammed while it hunts and not
## while it is driven off. The boss bar is drawn on this peer near it.

var settings_path: String = UserTmp.path("test_el_tigre_solo_settings.cfg")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _land(index: int) -> CoopSession:
	var island: GeneratedIsland = IslandGenerator.generate(1, index, ReefSamples.chain())
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var session := shell.session
	session.world_state["run_seed"] = 1
	session.travel_to("reef_traps", index, island.island_hash, {1: {"health": 100.0, "energy": 100.0}}, 0.0)
	await wait_process_frames(2)
	session.body(1).set_physics_process(false)
	return session


func _tigers(session: CoopSession) -> Array[Creature]:
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	return spawner.creatures(&"el_tigre")


func test_only_island_5_has_the_tiger() -> void:
	var on_3 := await _land(3)
	assert_eq(_tigers(on_3).size(), 0)
	assert_almost_eq(TigerHunt.ram_for(on_3), 0.0, 0.001, "no tiger, no ram")


func test_the_tiger_rams_a_raft_while_it_hunts() -> void:
	var session := await _land(5)
	var tigers := _tigers(session)
	assert_eq(tigers.size(), 1, "the reef's boss waits on island 5")
	if tigers.is_empty():
		return
	var tiger: Creature = tigers[0]
	assert_almost_eq(TigerHunt.ram_for(session), tiger.data.vessel_damage, 0.001)
	(tiger.brain as TigerHunt).drive_off(tiger, tiger.global_position + Vector2.LEFT)
	tiger.state_id = tiger.brain.state
	assert_almost_eq(TigerHunt.ram_for(session), 0.0, 0.001, "driven off, the way out is clear")
	var bar := tiger.get_node_or_null(NodePath(BossBar.NODE_NAME)) as BossBar
	assert_not_null(bar, "a boss carries its bar")
	session.body(1).global_position = tiger.global_position + Vector2(40, 0)
	bar.step()
	assert_true(bar.shown, "near it, the bar shows")
	assert_true(bar.line.begins_with("Se fue"), "and says it is gone for now")
