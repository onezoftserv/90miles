extends GutTest
## el-hotel over the network (island-generation "The resort's pool", "The half-built hotel";
## crafting-inventory "Pool water and boiled water", "An item names the word its sticks prompt says"):
## real shells for a host and a client over ENet on localhost (ShellHarness), on a line of the
## sandbar, the storm key and the final bar, pinned to the hotel. Both peers land on the same hotel (the
## same variant, island and roofs, no Rosita); the client's player scoops the pool through the host,
## who keeps the pool endless; the client puts its pool water on the host's fire's sticks with its own
## press, its prompt saying "Hervir:", and takes the boiled water into its own bags; in the hurricane
## the client's player under the shell's roof is neither pushed nor hurt and no bolt can pick it. The
## 1-player cases are in test_el_hotel_solo.gd.

const SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 1
const PRESS_FRAMES: int = 6
const FRAME_S: float = 1.0 / 60.0
const CHAIN: StringName = &"storm_family"
const HOTEL: StringName = &"hotel"
const SHELL: StringName = &"hotel_a_medio_hacer"
const POOL: StringName = &"piscina"
const SHED: StringName = &"planta_electrica"
const POOL_WATER: StringName = &"agua_de_piscina"
const BOILED: StringName = &"agua_hervida"
const TILE: float = 16.0

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(SOLO.storm_journey())
	ChainVariants.pin(CHAIN, HOTEL)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _at_the_hotel(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and SOLO.on_the_key(shell) and shell.session.get_node_or_null(NodePath("%s%s" % [Well.NAME_PREFIX, POOL])) != null


# Yuni hosting and Papo, both at the hotel with the sky's clock stopped. [] on a timeout.
func _pair_at_the_hotel() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _at_the_hotel(host) and _at_the_hotel(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both at the hotel")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	return [host, papo]


func _pool(shell: GameShell) -> Well:
	return shell.session.get_node_or_null(NodePath("%s%s" % [Well.NAME_PREFIX, POOL])) as Well


static func _clear(body: PlayerBody) -> void:
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)


static func _first(session: CoopSession, kind: Variant) -> Node:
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


func test_both_peers_land_on_the_same_hotel_and_the_clients_scoop_goes_through_the_host() -> void:
	var pair := await _pair_at_the_hotel()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	for shell: GameShell in pair:
		var layout: IslandLayoutData = shell.island.layout
		assert_eq(ChainVariants.variant_id(layout), HOTEL, "the hotel")
		assert_eq(layout.get_display_name("es"), "El hotel a medio hacer")
		for id: StringName in [SHELL, POOL, SHED]:
			assert_true(shell.island.built.poi_cells.has(id), "%s stands" % id)
		assert_null(NpcKeeper.of(shell.session).body_of(&"rosita"), "no Rosita")
	assert_eq(IslandSource.hash_of(papo.island.layout), IslandSource.hash_of(host.island.layout), "the same island on both")
	assert_eq(papo.island.built.shelter_cells, host.island.built.shelter_cells, "the same roofs")
	var papo_peer: int = shells.peer_id(papo)
	var papo_body := host.session.body(papo_peer)
	_clear(papo_body)
	# Papo holds interact at the pool: the host's pool is used by Papo's body there.
	_pool(host).use(papo_body)
	_pool(host).use(papo_body)
	assert_eq(papo_body.inventory.count_id(POOL_WATER), 2, "two cups into Papo's inventory, on the host")
	assert_eq(_pool(host).drawn, 2, "the host keeps the pool")
	assert_true(_pool(host).bucket_up, "and it gives the next at once")
	var mine := papo.session.body(papo_peer)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(POOL_WATER) == 2, SYNC_S), "the cups in Papo's own inventory")
	assert_eq(_pool(papo).prompt_id_for(mine), Well.PROMPT_DRAW, "his prompt still offers the pool")
	assert_eq(_pool(papo).prompt_target(mine, "es"), "de la piscina")


