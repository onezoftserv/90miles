extends GutTest
## las-picuas on a real reef, with exactly 1 player, offline: island 3 of the reef chain for run
## seed 1 has a barracuda school, its fish close together in the water and milling.

var settings_path: String = UserTmp.path("test_las_picuas_solo_settings.cfg")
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


func test_a_school_mills_together_in_the_water() -> void:
	await reef.land(self, settings_path)
	var spawner := reef.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var fish := spawner.creatures(&"picua")
	assert_gte(fish.size(), 3, "a school")
	var built := reef.built()
	var radius_px: float = (fish[0].data.spawn_rules[0].group_radius_tiles + 1.0) * CreatureNav.TILE
	for one: Creature in fish:
		assert_true(TerrainQuery.is_water(built.terrain.terrain_at(one.cell())), "in the water")
		assert_lte(one.nest.distance_to(fish[0].nest), radius_px * 2.0, "close to the rest of the school")
		assert_eq(one.brain.state_name(), &"MILL")
