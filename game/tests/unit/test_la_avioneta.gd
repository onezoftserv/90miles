extends GutTest
## la-avioneta, the plane's data and rules on their own (island-generation "The patrol plane";
## content-data "The patrol plane's data"; crossing "The American cutter"; npcs-dialogue "The American
## capture"): where it may come, its passes, what it drops, the American cutter's beat, window, numbers,
## lines and hull, and the lieutenant's scene.

const TILE: float = 16.0
const PIECE: StringName = &"patrol_plane"
const K := CrossingBeat.Kind
## The crossing's line row: two rows of 40 glyphs.
const ROW_GLYPHS: int = 80

var tuning: AvionetaTuning = AvionetaTuning.standard()
var americans: CutterTuning = CutterTuning.of_americans()
var words: HudText = HudText.load_default()


func after_each() -> void:
	SetPieceSites.hold_off()


func _chain(id: StringName) -> ChainData:
	return GameState.content.get_entry(&"chains", id) as ChainData


func test_it_comes_to_the_mid_and_far_islands_only() -> void:
	var piece := AvionetaKeeper.piece_of(tuning)
	assert_not_null(piece)
	for id: StringName in [&"reef_traps", &"mangrove_maze", &"lighthouse_caridad", &"rock_colony", &"storm_family", &"wreck_freighter"]:
		assert_true(SetPieceSites.fits(piece, _chain(id)), "%s" % id)
	assert_false(SetPieceSites.fits(piece, _chain(&"final_sandbar")), "never before the Strait, which has its own cutter")
	assert_false(SetPieceSites.fits(piece, null), "nor a drawn island")
	SetPieceSites.unpin_all()
	assert_false(SetPieceSites.rolled(piece, 0, 4), "never at run seed 0")
	var stood: int = 0
	for run_seed: int in range(1, 501):
		stood += 1 if SetPieceSites.rolled(piece, run_seed, 4) else 0
		assert_false(SetPieceSites.rolled(piece, run_seed, 2), "never before island 3")
	assert_between(stood, 75, 125, "about one stay in five")


func test_a_pass_is_a_straight_line_over_its_point_and_the_first_is_heard_first() -> void:
	var at := Vector2(320.0, 160.0)
	var first := AvionetaPass.make(AvionetaPass.Kind.LOOK, at, 1, tuning.lead_s)
	assert_eq(first.ground_at(0.0), first.ground_at(tuning.lead_s), "it waits out of sight while it is heard")
	assert_eq(first.ground_at(0.0), at - Vector2(tuning.leg_tiles * TILE, 0.0))
	assert_almost_eq(first.ground_at(first.overhead_s()).x, at.x, 0.01)
	assert_gte(first.overhead_s(), 15.0, "time to run for cover")
	assert_true(first.over(first.duration_s()))
	var back := AvionetaPass.make(AvionetaPass.Kind.DROP, at, -1, 0.0)
	assert_gt(back.ground_at(0.0).x, at.x, "the other way")
	assert_eq(first.fall_share(first.overhead_s() + 1.0), -1.0, "nothing falls from a look")
	assert_eq(back.fall_share(back.overhead_s() - 0.1), -1.0)
	assert_almost_eq(back.fall_share(back.overhead_s() + tuning.fall_s * 0.5), 0.5, 0.01)
	assert_eq(back.fall_share(back.overhead_s() + tuning.fall_s), 1.0)
	assert_gt(back.duration_s(), back.overhead_s() + tuning.fall_s, "the box is down before it is gone")
	assert_gt(2.0 * tuning.sight_tiles / tuning.speed_tiles_s, tuning.spot_s, "it can see whoever stands under it")


func test_what_it_drops_grows_with_the_party() -> void:
	var one := tuning.drops_for(1)
	assert_eq(one, tuning.supplies)
	var four := tuning.drops_for(4)
	for id: StringName in one:
		var item := GameState.content.get_entry(&"items", id) as ItemData
		assert_not_null(item, "%s" % id)
		assert_not_null(item.sprite, "%s's icon" % id)
		assert_eq(item.spawn_weight, 0.0, "%s comes from the plane alone" % id)
		assert_eq(four[id], one[id] + 3 * tuning.per_extra_player[id])
		assert_lte(four[id], item.stack_size, "%s: one pick-up holds the box's" % id)


func test_the_box_lies_on_the_nearest_land() -> void:
	var keeper := AvionetaKeeper.new()
	keeper.land = [Vector2i(9, 9), Vector2i(3, 3), Vector2i(4, 3)] as Array[Vector2i]
	assert_eq(keeper.box_cells(IslandLayout.cell_center(Vector2i(3, 2)), 2), [Vector2i(3, 3), Vector2i(4, 3)] as Array[Vector2i])
	assert_eq(keeper.box_point(IslandLayout.cell_center(Vector2i(8, 9))), IslandLayout.cell_center(Vector2i(9, 9)))
	keeper.land = []
	assert_eq(keeper.box_point(Vector2(5.0, 6.0)), Vector2(5.0, 6.0), "no land to choose: where it saw them")
	keeper.free()


