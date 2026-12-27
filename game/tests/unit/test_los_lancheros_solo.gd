extends GutTest
## los-lancheros: the smugglers' rolls as pure functions, their data and handwritten lines, and then
## exactly 1 player, offline, through the shell: they stand on a far beach only by night; hiding
## keeps them from ever seeing you; the robbery takes all but keepsakes and running far enough keeps
## it all; the deal takes all but keepsakes, tows the next crossing and they leave; a Músico always
## gets the deal.

const LANCHEROS: StringName = &"lancheros"
const KEEPSAKE: StringName = &"llave_almendron"

var rig: PeopleRig
var _deal_chance: float = 0.5


func before_each() -> void:
	rig = PeopleRig.new(self, "test_los_lancheros_solo")
	rig.before()
	_deal_chance = SmugglersData.of(LANCHEROS).deal_chance


func after_each() -> void:
	SmugglersData.of(LANCHEROS).deal_chance = _deal_chance
	rig.after()


# The first run seed (from 1) on which the crew turns up.
func _seed_they_turn_up() -> int:
	var data := SmugglersData.of(LANCHEROS)
	for run_seed: int in range(1, 400):
		if data.turns_up(run_seed, LANCHEROS):
			return run_seed
	return -1


# A solo shell travelled on to the far island where the crew stand, with the night begun; null when
# they stood nowhere on islands 3 to 6 of that seed.
func _at_their_island(run_seed: int) -> GameShell:
	var shell := rig.shell(run_seed)
	for index: int in range(3, 7):
		await rig.go_to(shell, index)
		if NpcKeeper.of(shell.session).body_of(LANCHEROS) != null:
			var clock: DayClock = WeatherManager.sky.clock
			clock.set_time(DayClock.NIGHT_START_S + 10.0, clock.day)
			return shell
	return null


# A seed and its shell on which the crew stand: the first seed they turn up on, and on to the next
# ones until they are placed (their beach needs a far chain of their families).
func _night_with_them() -> GameShell:
	var data := SmugglersData.of(LANCHEROS)
	var run_seed: int = _seed_they_turn_up()
	for tries: int in 8:
		var shell: GameShell = await _at_their_island(run_seed)
		if shell != null:
			return shell
		run_seed += 1
		while not data.turns_up(run_seed, LANCHEROS):
			run_seed += 1
	return null


# Whether the journey's island `left` can be one of theirs: a chain of its stop whose family their
# spawn rules name.
func _come_to(left: int) -> bool:
	var npc := GameState.content.get_entry(&"npcs", LANCHEROS) as NpcData
	for chain_id: StringName in Journey.pool(left):
		var chain := GameState.content.get_entry(&"chains", chain_id) as ChainData
		for rule: NpcSpawnRuleData in npc.spawn_rules:
			if chain != null and rule.chain_families.has(int(chain.family)):
				return true
	return false


func _carry(body: PlayerBody) -> void:
	PeopleRig.empty_hands(body)
	body.inventory.add(&"coco", 3)
	body.inventory.add(&"rope", 2)
	body.inventory.add(KEEPSAKE, 1)


func test_their_rolls_are_pure() -> void:
	var data := SmugglersData.of(LANCHEROS)
	assert_not_null(data, "resources/npc_smugglers_lancheros.tres")
	var up: int = 0
	var deals: int = 0
	for run_seed: int in range(1, 1001):
		assert_eq(data.turns_up(run_seed, LANCHEROS), data.turns_up(run_seed, LANCHEROS), "one seed, one answer")
		up += 1 if data.turns_up(run_seed, LANCHEROS) else 0
		deals += 1 if data.rolls_deal(run_seed, LANCHEROS, 4) else 0
	assert_between(up, 200, 400, "they turn up on about %d%% of runs" % roundi(data.chance * 100.0))
	assert_between(deals, 400, 600, "half the nights the deal, half the robbery")
	assert_false(data.ashore(DataEnums.DayPhase.DAY), "by day their boat is hidden")
	assert_false(data.ashore(DataEnums.DayPhase.DAWN))
	assert_true(data.ashore(DataEnums.DayPhase.NIGHT), "by night they beach")
	assert_lt(data.sight_tiles, data.run_tiles, "a player can get out of reach once seen")


