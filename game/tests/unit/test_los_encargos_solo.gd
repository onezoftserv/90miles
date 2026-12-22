extends GutTest
## los-encargos with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell. Yunior's errands lie only where he travels: never in a run where he does not join, the
## charger beside the first reef's flotsam line and the watch beside the next reef's empty raft once he
## joins on the coast cay, none once he is left behind, the charger again when a restart sends the
## party back. At his talk point: with no charger he chats; food in hand comes first; the charger
## carried is handed over (its prompt, its lines, the flag) once, and his chat says the phone charges;
## the watch carried is the lie (kept, no morale lost, his chat waits for his uncle), then held out it
## is the truth (taken, 15 morale). On a journey of four islands, his missed call home comes once on
## the last island, at the landing or as the charger is handed over there, and never before.

const YUNIOR: StringName = &"yunior"
const CHARGER: StringName = &"cargador_solar"
const WATCH: StringName = &"reloj_del_tio"
const PHONE_CALL: StringName = &"yunior_phone_call"

var rig: PeopleRig = PeopleRig.new(self, "test_los_encargos_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	Journey.use(null)
	rig.after()


# Islands sandbar, coast cay, reef, reef: island 4 is the last.
func _short_journey() -> void:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"coast_cay", &"reef_traps", &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 6, 20, 40])
	journey.act_starts = PackedInt32Array([1])
	Journey.use(journey)


# The first run seed whose own roll stands him on island 2.
func _seed() -> int:
	var npc := GameState.content.get_entry(&"npcs", YUNIOR) as NpcData
	for run_seed: int in range(1, 400):
		if CompanionLot.own_island(run_seed, npc) == 2:
			return run_seed
	return 0


# A solo run of that seed on the coast cay, where he stands.
func _on_his_cay() -> GameShell:
	var run_seed: int = _seed()
	assert_gt(run_seed, 0, "a seed whose roll stands him on island 2")
	var shell := rig.shell(run_seed)
	await rig.go_to(shell, 2)
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	return shell


# Talks him into the party with a cooked fish; returns his body. The hands are emptied after.
func _join(shell: GameShell) -> CompanionBody:
	var npc_keeper := NpcKeeper.of(shell.session)
	var standing := npc_keeper.body_of(YUNIOR)
	assert_not_null(standing, "he stands on the coast cay")
	if standing == null:
		return null
	var body := shell.session.body(1)
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	PeopleRig.empty_hands(body)
	PeopleRig.hold(body, &"fish_cooked")
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	npc_keeper.panel.close()
	await wait_process_frames(2)
	PeopleRig.empty_hands(body)
	body.held_slot = -1
	var joined := CompanionKeeper.of(shell.session).body_of(YUNIOR)
	assert_not_null(joined, "he joins")
	return joined


# He boards the raft with the lone player.
func _board(shell: GameShell) -> void:
	var keeper := CompanionKeeper.of(shell.session)
	var body := shell.session.body(1)
	var yunior := keeper.body_of(YUNIOR)
	if yunior != null:
		yunior.global_position = body.global_position + Vector2(8.0, 0.0)
	keeper.board(GameState.content.get_entry(&"routes", &"raft") as RouteData, body.global_position, [body] as Array[PlayerBody])
	assert_eq(keeper.members[YUNIOR].where, CompanionKeeper.Where.ABOARD, "he boards")


# The lone player's completed hold on his talk point; the lines he says.
func _use(shell: GameShell) -> Array[StringName]:
	var npc_keeper := NpcKeeper.of(shell.session)
	var yunior := CompanionKeeper.of(shell.session).body_of(YUNIOR)
	var body := shell.session.body(1)
	body.global_position = yunior.global_position + Vector2(8.0, 0.0)
	npc_keeper.last_heard = []
	yunior.interactable.use(body)
	var heard: Array[StringName] = npc_keeper.last_heard.duplicate()
	npc_keeper.panel.close()
	return heard


# Selects the slot of `id` the player already carries (nothing added).
func _select(body: PlayerBody, id: StringName) -> void:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return


func _prompt(shell: GameShell, locale: String = "es") -> String:
	var keeper := CompanionKeeper.of(shell.session)
	return keeper.prompt_for(keeper.body_of(YUNIOR), shell.session.body(1), locale)


# His chat lines over `talks` plain talks.
func _chats(shell: GameShell, talks: int) -> Array[StringName]:
	var heard: Array[StringName] = []
	for each: int in talks:
		heard.append_array(_use(shell))
	return heard


