extends GutTest
## lo-que-iba-en-la-balsa with exactly 1 player, offline or hosting alone, through the game shell: what
## came apart with a raft is all there again on going on with a kept run, once and only once.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const Ciclon := preload("res://tests/unit/test_el_ciclon_solo.gd")
const RAFT: StringName = &"raft"
## What a jaba and a cooler in the cajón hold, and what opening them leaves (the cloth, the cooler).
const TIED_UP: Array[StringName] = [&"machete", &"fish_raw", &"cancionero", &"cloth", &"nevera"]

var _shell: GameShell
var _path: String


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_lo_que_iba_en_la_balsa.cfg")
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	_shell.port = 0
	_shell.seed_source = func() -> int: return 7
	add_child_autofree(_shell)


func after_each() -> void:
	_shell._end_run()
	get_tree().paused = false
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	_forget()
	RunSave.enabled = false


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	PartySave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func _body() -> PlayerBody:
	return _shell.session.body(1)


# Carried or lying.
func _about(id: StringName) -> int:
	var found: int = _body().inventory.count_id(id)
	for node: Node in _shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == id:
			found += item.count
	return found


func _counts(ids: Array[StringName]) -> Dictionary:
	var out: Dictionary = {}
	for id: StringName in ids:
		out[id] = _about(id)
	return out


func _keeper() -> RunSaveKeeper:
	return RunSaveKeeper.of(_shell.session)


# As the game closed with no warning and opened again, going on with the run.
func _close_and_go_on(group: bool = false) -> void:
	assert_true(_keeper().save(not group))
	_keeper()._done = true
	_shell.back_to_title()
	await wait_process_frames(2)
	if group:
		assert_true(_shell.go_on_group())
		_shell._begin_party_run()
	else:
		assert_true(_shell.go_on_solo())
	await wait_process_frames(3)


func _result(launched: float, integrity: float) -> CrossingResult:
	var result := CrossingResult.new()
	result.route_id = RAFT
	result.launched = launched
	result.maximum = 100.0
	result.integrity = integrity
	return result


func _sail(result: CrossingResult) -> void:
	_shell.travel._results.append(result)
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)


func _stack(id: StringName, count: int = 1, inside: Array[InventorySlot] = []) -> InventorySlot:
	var slot := InventorySlot.new()
	slot.item_id = id
	slot.count = count
	slot.bundle = inside
	return slot


func _bundles() -> Array[InventorySlot]:
	return [
		_stack(&"jaba_amarrada", 1, [_stack(&"machete"), _stack(&"fish_raw", 3)] as Array[InventorySlot]),
		_stack(&"nevera_cerrada", 1, [_stack(&"cancionero")] as Array[InventorySlot]),
	] as Array[InventorySlot]


func _host() -> void:
	_shell.settings.name_asked = true
	_shell.settings.save()
	_shell.show_title()
	_shell.start_host()
	assert_true(_shell.session.begin_run())


# The landing wears the raft to nothing: its bundles lie opened round the site.
func _salvage(group: bool) -> void:
	if group:
		_host()
	else:
		_shell.start_solo()
	await wait_process_frames(2)
	_shell.travel.stow_cargo(RAFT, _bundles())
	await _sail(_result(50.0, 20.0))
	var landed: Dictionary = _counts(TIED_UP)
	for id: StringName in TIED_UP:
		assert_gt(landed[id], 0, "%s came ashore" % id)
	for again: int in 2:
		await _close_and_go_on(group)
		for id: StringName in TIED_UP:
			assert_eq(_about(id), landed[id], "%s, time %d" % [id, again])


# 1
func test_the_bundles_of_a_raft_the_landing_took_apart_are_there_on_going_on() -> void:
	await _salvage(false)


# 1
func test_and_for_a_host_going_on_with_the_party() -> void:
	await _salvage(true)


# 1: the raft stays whole, and the player opens a bundle out of a full cajón by hand.
func test_a_bundle_opened_out_of_a_full_cajon_is_not_lost() -> void:
	_shell.start_solo()
	var cargo: Array[InventorySlot] = [_bundles()[0]]
	for id: StringName in [&"rope", &"coconut", &"driftwood"]:
		cargo.append(_stack(id))
	_shell.travel.stow_cargo(RAFT, cargo)
	var result := _result(100.0, 100.0)
	result.fittings.append(&"raft_cajon")
	await _sail(result)
	var raft := _shell.session.get_node(NodePath(IslandTravel.RAFT_NAME)) as Raft
	var bag: Inventory = _body().inventory
	for index: int in raft.locker.contents.slots.size():
		var slot: InventorySlot = raft.locker.contents.slots[index]
		if slot.item_id == &"jaba_amarrada":
			assert_true(bag.add_bundle(slot.item_id, slot.bundle))
			slot.clear()
	var at: int = bag.slots.find_custom(func(slot: InventorySlot) -> bool: return slot.item_id == &"jaba_amarrada")
	assert_gt(Jaba.open(bag, at), 0)
	var ids: Array[StringName] = [&"machete", &"fish_raw", &"cloth", &"rope", &"coconut", &"driftwood"]
	var opened: Dictionary = _everywhere(ids)
	for again: int in 2:
		await _close_and_go_on()
		for id: StringName in ids:
			assert_eq(_everywhere(ids)[id], opened[id], "%s, time %d" % [id, again])


