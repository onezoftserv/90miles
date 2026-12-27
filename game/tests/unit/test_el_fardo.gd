extends GutTest
## el-fardo (crossing "The bale adrift", "Taking the bale"; npcs-dialogue "The bale's owners come
## looking", "The bale's owners: rob or trade"; content-data "The bale's data"; crafting-inventory
## "The bale"): the pure rules, with no shell. The bale is a flotsam piece the paced roll never deals;
## the set piece's own dice add it to a crossing's plan in an open gap; a rider aboard takes it, a
## swimmer's touch does not, a full bag leaves it; its lines; the play state carries the taker; and
## the second smugglers crew's data and price. The owners on an island are test_el_fardo_solo.gd's.

const K := CrossingBeat.Kind
const PIECE: StringName = &"the_bale"
const OWNERS: StringName = &"lancheros_del_fardo"
const LANCHEROS: StringName = &"lancheros"
const RUN_SEED: int = 7

var tuning: FardoTuning
var crossing_tuning: CrossingTuning
var raft: RouteData


func before_each() -> void:
	SetPieceSites.hold_off()
	tuning = FardoTuning.standard()
	crossing_tuning = CrossingTuning.standard()
	raft = GameState.content.get_entry(&"routes", &"raft") as RouteData


func after_each() -> void:
	SetPieceSites.hold_off()


func _bale() -> int:
	return CrossingFardo.piece(crossing_tuning)


# A 120 s plan with rocks at 20, 60 and 100 s: two wide gaps (40 and 80 s, 120 s past the calm start
# and before the reef line).
func _plan() -> CrossingPlan:
	return CrossingPlan.create(120.0, [CrossingBeat.create(20.0, K.ROCK, 1), CrossingBeat.create(60.0, K.ROCK, -1), CrossingBeat.create(100.0, K.ROCK, 2)] as Array[RefCounted])


func _east_edge(crossing: Crossing, body: PlayerBody) -> void:
	var deck := crossing.deck_rect()
	body.global_position = Vector2(deck.end.x - 1.0, deck.get_center().y)


func test_the_numbers_and_words_live_in_data() -> void:
	assert_eq(tuning.piece_id, PIECE)
	assert_eq(tuning.item_id, &"fardo")
	assert_eq(tuning.adrift_flag, SetPieceSites.flag_of(PIECE, &"adrift"), "a set piece's flag")
	assert_eq(tuning.taken_flag, SetPieceSites.flag_of(PIECE, &"agarrado"))
	assert_gt(tuning.line_s, 0.0)
	var piece := CrossingFardo.set_piece_of()
	assert_not_null(piece, "resources/set_pieces/the_bale.tres")
	if piece == null:
		return
	assert_eq(piece.context, DataEnums.SceneContext.CROSSING, "met at sea")
	assert_almost_eq(piece.chance, 0.05, 0.0001, "5% of crossings")
	assert_eq(piece.min_island, 1, "any crossing")
	assert_true(piece.once_per_run)
	assert_true(piece.animo_aura_id.is_empty(), "no island place picks it (AnimoPlaces skips a crossing's piece)")
	var item := GameState.content.get_entry(&"items", tuning.item_id) as ItemData
	assert_not_null(item, "resources/items/fardo.tres")
	if item == null:
		return
	assert_eq(item.weight, 5.0, "a sixth of the bag")
	assert_eq(item.stack_size, 1)
	assert_eq(item.spawn_weight, 0.0, "no chain, POI or layout lays it")
	assert_eq(item.trade_value, -1, "nobody trades for it")
	assert_true(item.uses.is_empty(), "it is never opened")
	assert_not_null(item.sprite, "it has its icon")
	for pair: PackedStringArray in [tuning.sight_line, tuning.taken_line]:
		assert_eq(pair.size() % 2, 0, "Spanish then English, in each of its ways")
	# Its words never say what is inside.
	var words: String = " ".join([item.name_es, item.name_en, item.description_es, item.description_en, piece.description_es, piece.description_en, " ".join(tuning.sight_line), " ".join(tuning.taken_line)]).to_lower()
	for named: String in ["droga", "drug", "coca", "cocaine", "marihuana", "marijuana", "yerba", "weed", "polvo", "powder", "kilo"]:
		assert_false(words.contains(named), "the bale's words never name what is inside: %s" % named)


