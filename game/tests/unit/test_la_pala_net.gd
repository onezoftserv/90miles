extends GutTest
## la-pala over ENet on localhost (NetHarness), a host and a client (crafting-inventory "The
## shovel-oar's pit"): a pit the host's world has stands on the client and shades its cell in the
## client's terrain too, while the client's terrain view keeps its own shade; the client's press with
## coconuts in hand buries them on the host, and what is buried shows on the client, whose prompt says
## what the host will do; a late joiner sees the pit as it is; the client's press with nothing in hand
## digs them out into its own bags; when the pit goes, its shade goes on every peer.

const TIMEOUT_S: float = 6.0
const PIT: StringName = &"hueco"
const COCO: StringName = &"coco"
const PRESS_FRAMES: int = 6
const T := DataEnums.Terrain

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


# Every peer's session stands on its own all-beach grid, as each peer builds its own island.
func _on_sand(session: CoopSession) -> void:
	var grid := GridTerrain.new()
	grid.default_terrain = T.BEACH
	session.terrain = grid


func _first(session: CoopSession, kind: Variant) -> Node:
	for node: Node in session.entities.get_children():
		if is_instance_of(node, kind) and not node.is_queued_for_deletion():
			return node
	return null


func _shaded(session: CoopSession, cell: Vector2i) -> bool:
	return (session.terrain as GridTerrain).is_shaded(cell)


# The client's own player presses interact: held for a few frames, then let go. The host reads the
# press from the client's intents.
func _press(mine: PlayerBody) -> void:
	mine.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	await wait_physics_frames(PRESS_FRAMES)
	mine.intent = MoveIntent.create()
	await wait_physics_frames(PRESS_FRAMES)


func test_a_client_buries_coconuts_in_the_hosts_pit_and_digs_them_out() -> void:
	var host := net.add_host(_on_sand)
	var client := await net.join(_on_sand)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var pit := host.spawn_structure(GameState.content.get_entry(&"recipes", PIT) as RecipeData, Vector2(56, 56)) as Hueco
	assert_not_null(pit)
	var cell: Vector2i = pit.cell()
	assert_eq(cell, SitePlacer.cell_at(Vector2(56, 56)), "the pit shades the cell it stands on")
	assert_true(_shaded(host, cell), "shade on the host")
	assert_true(await wait_until(func() -> bool: return _first(client, Hueco) != null, TIMEOUT_S), "the pit stands on the client")
	var theirs := _first(client, Hueco) as Hueco
	assert_true(_shaded(client, cell), "and shades the same cell in the client's terrain")
	assert_false((client.terrain as GridTerrain).shaded.has(cell), "while the client's terrain view keeps its own shade")
	var id: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(id)
	var mine: PlayerBody = client.body(id)
	for slot: InventorySlot in on_host.inventory.slots:
		slot.clear()
	on_host.inventory.add(COCO, 2)
	assert_true(await wait_until(func() -> bool: return mine.inventory.count_id(COCO) == 2 and mine.inventory.slots[0].item_id == COCO, TIMEOUT_S), "the coconuts reach the client's bags")
	on_host.global_position = pit.global_position
	mine.global_position = pit.global_position
	# The client takes the coconuts in hand, and the host is told.
	mine.held_slot = 0
	client.hold_slot(0)
	assert_true(await wait_until(func() -> bool: return on_host.held_slot == 0, TIMEOUT_S), "the host knows what is in the client's hand")
	assert_eq(theirs.point_prompt(mine), Hueco.PROMPT_PUT, "the client's prompt offers to bury them")
	await _press(mine)
	assert_true(await wait_until(func() -> bool: return pit.contents.count_id(COCO) == 2, TIMEOUT_S), "the host buried both")
	assert_eq(pit.buried, String(COCO))
	assert_true(await wait_until(func() -> bool: return theirs.buried == String(COCO), TIMEOUT_S), "the client sees them buried")
	assert_true(await wait_until(func() -> bool: return mine.inventory.count_id(COCO) == 0, TIMEOUT_S), "and out of its bags")
	mine.held_slot = -1
	client.hold_slot(-1)
	assert_true(await wait_until(func() -> bool: return on_host.held_slot == -1, TIMEOUT_S))
	assert_eq(theirs.point_prompt(mine), Hueco.PROMPT_TAKE, "the client's prompt offers to dig them out")
	assert_eq(theirs.prompt_target(mine, "es"), "Coco", "and names them")
	# A late joiner gets the pit, its shade and what is buried in it.
	var late := await net.join(_on_sand)
	assert_not_null(late)
	if late == null:
		return
	assert_true(await wait_until(func() -> bool:
		var seen := _first(late, Hueco) as Hueco
		return seen != null and seen.buried == String(COCO), TIMEOUT_S), "a late joiner sees the coconuts buried in the pit")
	assert_true(_shaded(late, cell), "and its shade")
	net.silence_input()
	await _press(mine)
	assert_true(await wait_until(func() -> bool: return mine.inventory.count_id(COCO) == 2, TIMEOUT_S), "the client's press dug them out into its bags")
	assert_true(pit.contents.slots.all(func(slot: InventorySlot) -> bool: return slot.is_empty()), "the host's pit is empty")
	assert_true(await wait_until(func() -> bool: return theirs.buried.is_empty(), TIMEOUT_S), "and the client's")
	# The pit goes on the host, and its shade with it everywhere.
	pit.queue_free()
	assert_true(await wait_until(func() -> bool: return _first(client, Hueco) == null and _first(late, Hueco) == null, TIMEOUT_S), "the pit is gone on every client")
	assert_false(_shaded(host, cell), "no shade left on the host")
	assert_false(_shaded(client, cell), "or the client")
	assert_false(_shaded(late, cell), "or the late joiner")
