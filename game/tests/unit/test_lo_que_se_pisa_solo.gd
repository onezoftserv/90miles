extends GutTest
## lo-que-se-pisa with exactly 1 player, offline, through the game shell: on the coast cay's dunes a
## fire-ant mound stings a barefoot step with its venom (poison that drains a little health), and in
## a reef's shallows a buried stingray whips a walking step into bleeding, while a crouched shuffle
## past it, or tire sandals, are left alone.

var rig: PeopleRig = PeopleRig.new(self, "test_lo_que_se_pisa_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _hazards(shell: GameShell, id: StringName) -> Array:
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	return spawner.creatures(id)


func _step_on(body: PlayerBody, hazard: Creature, move: MovementStep.Move) -> void:
	body.global_position = hazard.position
	body.movement_state = move
	hazard.advance(0.1)


func _step_off(body: PlayerBody, hazard: Creature) -> void:
	body.global_position = hazard.position + Vector2(3.0 * CreatureNav.TILE, 0.0)
	hazard.advance(hazard.data.retreat_time_s + 0.5)


func test_solo_fire_ants_on_the_coast_cay_dunes_sting_with_venom() -> void:
	var shell := rig.shell()
	shell.island.with_creatures = true
	await rig.go_to(shell, 2)
	var body := shell.session.body(1)
	body.player_input.enabled = false
	var mounds := _hazards(shell, &"hormigas")
	assert_gte(mounds.size(), 1, "an ant mound on the coast cay")
	if mounds.is_empty():
		return
	var mound: Creature = mounds[0]
	assert_eq(shell.island.built.terrain.terrain_at(mound.cell()), DataEnums.Terrain.DUNE, "on the dune")
	var health: float = body.meters.health
	_step_on(body, mound, MovementStep.Move.WALK)
	assert_eq((mound.brain as StaticHazard).pricks, 1, "barefoot: stung")
	assert_lt(body.meters.health, health, "the sting's damage")
	assert_true(body.meters.has_status(DataEnums.Status.POISON), "the venom")
	assert_false(body.meters.has_status(DataEnums.Status.BLEEDING), "venom, not the urchins' bleeding")
	assert_gt(body.meters.status_drain_per_s(DataEnums.Status.POISON), 0.0, "it drains a little health")


func test_solo_a_stingray_spares_a_crouched_shuffle_and_stings_a_walk() -> void:
	var shell := rig.shell()
	shell.island.with_creatures = true
	await rig.go_to(shell, 3)
	var body := shell.session.body(1)
	body.player_input.enabled = false
	var rays := _hazards(shell, &"raya")
	assert_gte(rays.size(), 1, "a stingray in the reef shallows")
	if rays.is_empty():
		return
	var ray: Creature = rays[0]
	assert_eq(shell.island.built.terrain.terrain_at(ray.cell()), DataEnums.Terrain.SHALLOWS, "in the shallows")
	var brain := ray.brain as StaticHazard
	var health: float = body.meters.health
	_step_on(body, ray, MovementStep.Move.CROUCH)
	assert_eq(brain.pricks, 0, "a crouched shuffle is spared")
	assert_eq(brain.negated, 1)
	assert_eq(body.meters.health, health)
	_step_off(body, ray)
	_step_on(body, ray, MovementStep.Move.WALK)
	assert_eq(brain.pricks, 1, "a plain walk is stung")
	assert_lt(body.meters.health, health)
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING), "the tail cuts")


func test_solo_tire_sandals_keep_the_ants_and_the_ray_off() -> void:
	var data_ants := GameState.content.get_entry(&"creatures", &"hormigas") as CreatureData
	var data_ray := GameState.content.get_entry(&"creatures", &"raya") as CreatureData
	var shell := rig.shell()
	var body := shell.session.body(1)
	body.inventory.add(&"sandals", 1)
	var slot: int = -1
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == &"sandals":
			slot = i
	assert_true(shell.session.use_for(1, slot, 0, 0), "the sandals go on")
	assert_true(CreatureWorld.wears_negator(data_ants, body), "the ants can't climb a sandal")
	assert_true(CreatureWorld.wears_negator(data_ray, body), "nor the ray's tail")