func test_its_owners_are_a_second_smugglers_crew() -> void:
	var data := SmugglersData.of(OWNERS)
	assert_not_null(data, "resources/npc_smugglers_lancheros_del_fardo.tres")
	if data == null:
		return
	assert_eq(data.comes_for_flag, tuning.taken_flag, "they come for the bale taken")
	assert_eq(data.met_flag, SetPieceSites.flag_of(PIECE, &"cerrado"))
	assert_eq(data.price_item, tuning.item_id, "the deal's price is the bale")
	assert_eq(data.tow_flag, &"fardo_tow", "a tow flag of their own")
	assert_eq(data.chance, 0.0, "they never roll to turn up")
	var own := SmugglersData.of(LANCHEROS)
	assert_eq(own.deal_chance, data.deal_chance, "the smugglers' numbers")
	assert_eq(own.deal_backgrounds, data.deal_backgrounds)
	assert_eq(own.deal_companions, data.deal_companions)
	assert_eq(own.rob_s, data.rob_s)
	assert_eq(own.run_tiles, data.run_tiles)
	assert_eq(own.tow_cut, data.tow_cut)
	assert_eq(own.tow_min_left_s, data.tow_min_left_s)
	assert_true(own.comes_for_flag.is_empty(), "the run's own smugglers roll as before")
	assert_true(own.met_flag.is_empty())
	assert_true(own.price_item.is_empty(), "and take everything carried")
	var npc := GameState.content.get_entry(&"npcs", OWNERS) as NpcData
	assert_not_null(npc, "resources/npcs/lancheros_del_fardo.tres")
	if npc == null:
		return
	assert_eq(npc.max_per_run, 0, "on every island after the take, until they meet the party")
	assert_eq(npc.spawn_rules.size(), 1)
	var rule: NpcSpawnRuleData = npc.spawn_rules[0]
	assert_eq(rule.stand_terrains, [DataEnums.Terrain.BEACH] as Array[DataEnums.Terrain], "on the beach")
	assert_eq(rule.min_island, 1)
	assert_eq(rule.max_island, 0)
	assert_true(rule.chain_families.is_empty() and rule.chain_ids.is_empty() and rule.layout_ids.is_empty(), "any island with a beach")
	var talk := NpcTalk.create(npc, GameState.content)
	for state: StringName in [SmugglersKeeper.OFFER, SmugglersKeeper.OFFER_EMPTY, SmugglersKeeper.DEAL_DONE, SmugglersKeeper.ROB_TALK, SmugglersKeeper.CALL_DEAL, SmugglersKeeper.CALL_ROB, SmugglersKeeper.CALL_ROBBED, SmugglersKeeper.CALL_ROBBED_EMPTY, SmugglersKeeper.CALL_GOT_AWAY]:
		assert_false(talk.state_lines(state, 0).is_empty(), "they have lines for %s" % state)
	assert_eq(talk.form_text(SmugglersKeeper.PAY_PROMPT, "es"), "Dar el fardo")
	assert_eq(talk.form_text(SmugglersKeeper.PAY_PROMPT, "en"), "Hand over the bale")
	assert_eq(talk.form_text(SmugglersKeeper.ARRIVE_NOTICE, "es"), "Una lancha sin luces varó en la playa. Vienen por su fardo.")
	var their_own := NpcTalk.create(GameState.content.get_entry(&"npcs", LANCHEROS) as NpcData, GameState.content)
	assert_eq(their_own.form_text(SmugglersKeeper.ARRIVE_NOTICE, "es"), "", "the run's own smugglers come ashore silent")
	var look := load(NpcLookData.LOOKS_PATH % OWNERS) as NpcLookData
	assert_not_null(look, "scenes/npc/looks/lancheros_del_fardo.tres")
	if look != null:
		assert_ne(look.clothing, (load(NpcLookData.LOOKS_PATH % LANCHEROS) as NpcLookData).clothing, "not dressed as the run's own smugglers")


