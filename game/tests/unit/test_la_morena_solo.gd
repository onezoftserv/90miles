extends GutTest
## la-morena on a real reef, with exactly 1 player, offline: island 3 of the reef chain for run
## seed 1 has morays waiting in reef holes, each in the shallows, reef flat or coral and hidden.

var settings_path: String = UserTmp.path("test_la_morena_solo_settings.cfg")
var reef: FoodReef


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func test_morays_wait_in_the_reef_holes() -> void:
	await reef.land(self, settings_path)
	var spawner := reef.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var eels := spawner.creatures(&"morena")
	assert_gte(eels.size(), 2, "two or more on a reef island")
	var built := reef.built()
	for eel: Creature in eels:
		var terrain: DataEnums.Terrain = built.terrain.terrain_at(eel.cell())
		assert_true([DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.REEF_FLAT, DataEnums.Terrain.CORAL].has(terrain), "in the reef water, not on the sand")
		assert_eq(eel.brain.state_name(), &"HIDDEN")