# Carried, lying or in the cajón.
func _everywhere(ids: Array[StringName]) -> Dictionary:
	var out: Dictionary = _counts(ids)
	var raft := _shell.session.get_node_or_null(NodePath(IslandTravel.RAFT_NAME)) as Raft
	if raft != null and raft.locker != null:
		for id: StringName in ids:
			out[id] += raft.locker.contents.count_id(id)
	return out


# The party comes ashore on the storm key on its raft with one rope aboard, and the storm smashes it.
func _smashed(group: bool, ropes_used: int) -> void:
	Journey.use(Ciclon.storm_journey())
	ChainVariants.pin(Ciclon.CHAIN, &"")
	_shell.seed_source = func() -> int: return Ciclon.RUN_SEED
	if group:
		_host()
	else:
		_shell.start_solo()
	_shell.island.with_creatures = false
	await wait_process_frames(2)
	_body().inventory.add(&"rope", 1)
	_shell.travel._results.append(_result(100.0, 100.0))
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)
	_body().inventory.remove_id(&"rope", ropes_used)
	WeatherManager.sky.weather.start_weather(HurricaneKeeper.of(_shell.session).weather.id)
	await wait_process_frames(2)
	assert_null(_shell.session.get_node_or_null(NodePath(IslandTravel.RAFT_NAME)), "the storm smashed it")


# 2
func _leftovers_lie_again(group: bool, ropes_used: int) -> void:
	await _smashed(group, ropes_used)
	var ids: Array[StringName] = [&"driftwood", &"rope"]
	var whole: Dictionary = _counts(ids)
	var carried: int = _body().inventory.count_id(&"rope")
	for again: int in 2:
		await _close_and_go_on(group)
		for id: StringName in ids:
			assert_eq(_about(id), whole[id], "%s, time %d" % [id, again])
		assert_eq(_body().inventory.count_id(&"rope"), carried, "the bag, time %d" % again)


func test_what_the_smash_leaves_lies_there_again() -> void:
	await _leftovers_lie_again(false, 0)


func test_what_the_smash_leaves_brings_back_nothing_used_up() -> void:
	await _leftovers_lie_again(false, 1)


func test_and_so_for_a_host_going_on_with_the_party() -> void:
	await _leftovers_lie_again(true, 1)


func test_a_run_kept_before_loads() -> void:
	_shell.start_solo()
	await _sail(_result(100.0, 100.0))
	assert_true(_keeper().save())
	_keeper()._done = true
	_shell.back_to_title()
	var save := _shell.run_save()
	var kept: Dictionary = save.read()
	(kept["now"] as Dictionary).erase("leftovers")
	assert_true(save.write(kept["arrival"], kept["now"], false))
	await wait_process_frames(2)
	assert_true(_shell.go_on_solo())
	assert_eq(_shell.travel.history.current_index(), 2)
	await wait_process_frames(4)


# 1: the raft landed whole and the hurricane smashed it after.
func test_the_bundles_of_a_raft_lost_since_the_landing_are_there_on_going_on() -> void:
	Journey.use(Ciclon.storm_journey())
	ChainVariants.pin(Ciclon.CHAIN, &"")
	_shell.seed_source = func() -> int: return Ciclon.RUN_SEED
	_shell.start_solo()
	_shell.island.with_creatures = false
	_shell.travel.stow_cargo(RAFT, _bundles())
	var result := _result(100.0, 100.0)
	result.fittings.append(&"raft_cajon")
	await _sail(result)
	WeatherManager.sky.weather.start_weather(HurricaneKeeper.of(_shell.session).weather.id)
	await wait_process_frames(2)
	var landed: Dictionary = _counts(TIED_UP)
	for again: int in 2:
		await _close_and_go_on()
		assert_false(_shell.travel.came_in_pieces, "lo-que-acaba-de-pasar: she landed whole, and nobody says otherwise")
		for id: StringName in TIED_UP:
			assert_gt(landed[id], 0, "%s was there" % id)
			assert_eq(_about(id), landed[id], "%s, time %d" % [id, again])


## se-la-lleva-el-viento: one player, offline, who holds the launch as the hurricane comes in: she breaks in their hands.
func test_solo_the_hurricane_takes_her_while_the_launch_is_held() -> void:
	Journey.use(Ciclon.storm_journey())
	ChainVariants.pin(Ciclon.CHAIN, &"")
	_shell.seed_source = func() -> int: return Ciclon.RUN_SEED
	_shell.start_solo()
	_shell.island.with_creatures = false
	await _sail(_result(100.0, 100.0))
	var raft := _shell.session.get_node(^"Raft") as Raft
	var body := _body()
	body.interaction_hold.update(true, Raft.LAUNCH_HOLD_S - 0.01, body, raft.interactable)
	assert_eq(body.interaction_hold.target, raft.interactable)
	WeatherManager.sky.weather.start_weather(HurricaneKeeper.of(_shell.session).weather.id)
	assert_false(raft.is_inside_tree(), "the staging is right: she was not tied up")
	assert_false(body.interaction_hold.update(true, 0.02, body, null))
	assert_null(_shell.session.get_node_or_null(^"Crossing"), "nobody sails on what is no longer there")
	await wait_process_frames(2)