func test_the_paced_roll_never_deals_the_bale() -> void:
	var bale: int = _bale()
	assert_eq(bale, 15, "appended after the fifteen before it (la-balsa-de-al-lao comes after): every piece keeps its index")
	assert_eq(crossing_tuning.flotsam_weights[bale], 0.0, "weight 0, as the bottle")
	var fallback: int = CrossingPlan.last_dealt(crossing_tuning)
	assert_ne(fallback, bale, "the draw's fallback is the last row that can be dealt")
	assert_gt(crossing_tuning.flotsam_weights[fallback], 0.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 35
	var dealt: int = 0
	for draw: int in 10000:
		if CrossingPlan._rolled_piece(rng, crossing_tuning) == bale:
			dealt += 1
	assert_eq(dealt, 0, "10,000 draws, never the bale")
	var plans: int = 0
	for seed_value: int in 200:
		var roll := RandomNumberGenerator.new()
		roll.seed = seed_value
		var plan := CrossingPlan.roll(raft, DataEnums.DistanceBand.MID, WeatherManager.sky, roll, crossing_tuning, 1)
		plans += 1 if plan.find_piece(bale) >= 0 else 0
	assert_eq(plans, 0, "no rolled plan carries it")


func test_add_adrift_takes_the_middle_of_an_open_gap() -> void:
	var bale: int = _bale()
	var lanes: Dictionary[int, bool] = {}
	var times: Dictionary[float, bool] = {}
	for seed_value: int in 40:
		var plan := _plan()
		var dice := RandomNumberGenerator.new()
		dice.seed = seed_value
		var beat := plan.add_adrift(bale, crossing_tuning, crossing_tuning.hazard_lead_s, dice)
		assert_not_null(beat)
		if beat == null:
			continue
		assert_eq(beat.kind, K.FLOTSAM)
		assert_eq(beat.extra, bale)
		assert_true(beat.time_s == 40.0 or beat.time_s == 80.0, "the middle of a gap: %.1f" % beat.time_s)
		assert_between(absi(beat.lane), crossing_tuning.flotsam_lanes.x, crossing_tuning.flotsam_lanes.y, "a lane a rider can reach")
		assert_eq(plan.events.size(), 4, "one beat added")
		assert_eq(plan.find_piece(bale), plan.index_of(beat), "sorted into the plan")
		lanes[signi(beat.lane)] = true
		times[beat.time_s] = true
	assert_eq(lanes.size(), 2, "either side")
	assert_eq(times.size(), 2, "either gap")
	# The same dice, the same beat.
	var one := _plan()
	var two := _plan()
	var a := RandomNumberGenerator.new()
	a.seed = 3
	var b := RandomNumberGenerator.new()
	b.seed = 3
	var first := one.add_adrift(bale, crossing_tuning, crossing_tuning.hazard_lead_s, a)
	var second := two.add_adrift(bale, crossing_tuning, crossing_tuning.hazard_lead_s, b)
	assert_eq([first.time_s, first.lane], [second.time_s, second.lane])


func test_add_adrift_keeps_off_the_calm_start_the_squall_and_the_reef_line() -> void:
	var bale: int = _bale()
	var dice := RandomNumberGenerator.new()
	dice.seed = 1
	# Beats every 5 s: no gap leaves the pacing's minimum on both sides.
	var full: Array[RefCounted] = []
	for at: int in range(5, 120, 5):
		full.append(CrossingBeat.create(float(at), K.ROCK, 1))
	var crowded := CrossingPlan.create(120.0, full)
	assert_null(crowded.add_adrift(bale, crossing_tuning, crossing_tuning.hazard_lead_s, dice), "no open gap")
	assert_eq(crowded.find_piece(bale), -1, "nothing added")
	# The only wide gap is in the calm start and the lead.
	var early := CrossingPlan.create(120.0, [CrossingBeat.create(1.0, K.ROCK, 1), CrossingBeat.create(10.0, K.ROCK, 1)] as Array[RefCounted])
	assert_null(early.add_adrift(bale, crossing_tuning, crossing_tuning.hazard_lead_s, dice), "never in the calm start")
	# The only wide gap holds the squall's blow.
	var squall := CrossingPlan.create(120.0, [CrossingBeat.create(20.0, K.ROCK, 1), CrossingBeat.create(40.0, K.SQUALL), CrossingBeat.create(60.0, K.ROCK, 1)] as Array[RefCounted])
	var in_squall := squall.add_adrift(bale, crossing_tuning, crossing_tuning.hazard_lead_s, dice)
	assert_true(in_squall == null or in_squall.time_s >= 40.0 + crossing_tuning.squall_blow_s + crossing_tuning.min_gap_s or in_squall.time_s <= 40.0 - crossing_tuning.min_gap_s, "never in the squall's blow")
	# The only wide gap ends past the reef line.
	var late := CrossingPlan.create(30.0, [CrossingBeat.create(24.0, K.ROCK, 1), CrossingBeat.create(30.0, K.ROCK, 1)] as Array[RefCounted])
	assert_null(late.add_adrift(bale, crossing_tuning, crossing_tuning.hazard_lead_s, dice), "never on the reef line")
	# A plan the host already sent (late beats appended) takes nothing.
	var sent := _plan()
	sent.append_late(CrossingBeat.create(50.0, K.SHARK_PASS, 1))
	assert_null(sent.add_adrift(bale, crossing_tuning, crossing_tuning.hazard_lead_s, dice), "never after a late beat")


func test_applied_rolls_on_the_set_pieces_own_dice() -> void:
	var session := CrossingRig.make_session(self, 1)
	var bale: int = _bale()
	assert_eq(CrossingFardo.applied(_plan(), session, crossing_tuning, raft, false, RUN_SEED, 2).find_piece(bale), -1, "GUT holds it off")
	SetPieceSites.pin(PIECE, true)
	var met := CrossingFardo.applied(_plan(), session, crossing_tuning, raft, false, RUN_SEED, 2)
	assert_gte(met.find_piece(bale), 0, "pinned on: the bale adrift")
	var again := CrossingFardo.applied(_plan(), session, crossing_tuning, raft, false, RUN_SEED, 2)
	assert_eq(again.beat_at(again.find_piece(bale)).time_s, met.beat_at(met.find_piece(bale)).time_s, "a re-launch from the same island meets it at the same time")
	assert_eq(again.beat_at(again.find_piece(bale)).lane, met.beat_at(met.find_piece(bale)).lane, "and in the same lane")
	assert_eq(CrossingFardo.applied(met, session, crossing_tuning, raft, false, RUN_SEED, 2).events.size(), 4, "one bale a plan")
	assert_eq(CrossingFardo.applied(_plan(), session, crossing_tuning, raft, true, RUN_SEED, 2).find_piece(bale), -1, "never on the final crossing")
	var swim := raft.duplicate() as RouteData
	swim.riders_swim = true
	assert_eq(CrossingFardo.applied(_plan(), session, crossing_tuning, swim, false, RUN_SEED, 2).find_piece(bale), -1, "never on a swim")
	var no_deck := raft.duplicate() as RouteData
	no_deck.vessel_integrity = 0.0
	assert_eq(CrossingFardo.applied(_plan(), session, crossing_tuning, no_deck, false, RUN_SEED, 2).find_piece(bale), -1, "never with no vessel")
	session.run_record.set_flag(tuning.adrift_flag)
	assert_eq(CrossingFardo.applied(_plan(), session, crossing_tuning, raft, false, RUN_SEED, 2).find_piece(bale), -1, "once a run")
	session.run_record.clear_flag(tuning.adrift_flag)
	SetPieceSites.pin(PIECE, false)
	assert_eq(CrossingFardo.applied(_plan(), session, crossing_tuning, raft, false, RUN_SEED, 2).find_piece(bale), -1, "pinned off")


func test_the_natural_roll_is_rare_and_never_at_seed_0() -> void:
	SetPieceSites.unpin_all()
	var session := CrossingRig.make_session(self, 1)
	var bale: int = _bale()
	var met: int = 0
	var tries: int = 0
	for run_seed: int in range(1, 201):
		for left: int in range(1, 6):
			tries += 1
			met += 1 if CrossingFardo.applied(_plan(), session, crossing_tuning, raft, false, run_seed, left).find_piece(bale) >= 0 else 0
	assert_between(met, roundi(tries * 0.02), roundi(tries * 0.09), "about 5%% of crossings: %d of %d" % [met, tries])
	for left: int in range(1, 7):
		assert_eq(CrossingFardo.applied(_plan(), session, crossing_tuning, raft, false, 0, left).find_piece(bale), -1, "never at run seed 0")
	SetPieceSites.hold_off()


func test_mark_sets_adrift_only_when_the_sent_plan_still_carries_it() -> void:
	var session := CrossingRig.make_session(self, 1)
	CrossingFardo.mark(_plan(), session, crossing_tuning)
	assert_false(session.run_record.has_flag(tuning.adrift_flag), "a plan without it (a pass cleared it) marks nothing")
	SetPieceSites.pin(PIECE, true)
	var met := CrossingFardo.applied(_plan(), session, crossing_tuning, raft, false, RUN_SEED, 2)
	assert_false(session.run_record.has_flag(tuning.adrift_flag), "applied alone marks nothing")
	CrossingFardo.mark(met, session, crossing_tuning)
	assert_true(session.run_record.has_flag(tuning.adrift_flag), "the run met it")


func test_solo_a_rider_aboard_takes_it_and_reads_the_lines() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(40.0, K.FLOTSAM, 3, _bale())])
	var body := crossing.body_of(1)
	var hud := crossing.get_node(^"Hud") as CrossingHud
	assert_eq(crossing.flotsam_name(0, "es"), "Fardo", "the prompt names it")
	CrossingRig.run(crossing, 40.0 - crossing_tuning.hazard_lead_s - 1.0)
	assert_eq(crossing.fardo.line_for(crossing, "es"), "", "nothing before it comes on the sea")
	CrossingRig.run(crossing, 1.1)
	assert_eq(crossing.fardo.line_for(crossing, "es"), tuning.sight_line[0], "it comes on the sea")
	assert_eq(hud.current_line("es"), tuning.sight_line[0], "and the HUD says so")
	assert_eq(crossing.fardo.line_for(crossing, "en"), tuning.sight_line[1])
	_east_edge(crossing, body)
	CrossingRig.run(crossing, 39.8 - crossing.elapsed_s)
	CrossingRig.hold(crossing, body, crossing_tuning.grab_hold_s + 0.2)
	CrossingRig.release(crossing, body)
	assert_eq(body.inventory.count_id(tuning.item_id), 1, "hauled aboard, into the bag")
	assert_true(crossing.taken.has(0))
	assert_eq(crossing.fardo.taker, 1)
	assert_true(crossing.session().run_record.has_flag(tuning.taken_flag), "its owners will come looking")
	assert_eq(crossing.fardo.line_for(crossing, "es"), tuning.taken_line[0], "every rider reads the taken line")
	assert_eq(hud.current_line("es"), tuning.taken_line[0])
	CrossingRig.run(crossing, tuning.line_s)
	assert_eq(crossing.fardo.line_for(crossing, "es"), "", "for line_s")
	assert_false(crossing.take_flotsam(0, 1), "taken once")


