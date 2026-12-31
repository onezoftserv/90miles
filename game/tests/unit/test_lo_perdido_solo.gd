extends GutTest
## lo-perdido (core-services "Going on undoes nothing") with exactly 1 player, offline: what an island cost stays paid
## however the run is left, and a file that is no run is no run. Each test here holds a rule that could be broken in the
## code with every other test green (found by breaking them on purpose, 2026-12-28).

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PAPO: StringName = &"papo"

var _shell: GameShell
var _path: String


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_lo_perdido_solo.cfg")
	_forget()
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	_shell.port = 0
	_shell.seed_source = func() -> int: return 7
	add_child_autofree(_shell)


func after_each() -> void:
	_shell._end_run()
	NetManager.leave()
	RunSave._writer = ""
	_forget()
	RunSave.enabled = false


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	PartySave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func _keeper() -> RunSaveKeeper:
	return RunSaveKeeper.of(_shell.session)


func _companions() -> CompanionKeeper:
	return NpcKeeper.of(_shell.session).companions


func _bag() -> Inventory:
	return _shell.session.body(1).inventory


# As the game closed with no warning and opened again.
func _close_and_go_on() -> void:
	assert_true(_keeper().save())
	_keeper()._done = true
	_shell.back_to_title()
	await wait_process_frames(2)
	assert_true(_shell.go_on_solo())
	await wait_process_frames(4)


func _to_the_next_island() -> void:
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(4)


func _stack(id: StringName, count: int) -> InventorySlot:
	var slot := InventorySlot.new()
	slot.item_id = id
	slot.count = count
	return slot


# One who lives and one who died, of the two who landed together.
func test_a_companion_that_died_here_stays_dead() -> void:
	_shell.start_solo()
	assert_eq(_shell.session.peer_ids().size(), 1, "exactly one player")
	_companions()._join(PAPO, _shell.session.body(1).global_position)
	var alive: StringName = StringName(CompanionKeeper.ALIVE_FLAG % PAPO)
	_companions().members[PAPO].where = CompanionKeeper.Where.ABOARD
	_companions().members[PAPO].riders.assign([1])
	await _to_the_next_island()
	assert_eq(_companions().members[PAPO].where, CompanionKeeper.Where.ISLAND, "he landed")
	await _close_and_go_on()
	assert_true(_companions()._alive(_companions().members[PAPO]))
	assert_true(_shell.session.run_record.has_flag(alive), "he lives, and is there on going on")
	_companions().members[PAPO].state.health = 0.0
	_companions().members[PAPO].state.alive = false
	_companions()._died(_companions().members[PAPO])
	await _close_and_go_on()
	assert_eq(_companions().members[PAPO].fate, EndingRoleData.NpcEndState.DIED)
	assert_false(_companions()._alive(_companions().members[PAPO]))
	assert_null(_companions().body_of(PAPO), "nobody stands there in his place")
	assert_false(_shell.session.run_record.has_flag(alive))


func test_a_recipe_lent_is_lent_for_the_uses_that_are_left() -> void:
	var before: Dictionary = {RunSnapshot.METERS: RunSnapshot.fields_out(SurvivalMeters.new(), []), RunSnapshot.PLAYER: {},
			RunSnapshot.OFICIO: {&"_lent": {&"used": 3, &"spent": 2, &"whole": 1}}}
	for meter: StringName in RunSave.GOOD_METERS + [&"energy"] as Array[StringName]:
		before[RunSnapshot.METERS][meter] = 50.0
	var now: Dictionary = {"meters": (before[RunSnapshot.METERS] as Dictionary).duplicate(), "timed": [], "falls": 0,
			"lent": {&"used": 1, &"whole": 4}}
	RunSave._own_worst(before, now)
	assert_eq(before[RunSnapshot.OFICIO][&"_lent"], {&"used": 1, &"spent": 0, &"whole": 1})


