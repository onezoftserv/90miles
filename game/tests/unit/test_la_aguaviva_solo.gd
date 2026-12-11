extends GutTest
## la-aguaviva with exactly 1 player, offline: island 3 of the reef chain for run seed 1 has men o'
## war drifting in its shallows; a sting shows "Picao" on the meters panel and drains thirst faster
## until it wears off.

const METERS_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")

var settings_path: String = UserTmp.path("test_la_aguaviva_solo_settings.cfg")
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


func test_men_o_war_drift_in_the_reef_shallows() -> void:
	await reef.land(self, settings_path)
	var spawner := reef.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var jellies := spawner.creatures(&"aguaviva")
	assert_gte(jellies.size(), 1, "one or more on a reef island")
	var built := reef.built()
	for jelly: Creature in jellies:
		assert_true(TerrainQuery.is_water(built.terrain.terrain_at(jelly.cell())), "in the water")
		assert_eq(jelly.brain.state_name(), &"DRIFT")


func test_a_sting_shows_picao_and_drains_thirst_faster() -> void:
	var meters := SurvivalMeters.new()
	meters.solo = true
	add_child_autofree(meters)
	var hud := METERS_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.bind(meters)
	var row := hud.status_row(&"stung")
	assert_not_null(row)
	assert_false(row.visible)
	var context := MeterContext.new()
	var before: float = meters.thirst
	meters.tick(1.0, context)
	var plain: float = before - meters.thirst
	meters.set_status(DataEnums.Status.STUNG, true)
	await wait_process_frames(1)
	assert_true(row.visible, "Picao while it burns")
	assert_eq(row.word.text, "Picao")
	before = meters.thirst
	meters.tick(1.0, context)
	assert_almost_eq(before - meters.thirst, plain * meters.tuning.stung_thirst_factor, 0.0001, "thirst drains faster")
	for second: int in int(meters.tuning.stung_s) + 1:
		meters.tick(1.0, context)
	await wait_process_frames(1)
	assert_false(meters.has_status(DataEnums.Status.STUNG), "it wears off")
	assert_false(row.visible)
