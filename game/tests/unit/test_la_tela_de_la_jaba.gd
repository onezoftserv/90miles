extends GutTest
## la-tela-de-la-jaba with exactly 1 player, offline or hosting alone, through the game shell: a bundle
## brought in the bag and opened by hand leaves its cloth or cooler there on going on, once and only once.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RAFT: StringName = &"raft"
## What a jaba and a cooler hold, and what opening them leaves (the cloth, the cooler).
const IDS: Array[StringName] = [&"machete", &"fish_raw", &"cancionero", &"cloth", &"nevera"]

var _shell: GameShell
var _path: String
## What the island itself lays down of `IDS`: none of it is the player's.
var _islands: Dictionary = {}


func before_each() -> void:
	_islands = {}
	RunSave.enabled = true
	_path = UserTmp.path("test_la_tela_de_la_jaba.cfg")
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


# Carried, lying or in the cajón.
func _counts() -> Dictionary:
	var out: Dictionary = {}
	var raft := _shell.session.get_node_or_null(NodePath(IslandTravel.RAFT_NAME)) as Raft
	for id: StringName in IDS:
		var found: int = _body().inventory.count_id(id)
		for node: Node in _shell.session.pickups.get_children():
			var item := node as WorldItem
			if item != null and not item.is_queued_for_deletion() and item.item_id == id:
				found += item.count
		if raft != null and raft.locker != null:
			found += raft.locker.contents.count_id(id)
		out[id] = found - _islands.get(id, 0)
	return out


# As the game closed with no warning and opened again, going on with the run, twice over.
func _close_and_go_on_twice(group: bool, expected: Dictionary) -> void:
	for again: int in 2:
		var keeper := RunSaveKeeper.of(_shell.session)
		assert_true(keeper.save(not group))
		keeper._done = true
		_shell.back_to_title()
		await wait_process_frames(2)
		if group:
			assert_true(_shell.go_on_group())
			_shell._begin_party_run()
		else:
			assert_true(_shell.go_on_solo())
		await wait_process_frames(3)
		var found: Dictionary = _counts()
		for id: StringName in IDS:
			assert_eq(found[id], expected[id], "%s, time %d" % [id, again])


func _stack(id: StringName, count: int = 1, inside: Array[InventorySlot] = []) -> InventorySlot:
	var slot := InventorySlot.new()
	slot.item_id = id
	slot.count = count
	slot.bundle = inside
	return slot


func _jaba() -> InventorySlot:
	return _stack(&"jaba_amarrada", 1, [_stack(&"machete"), _stack(&"fish_raw", 3)] as Array[InventorySlot])


func _nevera() -> InventorySlot:
	return _stack(&"nevera_cerrada", 1, [_stack(&"cancionero")] as Array[InventorySlot])


func _open(id: StringName) -> void:
	var bag: Inventory = _body().inventory
	var at: int = bag.slots.find_custom(func(slot: InventorySlot) -> bool: return slot.item_id == id)
	assert_gt(Jaba.open(bag, at), 0, "%s opened" % id)


# Lands with `carried` tied up in the bag (and `stowed` in the raft's cajón) and opens the bag's by hand.
func _land_and_open(group: bool, carried: Array[InventorySlot], stowed: Array[InventorySlot] = []) -> void:
	if group:
		_shell.settings.name_asked = true
		_shell.settings.save()
		_shell.show_title()
		_shell.start_host()
		assert_true(_shell.session.begin_run())
	else:
		_shell.start_solo()
	await wait_process_frames(2)
	for bundle: InventorySlot in carried:
		assert_true(_body().inventory.add_bundle(bundle.item_id, bundle.bundle))
	var result := CrossingResult.new()
	result.route_id = RAFT
	result.launched = 100.0
	result.maximum = 100.0
	result.integrity = 100.0
	if not stowed.is_empty():
		_shell.travel.stow_cargo(RAFT, stowed)
		result.fittings.append(&"raft_cajon")
	_shell.travel._results.append(result)
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)
	_islands = _counts()
	for id: StringName in IDS:
		_islands[id] -= _body().inventory.count_id(id)
		if _shell.session.get_node_or_null(NodePath(IslandTravel.RAFT_NAME)) != null and not stowed.is_empty():
			var locker := (_shell.session.get_node(NodePath(IslandTravel.RAFT_NAME)) as Raft).locker
			_islands[id] -= locker.contents.count_id(id)
	for bundle: InventorySlot in carried:
		_open(bundle.item_id)


func _both() -> Array[InventorySlot]:
	return [_jaba(), _nevera()] as Array[InventorySlot]