func test_they_are_data_with_handwritten_lines() -> void:
	var npc := GameState.content.get_entry(&"npcs", LANCHEROS) as NpcData
	assert_not_null(npc, "resources/npcs/lancheros.tres")
	assert_eq(npc.dialogue_mode, NpcData.DialogueMode.HANDWRITTEN)
	assert_eq(npc.max_per_run, 1)
	assert_gte(npc.spawn_rules[0].min_island, 3, "a far island, never the sandbar or the coast cay")
	assert_gt(rig.check_dialogue(npc.dialogue_id, LANCHEROS), 10)
	var talk := NpcTalk.create(npc, GameState.content)
	for state: StringName in [SmugglersKeeper.OFFER, SmugglersKeeper.OFFER_EMPTY, SmugglersKeeper.DEAL_DONE, SmugglersKeeper.ROB_TALK, SmugglersKeeper.CALL_DEAL, SmugglersKeeper.CALL_ROB, SmugglersKeeper.CALL_ROBBED, SmugglersKeeper.CALL_ROBBED_EMPTY, SmugglersKeeper.CALL_GOT_AWAY]:
		assert_false(talk.state_lines(state, 0).is_empty(), "they have lines for %s" % state)
	assert_eq(talk.form_text(SmugglersKeeper.PAY_PROMPT, "es"), "Pagar el viaje")
	assert_false(talk.form_text(SmugglersKeeper.LEFT_NOTICE, "en").is_empty())
	assert_false(talk.form_text(SmugglersKeeper.LEFT_DEALT_NOTICE, "es").is_empty())
	var keepsake := GameState.content.get_entry(&"items", KEEPSAKE) as ItemData
	assert_true(keepsake.tags.has(DataEnums.ItemTag.KEEPSAKE), "the test's keepsake is one")


func test_solo_by_day_nobody_stands_there_and_hidden_they_never_see_you() -> void:
	var shell: GameShell = await _night_with_them()
	assert_not_null(shell, "they stand on a far beach on some seed")
	if shell == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var keeper := NpcKeeper.of(shell.session)
	var smugglers := keeper.smugglers
	smugglers.landed_for_s = 60.0
	var body := shell.session.body(1)
	var crew := keeper.body_of(LANCHEROS)
	var clock: DayClock = WeatherManager.sky.clock
	_carry(body)
	body.global_position = crew.global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	# By day the beach is empty: no figure, no talk point, and they see nobody.
	clock.set_time(DayClock.MIDDAY_START_S + 10.0, clock.day)
	smugglers.step(0.1)
	assert_false(smugglers.is_ashore(LANCHEROS))
	assert_false(crew.visible, "by day nobody stands there")
	assert_false(crew.interactable.enabled)
	assert_eq(smugglers.mood_of(LANCHEROS), SmugglersKeeper.Mood.UNSEEN)
	for id: StringName in keeper.cells_placed():
		if id != LANCHEROS:
			assert_true(keeper.body_of(id).visible, "%s stands as before: only the crew hides" % id)
			assert_true(keeper.body_of(id).interactable.enabled)
	# By night they are there, but a hidden player is never seen.
	clock.set_time(DayClock.NIGHT_START_S + 10.0, clock.day)
	body.stealth_state = MovementStep.Stealth.HIDDEN
	smugglers.step(0.1)
	assert_true(smugglers.is_ashore(LANCHEROS), "by night they beach")
	assert_true(crew.visible)
	assert_true(crew.interactable.enabled)
	for tick: int in 120:
		smugglers.step(0.1)
	assert_eq(smugglers.mood_of(LANCHEROS), SmugglersKeeper.Mood.UNSEEN, "hidden, they never see you")
	# Under water is the same.
	body.stealth_state = MovementStep.Stealth.SUBMERGED
	smugglers.step(0.1)
	assert_eq(smugglers.mood_of(LANCHEROS), SmugglersKeeper.Mood.UNSEEN)
	# At dawn, never having seen anyone, their boat is simply gone again; nothing was taken.
	clock.set_time(DayClock.DAY_START_S - 10.0, clock.day + 1)
	smugglers.step(0.1)
	assert_false(smugglers.is_ashore(LANCHEROS))
	assert_eq(body.inventory.count_id(&"coco"), 3, "nothing was taken")
	assert_eq(smugglers.robbed_units, 0)


