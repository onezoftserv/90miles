extends GutTest
## golpe-de-mar (crossing "Golpe de mar"), with exactly 1 player, offline, on hand-written plans
## unless a test says two riders: a swell is a beat of the plan, called and drawn before it lands;
## a rider who holds on at the lashings keeps their feet and saves the raft; one who does not is
## swept off and the raft takes the hit; either way the raft is shoved off its line; a tied rider
## is safe; in a party one hand saves the raft while each rider saves themselves; and the plan's
## roll adds swells without touching the crossing's own draws.

const K := CrossingBeat.Kind
const WEST: int = CrossingBeat.Side.WEST
const EAST: int = CrossingBeat.Side.EAST

var tuning: SwellTuning


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = SwellTuning.standard()


func after_each() -> void:
	WeatherManager.stop()
	FixtureRoutes.take_out()


func _swell(at_s: float, side: int) -> Array[RefCounted]:
	return [CrossingBeat.create(at_s, K.SWELL, 0, side)]


func _at_the_lashings(crossing: Crossing, body: PlayerBody) -> void:
	body.global_position = crossing.swell.spot_of(crossing, crossing.peer_of(body))


func test_the_numbers_and_words_live_in_data() -> void:
	assert_gt(tuning.lead_s, 3.0, "a readable warning")
	assert_between(tuning.shove_tiles, 2.0, 3.0)
	assert_gt(tuning.hit, 0.0)
	# con-mas-cuento: the plain way of each line, its first pair; the others may take the row's second line
	# (test_letra_entera).
	for ways: PackedStringArray in [tuning.from_west, tuning.from_east, tuning.holding, tuning.tied, tuning.held, tuning.swept]:
		var pair: PackedStringArray = ways.slice(0, 2)
		assert_eq(pair.size(), 2)
		assert_lte(pair[0].length(), 38, "fits the crossing's 320 px line: " + pair[0])
		assert_lte(pair[1].length(), 38, "fits the crossing's 320 px line: " + pair[1])
	var text := HudText.load_default()
	assert_eq(text.prompt_verbs.get(&"brace", PackedStringArray()).size(), 2)
	assert_eq(text.prompt_labels.get(&"brace", PackedStringArray()).size(), 2)


func test_a_swell_beat_travels_like_any_beat() -> void:
	var beat := CrossingBeat.create(20.0, K.SWELL, 0, EAST)
	var back := CrossingBeat.from_array(beat.to_array())
	assert_not_null(back)
	assert_eq(back.kind, K.SWELL)
	assert_eq(back.side(), EAST)
	assert_null(CrossingBeat.from_array([20.0, int(K.SWELL), 0, 2]), "a side is west or east")
	assert_null(CrossingBeat.from_array([20.0, int(K.SWELL), 3, 0]), "a swell rides no lane")
	assert_false(beat.is_lane_beat())


func test_solo_it_is_called_before_it_lands_and_only_then_can_be_held() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _swell(20.0, WEST))
	var body := crossing.body_of(1)
	var hud := crossing.get_node(^"Hud") as CrossingHud
	_at_the_lashings(crossing, body)
	CrossingRig.run(crossing, 20.0 - tuning.lead_s - 1.0)
	assert_null(crossing.swell.coming(crossing), "not yet called")
	assert_eq(hud.current_line("es"), "")
	CrossingRig.run(crossing, 1.1)
	assert_not_null(crossing.swell.coming(crossing))
	assert_eq(hud.current_line("es"), tuning.from_west[0])
	assert_eq(hud.current_line("en"), tuning.from_west[1])
	var look: CrossingSwellLook = null
	for child: Node in crossing.get_children():
		if child is CrossingSwellLook:
			look = child
	assert_not_null(look)
	var first_x: float = look.crest_x()
	assert_lt(first_x, crossing.deck_rect().position.x, "the crest comes from the west")
	CrossingRig.run(crossing, 2.0)
	assert_gt(look.crest_x(), first_x, "and closes on the deck")
	var brace: BracePoint = null
	for child: Node in crossing.get_children():
		if child is BracePoint:
			brace = child
	assert_true(brace.enabled and brace.usable_by(body), "the lashings offer the hold while a swell comes")
	assert_eq(brace.prompt_id_for(body), &"brace")
	assert_gt(brace.priority, crossing.tuning.pull_priority, "holding on comes before the other jobs in reach")
	CrossingRig.run(crossing, tuning.lead_s)
	assert_false(brace.enabled, "and not once it has landed")


