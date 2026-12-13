extends GutTest
## los-erizos with exactly 1 player, offline, through the game shell: the lone player makes tire
## sandals at the sandbar's bench from a tire and a rope with the sandbar's knife, and on a reef
## island a field of urchins lies in the shallows; barefoot a step on it pricks and bleeds, and with
## the sandals on the same step does nothing.

const BENCH: NodePath = ^"HutWorkbench"

var rig: PeopleRig = PeopleRig.new(self, "test_los_erizos_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _slot_of(body: PlayerBody, item_id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == item_id:
			return i
	return -1


func _pick_up(shell: GameShell, item_id: StringName) -> bool:
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.is_queued_for_deletion() or item.item_id != item_id:
			continue
		var body := shell.session.body(1)
		var before: int = body.inventory.count_id(item_id)
		body.global_position = item.global_position + Vector2(4.0, 0.0)
		item.interactable.use(body)
		return body.inventory.count_id(item_id) > before
	return false


func test_one_offline_player_and_no_one_else() -> void:
	var shell := rig.shell()
	assert_eq(shell.session.peer_ids().size(), 1)
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_solo_makes_sandals_and_walks_the_urchins_unhurt() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	assert_true(_pick_up(shell, &"knife"), "the sandbar's knife")
	body.inventory.add(&"tire", 1)
	body.inventory.add(&"rope", 1)
	var bench := shell.session.get_node(BENCH) as Workbench
	body.global_position = bench.global_position + Vector2(0.0, 10.0)
	assert_true(shell.session.craft_for(1, &"chancletas", shell.session.get_path_to(bench)), "the bench makes the sandals")
	body.crafter.advance((GameState.content.get_entry(&"recipes", &"chancletas") as RecipeData).time_s + 0.1)
	assert_eq(body.inventory.count_id(&"sandals"), 1, "a pair of tire sandals")
	assert_eq(body.inventory.count_id(&"tire"), 0)
	shell.island.with_creatures = true
	await rig.go_to(shell, 3)
	body = shell.session.body(1)
	body.player_input.enabled = false
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var fields := spawner.creatures(&"erizos")
	assert_gte(fields.size(), 1, "urchins in the reef shallows")
	if fields.is_empty():
		return
	var field: Creature = fields[0]
	assert_eq(shell.island.built.terrain.terrain_at(field.cell()), DataEnums.Terrain.SHALLOWS, "in the shallows")
	var brain := field.brain as StaticHazard
	body.global_position = field.position
	body.movement_state = MovementStep.Move.WALK
	var health: float = body.meters.health
	field.advance(0.1)
	assert_eq(brain.pricks, 1, "barefoot: pricked")
	assert_lt(body.meters.health, health)
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING))
	# A step off it while it bristles, the sandals on, and back onto it.
	body.global_position = field.position + Vector2(3.0 * CreatureNav.TILE, 0.0)
	field.advance((GameState.content.get_entry(&"creatures", &"erizos") as CreatureData).retreat_time_s + 0.5)
	assert_true(shell.session.use_for(1, _slot_of(body, &"sandals"), 0, 0), "the sandals go on")
	body.global_position = field.position
	health = body.meters.health
	field.advance(0.1)
	field.advance(5.0)
	assert_eq(brain.pricks, 1, "with the sandals on: nothing more")
	assert_almost_eq(body.meters.health, health, 0.5, "only the old bleeding")