func _items(shell: GameShell, id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == id:
			found.append(item)
	return found


# Whether `item` lies within 6 tiles of point `poi` of the reef the party is on.
func _beside(shell: GameShell, item: WorldItem, poi: StringName) -> bool:
	var chain := GameState.content.get_entry(&"chains", &"reef_traps") as ChainData
	var island: GeneratedIsland = IslandSource.generated_island(chain, shell.travel.history.current_index(), shell.travel.run_seed(), GameState.content)
	var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, poi)
	return anchor != NpcPlacement.NO_CELL and item.position.distance_to(IslandLayout.cell_center(anchor)) <= 6.0 * IslandLayout.TILE


func test_solo_nothing_is_laid_when_he_never_joins() -> void:
	var shell := await _on_his_cay()
	for index: int in [3, 4, 5, 6]:
		await rig.go_to(shell, index)
		assert_eq(_items(shell, CHARGER).size(), 0, "no charger on island %d" % index)
		assert_eq(_items(shell, WATCH).size(), 0, "no watch on island %d" % index)


func test_solo_the_charger_and_the_watch_lie_where_he_travels() -> void:
	var shell := await _on_his_cay()
	assert_not_null(await _join(shell))
	assert_true(shell.session.run_record.has_flag(&"companion_yunior_alive"))
	_board(shell)
	await rig.go_to(shell, 3)
	var chargers := _items(shell, CHARGER)
	assert_eq(chargers.size(), 1, "the first reef has the charger")
	if chargers.size() == 1:
		assert_true(_beside(shell, chargers[0], &"flotsam_line"), "beside its flotsam line")
		assert_true(shell.island.built.reachable_from(shell.island.built.landing_cells()[0]).has(SitePlacer.cell_at(chargers[0].position)), "where a player can walk")
	assert_eq(_items(shell, WATCH).size(), 0, "no watch before island 4")
	_board(shell)
	await rig.go_to(shell, 4)
	var watches := _items(shell, WATCH)
	assert_eq(watches.size(), 1, "the next reef has the watch")
	if watches.size() == 1:
		assert_true(_beside(shell, watches[0], &"balsa_vacia"), "beside its empty raft")
	assert_eq(_items(shell, CHARGER).size(), 0, "the charger was laid once")
	# A restart sends the party back to island 3, which loads anew while he lives.
	_board(shell)
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 3)
	assert_eq(_items(shell, CHARGER).size(), 1, "the charger again")
	assert_eq(_items(shell, WATCH).size(), 0, "and no watch")


func test_solo_left_behind_he_gets_none() -> void:
	var shell := await _on_his_cay()
	assert_not_null(await _join(shell))
	await rig.go_to(shell, 3)
	assert_eq(CompanionKeeper.of(shell.session).members[YUNIOR].where, CompanionKeeper.Where.GONE, "left on the coast cay")
	assert_false(shell.session.run_record.has_flag(&"companion_yunior_alive"))
	assert_eq(_items(shell, CHARGER).size(), 0, "his flag went before the pages were laid: no charger")
	await rig.go_to(shell, 4)
	assert_eq(_items(shell, WATCH).size(), 0, "and no watch")


func test_solo_the_charger_is_handed_over_once() -> void:
	var shell := await _on_his_cay()
	assert_not_null(await _join(shell))
	var body := shell.session.body(1)
	var keeper := CompanionKeeper.of(shell.session)
	var member: CompanionKeeper.Member = keeper.members[YUNIOR]
	# No charger: he chats, his phone "charging" in the sun.
	assert_eq(_prompt(shell), "Hablar con Yunior")
	var chats: Array[StringName] = _chats(shell, 5)
	assert_has(chats, &"yunior_chat_3", "the phone he sets in the sun")
	assert_has(chats, &"yunior_chat_5", "and he asks for his uncle")
	# Food in hand comes first.
	body.inventory.add(CHARGER, 1)
	PeopleRig.hold(body, &"fish_cooked")
	var hunger: float = member.state.hunger
	assert_eq(_prompt(shell), "Darle de comer a Yunior", "food in hand: the meal")
	_use(shell)
	assert_gt(member.state.hunger, hunger, "he eats")
	assert_eq(body.inventory.count_id(CHARGER), 1, "the charger is still the player's")
	assert_false(shell.session.run_record.has_flag(&"yunior_el_telefono_done"), "the favour still open")
	# Empty hand, the charger in the bag: the hand-over.
	body.held_slot = -1
	assert_eq(_prompt(shell), "Darle el cargador a Yunior")
	assert_eq(_prompt(shell, "en"), "Give Yunior the charger")
	var heard: Array[StringName] = _use(shell)
	assert_eq(heard, [&"yunior_charger_done_1", &"yunior_charger_done_2"] as Array[StringName], "his done lines")
	assert_eq(body.inventory.count_id(CHARGER), 0, "the charger is his")
	assert_true(shell.session.run_record.has_flag(&"yunior_el_telefono_done"))
	assert_true(NpcKeeper.of(shell.session).talk_of(YUNIOR).quest_done, "done for the party")
	assert_ne(keeper.last_call, PHONE_CALL, "the coast cay is not the last island: no call")
	# His chat now says the phone charges.
	chats = _chats(shell, 5)
	assert_has(chats, &"yunior_chat_3b")
	assert_does_not_have(chats, &"yunior_chat_3")
	# Done once: a second charger is not taken.
	body.inventory.add(CHARGER, 1)
	assert_eq(_prompt(shell), "Hablar con Yunior")
	heard = _use(shell)
	assert_eq(body.inventory.count_id(CHARGER), 1, "nothing taken")
	assert_does_not_have(heard, &"yunior_charger_done_1")