func test_solo_holding_on_saves_the_rider_and_the_raft() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _swell(20.0, WEST))
	var body := crossing.body_of(1)
	_at_the_lashings(crossing, body)
	CrossingRig.run(crossing, 18.0)
	CrossingRig.hold(crossing, body, 2.5)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "still on their feet")
	assert_eq(crossing.integrity.value, 100.0, "and the raft took nothing")
	assert_almost_eq(crossing.steer.position, tuning.shove_tiles - 0.5 * crossing.tuning.pull_back_tiles_per_s, 0.11, "shoved east by a swell from the west")
	assert_true(crossing.swell.landed.has(0))
	assert_eq(crossing.swell.landed[0], [], "nobody swept")
	assert_eq((crossing.get_node(^"Hud") as CrossingHud).current_line("es"), tuning.held[0])
	assert_false(crossing.swell.is_holding(1), "the hold ends with the swell")
	CrossingRig.release(crossing, body)


func test_solo_not_holding_on_is_swept_off_and_the_raft_takes_it() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _swell(20.0, EAST))
	var body := crossing.body_of(1)
	var energy: float = body.meters.energy
	CrossingRig.run(crossing, 20.1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER, "lost their footing")
	assert_eq(crossing.integrity.value, 100.0 - tuning.hit)
	assert_lt(body.meters.energy, energy)
	assert_lt(crossing.steer.position, -tuning.shove_tiles + 0.2, "shoved west by a swell from the east")
	assert_eq(crossing.swell.landed[0], [1])
	assert_eq((crossing.get_node(^"Hud") as CrossingHud).current_line("es"), tuning.swept[0])


func test_solo_letting_go_before_it_lands_does_not_count() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _swell(20.0, WEST))
	var body := crossing.body_of(1)
	_at_the_lashings(crossing, body)
	CrossingRig.run(crossing, 16.0)
	CrossingRig.hold(crossing, body, 2.0)
	assert_true(crossing.swell.is_holding(1))
	CrossingRig.release(crossing, body)
	assert_false(crossing.swell.is_holding(1))
	CrossingRig.run(crossing, 2.5)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER)
	assert_eq(crossing.integrity.value, 100.0 - tuning.hit)


func test_solo_a_tied_rider_is_safe_and_so_is_the_raft() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _swell(20.0, WEST))
	crossing.tie(1)
	CrossingRig.run(crossing, 20.5)
	assert_eq(crossing.rider_state(1), Crossing.Rider.TIED)
	assert_eq(crossing.integrity.value, 100.0)
	assert_gt(crossing.steer.position, 0.0, "the raft is shoved all the same")


func test_solo_falling_to_a_swell_drops_what_was_in_hand() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _swell(20.0, WEST))
	var body := crossing.body_of(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"rope", 1)
	body.held_slot = 0
	CrossingRig.run(crossing, 20.1)
	assert_eq(body.inventory.count_id(&"rope"), 0)
	assert_eq(crossing.overboard.adrift.size(), 1, "lo-que-se-lleva-el-mar: the swell took it")


func test_in_a_party_one_hand_saves_the_raft_and_each_rider_saves_themselves() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 60.0, _swell(20.0, WEST))
	var holder := crossing.body_of(1)
	_at_the_lashings(crossing, holder)
	var deck := crossing.deck_rect()
	crossing.body_of(2).global_position = Vector2(deck.end.x - 4.0, deck.get_center().y)
	CrossingRig.run(crossing, 18.0)
	CrossingRig.hold(crossing, holder, 2.5)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD)
	assert_eq(crossing.rider_state(2), Crossing.Rider.IN_WATER, "the one who did not hold on is swept")
	assert_eq(crossing.integrity.value, 100.0, "one hand at the lashings saved the raft")
	assert_eq(crossing.swell.landed[0], [2])
	CrossingRig.release(crossing, holder)


func test_the_swell_state_travels_in_the_play_state() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _swell(20.0, WEST))
	CrossingRig.run(crossing, 20.1)
	var other := CrossingSwell.new()
	other.read(crossing.play_state()["swell"], crossing)
	assert_eq(other.landed[0], [1])
	other.read([{}, {99: []}], crossing)
	assert_eq(other.landed[0], [1], "an index outside the plan changes nothing")