# 1
func test_the_leavings_of_bundles_opened_from_the_bag_are_there_on_going_on() -> void:
	await _land_and_open(false, _both())
	var opened: Dictionary = _counts()
	assert_eq(opened[&"cloth"], 1)
	assert_eq(opened[&"nevera"], 1)
	await _close_and_go_on_twice(false, opened)


# 1
func test_and_for_a_host_going_on_with_the_party() -> void:
	await _land_and_open(true, _both())
	await _close_and_go_on_twice(true, _counts())


# 1
func test_a_cloth_used_up_does_not_come_back() -> void:
	await _land_and_open(false, _both())
	assert_true(_body().inventory.remove_id(&"cloth", 1))
	var used: Dictionary = _counts()
	assert_eq(used[&"cloth"], 0)
	await _close_and_go_on_twice(false, used)


# 1
func test_a_cloth_set_down_on_the_ground_comes_once() -> void:
	await _land_and_open(false, _both())
	assert_true(_body().inventory.remove_id(&"cloth", 1))
	_body().inventory.overflowed.emit(&"cloth", 1, -1, -1.0)
	await wait_process_frames(2)
	var down: Dictionary = _counts()
	assert_eq(_body().inventory.count_id(&"cloth"), 0)
	assert_eq(down[&"cloth"], 1, "it lies there")
	await _close_and_go_on_twice(false, down)


# 1: one jaba in the bag, another in the cajón, both opened; and the same with the cajón's left sealed.
func _bag_and_cajon(group: bool, open_cajon: bool) -> void:
	await _land_and_open(group, [_jaba()] as Array[InventorySlot], [_jaba()] as Array[InventorySlot])
	if open_cajon:
		var raft := _shell.session.get_node(NodePath(IslandTravel.RAFT_NAME)) as Raft
		var bag: Inventory = _body().inventory
		for slot: InventorySlot in raft.locker.contents.slots:
			if slot.item_id == &"jaba_amarrada":
				assert_true(bag.add_bundle(slot.item_id, slot.bundle))
				slot.clear()
		_open(&"jaba_amarrada")
	var opened: Dictionary = _counts()
	assert_eq(opened[&"cloth"], 2 if open_cajon else 1)
	await _close_and_go_on_twice(group, opened)


# 1
func test_a_bundle_in_the_bag_and_another_in_the_cajon() -> void:
	await _bag_and_cajon(false, true)


# 1
func test_and_a_host_with_a_bundle_in_each() -> void:
	await _bag_and_cajon(true, true)


# 1: PartySave alone, a guest who came back aboard with a jaba opened and a host with one still sealed.
func test_a_returning_guest_gets_their_cloth_back_and_nobody_twice() -> void:
	var sealed: Array[Dictionary] = RunSnapshot.stacks_out([_jaba()] as Array[InventorySlot])
	var meters: Dictionary = {&"energy": 1.0}
	for meter: StringName in RunSave.GOOD_METERS:
		meters[meter] = 1
	var rows: Dictionary = {}
	var later: Dictionary = {}
	for id: String in ["host", "guest"]:
		rows[id] = {"bag": sealed.duplicate(true), "state": {RunSnapshot.METERS: meters.duplicate(), RunSnapshot.PLAYER: {}},
				"captive": false, "dead": false, "cause": &"", "pinta": 0}
		later[id] = {"meters": meters, "timed": [], "falls": 0, "lent": {}, "own": {}, "captive": false, "dead": false}
	var about: Dictionary = {}
	for id: StringName in [&"jaba_amarrada", &"machete", &"fish_raw", &"cloth"]:
		about[id] = {"count": 1, "uses": 99, "spoil": 99.0}
	about[&"machete"]["count"] = 2
	about[&"fish_raw"]["count"] = 6
	later["host"]["own"] = {&"jaba_amarrada": about[&"jaba_amarrada"].duplicate()}
	later["guest"]["own"] = {&"cloth": about[&"cloth"].duplicate()}
	var kept: Dictionary = {"arrival": {"host": "host", "players": rows, "landing": {}, "state": {&"members": {},
			RunSnapshot.RECORD: {&"flags": {}}}}, "now": {"players": later, "items": about, "members": {}, "flags": {},
			"captive": false, "sky": {}, "played_s": 0.0, "stay_s": 0.0, "removed": [], "causes": {}}}
	var run: Dictionary = PartySave.new(Perfil.path_beside(_path)).worst(kept)
	assert_eq(_cloths(run["players"]["guest"]["bag"]), 1, "the guest's, opened")
	assert_eq(_cloths(run["players"]["host"]["bag"]), 0, "the host's is still sealed")


func _cloths(stacks: Array) -> int:
	var found: int = 0
	for stack: Dictionary in stacks:
		if stack[&"item_id"] == &"cloth":
			found += stack[&"count"]
	return found
