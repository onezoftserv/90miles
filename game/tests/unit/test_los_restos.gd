extends GutTest
## los-restos (crossing "Salvage from a raft lost to the landing") with exactly 1 player, offline (no
## hosting, no port, no second peer), through the shell: a raft that came ashore but was worn to 0 by
## the landing leaves its tubes and half its wood and rope on the next island's site and its cajón's
## load on the land round it, and the notice row says so; a raft that beaches, a broken raft and a
## capture's restart leave nothing.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"
const KIT: Dictionary[StringName, int] = {&"inner_tube": 2, &"driftwood": 3, &"rope": 1}

var settings_path: String = UserTmp.path("test_los_restos_settings.cfg")
var told: int = 0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	told = 0


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	# Seed 0: the islands as drawn, so a paraje's pick-ups (a cloth, a driftwood) never add to the
	# stacks counted below.
	shell.seed_source = func() -> int: return 0
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.raft_salvaged.connect(func() -> void: told += 1)
	return shell


# The lone player's raft crossing ended at `integrity` of 100, having set out at `launched`.
func _result(integrity: float, launched: float, broken: bool = false) -> CrossingResult:
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = integrity
	result.launched = launched
	result.maximum = 100.0
	result.broken = broken
	result.riders[1] = {"health": 90.0, "energy": 60.0, "aboard": not broken, "dead": false}
	return result


func _stack(item_id: StringName, count: int, uses: int = 0, spoil: float = 0.0) -> InventorySlot:
	var slot := InventorySlot.new()
	slot.item_id = item_id
	slot.count = count
	slot.uses_left = uses
	slot.spoil_left_s = spoil
	return slot


# Lands the lone player on the coast cay the way the host's travel does.
func _land(shell: GameShell) -> void:
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(2)


func _site(shell: GameShell) -> BuildSite:
	return shell.session.get_node_or_null(^"RaftSite") as BuildSite