func test_the_beat_says_whose_cutter_it_is() -> void:
	for side: int in [CrossingBeat.Side.WEST, CrossingBeat.Side.EAST, CrossingBeat.CUTTER_IN_PORT]:
		var beat := CrossingBeat.from_array([20.0, K.CUTTER, 0, CrossingBeat.CUTTER_AMERICAN + side])
		assert_not_null(beat, "side %d" % side)
		assert_true(beat.is_american())
		assert_eq(beat.cutter_side(), side)
		assert_same(CutterTuning.of_beat(beat), americans)
		var own := CrossingBeat.from_array([20.0, K.CUTTER, 0, side])
		assert_false(own.is_american())
		assert_eq(own.cutter_side(), side)
		assert_same(CutterTuning.of_beat(own), CutterTuning.standard())
	assert_null(CrossingBeat.from_array([20.0, K.CUTTER, 0, 7]))
	assert_false(CrossingBeat.create(20.0, K.FLOTSAM, 0, 5).is_american())


func test_the_american_cutter_takes_the_same_window_on_its_own_side() -> void:
	var plan := CrossingPlan.create(120.0, [] as Array[RefCounted])
	var crossing_tuning := load("res://resources/crossing_tuning.tres") as CrossingTuning
	var theirs := CutterPass.beat_of(CutterPass.applied(plan, -1, crossing_tuning, americans, true))
	var ours := CutterPass.beat_of(CutterPass.applied(plan, 0, crossing_tuning))
	assert_true(theirs.is_american())
	assert_false(ours.is_american())
	assert_eq(theirs.cutter_side(), ours.cutter_side())
	assert_eq(theirs.time_s, ours.time_s)
	assert_eq(americans.window_s(), CutterTuning.standard().window_s(), "the tiger and the Strait plan round one window")


func test_its_flags_and_lines_are_there_and_fit() -> void:
	assert_true(americans.american)
	assert_true(americans.radio_flags.has(tuning.flag), "the plane's report brings it")
	assert_false(CutterTuning.standard().radio_flags.has(tuning.flag), "and not Rodríguez")
	for locale: String in ["es", "en"]:
		for key: StringName in [AvionetaKeeper.CAME_LINE, AvionetaKeeper.GONE_LINE]:
			assert_false(words.line(key, locale).is_empty(), "%s %s" % [key, locale])
		assert_false(words.flag_line(tuning.flag, locale).is_empty())
	assert_true(words.flag_line(tuning.met_flag, "es").is_empty(), "meeting it says nothing by itself")
	for lines: PackedStringArray in [americans.warn_start, americans.called_west, americans.called_east, americans.loudhailer, americans.spotted, americans.chase_hail, americans.passed, americans.lost, americans.caught, americans.in_port]:
		assert_gte(lines.size(), 2)
		for line: String in lines:
			assert_lte(line.length(), ROW_GLYPHS, line)


func test_its_hull_is_its_own_and_the_same_shape() -> void:
	var art := GuardacostasArt.standard()
	assert_not_null(art.american_cutter_frames)
	for animation: StringName in [CrossingCutterLook.CALL, CrossingCutterLook.SWEEP, CrossingCutterLook.CHASE, CrossingCutterLook.LEAVE]:
		assert_eq(art.american_cutter_frames.get_frame_count(animation), art.cutter_frames.get_frame_count(animation), "%s" % animation)
		assert_eq(art.american_cutter_frames.get_frame_texture(animation, 0).get_size(), Vector2(art.cutter_cell))


func test_the_lieutenants_scene_feeds_the_party_and_sends_it_back_with_its_fire() -> void:
	var scene := GameState.content.get_entry(&"dialogue", americans.capture_dialogue_id) as DialogueData
	assert_not_null(scene)
	var npc := GameState.content.get_entry(&"npcs", scene.npc_id) as NpcData
	assert_not_null(npc.portrait, "her portrait")
	# otra-planilla: each is told in more than one way, with one priority for them all.
	var outcomes: Dictionary[int, int] = {}
	for state: DialogueStateData in scene.states:
		for line: DialogueLineData in state.lines:
			assert_false(line.text_en.is_empty(), "%s in English" % line.id)
		if state.state != &"outcome":
			continue
		outcomes[state.priority] = outcomes.get(state.priority, 0) + 1
		assert_true(CaptureScene.travels(state))
		assert_false(CaptureScene.goes_on(state), "back, not on")
		for effect: EffectData in state.on_enter_effects:
			assert_ne(effect.kind, EffectData.Kind.TAKE_ITEMS_WITH_CAPABILITY, "she takes no matches")
	assert_eq(outcomes.size(), 2, "with the car aboard and without")
	for priority: int in outcomes:
		assert_gte(outcomes[priority], 2, "and neither always in the same words")
