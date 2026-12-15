extends GutTest
## island-generation, solo and offline: the sandbar's palms, pick-ups, knife, squall refresh,
## the shell's run on it and its camera. One player alone does all of it.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
var settings_path: String = UserTmp.path("test_sandbar_settings.cfg")

var island: SandbarIsland
var session: CoopSession


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _run() -> PlayerBody:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	island.place_pickups(session)
	var body := session.body(1)
	body.player_input.enabled = false
	return body


# The laid pick-ups by item, leaving out the identify game's plants (fruta-roja: Matas grows 3 or 4 on
# every journey island, after everything else; test_matas.gd checks them).
func _counts() -> Dictionary:
	var counts: Dictionary = {}
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if not item.is_queued_for_deletion() and not _is_plant(item):
			counts[item.item_id] = counts.get(item.item_id, 0) + item.count
	return counts


func _is_plant(item: WorldItem) -> bool:
	return PlantLooks.is_plant(GameState.content.get_entry(&"items", item.item_id) as ItemData)


# How many of `of_session`'s pick-ups are the identify game's plants.
func _plants(of_session: CoopSession) -> int:
	var found: int = 0
	for node: Node in of_session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and _is_plant(item):
			found += 1
	return found


# How many pick-ups lying in the session are `id`.
func _count_id(of_session: CoopSession, id: StringName) -> int:
	var found: int = 0
	for node: Node in of_session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == id:
			found += 1
	return found


# How many of a built layout's pick-ups are `id`.
func _count_in(built: IslandLayout, id: StringName) -> int:
	var found: int = 0
	for pickup: Dictionary in built.pickups:
		if pickup["item_id"] == id:
			found += 1
	return found


# How many of a built layout's pick-ups are the identify game's plants (what a paraje lays).
func _plants_in(built: IslandLayout) -> int:
	var found: int = 0
	for pickup: Dictionary in built.pickups:
		if PlantLooks.is_plant(GameState.content.get_entry(&"items", pickup["item_id"]) as ItemData):
			found += 1
	return found


func _take(body: PlayerBody, item_id: StringName) -> void:
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item.item_id == item_id and not item.is_queued_for_deletion():
			item.interactable.interacted.emit(body)
			await wait_frames(1)
			return


func test_the_island_builds_6_palms_and_one_workbench() -> void:
	_run()
	var palms := island.get_node("Palms")
	assert_eq(palms.get_child_count(), 6)
	var coconuts: int = 0
	for palm: Palm in palms.get_children():
		coconuts += palm.coconuts
	# Re-pinned 2026-12-10 (tuning-pass-1): the sandbar holds 7 coconuts, it was 10.
	assert_eq(coconuts, 7)
	var bench := session.get_node_or_null("HutWorkbench") as Workbench
	assert_not_null(bench)
	assert_eq(bench.position, IslandLayout.cell_center(island.built.workbench))
	assert_true(island.terrain.is_shaded(island.built.workbench))
	assert_false(island.terrain.is_shaded(island.built.solo_spawn))


func test_the_host_places_every_pickup_once() -> void:
	_run()
	# salpreso (2026-12-10): the host also lays the island's salt crusts as ordinary pick-ups
	# (island-generation "Salt crusts and the old net"): 2 crusts of 2 salt on the sandbar.
	# los-prismaticos (2026-12-12): and the binoculars the swim asks for (escape-routes "Route finds").
	# dunas-largas (2026-12-15): the island's rows changed, so its own dice (FoodSpots, seeded from
	# the rows) now roll the old cast net (0.35 odds) on the sandbar: one more pick-up.
	assert_eq(_counts(), {&"tarp": 1, &"driftwood": 8, &"knife": 1, &"inner_tube": 2, &"plastic_jug": 3, &"rope": 3, &"dry_grass": 3, &"salt": 4, &"binoculars": 1, &"net": 1})
	# fruta-roja (2026-12-13): plus the island's 3 or 4 unknown plants.
	assert_between(_plants(session), 3, 4)
	assert_eq(session.pickups.get_child_count(), 24 + _plants(session))


func test_a_solo_player_climbs_and_opens_the_coconut_with_the_hut_knife() -> void:
	var body := _run()
	body.meters.energy = 80.0
	body.meters.thirst = 50.0
	body.meters.hunger = 50.0
	await _take(body, &"knife")
	var palm := island.get_node("Palms").get_child(0) as Palm
	palm.interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"coco"), 1)
	assert_almost_eq(body.meters.energy, 75.0, 0.01)
	var slot: int = -1
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == &"coco":
			slot = i
	session.use_item(slot, 0)
	assert_eq(body.inventory.count_id(&"coco"), 0)
	assert_almost_eq(body.meters.thirst, 65.0, 0.01)
	assert_almost_eq(body.meters.hunger, 55.0, 0.01)
	assert_almost_eq(body.meters.energy, 85.0, 0.5)
	for held: InventorySlot in body.inventory.slots:
		if held.item_id == &"knife":
			assert_eq(held.uses_left, 39)


func test_a_solo_player_takes_every_coconut_alone() -> void:
	var body := _run()
	body.meters.energy = 100.0
	for palm: Palm in island.get_node("Palms").get_children():
		while palm.coconuts > 0:
			palm.interactable.interacted.emit(body)
	# Re-pinned 2026-12-10 (tuning-pass-1): 7 coconuts and 7 climbs of 5 energy; it was 10 and 50.
	assert_eq(body.inventory.count_id(&"coco"), 7)
	assert_almost_eq(body.meters.energy, 65.0, 0.01)
	(island.get_node("Palms").get_child(0) as Palm).interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"coco"), 7)
	assert_almost_eq(body.meters.energy, 65.0, 0.01)