# Every pick-up of `item_id` lying in the session.
func _lying(shell: GameShell, item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion():
			found.append(item)
	return found


func test_the_salvage_is_the_rafts_tubes_and_half_its_wood_and_rope() -> void:
	var salvage: Dictionary[StringName, int] = CrossingTuning.standard().salvage
	assert_eq(salvage, KIT)
	var raft := GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	for id: StringName in salvage:
		assert_true(GameState.content.get_entry(&"items", id) is ItemData, "%s is an item" % id)
		assert_true(raft.inputs.has(id), "%s goes into the raft" % id)
		assert_lt(salvage[id], raft.inputs[id] + 1, "never more %s than the raft takes" % id)
	assert_lt(salvage[&"driftwood"], raft.inputs[&"driftwood"], "the rebuild still asks for wood")
	assert_lt(salvage[&"rope"], raft.inputs[&"rope"], "and rope")


func test_a_raft_worn_to_0_by_the_landing_leaves_its_salvage_on_the_site() -> void:
	var shell := _shell()
	# Set out at 50 (not whole), ended at 20: the sandbar's wear of 30 takes it to 0.
	shell.travel._results = [_result(20.0, 50.0)] as Array[CrossingResult]
	assert_eq(shell.travel.arrival_integrity(), 0.0, "worn through")
	assert_eq(shell.travel.salvage_kit(), KIT)
	await _land(shell)
	assert_eq(shell.island.layout.id, COAST)
	assert_null(shell.session.get_node_or_null(^"Raft"), "no raft is beached")
	var site := _site(shell)
	assert_not_null(site, "the site is there to build on")
	if site == null:
		return
	assert_eq(site.deposited, KIT, "with the tubes and half the wood and rope already in")
	assert_eq(site.missing_items(), {&"driftwood": 3, &"rope": 2} as Dictionary[StringName, int], "the rest to find")
	assert_eq(site.progress(), 0.0, "the work is still to do")
	assert_eq(told, 1, "told once")
	var line: String = HudText.load_default().line(&"raft_salvaged", "es")
	assert_eq(line, "La balsa se desarmó al llegar. Lo que quedó 'tá ahí pa' armarla otra vez.")
	assert_eq(shell.hud.notice.shown_text(), line, "on the notice row")


func test_the_cajon_load_comes_ashore_round_the_site() -> void:
	var shell := _shell()
	var bundle := _stack(Jaba.tuning().bundle_item_id, 1)
	bundle.bundle = [_stack(&"coco", 2, 1)] as Array[InventorySlot]
	shell.travel.stow_cargo(&"raft", [_stack(&"fish_raw", 1, 0, 300.0), _stack(&"knife", 1, 25), bundle] as Array[InventorySlot])
	shell.travel._results = [_result(20.0, 50.0)] as Array[CrossingResult]
	await _land(shell)
	var island := shell.island
	var walk: Dictionary[Vector2i, int] = island.built.walk_distances_from(island.built.raft_site)
	var cells: Dictionary[Vector2i, bool] = {}
	var laid: Array[WorldItem] = []
	for id: StringName in [&"fish_raw", &"knife", &"coco", Jaba.tuning().leaves_item_id]:
		var lying := _lying(shell, id)
		assert_eq(lying.size(), 1, "one %s stack" % id)
		laid.append_array(lying)
	assert_eq(_lying(shell, Jaba.tuning().bundle_item_id), [] as Array[WorldItem], "the bundle came out opened")
	for item: WorldItem in laid:
		var cell := Vector2i((item.position / IslandLayout.TILE).floor())
		assert_true(walk.has(cell), "%s lies where the player walks" % item.item_id)
		assert_true(IslandLayout.LAND.has(island.built.terrain.terrain_at(cell)), "on land")
		assert_lte(walk.get(cell, 99), 3, "next to the site")
		cells[cell] = true
	assert_eq(cells.size(), laid.size(), "one stack to a cell")
	assert_eq(_lying(shell, &"coco")[0].count, 2)
	# Taken, each stack is what it was: the fish's freshness, the knife's uses.
	var body := shell.session.body(1)
	for item: WorldItem in laid:
		item.interactable.interacted.emit(body)
	var fish: int = -1
	var knife: int = -1
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == &"fish_raw":
			fish = i
		elif body.inventory.slots[i].item_id == &"knife":
			knife = i
	assert_gt(fish, -1, "the fish was taken")
	assert_gt(knife, -1, "the knife was taken")
	if fish < 0 or knife < 0:
		return
	assert_almost_eq(body.inventory.slots[fish].spoil_left_s, 300.0, 0.001, "the fish as fresh as it was")
	assert_eq(body.inventory.slots[knife].uses_left, 25, "the knife as worn as it was")
	assert_eq(body.inventory.count_id(&"coco"), 2)


func test_a_raft_that_beaches_leaves_no_salvage() -> void:
	var shell := _shell()
	shell.travel.stow_cargo(&"raft", [_stack(&"coco", 3, 1)] as Array[InventorySlot])
	shell.travel._results = [_result(70.0, 100.0)] as Array[CrossingResult]
	assert_eq(shell.travel.salvage_kit(), {} as Dictionary[StringName, int])
	await _land(shell)
	var raft := shell.session.get_node_or_null(^"Raft") as Raft
	assert_not_null(raft, "the raft is beached")
	if raft != null:
		assert_eq(raft.integrity, 40.0)
	assert_null(_site(shell), "the raft stands on its site")
	assert_eq(_lying(shell, &"coco").filter(func(item: WorldItem) -> bool: return item.count == 3), [], "the cocos stay in its cajón")
	assert_eq(told, 0)


func test_a_broken_raft_leaves_nothing() -> void:
	var shell := _shell()
	shell.travel.stow_cargo(&"raft", [_stack(&"knife", 1, 25)] as Array[InventorySlot])
	var knives: int = _lying(shell, &"knife").size()
	shell.travel._results = [_result(20.0, 50.0, true)] as Array[CrossingResult]
	assert_eq(shell.travel.salvage_kit(), {} as Dictionary[StringName, int], "the sea took it, not the landing")
	await _land(shell)
	var site := _site(shell)
	assert_not_null(site)
	if site != null:
		assert_eq(site.deposited, {} as Dictionary[StringName, int], "an empty site")
	assert_eq(_lying(shell, &"knife").filter(func(item: WorldItem) -> bool: return item.uses_left == 25), [], "the cajón went down with it")
	assert_lte(_lying(shell, &"knife").size(), knives + 1, "only the island's own knife, if it has one")
	assert_eq(told, 0)


func test_a_captures_restart_salvages_nothing() -> void:
	var shell := _shell()
	shell.travel._results = [_result(20.0, 50.0)] as Array[CrossingResult]
	shell.travel.restart()
	await wait_process_frames(2)
	var site := _site(shell)
	assert_not_null(site)
	if site != null:
		assert_eq(site.deposited, {} as Dictionary[StringName, int], "a restart beaches nothing and salvages nothing")
	assert_eq(told, 0)


func test_a_site_takes_no_more_than_it_asks() -> void:
	var shell := _shell()
	var site := _site(shell)
	assert_not_null(site)
	if site == null:
		return
	site.deposited[&"driftwood"] = 4
	var added: int = site.put_in({&"inner_tube": 9, &"driftwood": 1, &"flare": 2} as Dictionary[StringName, int])
	assert_eq(site.deposited[&"inner_tube"], 2, "the raft takes 2 tubes")
	assert_eq(site.deposited[&"driftwood"], 4, "raised to, never lowered")
	assert_false(site.deposited.has(&"flare"), "nothing the raft does not take")
	assert_eq(added, 2)


func test_the_cells_are_land_next_to_the_site() -> void:
	var shell := _shell()
	var island := shell.island
	var cells: Array[Vector2i] = island.salvage_cells(6)
	assert_eq(cells.size(), 6)
	var walk: Dictionary[Vector2i, int] = island.built.walk_distances_from(island.built.raft_site)
	var last: int = 1
	for cell: Vector2i in cells:
		assert_true(IslandLayout.LAND.has(island.built.terrain.terrain_at(cell)), "%s is land" % cell)
		assert_gte(walk.get(cell, 0), last, "nearest first")
		last = walk.get(cell, 0)
		assert_ne(cell, island.built.raft_site, "never the site's own cell")
	assert_eq(island.salvage_cells(0), [] as Array[Vector2i])


# mientras-duerme: what one landing leaves is that landing's own.
func test_the_salvage_of_one_landing_is_not_laid_again_on_the_next() -> void:
	var shell := _shell()
	shell.travel._results = [_result(20.0, 50.0)] as Array[CrossingResult]
	await _land(shell)
	assert_eq(_site(shell).deposited, KIT)
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(_site(shell).deposited, {} as Dictionary[StringName, int], "the sandbar's site is bare")
	assert_eq(told, 1, "and nobody is told of a raft again")


func test_a_raft_beaches_once() -> void:
	var shell := _shell()
	shell.travel._results = [_result(90.0, 100.0)] as Array[CrossingResult]
	await _land(shell)
	assert_not_null(shell.session.get_node_or_null(^"Raft"))
	assert_eq(shell.travel.landed_results.size(), 1, "the crossing that brought them")
	assert_eq(shell.travel.arrival_integrity(), 0.0, "and it brings no raft to the island after")
	var old: SandbarIsland = shell.island
	shell.travel.restart()
	await wait_process_frames(3)
	assert_false(is_instance_valid(old), "the island left behind is gone")
	assert_eq(shell.travel.landed_results.size(), 0)
	assert_null(shell.session.get_node_or_null(^"Raft"))


func test_only_a_raft_comes_in_pieces() -> void:
	for route_id: StringName in [&"raft", &"tabla"]:
		var shell := _shell()
		var result := _result(0.0, 100.0, true)
		result.route_id = route_id
		shell.travel._results = [result] as Array[CrossingResult]
		await _land(shell)
		assert_eq(shell.travel.came_in_pieces, route_id == &"raft", String(route_id))
		shell.queue_free()
		await wait_process_frames(2)