func test_solo_the_lie_then_the_truth() -> void:
	var shell := await _on_his_cay()
	assert_not_null(await _join(shell))
	var body := shell.session.body(1)
	body.meters.morale = 60.0
	# Carried, driftwood in hand: the lie.
	body.inventory.add(WATCH, 1)
	PeopleRig.hold(body, &"driftwood")
	assert_eq(_prompt(shell), "Decirle a Yunior que no lo has visto")
	var heard: Array[StringName] = _use(shell)
	assert_eq(heard, [&"yunior_quiet_done_1", &"yunior_quiet_done_2"] as Array[StringName], "he believes it")
	assert_eq(body.inventory.count_id(WATCH), 1, "the watch kept")
	assert_true(shell.session.run_record.has_flag(&"yunior_tio_callado_done"))
	assert_almost_eq(body.meters.morale, 60.0, 0.01, "the lie costs nothing now")
	assert_eq(_prompt(shell), "Hablar con Yunior", "told once")
	var chats: Array[StringName] = _chats(shell, 5)
	assert_has(chats, &"yunior_chat_lied_1", "his chat waits for his uncle")
	# Held out: the truth.
	_select(body, WATCH)
	assert_eq(_prompt(shell), "Darle el reloj del tío a Yunior")
	heard = _use(shell)
	assert_eq(heard, [&"yunior_watch_done_1", &"yunior_watch_done_2", &"yunior_watch_done_3"] as Array[StringName], "he knew")
	assert_eq(body.inventory.count_id(WATCH), 0, "the watch is his")
	assert_almost_eq(body.meters.morale, 45.0, 0.01, "the teller loses 15")
	assert_true(shell.session.run_record.has_flag(&"yunior_tio_done"))
	chats = _chats(shell, 5)
	assert_has(chats, &"yunior_chat_told_1", "his chat speaks of the watch")
	assert_does_not_have(chats, &"yunior_chat_lied_1")


func test_solo_he_calls_home_once_on_the_last_island() -> void:
	_short_journey()
	var shell := await _on_his_cay()
	assert_not_null(await _join(shell))
	var keeper := CompanionKeeper.of(shell.session)
	var member: CompanionKeeper.Member = keeper.members[YUNIOR]
	member.state.hunger = 100.0
	shell.session.body(1).inventory.add(CHARGER, 1)
	_use(shell)
	assert_true(shell.session.run_record.has_flag(&"yunior_el_telefono_done"))
	assert_ne(keeper.last_call, PHONE_CALL, "not on island 2")
	_board(shell)
	await rig.go_to(shell, 3)
	assert_false(shell.travel.on_last_island())
	assert_ne(keeper.last_call, PHONE_CALL, "not on island 3")
	_board(shell)
	await rig.go_to(shell, 4)
	assert_true(shell.travel.on_last_island(), "island 4 is this journey's last")
	assert_eq(keeper.last_call, PHONE_CALL, "one bar: his missed call home")
	assert_true(member.last_called)
	# Back to island 3 and landing on the last island again: not twice.
	_board(shell)
	shell.travel.restart()
	await wait_process_frames(2)
	keeper.last_call = &""
	_board(shell)
	await rig.go_to(shell, 4)
	assert_true(shell.travel.on_last_island())
	assert_ne(keeper.last_call, PHONE_CALL, "once a run")


func test_solo_the_charger_handed_over_on_the_last_island_calls_at_once() -> void:
	_short_journey()
	var shell := await _on_his_cay()
	assert_not_null(await _join(shell))
	var keeper := CompanionKeeper.of(shell.session)
	keeper.members[YUNIOR].state.hunger = 100.0
	_board(shell)
	await rig.go_to(shell, 3)
	_board(shell)
	await rig.go_to(shell, 4)
	assert_true(shell.travel.on_last_island())
	assert_ne(keeper.last_call, PHONE_CALL, "no charger yet: no call at the landing")
	shell.session.body(1).inventory.add(CHARGER, 1)
	var heard: Array[StringName] = _use(shell)
	assert_eq(heard, [&"yunior_charger_done_1", &"yunior_charger_done_2"] as Array[StringName], "his done lines")
	assert_eq(keeper.last_call, PHONE_CALL, "and the call, there and then")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
