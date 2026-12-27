extends GutTest
## la-balsa-de-al-lao (crossing "The other balseros' raft") with exactly 1 player, offline (no hosting,
## no port, no second peer), on a bare session, plus the pure rules: their raft is a flotsam piece that
## only its own dice put in a plan, after every other draw; hailed from the rail it cheers the rider and
## rows on; the run that helped them gets a gift; the run that robbed them cannot hail them; and a
## client's crossing mirrors what happened. Its art is the run's own people on a raft.

const K := CrossingBeat.Kind
const PIECE: StringName = &"otra_balsa"
const HELPED: StringName = &"balseros_ayudados"
const ROBBED: StringName = &"balseros_robados"

var tuning: EncounterTuning = EncounterTuning.of(CrossingTuning.standard(), PIECE)
var session: CoopSession


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


static func _piece() -> int:
	return CrossingTuning.standard().flotsam_items.find(PIECE)


# A crossing whose plan holds their raft at 40 s, `lane` tiles to the east, in a run with `flags`.
func _crossing(flags: Array[StringName] = [], lane: int = 6) -> Crossing:
	session = CrossingRig.make_session(self, 1)
	for flag: StringName in flags:
		session.run_record.set_flag(flag)
	return CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 80.0, [CrossingBeat.create(40.0, K.FLOTSAM, lane, _piece())] as Array[RefCounted])


func _line(crossing: Crossing) -> String:
	return crossing.encounter_line("es")


func test_the_words_fit_and_are_in_both_languages() -> void:
	assert_not_null(tuning)
	var pairs: Array[PackedStringArray] = [tuning.piece_name, tuning.sight_line, tuning.taken_line, tuning.lost_line]
	for mood: EncounterMood in tuning.moods:
		pairs.append_array([mood.sight_line, mood.lost_line])
		if not mood.closed:
			pairs.append(mood.taken_line)
		for gift: StringName in mood.gifts:
			assert_not_null(GameState.content.get_entry(&"items", gift), String(gift))
	for pair: PackedStringArray in pairs:
		assert_eq(pair.size() % 2, 0, "Spanish then English, in each of its ways")
		for line: String in pair:
			assert_lte(HudStyle.wrap(line, CrossingHud.line_width()).size(), CrossingHud.LINE_ROWS, "the crossing's line fits: %s" % line)


func test_its_own_dice_move_nothing_else_in_the_plan() -> void:
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var with_raft := CrossingTuning.standard()
	var without := with_raft.duplicate() as CrossingTuning
	var others: Array[EncounterTuning] = []
	for encounter: EncounterTuning in with_raft.encounters:
		if encounter != tuning:
			others.append(encounter)
	without.encounters = others
	var met: int = 0
	for seed_value: int in 200:
		for left: int in [1, 4]:
			var plans: Array[CrossingPlan] = []
			for each: CrossingTuning in [with_raft, without]:
				var rng := RandomNumberGenerator.new()
				rng.seed = seed_value
				plans.append(CrossingPlan.roll(route, DataEnums.DistanceBand.COAST, WeatherManager.sky, rng, each, 1, Journey.stage(left), false, left))
			var at: int = plans[0].find_piece(_piece())
			if at >= 0:
				met += 1
				assert_eq(left, 4, "never off the sandbar")
				assert_between(absi(plans[0].beat_at(at).lane), tuning.lanes.x, tuning.lanes.y, "clear of the deck")
			var kept: Array = plans[0].events.filter(func(beat: CrossingBeat) -> bool: return beat.kind != K.FLOTSAM or beat.extra != _piece()).map(func(beat: CrossingBeat) -> String: return "%s" % [[beat.time_s, beat.kind, beat.lane, beat.extra]])
			var plain: Array = plans[1].events.map(func(beat: CrossingBeat) -> String: return "%s" % [[beat.time_s, beat.kind, beat.lane, beat.extra]])
			assert_eq(kept, plain, "seed %d leaving island %d" % [seed_value, left])
	assert_between(met, 10, 50, "about one crossing in seven: %d of 200" % met)


func test_solo_strangers_are_hailed_from_the_rail_and_row_on() -> void:
	var crossing := _crossing()
	var body := session.body(1)
	body.meters.morale = 50.0
	CrossingRig.run(crossing, 36.0)
	assert_eq(_line(crossing), tuning.sight_line[0], "in sight")
	var beat := crossing.plan.beat_at(0)
	var point := crossing.get("_grab_points").get(0) as RescuePoint
	assert_true(point.enabled)
	assert_eq(point.prompt_id_for(body), &"hail_raft")
	assert_eq(point.prompt_target(body, "es"), "los otros balseros")
	assert_almost_eq(point.global_position.x, crossing.deck_rect().end.x, 0.01, "at the rail on their side")
	var carried: int = body.inventory.count_id(&"inner_tube")
	var morale: float = body.meters.morale
	assert_true(crossing.take_flotsam(0, 1))
	assert_almost_eq(body.meters.morale, morale + tuning.cheer, 0.01)
	assert_eq(body.inventory.count_id(&"inner_tube"), carried)
	assert_eq(_line(crossing), tuning.taken_line[0])
	assert_true(crossing.beat_shown(beat), "they row on, still on the sea")
	assert_false(crossing.take_flotsam(0, 1), "once")
	crossing.queue_free()