func test_an_entry_with_a_count_is_one_pickup_carrying_it() -> void:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	island.built.pickups = [{"cell": island.built.solo_spawn, "item_id": &"driftwood", "count": 3, "respawn": DataEnums.RespawnTrigger.SQUALL, "group": &"beach"}] as Array[Dictionary]
	island.place_pickups(session)
	# salpreso (2026-12-10): the host also lays the island's salt crusts as ordinary pick-ups
	# (island-generation "Salt crusts and the old net"): 2 crusts of 2 salt on the sandbar,
	# each a node of its own on a cell with no other pick-up. The layout's entry is still one node.
	var on_the_cell: int = 0
	var entry_nodes: int = 0
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item.position.distance_to(IslandLayout.cell_center(island.built.solo_spawn)) < 1.0:
			on_the_cell += 1
		if item.item_id == &"driftwood":
			entry_nodes += 1
	assert_eq(entry_nodes, 1, "one node, not three on one cell")
	assert_eq(on_the_cell, 1, "and nothing else laid on its cell")
	# fruta-roja (2026-12-13): and the island's unknown plants.
	# dunas-largas (2026-12-15): the island's rows changed, so its own dice (FoodSpots, seeded from
	# the rows) now roll the old cast net (0.35 odds) on the sandbar: one more pick-up.
	assert_eq(session.pickups.get_child_count(), 5 + _plants(session), "the entry, the two salt crusts, the binoculars, the net and the plants")
	assert_eq(_counts(), {&"driftwood": 3, &"salt": 4, &"binoculars": 1, &"net": 1})
	var body := session.body(1)
	body.player_input.enabled = false
	await _take(body, &"driftwood")
	assert_eq(body.inventory.count_id(&"driftwood"), 3)
	assert_eq(_counts(), {&"salt": 4, &"binoculars": 1, &"net": 1})
	WeatherManager.sky.weather.start_weather(&"squall")
	WeatherManager.sky.weather.start_weather(&"calm")
	assert_eq(_counts(), {&"driftwood": 3, &"salt": 4, &"binoculars": 1, &"net": 1}, "the refresh puts the whole entry back once")


func test_flotsam_refreshes_after_a_squall_ends() -> void:
	var body := _run()
	await _take(body, &"inner_tube")
	await _take(body, &"inner_tube")
	await _take(body, &"plastic_jug")
	await _take(body, &"knife")
	for i: int in 3:
		await _take(body, &"driftwood")
	WeatherManager.sky.weather.start_weather(&"squall")
	assert_eq(_counts().get(&"inner_tube", 0), 0, "not back while the squall falls")
	WeatherManager.sky.weather.start_weather(&"calm")
	var counts := _counts()
	assert_eq(counts.get(&"inner_tube", 0), 2)
	assert_eq(counts.get(&"plastic_jug", 0), 3, "untaken jugs are not doubled")
	assert_eq(counts.get(&"rope", 0), 3, "the flotsam rope plus the two in the hut, which never come back")
	assert_eq(counts.get(&"knife", 0), 0, "hut loot never comes back")
	assert_eq(counts.get(&"driftwood", 0), 6, "the beach driftwood is back; the hut's 2 pieces are not")


func test_calm_to_calm_restores_nothing() -> void:
	var body := _run()
	for i: int in 3:
		await _take(body, &"rope")
	WeatherManager.sky.weather.apply(&"calm", 10.0, &"", -1.0)
	assert_eq(_counts().get(&"rope", 0), 0)


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.port = 0
	add_child_autofree(shell)
	return shell


func test_a_solo_run_starts_on_the_sandbar() -> void:
	var shell := _shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_true(shell.island is SandbarIsland)
	assert_true(shell.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "no network port")
	var body := shell.session.body(1)
	assert_eq(body.position, shell.island.spawn_points(true)[0])
	# salpreso (2026-12-10): the host also lays the island's salt crusts as ordinary pick-ups
	# (island-generation "Salt crusts and the old net"): 2 crusts of 2 salt on the sandbar.
	# los-parajes (2026-12-12): plus what the run's parajes lay on the sandbar as dressed.
	# los-prismaticos (2026-12-12): plus the binoculars the swim asks for.
	var drawn := IslandLayout.build(load("res://resources/islands/sandbar.tres") as IslandLayoutData)
	var laid: int = shell.island.built.pickups.size() - drawn.pickups.size()
	assert_gt(laid, 0, "the run's parajes lay pick-ups")
	# fruta-roja (2026-12-13): plus the island's 3 or 4 unknown plants (a paraje may lay a plant of its
	# own, already in `laid`).
	var grown: int = _plants(shell.session) - _plants_in(shell.island.built)
	assert_between(grown, 3, 4)
	# enredado: the old net washes up on some runs (FoodSpots' net_chance), so it is counted as found.
	var nets: int = _count_id(shell.session, &"net") - _count_in(shell.island.built, &"net")
	assert_between(nets, 0, 1)
	# salpreso: the host's crusts, one fewer when a paraje's salt already lies on a crust's cell.
	var crusts: int = _count_id(shell.session, &"salt") - _count_in(shell.island.built, &"salt")
	assert_between(crusts, 1, 2)
	assert_eq(shell.session.pickups.get_child_count(), 21 + crusts + laid + grown + nets)
	assert_eq(shell.island.get_node("Palms").get_child_count(), 6)
	# Re-pinned 2026-12-11 (islas-grandes): the sandbar's grid is 112×92 (was 80×72).
	assert_eq(body.camera.limit_right, 112 * 16)
	assert_eq(body.camera.limit_bottom, 92 * 16)


func test_leaving_the_run_frees_the_island_and_pickups() -> void:
	var shell := _shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.back_to_title()
	assert_null(shell.island)
	assert_null(shell.session)
