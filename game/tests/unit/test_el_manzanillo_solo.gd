extends GutTest
## el-manzanillo with exactly 1 player, offline, through the game shell: the manchineel tree on the
## coast cay is shade like any tree while it is dry; in a squall the sap that drips off its leaves
## burns ("Quemao") whoever stands under it, for 10 s after they step out, and aloe cures it.

var rig: PeopleRig = PeopleRig.new(self, "test_el_manzanillo_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _tree_on_the_coast() -> Array:
	var shell := rig.shell()
	shell.island.with_creatures = true
	await rig.go_to(shell, 2)
	var body := shell.session.body(1)
	body.player_input.enabled = false
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var data := GameState.content.get_entry(&"creatures", &"manzanillo_arbol") as CreatureData
	var spot: Vector2 = body.global_position + Vector2(3.0 * CreatureNav.TILE, 0.0)
	var tree := shell.session.spawn_creature(data, spot)
	tree.world = spawner.world
	tree.nest = spot
	return [shell, body, tree]


func test_solo_the_tree_burns_only_in_the_rain() -> void:
	var parts: Array = await _tree_on_the_coast()
	var body: PlayerBody = parts[1]
	var tree: Creature = parts[2]
	body.global_position = tree.position
	body.climate.weather_id = &"calm"
	for i: int in 5:
		tree.advance(1.0)
	assert_false(body.meters.has_status(DataEnums.Status.SUNBURN), "dry, it is only shade")
	assert_eq(body.meters.health, 100.0)
	body.climate.weather_id = &"squall"
	tree.advance(1.0)
	assert_true(body.meters.has_status(DataEnums.Status.SUNBURN), "in the rain its sap burns")
	assert_gt(body.meters.status_drain_per_s(DataEnums.Status.SUNBURN), 0.0, "and costs health")
	body.global_position = tree.position + Vector2(4.0 * CreatureNav.TILE, 0.0)
	tree.advance(1.0)
	assert_almost_eq(body.meters.status_time_left(DataEnums.Status.SUNBURN), 10.0, 1.1, "10 s once out")


func test_solo_out_from_under_it_the_rain_does_not_burn() -> void:
	var parts: Array = await _tree_on_the_coast()
	var body: PlayerBody = parts[1]
	var tree: Creature = parts[2]
	body.climate.weather_id = &"squall"
	body.global_position = tree.position + Vector2(3.0 * CreatureNav.TILE, 0.0)
	tree.advance(2.0)
	assert_false(body.meters.has_status(DataEnums.Status.SUNBURN), "3 tiles off the trunk: dry of its sap")


func test_solo_aloe_cures_the_sap_burn() -> void:
	var parts: Array = await _tree_on_the_coast()
	var body: PlayerBody = parts[1]
	var tree: Creature = parts[2]
	body.climate.weather_id = &"squall"
	body.global_position = tree.position
	tree.advance(1.0)
	body.global_position = tree.position + Vector2(4.0 * CreatureNav.TILE, 0.0)
	var aloe := GameState.content.get_entry(&"items", &"aloe") as ItemData
	var cures: bool = false
	for use: ItemUseData in aloe.uses:
		for effect: EffectData in use.effects:
			if effect.kind == EffectData.Kind.CURE_STATUS and effect.status == DataEnums.Status.SUNBURN:
				EffectApplier.apply(effect, body, body)
				cures = true
	assert_true(cures, "aloe's use cures Quemao")
	assert_false(body.meters.has_status(DataEnums.Status.SUNBURN), "cured")


func test_the_tree_is_data_that_grows_in_the_brush() -> void:
	var data := GameState.content.get_entry(&"creatures", &"manzanillo_arbol") as CreatureData
	assert_eq(data.behavior, CreatureData.Behavior.GAS_CLOUD)
	assert_eq(data.health, 0, "nothing to swing at")
	assert_true(data.despawn_phases.is_empty(), "a tree stays")
	assert_eq(data.spawn_rules[0].phases.size(), 0, "grows once at landing")
	assert_eq(data.spawn_rules[0].terrain, [DataEnums.Terrain.SCRUB] as Array[DataEnums.Terrain])
	var sap: EffectData = data.aura_effects[0]
	assert_eq(sap.conditions[0].kind, ConditionData.Kind.WEATHER_IS)
	assert_eq(sap.conditions[0].ref_id, &"squall")