# art-pass "The smugglers' boat beached beside them": one offline player sees their boat beached
# beside them by night, on the side of the water, not by day, and it goes when they do.
func test_solo_their_boat_lies_beached_beside_them_and_goes_with_them() -> void:
	SmugglersData.of(LANCHEROS).deal_chance = 0.0
	var shell: GameShell = await _night_with_them()
	assert_not_null(shell)
	if shell == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var keeper := NpcKeeper.of(shell.session)
	var smugglers := keeper.smugglers
	smugglers.landed_for_s = 60.0
	var crew := keeper.body_of(LANCHEROS)
	var look := crew.get_node_or_null(NodePath(String(LanchaLook.NODE_NAME))) as LanchaLook
	assert_not_null(look, "their boat lies beside them")
	if look == null:
		return
	var island: SandbarIsland = keeper.travel.island
	var reach: int = LanchaArt.standard().reach_tiles
	assert_eq(look.side, LanchaLook.water_side(island.built, CreatureNav.cell_of(crew.position), reach), "on the side of the water")
	for id: StringName in keeper.cells_placed():
		if id != LANCHEROS:
			assert_null(keeper.body_of(id).get_node_or_null(NodePath(String(LanchaLook.NODE_NAME))), "%s has no boat" % id)
	var clock: DayClock = WeatherManager.sky.clock
	# Hidden, so they see nobody and the boat stays through the day.
	var body := shell.session.body(1)
	body.stealth_state = MovementStep.Stealth.HIDDEN
	smugglers.step(0.1)
	assert_true(look.is_visible_in_tree(), "by night it is there")
	# en-la-misma-fila: whoever stands on their very row, where the boat came to lie, is seen through it.
	var through := look.sprite.get_node(NodePath(SeeThrough.NODE)) as SeeThrough
	var opens_at := func(at: Vector2) -> bool:
		return Array(through.points_behind()).any(func(point: Vector3) -> bool: return Vector2(point.x, point.y).is_equal_approx(at))
	body.global_position = crew.global_position + Vector2(look.side * 50.0, 0.0)
	assert_true(opens_at.call(body.global_position), "under their boat, on their row: it opens round the player")
	assert_false(opens_at.call(crew.global_position), "and not round them, whose boat it is")
	body.global_position += Vector2(0.0, 6.0)
	assert_false(opens_at.call(body.global_position), "in front of it nothing opens")
	clock.set_time(DayClock.MIDDAY_START_S + 10.0, clock.day)
	smugglers.step(0.1)
	assert_false(look.is_visible_in_tree(), "by day it is out at sea with them")
	clock.set_time(DayClock.NIGHT_START_S + 10.0, clock.day)
	smugglers.step(0.1)
	assert_true(look.is_visible_in_tree(), "back by night")
	assert_same(crew.get_node_or_null(NodePath(String(LanchaLook.NODE_NAME))), look, "still the one boat")
	# Robbed and gone: the boat goes with them.
	_carry(body)
	body.stealth_state = MovementStep.Stealth.VISIBLE
	body.global_position = crew.global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	smugglers.step(0.1)
	smugglers.step(SmugglersData.of(LANCHEROS).rob_s)
	await wait_process_frames(2)
	assert_null(keeper.body_of(LANCHEROS), "they shove off")
	assert_false(is_instance_valid(look), "and their boat with them")


