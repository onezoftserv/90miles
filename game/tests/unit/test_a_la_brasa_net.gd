extends GutTest
## a-la-brasa over ENet on localhost (NetHarness), a host and a client (crafting-inventory "Roasting
## at a fire"): the client's press at the host's fire, a raw fish in hand, puts it on the sticks on
## the host; what is on the sticks and whether it is roasted show on the client, whose prompt says
## what the host will do; the client's press takes the roasted fish into its own bags; a late joiner
## sees the sticks as they are.

const TIMEOUT_S: float = 6.0
const FISH: StringName = &"fish_raw"
const COOKED: StringName = &"fish_cooked"
const TILE: float = 16.0
const PRESS_FRAMES: int = 6

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _first(session: CoopSession, kind: Variant) -> Node:
	for node: Node in session.entities.get_children():
		if is_instance_of(node, kind) and not node.is_queued_for_deletion():
			return node
	return null


# The client's own player presses interact: held for a few frames, then let go. The host reads the
# press from the client's intents.
func _press(mine: PlayerBody) -> void:
	mine.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	await wait_physics_frames(PRESS_FRAMES)
	mine.intent = MoveIntent.create()
	await wait_physics_frames(PRESS_FRAMES)


func test_a_client_roasts_a_fish_on_the_hosts_fire() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var fire := host.spawn_structure(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, Vector2(40, 40)) as Fire
	assert_not_null(fire)
	assert_true(await wait_until(func() -> bool: return _first(client, Fire) != null, TIMEOUT_S), "the fire stands on the client")
	var theirs := _first(client, Fire) as Fire
	assert_true(await wait_until(func() -> bool: return theirs.lit and theirs.roast != null, TIMEOUT_S), "lit, with its sticks")
	var id: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(id)
	var mine: PlayerBody = client.body(id)
	for slot: InventorySlot in on_host.inventory.slots:
		slot.clear()
	on_host.inventory.add(FISH, 1)
	assert_true(await wait_until(func() -> bool: return mine.inventory.count_id(FISH) == 1 and mine.inventory.slots[0].item_id == FISH, TIMEOUT_S), "the fish reaches the client's bags")
	var spot: Vector2 = fire.global_position + Vector2(TILE, 0.0)
	on_host.global_position = spot
	mine.global_position = spot
	# The client takes the fish in hand, and the host is told.
	mine.held_slot = 0
	client.hold_slot(0)
	assert_true(await wait_until(func() -> bool: return on_host.held_slot == 0, TIMEOUT_S), "the host knows what is in the client's hand")
	assert_eq(theirs.roast.point_prompt(mine), Asador.PROMPT_PUT, "the client's prompt offers to roast it")
	await _press(mine)
	assert_true(await wait_until(func() -> bool: return fire.roast.count == 1, TIMEOUT_S), "the host put it on the sticks")
	assert_true(await wait_until(func() -> bool: return theirs.roast.count == 1 and theirs.roast.item_id == FISH, TIMEOUT_S), "the client sees it on the sticks")
	assert_true(await wait_until(func() -> bool: return mine.inventory.count_id(FISH) == 0, TIMEOUT_S), "and out of its bags")
	assert_false(theirs.roast.cooked, "raw for now")
	fire.roast.advance((GameState.content.get_entry(&"items", FISH) as ItemData).cook_time_s)
	assert_true(fire.roast.cooked, "roasted on the host")
	assert_true(await wait_until(func() -> bool: return theirs.roast.cooked, TIMEOUT_S), "and shown roasted on the client")
	mine.held_slot = -1
	client.hold_slot(-1)
	assert_true(await wait_until(func() -> bool: return on_host.held_slot == -1, TIMEOUT_S))
	assert_eq(theirs.roast.point_prompt(mine), Asador.PROMPT_TAKE, "the client's prompt offers to take it off")
	assert_eq(theirs.roast.yield_id(), COOKED, "and names the roasted fish")
	# A late joiner gets the sticks with the fire.
	var late := await net.join()
	assert_not_null(late)
	if late == null:
		return
	assert_true(await wait_until(func() -> bool:
		var seen := _first(late, Fire) as Fire
		return seen != null and seen.roast != null and seen.roast.count == 1 and seen.roast.cooked, TIMEOUT_S), "a late joiner sees the roasted fish on the sticks")
	net.silence_input()
	await _press(mine)
	assert_true(await wait_until(func() -> bool: return mine.inventory.count_id(COOKED) == 1, TIMEOUT_S), "the client's press took it into its bags")
	assert_eq(fire.roast.count, 0, "the host's sticks are empty")
	assert_true(await wait_until(func() -> bool: return theirs.roast.count == 0, TIMEOUT_S), "and the client's")
