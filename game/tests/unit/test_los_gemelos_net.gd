extends GutTest
## los-gemelos over the network (island-generation "The twin bars", "A duo starts on different bars"):
## real shells for a host and a client over ENet on localhost (ShellHarness), on a run seed whose
## island 1 draws the twin bars, nothing pinned: each peer draws the twin bars for itself from the run
## seed. Both start on the same twin bars (the same variant and text hash), the host on the north bar
## and the client on the south bar, 20-30 tiles apart, each seeing the other where the host has them;
## the client's player crosses to the north bar's hut and takes the knife there with its own press, the
## host taking it off the ground for both. The 1-player cases are in test_los_gemelos_solo.gd.

const SYNC_S: float = 6.0
const START_S: float = 30.0
const PRESS_FRAMES: int = 6
const SANDBAR: StringName = &"sandbar"
const TWINS: StringName = &"gemelos"
## The journey index of a run's first island (1-based, as IslandHistory counts): the draw's dice.
const INDEX: int = 1
## The channel's rows at the ford: north of them is the north bar, south of them the south bar.
const FORD: Rect2i = Rect2i(73, 31, 5, 2)
const KNIFE: StringName = &"knife"

var shells: ShellHarness
## The first run seed whose island 1 draws the twin bars.
var twins_seed: int = 0


func before_all() -> void:
	# The pre-run hook holds every test on the crescent; this script reads the natural draw.
	ChainVariants.unpin_all()
	var sandbar := GameState.content.get_entry(&"islands", SANDBAR) as IslandLayoutData
	for value: int in range(1, 41):
		var drawn := ChainVariants.pick_layout(sandbar, INDEX, value)
		if drawn != null and drawn.id == TWINS:
			twins_seed = value
			break


func before_each() -> void:
	ChainVariants.unpin_all()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_the_bars(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == SANDBAR \
		and is_instance_valid(shell.island) and ChainVariants.variant_id(shell.island.layout) == TWINS


# Yuni hosting and Papo, both started on the twin bars. [] on a timeout.
func _pair_on_the_bars() -> Array[GameShell]:
	assert_gt(twins_seed, 0, "some run seed draws the twin bars")
	var host := shells.add_host("Yuni", func() -> int: return twins_seed)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	var started := func() -> bool: return _on_the_bars(host) and _on_the_bars(papo) and papo.session.body(shells.peer_id(papo)) != null and not _lying(papo, KNIFE).is_empty()
	assert_true(await shells.wait(started, START_S), "both on the twin bars")
	if not started.call():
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


func test_both_peers_start_on_the_same_twin_bars_one_on_each_bar() -> void:
	var pair := await _pair_on_the_bars()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	for shell: GameShell in pair:
		assert_eq(shell.island.layout.id, SANDBAR, "the sandbar's place")
		assert_eq(shell.island.layout.get_display_name("es"), "Los bancos gemelos")
	assert_ne(IslandSource.hash_of(host.island.layout), "", "dressed twin bars")
	assert_eq(IslandSource.hash_of(papo.island.layout), IslandSource.hash_of(host.island.layout), "the same island on both")
	assert_eq(papo.island.built.shelter_cells, host.island.built.shelter_cells, "the same hut")
	var host_peer: int = shells.peer_id(host)
	var papo_peer: int = shells.peer_id(papo)
	var yuni := host.session.body(host_peer)
	var papo_on_host := host.session.body(papo_peer)
	assert_lt(yuni.cell().y, FORD.position.y, "the host starts on the north bar: %s" % yuni.cell())
	assert_gt(papo_on_host.cell().y, FORD.end.y, "Papo starts on the south bar: %s" % papo_on_host.cell())
	var apart: float = yuni.global_position.distance_to(papo_on_host.global_position) / IslandLayout.TILE
	assert_between(apart, 20.0, 30.0, "20-30 tiles apart, as a scattered landing")
	# Each sees the other where the host has them.
	var seen := func() -> bool:
		var yuni_on_papo := papo.session.body(host_peer)
		var mine := papo.session.body(papo_peer)
		return yuni_on_papo != null and mine != null and yuni_on_papo.global_position.distance_to(yuni.global_position) < 2.0 and mine.global_position.distance_to(papo_on_host.global_position) < 2.0
	assert_true(await shells.wait(seen, SYNC_S), "both bodies stand on Papo's screen where they stand on the host's")


func test_the_clients_take_across_the_channel_goes_through_the_host() -> void:
	var pair := await _pair_on_the_bars()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var on_host := host.session.body(papo_peer)
	var mine := papo.session.body(papo_peer)
	_clear(on_host)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(KNIFE) == 0, SYNC_S))
	var knives: Array[WorldItem] = _lying(host, KNIFE)
	assert_eq(knives.size(), 1, "the hut's knife")
	if knives.is_empty():
		return
	var cell: Vector2i = _cell_of(knives[0])
	assert_lt(cell.y, FORD.position.y, "in the hut on the north bar, across the channel from Papo")
	# Papo has crossed to the hut: the host's body for Papo and Papo's own stand at the knife.
	on_host.global_position = knives[0].global_position
	mine.global_position = knives[0].global_position
	await _press(mine)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(KNIFE) == 1, SYNC_S), "the knife in Papo's own bags")
	assert_eq(on_host.inventory.count_id(KNIFE), 1, "the host holds it as Papo's")
	var gone := func() -> bool:
		for item: WorldItem in _lying(papo, KNIFE):
			if _cell_of(item) == cell:
				return false
		return true
	assert_true(await shells.wait(gone, SYNC_S), "gone from the hut on Papo's screen")
	assert_true(_lying(host, KNIFE).is_empty(), "and from the host's ground")