func test_left_it_drifts_past_with_no_line() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(40.0, K.FLOTSAM, 3, _bale())])
	CrossingRig.run(crossing, 40.0 - crossing_tuning.hazard_lead_s + tuning.line_s + 0.2)
	assert_eq(crossing.fardo.line_for(crossing, "es"), "", "the sighting line is done")
	CrossingRig.run(crossing, 20.0)
	assert_false(crossing.taken.has(0), "left: it drifts past")
	assert_eq(crossing.fardo.line_for(crossing, "es"), "")
	assert_false(crossing.session().run_record.has_flag(tuning.taken_flag), "leave it: nothing")
	var plain := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(40.0, K.FLOTSAM, 3, crossing_tuning.flotsam_items.find(&"coco"))])
	CrossingRig.run(plain, 36.0)
	assert_eq(plain.fardo.line_for(plain, "es"), "", "a plan without it has no line")


func test_a_swimmers_touch_does_not_take_it() -> void:
	var coco: int = crossing_tuning.flotsam_items.find(&"coco")
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(40.0, K.FLOTSAM, 3, _bale()), CrossingBeat.create(40.0, K.FLOTSAM, -3, coco)])
	var body := crossing.body_of(1)
	var bale_at: int = crossing.plan.find_piece(_bale())
	var coco_at: int = crossing.plan.find_piece(coco)
	CrossingRig.run(crossing, 34.0)
	crossing.throw_in(1)
	# From before it comes on the sea until a second before it reaches the deck, the swimmer on it.
	for step: int in 50:
		body.global_position = crossing.beat_center(crossing.plan.beat_at(bale_at))
		crossing.advance(0.1)
	assert_true(crossing.beat_on_sea(crossing.plan.beat_at(bale_at)), "the swimmer was on it on the sea")
	assert_false(crossing.taken.has(bale_at), "brushing past a heavy bale does not haul it in")
	assert_eq(body.inventory.count_id(tuning.item_id), 0)
	body.global_position = crossing.beat_center(crossing.plan.beat_at(coco_at))
	crossing.advance(0.1)
	assert_true(crossing.taken.has(coco_at), "a coconut is still taken by touch")


