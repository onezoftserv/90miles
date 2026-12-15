extends GutTest
## el-caserio over the network (island-generation "The fishing village", "A building over each roof";
## npcs-dialogue "An NPC a variant leaves out"): real shells for a host and a client over ENet on
## localhost (ShellHarness), on a run seed whose coast cay draws the village, nothing pinned: each peer
## draws the village for itself from the run seed. Both land on the same village (the same variant, text
## hash, roofs, houses and grapefruit, no Tania); the client's player drinks at the rusted well with its
## own held press, the host deciding the drink, and takes a grapefruit in a house with its own press, the
## host taking it off the ground for both. The 1-player cases are in test_el_caserio_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const PRESS_FRAMES: int = 6
## A held press longer than the drink's 2 s hold, in physics frames.
const HOLD_FRAMES: int = 150
const COAST: StringName = &"coast_cay"
const VILLAGE: StringName = &"caserio"
const INDEX: int = 2
const HOUSE_SCENE: String = "res://scenes/art/casa_pescador.tscn"
const WELL: Vector2i = Vector2i(64, 34)
const GRAPEFRUIT: StringName = &"toronja"

var shells: ShellHarness
## The first run seed whose coast cay at island 2 draws the village.
var village_seed: int = 0


func before_all() -> void:
	var coast := GameState.content.get_entry(&"islands", COAST) as IslandLayoutData
	for value: int in range(1, 41):
		var drawn := ChainVariants.pick_layout(coast, INDEX, value)
		if drawn != null and drawn.id == VILLAGE:
			village_seed = value
			break


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _in_the_village(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == COAST \
		and is_instance_valid(shell.island) and ChainVariants.variant_id(shell.island.layout) == VILLAGE


# Yuni hosting and Papo, both in the village. [] on a timeout.
func _pair_in_the_village() -> Array[GameShell]:
	assert_gt(village_seed, 0, "some run seed draws the village")
	var host := shells.add_host("Yuni", func() -> int: return village_seed)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(COAST)
	var landed := func() -> bool: return _in_the_village(host) and _in_the_village(papo) and papo.session.body(shells.peer_id(papo)) != null and not _lying(papo, GRAPEFRUIT).is_empty()
	assert_true(await shells.wait(landed, LAND_S), "both in the village")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	return [host, papo]


static func _lying(shell: GameShell, item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion():
			found.append(item)
	return found


static func _cell_of(node: Node2D) -> Vector2i:
	return Vector2i(floori(node.global_position.x / IslandLayout.TILE), floori(node.global_position.y / IslandLayout.TILE))


static func _well(shell: GameShell) -> DrinkSpot:
	for k: int in 4:
		var spot := shell.session.get_node_or_null(NodePath("DrinkSpot%d" % k)) as DrinkSpot
		if spot != null and _cell_of(spot) == WELL:
			return spot
	return null


static func _clear(body: PlayerBody) -> void:
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)


# The client's own player presses interact: held for `frames`, then let go. The host reads the press
# from the client's intents.
func _press(mine: PlayerBody, frames: int = PRESS_FRAMES) -> void:
	mine.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	await wait_physics_frames(frames)
	mine.intent = MoveIntent.create()
	await wait_physics_frames(PRESS_FRAMES)


func test_both_peers_land_in_the_same_village() -> void:
	var pair := await _pair_in_the_village()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	for shell: GameShell in pair:
		var layout: IslandLayoutData = shell.island.layout
		assert_eq(layout.id, COAST, "the coast cay's place")
		assert_eq(layout.get_display_name("es"), "El caserío")
		for k: int in 3:
			var house_name: String = String(SandbarIsland.SHELTER_NAME) if k == 0 else "%s%d" % [SandbarIsland.SHELTER_NAME, k + 1]
			var art := shell.island.get_node_or_null(NodePath(house_name)) as Node2D
			assert_true(art != null and art.scene_file_path == HOUSE_SCENE, "%s is a fishermen's house" % house_name)
		assert_null(NpcKeeper.of(shell.session).body_of(&"tania"), "no Tania")
		assert_not_null(_well(shell), "the well's drinking spot")
	assert_ne(IslandSource.hash_of(host.island.layout), "", "a dressed village")
	assert_eq(IslandSource.hash_of(papo.island.layout), IslandSource.hash_of(host.island.layout), "the same island on both")
	assert_eq(papo.island.built.shelter_cells, host.island.built.shelter_cells, "the same roofs")
	var fruit_host: Array[Vector2i] = []
	var fruit_papo: Array[Vector2i] = []
	for item: WorldItem in _lying(host, GRAPEFRUIT):
		fruit_host.append(_cell_of(item))
	for item: WorldItem in _lying(papo, GRAPEFRUIT):
		fruit_papo.append(_cell_of(item))
	fruit_host.sort()
	fruit_papo.sort()
	assert_eq(fruit_papo, fruit_host, "the same grapefruit in the same houses")


func test_the_clients_drink_at_the_well_and_take_in_a_house_go_through_the_host() -> void:
	var pair := await _pair_in_the_village()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var on_host := host.session.body(papo_peer)
	var mine := papo.session.body(papo_peer)
	var well: DrinkSpot = _well(host)
	assert_not_null(well)
	if well == null:
		return
	# Papo holds interact at the well: the host's body for him drinks the lagoon's water.
	var tuning := on_host.meters.tuning.duplicate() as SurvivalTuning
	tuning.thirst_per_s = 0.0
	on_host.meters.tuning = tuning
	on_host.meters.thirst = 50.0
	on_host.global_position = well.global_position
	mine.global_position = well.global_position
	await _press(mine, HOLD_FRAMES)
	assert_almost_eq(on_host.meters.thirst, 60.0, 0.01, "the host gave Papo his drink")
	assert_true(await shells.wait(func() -> bool: return absf(mine.meters.thirst - 60.0) < 0.5, SYNC_S), "and Papo's own meter shows it")
	# Papo presses at a grapefruit in a house: the host takes it off the ground into his bags.
	_clear(on_host)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(GRAPEFRUIT) == 0, SYNC_S))
	var fruit: Array[WorldItem] = _lying(host, GRAPEFRUIT)
	assert_false(fruit.is_empty(), "a grapefruit lies in a house")
	if fruit.is_empty():
		return
	var cell: Vector2i = _cell_of(fruit[0])
	var before: int = _lying(papo, GRAPEFRUIT).size()
	on_host.global_position = fruit[0].global_position
	mine.global_position = fruit[0].global_position
	await _press(mine)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(GRAPEFRUIT) >= 1, SYNC_S), "the grapefruit in Papo's own bags")
	assert_gte(on_host.inventory.count_id(GRAPEFRUIT), 1, "the host holds it as his")
	var gone := func() -> bool:
		for item: WorldItem in _lying(papo, GRAPEFRUIT):
			if _cell_of(item) == cell:
				return false
		return true
	assert_true(await shells.wait(gone, SYNC_S), "gone from the house on Papo's screen")
	assert_eq(_lying(papo, GRAPEFRUIT).size(), before - 1, "and only that one")