func test_solo_the_robbery_takes_all_but_keepsakes_and_they_leave() -> void:
	SmugglersData.of(LANCHEROS).deal_chance = 0.0
	var shell: GameShell = await _night_with_them()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := NpcKeeper.of(shell.session)
	var smugglers := keeper.smugglers
	smugglers.landed_for_s = 60.0
	var body := shell.session.body(1)
	var crew := keeper.body_of(LANCHEROS)
	var data := SmugglersData.of(LANCHEROS)
	_carry(body)
	body.stealth_state = MovementStep.Stealth.VISIBLE
	body.global_position = crew.global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	watch_signals(smugglers)
	smugglers.step(0.1)
	assert_eq(smugglers.mood_of(LANCHEROS), SmugglersKeeper.Mood.ROB, "seen: tonight it is the robbery")
	assert_true(smugglers.marked(LANCHEROS, 1))
	assert_true(String(keeper.last_call).begins_with("lancheros_call_rob"), "they call it")
	assert_eq(PeopleRig.talk(shell, LANCHEROS)[0], &"lancheros_rob_talk_1", "no talking them out of it")
	body.global_position = crew.global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	smugglers.step(data.rob_s)
	assert_eq(body.inventory.count_id(&"coco"), 0, "the robbery takes what you carry")
	assert_eq(body.inventory.count_id(&"rope"), 0)
	assert_eq(body.inventory.count_id(KEEPSAKE), 1, "but never a keepsake")
	assert_eq(smugglers.robbed_units, 5)
	assert_signal_emitted_with_parameters(smugglers, "robbed", [LANCHEROS, 5])
	assert_true(shell.session.run_record.has_flag(SmugglersKeeper.ROBBED_FLAG))
	assert_signal_emitted_with_parameters(smugglers, "left", [LANCHEROS, false])
	await wait_process_frames(2)
	assert_null(keeper.body_of(LANCHEROS), "they shove off")
	assert_false(smugglers.last_notice.is_empty(), "the notice says so")
	assert_false(shell.session.run_record.has_flag(data.tow_flag), "no tow from a robbery")
	assert_true(CoopSession.is_alive(body), "a robbery hurts nobody: the run goes on")


func test_solo_robbed_of_nothing_is_no_robbery() -> void:
	SmugglersData.of(LANCHEROS).deal_chance = 0.0
	var shell: GameShell = await _night_with_them()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := NpcKeeper.of(shell.session)
	var smugglers := keeper.smugglers
	smugglers.landed_for_s = 60.0
	var body := shell.session.body(1)
	PeopleRig.empty_hands(body)
	body.inventory.add(KEEPSAKE, 1)
	body.stealth_state = MovementStep.Stealth.VISIBLE
	body.global_position = keeper.body_of(LANCHEROS).global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	watch_signals(smugglers)
	smugglers.step(0.1)
	assert_true(smugglers.marked(LANCHEROS, 1), "seen and marked")
	smugglers.step(SmugglersData.of(LANCHEROS).rob_s)
	assert_eq(body.inventory.count_id(KEEPSAKE), 1)
	assert_eq(keeper.last_call, &"lancheros_call_robbed_empty_1", "no thanks for a contribution nobody made")
	assert_false(shell.session.run_record.has_flag(SmugglersKeeper.ROBBED_FLAG), "and El Chino has nothing to tell")
	assert_signal_emitted_with_parameters(smugglers, "left", [LANCHEROS, false])


func test_solo_running_far_enough_keeps_it_all() -> void:
	SmugglersData.of(LANCHEROS).deal_chance = 0.0
	var shell: GameShell = await _night_with_them()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := NpcKeeper.of(shell.session)
	var smugglers := keeper.smugglers
	smugglers.landed_for_s = 60.0
	var body := shell.session.body(1)
	var crew := keeper.body_of(LANCHEROS)
	var data := SmugglersData.of(LANCHEROS)
	_carry(body)
	body.stealth_state = MovementStep.Stealth.VISIBLE
	body.global_position = crew.global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	watch_signals(smugglers)
	smugglers.step(0.1)
	assert_true(smugglers.marked(LANCHEROS, 1), "seen and marked")
	# Gone beyond their reach before the robbery falls.
	body.global_position = crew.global_position + Vector2((data.run_tiles + 1.0) * IslandLayout.TILE, 0.0)
	smugglers.step(0.1)
	assert_false(smugglers.marked(LANCHEROS, 1), "out of reach")
	assert_true(String(keeper.last_call).begins_with("lancheros_call_got_away"))
	assert_eq(body.inventory.count_id(&"coco"), 3, "you keep it all")
	assert_eq(body.inventory.count_id(&"rope"), 2)
	assert_eq(smugglers.robbed_units, 0)
	assert_signal_emitted_with_parameters(smugglers, "left", [LANCHEROS, false])
	assert_false(shell.session.run_record.has_flag(SmugglersKeeper.ROBBED_FLAG))
	await wait_process_frames(2)
	assert_null(keeper.body_of(LANCHEROS), "nobody left to rob: they shove off")