func test_a_full_bag_leaves_it_floating() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(40.0, K.FLOTSAM, 3, _bale())])
	var body := crossing.body_of(1)
	while body.inventory.add(&"driftwood", 1) > 0:
		pass
	CrossingRig.run(crossing, 39.0)
	assert_false(crossing.take_flotsam(0, 1), "no room for it")
	assert_false(crossing.taken.has(0), "it keeps floating")
	assert_eq(crossing.fardo.taker, 0)
	assert_false(crossing.session().run_record.has_flag(tuning.taken_flag), "nobody comes for a bale left at sea")
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	assert_true(crossing.take_flotsam(0, 1), "with room it can still be taken")


func test_the_play_state_carries_the_taker() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(40.0, K.FLOTSAM, 3, _bale())])
	CrossingRig.run(crossing, 39.0)
	assert_true(crossing.take_flotsam(0, 1))
	var play: Dictionary = crossing.play_state()
	assert_eq(play["fardo"], [1, crossing.fardo.taken_at_s])
	# A client's crossing reads the host's taker and shows the taken line from the host's time.
	var other := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(40.0, K.FLOTSAM, 3, _bale())])
	CrossingRig.run(other, 39.0)
	other.apply_play(play)
	assert_eq(other.fardo.taker, 1)
	assert_eq(other.fardo.line_for(other, "es"), tuning.taken_line[0])
	# Malformed values or an unknown rider change nothing.
	for bad: Variant in ["x", [], [1], [99, 1.0], [0, 1.0], [1, "x"], [1, NAN]]:
		var fresh := CrossingFardo.new()
		fresh.read(bad, other)
		assert_eq(fresh.taker, 0, "%s is no taker" % [bad])
	# A rider who reconnects keeps the take.
	crossing.fardo.rebind(1, 5)
	assert_eq(crossing.fardo.taker, 5)


func test_the_deals_price_is_one_bale() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var owners := SmugglersData.of(OWNERS)
	var own := SmugglersData.of(LANCHEROS)
	body.inventory.add(&"coco", 3)
	assert_eq(SmugglersKeeper.payable(own, body), 3, "the run's own smugglers take everything carried")
	assert_eq(SmugglersKeeper.payable(owners, body), 0, "no bale, nothing to pay them with")
	body.inventory.add(tuning.item_id, 1)
	assert_eq(SmugglersKeeper.payable(owners, body), 1, "one bale")
	assert_eq(SmugglersKeeper.payable(own, body), 4)