# The work that comes back to whoever goes on is not for one who closes the game to be saved.
func test_whoever_lay_dying_gets_no_work_back() -> void:
	for fallen: StringName in [&"", &"downed", &"last_stand"] as Array[StringName]:
		var before: Dictionary = {RunSnapshot.METERS: {}, RunSnapshot.PLAYER: {}}
		for meter: StringName in RunSave.GOOD_METERS + RunSave.WORK_METERS + [&"energy"] as Array[StringName]:
			before[RunSnapshot.METERS][meter] = 100.0
		var now: Dictionary = {"meters": (before[RunSnapshot.METERS] as Dictionary).duplicate(), "timed": [], "falls": 0, "lent": {}}
		for meter: StringName in RunSave.WORK_METERS:
			now["meters"][meter] = 0.0
		if not fallen.is_empty():
			now["meters"][fallen] = true
		RunSave._own_worst(before, now)
		for meter: StringName in RunSave.WORK_METERS:
			assert_eq(before[RunSnapshot.METERS][meter] > 0.0, fallen.is_empty(), "%s, %s" % [meter, fallen])


# Against the hurricane: a raft that nobody had tied is not found tied, and one that was tied is.
func test_a_raft_nobody_tied_is_not_tied_on_going_on() -> void:
	_shell.start_solo()
	await _to_the_next_island()
	var raft := _shell.session.get_node_or_null(NodePath(IslandTravel.RAFT_NAME)) as Raft
	if raft == null:
		raft = SandbarIsland.RAFT_SCENE.instantiate() as Raft
		raft.name = IslandTravel.RAFT_NAME
		_shell.session.add_child(raft)
	_keeper()._storm_care_back({"raft_tied": false})
	assert_false(raft.tied)
	_keeper()._storm_care_back({"raft_tied": true})
	assert_true(raft.tied)


# The pot was given away or lost, and what had crossed in it is still about: raw in the bag, not in a pot that is not there.
func test_a_stew_whose_pot_is_gone_is_no_stew() -> void:
	var pot: StringName = CalderoTable.standard().pot_item_id
	var stove: Dictionary = {"mounted": true, "ids": [&"fish_raw"], "fresh": [100.0], "dish": &"", "portions": 0}
	var left: Dictionary = {&"fish_raw": {"count": 1, "uses": 0, "spoil": 100.0}}
	RunSave._stove_still_there(stove, left)
	assert_false(stove["mounted"])
	assert_eq(stove["ids"], [] as Array[StringName])
	assert_eq(left[&"fish_raw"]["count"], 1, "it is still to be shared out")
	stove = {"mounted": true, "ids": [&"fish_raw"], "fresh": [100.0], "dish": &"", "portions": 0}
	left[pot] = {"count": 1, "uses": 0, "spoil": 0.0}
	RunSave._stove_still_there(stove, left)
	assert_true(stove["mounted"])
	assert_eq(stove["ids"], [&"fish_raw"] as Array[StringName])
	assert_eq(left[pot]["count"], 0, "one pot is one pot")


# Two of the three things in the pot were taken out and eaten, or two of its three portions.
func test_of_a_stew_what_is_left_is_left_as_it_was() -> void:
	var pot: StringName = CalderoTable.standard().pot_item_id
	var ids: Array[StringName] = [&"crab_raw", &"fish_raw", &"crab_raw"]
	var stove: Dictionary = {"mounted": true, "ids": ids, "fresh": [10.0, 20.0, 30.0], "dish": &"sancocho", "portions": 3}
	var left: Dictionary = {pot: {"count": 1}, &"fish_raw": {"count": 1}, &"sancocho": {"count": 1}}
	RunSave._stove_still_there(stove, left)
	assert_eq(stove["ids"], [&"fish_raw"] as Array[StringName])
	assert_eq(stove["fresh"], [20.0] as Array[float], "as fresh as that one was")
	assert_eq(stove["portions"], 1)
	left[&"sancocho"]["count"] = 5
	RunSave._stove_still_there(stove, left.merged({pot: {"count": 1}}, true))
	assert_eq(stove["portions"], 1, "never more than crossed")


