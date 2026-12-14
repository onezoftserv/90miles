extends GutTest
## la-plaga with exactly 1 player, offline, through the game shell: at dusk on the coast cay a cloud
## of mosquitoes hangs over the brush and wears down the energy and Ánimo of whoever stands in it;
## the water and a fire's smoke keep it off, and night sends it away. Jejenes do the same to Ánimo on
## the beach.

var rig: PeopleRig = PeopleRig.new(self, "test_la_plaga_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _coast_at_dusk() -> Array:
	var shell := rig.shell()
	shell.island.with_creatures = true
	await rig.go_to(shell, 2)
	var body := shell.session.body(1)
	body.player_input.enabled = false
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.apply_phase(DataEnums.DayPhase.DUSK)
	return [shell, body, spawner]


func test_solo_mosquitoes_at_dusk_wear_down_energy_and_animo() -> void:
	var parts: Array = await _coast_at_dusk()
	var shell: GameShell = parts[0]
	var body: PlayerBody = parts[1]
	var spawner: CreatureSpawner = parts[2]
	var clouds := spawner.creatures(&"mosquitos")
	assert_gte(clouds.size(), 1, "a mosquito cloud over the brush at dusk")
	if clouds.is_empty():
		return
	var cloud: Creature = clouds[0]
	assert_eq(shell.island.built.terrain.terrain_at(cloud.cell()), DataEnums.Terrain.SCRUB, "over the brush")
	body.global_position = cloud.position
	var energy: float = body.meters.energy
	var morale: float = body.meters.morale
	for i: int in 10:
		cloud.advance(1.0)
	assert_eq((cloud.brain as GasCloud).state_name(), &"BITE")
	assert_almost_eq(body.meters.energy, energy - 5.0, 0.2, "0.5 energy a second")
	assert_almost_eq(body.meters.morale, morale - 5.0, 0.2, "0.5 Ánimo a second")
	assert_eq(body.meters.health, 100.0, "they never hurt")
	body.global_position = cloud.position + Vector2(6.0 * CreatureNav.TILE, 0.0)
	cloud.advance(1.0)
	assert_eq((cloud.brain as GasCloud).state_name(), &"HOVER", "out of the cloud, left alone")
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	await wait_process_frames(1)
	assert_eq(spawner.creatures(&"mosquitos").size(), 0, "night sends them away")


func test_solo_a_fires_smoke_keeps_the_mosquitoes_off() -> void:
	var parts: Array = await _coast_at_dusk()
	var body: PlayerBody = parts[1]
	var spawner: CreatureSpawner = parts[2]
	var clouds := spawner.creatures(&"mosquitos")
	if clouds.is_empty():
		fail_test("no mosquito cloud")
		return
	var cloud: Creature = clouds[0]
	body.global_position = cloud.position
	var fire := Node2D.new()
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	add_child_autofree(fire)
	fire.global_position = cloud.position
	var energy: float = body.meters.energy
	cloud.advance(2.0)
	assert_eq(body.meters.energy, energy, "in the fire's smoke: no bites")
	assert_eq((cloud.brain as GasCloud).state_name(), &"HOVER")


func test_solo_jejenes_cost_only_animo() -> void:
	var data := GameState.content.get_entry(&"creatures", &"jejenes") as CreatureData
	assert_eq(data.behavior, CreatureData.Behavior.GAS_CLOUD)
	assert_eq(data.aura_effects.size(), 1)
	assert_eq(data.aura_effects[0].meter, DataEnums.Meter.MORALE)
	assert_true(data.despawn_phases.has(DataEnums.DayPhase.NIGHT), "gone at night")
	assert_eq(data.spawn_rules[0].phases, [DataEnums.DayPhase.DUSK] as Array[DataEnums.DayPhase], "dusk only")
	assert_eq(data.health, 0, "nothing to swing at")