func test_the_client_boils_pool_water_on_the_hosts_fire() -> void:
	var pair := await _pair_at_the_hotel()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var on_host := host.session.body(papo_peer)
	var mine := papo.session.body(papo_peer)
	var pool: Well = _pool(host)
	var spot: Vector2 = pool.global_position + Vector2(0.0, 2.0 * TILE)
	var fire := host.session.spawn_structure(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, spot + Vector2(TILE, 0.0)) as Fire
	assert_not_null(fire, "Yuni lights a fire by the pool")
	if fire == null:
		return
	assert_true(await shells.wait(func() -> bool: return _first(papo.session, Fire) != null, SYNC_S), "the fire stands on Papo's screen")
	var theirs := _first(papo.session, Fire) as Fire
	assert_true(await shells.wait(func() -> bool: return theirs.lit and theirs.roast != null, SYNC_S), "lit, with its sticks")
	_clear(on_host)
	on_host.inventory.add(POOL_WATER, 2)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(POOL_WATER) == 2 and mine.inventory.slots[0].item_id == POOL_WATER, SYNC_S), "the cups reach Papo's bags")
	on_host.global_position = spot
	mine.global_position = spot
	# Papo takes the cups in hand, and the host is told. His strip selects the slot too: while it
	# shows, it puts its selected slot back in hand every frame.
	papo.hud.strip.select(0)
	mine.held_slot = 0
	papo.session.hold_slot(0)
	assert_true(await shells.wait(func() -> bool: return on_host.held_slot == 0, SYNC_S), "the host knows what is in Papo's hand")
	var words := HudText.load_default()
	assert_eq(theirs.roast.point_prompt(mine), &"boil_put", "Papo's prompt offers to boil it")
	assert_eq(InteractPrompt.head_text(theirs.roast.interactable, mine, "E", words, "es"), "[E] Hervir: Vaso de agua de piscina")
	await _press(mine)
	assert_true(await shells.wait(func() -> bool: return fire.roast.count == 2, SYNC_S), "the host put both cups on the sticks")
	assert_true(await shells.wait(func() -> bool: return theirs.roast.count == 2 and theirs.roast.item_id == POOL_WATER, SYNC_S), "Papo sees them on the sticks")
	fire.roast.advance(20.1)
	assert_true(fire.roast.cooked, "boiled on the host")
	assert_true(await shells.wait(func() -> bool: return theirs.roast.cooked, SYNC_S), "and shown boiled on Papo's screen")
	# Both cups are on the sticks, so the slot in his hand is empty and his hand holds nothing. (An
	# empty hand set as slot -1 here raced his strip, which put slot 0 back in hand: CI, 2026-12-14.)
	var empty_handed := func() -> bool: return ToolVerbs.held_item(on_host) == null and ToolVerbs.held_item(mine) == null
	assert_true(await shells.wait(empty_handed, SYNC_S), "the host and Papo both see his hand empty")
	assert_eq(theirs.roast.yield_id(), BOILED, "his prompt names the boiled water")
	await _press(mine)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(BOILED) == 2, SYNC_S), "Papo's press took both cups into his bags")
	assert_eq(fire.roast.count, 0, "the host's sticks are bare")


func test_the_clients_player_under_the_shells_roof_is_spared_by_the_hurricane() -> void:
	var pair := await _pair_at_the_hotel()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	SOLO._turn(host, SOLO.WARNING_S + 1.0)
	host.session.send_sky()
	assert_true(HurricaneKeeper.of(host.session).is_blowing(), "the hurricane is in")
	var papo_peer: int = shells.peer_id(papo)
	var papo_body := host.session.body(papo_peer)
	var anchor: Vector2i = host.island.built.poi_cells[SHELL]
	var roof := Vector2i(-1, -1)
	for cell: Vector2i in SandbarIsland.shelter_block(host.island.built):
		if roof.x < 0 and cell != anchor and host.session.terrain.is_sheltered(cell):
			roof = cell
	assert_gte(roof.x, 0, "a roofed cell under the shell")
	if roof.x < 0:
		return
	assert_true(papo.session.terrain.is_sheltered(roof), "roofed on Papo's island too")
	papo_body.global_position = IslandLayout.cell_center(roof)
	var from: Vector2 = papo_body.global_position
	for i: int in 60:
		papo_body.intent = MoveIntent.new()
		papo_body.advance(FRAME_S)
	assert_almost_eq(papo_body.global_position.distance_to(from), 0.0, 0.5, "the host pushes Papo nowhere under the slab")
	var health: float = papo_body.meters.health
	for i: int in 30:
		papo_body.meters.tick(1.0, papo_body._meter_context())
	assert_almost_eq(papo_body.meters.health, health, 0.01, "and the storm takes nothing from him")
	assert_false(LightningKeeper.can_strike(papo_body), "no bolt can pick him")