# The belt lies in the middle of the bag and what is in its pockets comes after: each stack goes back to its place.
func test_a_worn_belt_makes_room_for_its_own_pockets() -> void:
	_shell.start_solo()
	var bag := _bag()
	var base: int = bag.base_slots()
	for slot: InventorySlot in bag.slots:
		slot.clear()
	bag.slots[4] = _stack(&"military_belt", 1)
	assert_true(bag.wear(4))
	assert_gt(bag.slots.size(), base)
	bag.slots[base] = _stack(&"rope", 1)
	bag.slots[base + 1] = _stack(&"coco", 1)
	await _to_the_next_island()
	var before: Array = _bag().to_net()
	assert_eq(_bag().slots[base + 1].item_id, &"coco")
	await _close_and_go_on()
	assert_eq(_bag().to_net(), before)


# What lies in a pit or on an open jaba is still the player's; what is cooked there is not the raw thing it was.
func test_what_is_buried_or_on_an_open_jaba_comes_back() -> void:
	_shell.start_solo()
	_bag().add(&"rope", 2)
	_bag().add(&"coco", 2)
	_bag().add(&"fish_raw", 2)
	await _to_the_next_island()
	var had: Dictionary[StringName, int] = {}
	for id: StringName in [&"rope", &"coco", &"fish_raw"] as Array[StringName]:
		had[id] = _bag().count_id(id)
		assert_gt(had[id], 1, id)
		_bag().remove_id(id, had[id])
	var pit := Hueco.new()
	_shell.session.add_child(pit)
	pit.contents.slots[0] = _stack(&"rope", had[&"rope"])
	var jaba := JabaAbierta.new()
	_shell.session.add_child(jaba)
	jaba.contents = [_stack(&"coco", had[&"coco"])] as Array[InventorySlot]
	var rack := Tendedero.new()
	_shell.session.add_child(rack)
	rack.item_id = &"fish_raw"
	rack.count = had[&"fish_raw"]
	rack.dried = true
	await _close_and_go_on()
	assert_eq(_bag().count_id(&"rope"), had[&"rope"])
	assert_eq(_bag().count_id(&"coco"), had[&"coco"])
	assert_eq(_bag().count_id(&"fish_raw"), 0, "it was dried, and that is another thing")


func test_the_inspector_remembers_the_day_he_was_paid_for() -> void:
	const HIM: StringName = &"inspector"
	_shell.start_solo()
	await _to_the_next_island()
	var kept: Dictionary = {}
	var book := NpcKeeper.of(_shell.session).inspectors.book_of(HIM)
	book.day = 3
	book.bribed = true
	book.called = true
	kept = RunSnapshot._talks_out(NpcKeeper.of(_shell.session))
	NpcKeeper.of(_shell.session).inspectors._books.clear()
	RunSnapshot._talks_in(NpcKeeper.of(_shell.session), kept)
	book = NpcKeeper.of(_shell.session).inspectors.book_of(HIM)
	assert_eq([book.day, book.bribed, book.called], [3, true, true])


func test_a_file_that_holds_no_run_is_no_run() -> void:
	var run: Dictionary = {"format": RunSave.FORMAT, "arrival": {}, "now": {}}
	var config := ConfigFile.new()
	config.set_value(RunSave.SECTION, "run", run)
	assert_true(RunSave._reads(config))
	for wrong: Dictionary in [{"format": RunSave.KIND_FORMAT + 1}, {"format": null}, {"arrival": null}, {"now": []}] as Array[Dictionary]:
		config.set_value(RunSave.SECTION, "run", run.merged(wrong, true))
		assert_false(RunSave._reads(config), str(wrong))
	config.set_value(RunSave.SECTION, "run", "a word")
	assert_false(RunSave._reads(config))