func test_the_roll_adds_swells_without_touching_the_crossings_draws() -> void:
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var crossing_tuning := CrossingTuning.standard()
	var with_swell: int = 0
	var plans: int = 60
	for seed_value: int in plans:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var twin := RandomNumberGenerator.new()
		twin.seed = seed_value
		var plan := CrossingPlan.roll(route, DataEnums.DistanceBand.COAST, WeatherManager.sky, rng, crossing_tuning, 1)
		var again := CrossingPlan.roll(route, DataEnums.DistanceBand.COAST, WeatherManager.sky, twin, crossing_tuning, 1)
		assert_eq(plan.to_array(), again.to_array(), "the same seed rolls the same plan")
		var swells: int = 0
		var times: Array[float] = []
		for item: RefCounted in plan.events:
			var beat := item as CrossingBeat
			if beat.kind == K.SQUALL_WARN:
				continue
			if beat.kind == K.SWELL:
				swells += 1
				assert_gte(beat.time_s, crossing_tuning.calm_start_s + tuning.lead_s, "never in the calm start")
				var hit: float = plan.squall_hit_s()
				assert_false(hit >= 0.0 and beat.time_s > hit - crossing_tuning.min_gap_s and beat.time_s < hit + crossing_tuning.squall_blow_s, "never in a squall's blow")
			if not times.has(beat.time_s):
				times.append(beat.time_s)
		assert_lte(swells, tuning.max_per_crossing)
		with_swell += 1 if swells > 0 else 0
		times.sort()
		for index: int in range(1, times.size()):
			assert_gte(times[index] - times[index - 1], crossing_tuning.min_gap_s - 0.001, "the pacing's minimum gap still holds (seed %d)" % seed_value)
	assert_between(with_swell, int(plans * 0.2), int(plans * 0.8), "about the tuning's chance of plans meet a swell: %d of %d" % [with_swell, plans])
	var swim := GameState.content.get_entry(&"routes", &"binoculars_swim") as RouteData
	for seed_value: int in 20:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var plan := CrossingPlan.roll(swim, DataEnums.DistanceBand.COAST, WeatherManager.sky, rng, crossing_tuning, 1)
		for item: RefCounted in plan.events:
			assert_ne((item as CrossingBeat).kind, K.SWELL, "swimmers meet no swell")


func test_on_boards_each_rider_holds_their_own() -> void:
	FixtureRoutes.put_in()
	var crossing := CrossingRig.make(self, &"test_board", 2, 0.0, 60.0, _swell(20.0, WEST))
	assert_true(crossing.is_board_route())
	var holder := crossing.body_of(1)
	var before: float = crossing.boards[2].value
	_at_the_lashings(crossing, holder)
	CrossingRig.run(crossing, 18.0)
	CrossingRig.hold(crossing, holder, 2.5)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD)
	assert_eq(crossing.boards[1].value, before, "the held board took nothing")
	assert_eq(crossing.rider_state(2), Crossing.Rider.IN_WATER)
	assert_eq(crossing.boards[2].value, before - tuning.board_hit, "the other board took the swell")
	# a-bordo-con-nombre: nobody pulls the other in from here, so the word on their own hold stays theirs.
	assert_eq((crossing.get_node(^"Hud") as CrossingHud).current_line("es"), tuning.held[0])
	CrossingRig.release(crossing, holder)


# aguanta-ahi: the line stays with the hold, and the rope that keeps a rider safe is not undone by it.
func test_solo_holding_on_is_told_to_keep_holding() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _swell(20.0, WEST))
	var body := crossing.body_of(1)
	var hud := crossing.get_node(^"Hud") as CrossingHud
	_at_the_lashings(crossing, body)
	CrossingRig.run(crossing, 15.0)
	CrossingRig.hold(crossing, body, 1.0)
	assert_eq(hud.current_line("es"), tuning.holding[0])
	assert_eq(hud.current_line("en"), tuning.holding[1])
	CrossingRig.run(crossing, 3.5)
	assert_eq(hud.current_line("es"), tuning.holding[0], "until it lands, not for a moment")
	CrossingRig.release(crossing, body)
	CrossingRig.run(crossing, 0.1)
	assert_eq(hud.current_line("es"), tuning.from_west[0], "let go, it is called again")


func test_solo_a_tied_rider_cannot_untie_under_the_swell() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _swell(20.0, WEST))
	var body := crossing.body_of(1)
	var hud := crossing.get_node(^"Hud") as CrossingHud
	var lash: RescuePoint = null
	for child: Node in crossing.get_children():
		if child is RescuePoint and (child as RescuePoint).kind == RescuePoint.Kind.LASH:
			lash = child
	crossing.tie(1)
	_at_the_lashings(crossing, body)
	assert_true(lash.usable_by(body), "before it is called they may untie")
	CrossingRig.run(crossing, 20.0 - tuning.lead_s + 0.1)
	assert_eq(hud.current_line("es"), tuning.tied[0], "told they are safe as they are")
	assert_false(lash.usable_by(body), "the key that holds on does not untie them")
	CrossingRig.hold(crossing, body, 3.0)
	CrossingRig.release(crossing, body)
	assert_eq(crossing.rider_state(1), Crossing.Rider.TIED)
	CrossingRig.run(crossing, tuning.lead_s)
	assert_eq(crossing.rider_state(1), Crossing.Rider.TIED, "and it passed over them")
	assert_eq(crossing.integrity.value, 100.0)
	assert_true(lash.usable_by(body), "once it has landed they may untie again")


func test_solo_tied_the_squall_says_to_stay_tied() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(20.0, K.SQUALL)] as Array[RefCounted])
	var hud := crossing.get_node(^"Hud") as CrossingHud
	crossing.tie(1)
	CrossingRig.run(crossing, 10.5)
	assert_eq(hud.current_line("es"), CrossingText.standard().squall_near_tied[0])