func test_solo_the_deal_takes_all_but_keepsakes_and_tows_the_next_crossing() -> void:
	SmugglersData.of(LANCHEROS).deal_chance = 1.0
	var shell: GameShell = await _night_with_them()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := NpcKeeper.of(shell.session)
	var smugglers := keeper.smugglers
	smugglers.landed_for_s = 60.0
	var body := shell.session.body(1)
	var crew := keeper.body_of(LANCHEROS)
	var data := SmugglersData.of(LANCHEROS)
	body.stealth_state = MovementStep.Stealth.VISIBLE
	body.global_position = crew.global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	smugglers.step(0.1)
	assert_eq(smugglers.mood_of(LANCHEROS), SmugglersKeeper.Mood.DEAL, "seen: tonight it is the deal")
	assert_true(String(keeper.last_call).begins_with("lancheros_call_deal"))
	assert_false(smugglers.marked(LANCHEROS, 1), "a deal marks nobody")
	# Empty hands: nothing to pay with, and no pay prompt.
	assert_eq(PeopleRig.talk(shell, LANCHEROS), [&"lancheros_offer_empty_1"] as Array[StringName])
	assert_ne(keeper.prompt_for(LANCHEROS, body, "es"), "Pagar el viaje")
	# The first talk with something to pay is the offer; then the prompt is to pay.
	_carry(body)
	var offer: Array[StringName] = PeopleRig.talk(shell, LANCHEROS)
	assert_eq(offer[0], &"lancheros_offer_1", "they make the offer")
	assert_eq(body.inventory.count_id(&"coco"), 3, "an offer takes nothing")
	assert_eq(keeper.prompt_for(LANCHEROS, body, "es"), "Pagar el viaje")
	# The second talk pays: all but the keepsake goes, and the tow is the party's.
	assert_eq(PeopleRig.talk(shell, LANCHEROS)[0], &"lancheros_deal_done_1")
	assert_eq(body.inventory.count_id(&"coco"), 0)
	assert_eq(body.inventory.count_id(&"rope"), 0)
	assert_eq(body.inventory.count_id(KEEPSAKE), 1, "never a keepsake")
	assert_eq(smugglers.paid_units, 5)
	assert_true(shell.session.run_record.has_flag(data.tow_flag), "the tow is the party's")
	watch_signals(smugglers)
	smugglers.step(0.1)
	assert_signal_emitted_with_parameters(smugglers, "left", [LANCHEROS, true])
	await wait_process_frames(2)
	assert_null(keeper.body_of(LANCHEROS), "they shove off")
	# The next crossing is towed a long way, once: a raft crossing the host really rolls off each island
	# they can come to (lo-que-dice-la-mar).
	var tuning := CrossingTuning.standard()
	var islands: int = 0
	for left: int in range(1, Journey.island_count() + 1):
		if not _come_to(left):
			continue
		islands += 1
		shell.session.run_record.set_flag(data.tow_flag)
		var plan := CrossingRig.rolled(&"raft", left, 7)
		var towed := LancheroTow.applied(plan, shell.session, tuning)
		assert_almost_eq(towed.length_s, maxf(plan.length_s * (1.0 - data.tow_cut), data.tow_min_left_s), 0.001, "island %d: their tow cuts the crossing by their share" % left)
		assert_false(shell.session.run_record.has_flag(data.tow_flag), "the tow is spent")
		assert_same(LancheroTow.applied(plan, shell.session, tuning), plan, "one tow, one crossing")
	assert_gt(islands, 2, "they come to several islands")


func test_solo_a_musico_always_gets_the_deal() -> void:
	SmugglersData.of(LANCHEROS).deal_chance = 0.0
	var shell: GameShell = await _night_with_them()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := NpcKeeper.of(shell.session)
	var smugglers := keeper.smugglers
	smugglers.landed_for_s = 60.0
	var body := shell.session.body(1)
	var crew := keeper.body_of(LANCHEROS)
	body.background_id = &"musico"
	assert_true(smugglers.party_deals(LANCHEROS), "they deal with a Músico")
	body.stealth_state = MovementStep.Stealth.VISIBLE
	body.global_position = crew.global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	smugglers.step(0.1)
	assert_eq(smugglers.mood_of(LANCHEROS), SmugglersKeeper.Mood.DEAL, "the roll says robbery, the Músico says deal")
	assert_false(smugglers.marked(LANCHEROS, 1))