# The game that writes a file it cannot read back would lose the run without a word.
func test_a_run_that_could_not_be_written_is_not_left() -> void:
	_shell.start_solo()
	_keeper().file.path = _path + ".no_such_folder/run.cfg"
	assert_false(_keeper().leave())
	assert_false(_keeper()._done, "the run goes on, and is asked again")


# Left for later here and taken up in another window: giving up what is on this screen takes nothing of theirs.
func test_giving_up_a_run_left_for_later_spares_another_windows() -> void:
	_shell.start_solo()
	assert_true(_keeper().leave())
	var kept: Dictionary = _shell.run_save().read()
	RunSave._writer = "another copy"
	assert_true(_shell.run_save().write(kept["arrival"], kept["now"], true))
	RunSave._writer = "this copy"
	_keeper().over()
	assert_false(_shell.run_save().read().is_empty(), "it is the other window's now")
	RunSave._writer = "another copy"
	_keeper().over()
	assert_true(_shell.run_save().read().is_empty())


# The summary is up: its end is in the profile, and the file waits for that to be on the disk.
func test_a_run_that_has_ended_is_not_given_up_too() -> void:
	_shell.start_solo()
	assert_true(_keeper().save())
	_keeper().ended(Perfil.load_from(Perfil.path_beside(_path)))
	_keeper().over()
	assert_false(_shell.run_save().read().is_empty())


# --- one player who hosts, and nobody comes ---------------------------------------------------------

func _host_alone() -> void:
	_shell.settings.name_asked = true
	_shell.settings.save()
	_shell.start_host()
	assert_true(_shell.session.begin_run())
	assert_eq(_shell.session.peer_ids().size(), 1, "exactly one player")
	await _to_the_next_island()


# Hosted runs: as the game closed with no warning and opened again.
func _close_and_host_on() -> void:
	assert_true(_keeper().save())
	_keeper()._done = true
	_shell.back_to_title()
	await wait_process_frames(2)
	RunSave._writer = ""
	_shell.group_save().tuning.silent_after_s = 0.0
	assert_true(_shell.go_on_group())
	_shell._begin_party_run()
	await wait_process_frames(4)


func test_hosting_alone_a_capture_goes_on() -> void:
	await _host_alone()
	_shell.session.body(1).set_captive(true)
	assert_eq(_keeper().why_not(), RunSaveKeeper.CAUGHT)
	await _close_and_host_on()
	assert_true(CaptureScene.of(_shell.session).playing, "closing the game shakes off no patrol")


# What was in a jaba goes back into the bag it was opened from, with things picked up since in the way.
func test_hosting_alone_what_does_not_fit_the_bag_lies_at_the_feet() -> void:
	await _host_alone()
	for slot: InventorySlot in _bag().slots:
		slot.clear()
		slot.item_id = &"rope"
		slot.count = 1
	var row: Dictionary = (_keeper() as PartySaveKeeper)._arrival["players"].values()[0]
	row["bag"] = RunSnapshot.stacks_out(_bag().slots)
	row["bag"].append_array(RunSnapshot.stacks_out([_stack(&"machete", 1), _stack(&"caldero", 1)] as Array[InventorySlot]))
	_shell.session.spawn_pickup(&"machete", 1, _shell.session.body(1).position)
	_shell.session.spawn_pickup(&"caldero", 1, _shell.session.body(1).position)
	var ropes: int = _bag().count_id(&"rope") + _lying(&"rope")
	for again: int in 2:
		await _close_and_host_on()
		for id: StringName in [&"machete", &"caldero"] as Array[StringName]:
			assert_eq(_bag().count_id(id) + _lying(id), 1, "%s, time %d" % [id, again])
		assert_eq(_bag().count_id(&"rope") + _lying(&"rope"), ropes)


func _lying(id: StringName) -> int:
	var found: int = 0
	for node: Node in _shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == id:
			found += item.count
	return found