func test_solo_nobody_raised_a_hand() -> void:
	var crossing := _crossing()
	var body := session.body(1)
	CrossingRig.run(crossing, 36.0)
	# al-pasar-la-ola: only of who was read of on the row does it say how it went.
	(crossing.get_node(^"Hud") as CrossingHud)._process(0.0)
	CrossingRig.run(crossing, 3.0)
	var met := crossing.encounter_of(PIECE)
	for second: int in 20:
		if met.state == CrossingEncounter.LOST:
			break
		CrossingRig.run(crossing, 1.0)
	assert_eq(met.state, CrossingEncounter.LOST)
	assert_eq(_line(crossing), tuning.lost_line[0])
	assert_gt(body.meters.morale, 90.0, "it costs nothing")
	crossing.queue_free()


func test_solo_the_ones_you_helped_throw_you_something() -> void:
	var crossing := _crossing([HELPED])
	var body := session.body(1)
	PeopleRig.empty_hands(body)
	body.meters.morale = 50.0
	CrossingRig.run(crossing, 36.0)
	var mood: EncounterMood = crossing.encounter_of(PIECE).mood(crossing)
	assert_eq(_line(crossing), mood.sight_line[0])
	var morale: float = body.meters.morale
	assert_true(crossing.take_flotsam(0, 1))
	assert_almost_eq(body.meters.morale, morale + mood.cheer, 0.01)
	var got: int = 0
	for gift: StringName in mood.gifts:
		got += body.inventory.count_id(gift)
	assert_eq(got, 1, "one gift")
	crossing.queue_free()


func test_solo_the_ones_you_robbed_row_away() -> void:
	var crossing := _crossing([HELPED, ROBBED])
	var body := session.body(1)
	CrossingRig.run(crossing, 36.0)
	var met := crossing.encounter_of(PIECE)
	var mood: EncounterMood = met.mood(crossing)
	assert_true(mood.closed, "robbed weighs more than helped")
	assert_eq(_line(crossing), mood.sight_line[0])
	assert_false((crossing.get("_grab_points").get(0) as RescuePoint).enabled, "nobody to hail")
	assert_false(crossing.take_flotsam(0, 1))
	assert_eq(met.state, 0)
	body.meters.morale = 80.0
	for second: int in 25:
		if met.state == CrossingEncounter.LOST:
			break
		CrossingRig.run(crossing, 1.0)
	assert_eq(_line(crossing), mood.lost_line[0])
	assert_lt(body.meters.morale, 80.0 - mood.sorrow + 0.5)
	crossing.queue_free()


func test_a_client_mirrors_the_hail() -> void:
	var crossing := _crossing()
	CrossingRig.run(crossing, 38.0)
	var met := CrossingEncounter.new(tuning)
	met.read([1, crossing.elapsed_s], crossing)
	assert_eq(met.line_for(crossing, "es"), tuning.taken_line[0])
	# lo-ya-dicho: hailed long before this peer joined: no line now.
	var late := CrossingEncounter.new(tuning)
	late.read([1, crossing.elapsed_s - tuning.line_s - 1.0], crossing)
	assert_eq(late.state, 1)
	assert_eq(late.line_for(crossing, "es"), "")
	crossing.queue_free()


func test_their_raft_is_drawn_with_the_runs_people() -> void:
	var crossing := _crossing()
	CrossingRig.run(crossing, 39.0)
	var look: Dictionary = (crossing.get_node(^"Hazards") as CrossingHazards).piece_look(crossing.plan.beat_at(0))
	assert_eq((look["texture"] as Texture2D).get_size(), Vector2(OtherRaftArt.SIZE))
	assert_null(look["ring"], "a raft rides on the water, not in a ring")
	var two := OtherRaftArt.texture([&"otros_balseros", &"balsero_gorra"] as Array[StringName])
	var three := OtherRaftArt.texture([&"otros_balseros", &"balsero_gorra", &"balsera_trenza"] as Array[StringName])
	assert_ne(two.get_image().get_data(), three.get_image().get_data(), "everybody aboard is drawn")
	crossing.queue_free()
