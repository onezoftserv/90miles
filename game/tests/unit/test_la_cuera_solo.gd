extends GutTest
## la-cuera with exactly 1 player, offline, through the game shell: a worn wetsuit halves the cut a
## stingray in the reef shallows gives (a coral cut); on the dune an ant's sting is no coral cut.

var rig: PeopleRig = PeopleRig.new(self, "test_la_cuera_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _wear(shell: GameShell, body: PlayerBody, id: StringName) -> void:
	body.inventory.add(id, 1)
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			assert_true(shell.session.use_for(1, i, 0, 0), "%s goes on" % id)
			return


func _cut_by_the_ray(wetsuit: bool) -> float:
	var shell := rig.shell()
	shell.island.with_creatures = true
	await rig.go_to(shell, 3)
	var body := shell.session.body(1)
	body.player_input.enabled = false
	if wetsuit:
		_wear(shell, body, &"wetsuit_top")
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var rays := spawner.creatures(&"raya")
	if rays.is_empty():
		fail_test("no stingray in the shallows")
		return 0.0
	var ray: Creature = rays[0]
	var health: float = body.meters.health
	body.global_position = ray.position
	body.movement_state = MovementStep.Move.WALK
	ray.advance(0.1)
	assert_eq((ray.brain as StaticHazard).pricks, 1, "stung")
	var cut: float = health - body.meters.health
	shell.queue_free()
	await wait_process_frames(2)
	return cut


func test_solo_a_wetsuit_halves_the_stingray_cut() -> void:
	var bare: float = await _cut_by_the_ray(false)
	rig.after()
	rig.before()
	var covered: float = await _cut_by_the_ray(true)
	assert_gt(bare, 0.0)
	assert_almost_eq(covered, bare * 0.5, 0.01, "the wetsuit takes half the coral cut")


func test_on_dry_ground_nothing_is_a_coral_cut() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	_wear(shell, body, &"wetsuit_top")
	var world := CreatureWorld.new()
	world.terrain = shell.island.built.terrain
	body.global_position = IslandLayout.cell_center(shell.island.built.solo_spawn)
	assert_eq(StaticHazard.coral_factor(body, world), 1.0, "on the sand the wetsuit takes nothing off")
