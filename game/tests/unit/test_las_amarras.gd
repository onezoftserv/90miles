extends GutTest
## la-travesia "Las amarras" (crossing): what an arrival takes off the beached raft, the launch that
## warns under 50 and is refused under 30, and the lone player who is never stranded. Every case has
## exactly 1 player, offline (no hosting, no port, no second peer), on a generated reef.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const MEND: StringName = &"raft_mend"

var island: SandbarIsland
var session: CoopSession
var body: PlayerBody
var refused: Array = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	refused.clear()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# A solo session on the reef of run seed 1 (island 3) with its pick-ups laid and a raft beached at
# `integrity`.
func _on_the_reef(integrity: float) -> Raft:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = ReefSamples.island(1).layout
	island.journey_index = 3
	island.with_creatures = false
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.furnish(session)
	session.start()
	island.beach_raft(integrity)
	island.place_pickups(session)
	body = session.body(1)
	body.player_input.enabled = false
	body.global_position = IslandLayout.cell_center(island.built.landing_cells()[0])
	(session.get_node("Routes") as IslandRoutes).launch_refused.connect(func(route_id: StringName, peer: int) -> void: refused.append([route_id, peer]))
	return session.get_node_or_null("Raft") as Raft


# Whether the lone player can walk from where they stand to `to` (the island's own path grid).
func _can_walk_to(to: Vector2) -> bool:
	var nav := CreatureNav.build(island.built.terrain, island.built.size)
	return not nav.land.get_id_path(CreatureNav.cell_of(body.global_position), CreatureNav.cell_of(to)).is_empty()


# The player walks to one pick-up of `item_id` and takes it. False when none can be reached.
func _fetch(item_id: StringName) -> bool:
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.item_id != item_id or item.is_queued_for_deletion():
			continue
		if not _can_walk_to(item.global_position):
			continue
		body.global_position = item.global_position
		item.interactable.interacted.emit(body)
		return true
	return false


func _mend(raft: Raft) -> bool:
	if not _can_walk_to(raft.work_point.global_position):
		return false
	body.global_position = raft.work_point.global_position
	if not session.craft_for(CoopSession.HOST_ID, MEND, session.get_path_to(raft)):
		return false
	var job := raft.job
	job.deposit(body)
	if not body.crafter.start_work(job):
		return false
	body.crafter.advance(10.0)
	return true


func _launch(raft: Raft) -> bool:
	body.global_position = raft.global_position
	return session.start_route_for(CoopSession.HOST_ID, &"raft")


func test_the_wear_is_30_and_5_more_a_stage_never_below_0() -> void:
	var tuning := CrossingTuning.standard()
	assert_eq(tuning.lashing_wear, 30.0)
	assert_eq(tuning.lashing_wear_per_stage, 5.0)
	assert_eq(tuning.launch_warn_below, 50.0)
	assert_eq(tuning.launch_refuse_below, 30.0)
	var by_stage: Array[float] = []
	for stage: int in 5:
		by_stage.append(tuning.wear_at(stage))
	assert_eq(by_stage, [30.0, 35.0, 40.0, 45.0, 50.0] as Array[float])
	assert_eq(tuning.worn(100.0, 0), 70.0)
	assert_eq(tuning.worn(48.0, 2), 8.0)
	assert_eq(tuning.worn(20.0, 0), 0.0, "never below 0")
	assert_eq(tuning.wear_at(Journey.stage(1)), 30.0, "leaving the sandbar")
	assert_eq(tuning.wear_at(Journey.stage(5)), 45.0, "leaving the third reef")


func test_a_solo_raft_at_30_launches_and_one_at_29_is_refused() -> void:
	var raft := _on_the_reef(30.0)
	assert_false(IslandRoutes.too_loose(30.0))
	assert_true(IslandRoutes.loose(30.0), "but it warns")
	assert_true(_launch(raft), "30 still launches")
	assert_eq(refused, [], "nothing refused")


func test_a_solo_raft_under_30_does_not_launch_and_spends_nothing() -> void:
	var raft := _on_the_reef(29.0)
	assert_false(_launch(raft), "the launch is refused")
	assert_eq(refused, [[&"raft", 1]], "and says so once")
	assert_same(session.get_node_or_null("Raft"), raft, "the raft still lies there")
	assert_eq(raft.integrity, 29.0)
	var routes := session.get_node("Routes") as IslandRoutes
	assert_false(routes.has_left(1), "nobody left")
	assert_false(body.left_island)


func test_the_prompt_warns_under_50_and_refuses_under_30() -> void:
	var raft := _on_the_reef(100.0)
	var words := HudText.load_default()
	var warning: String = words.line(&"raft_warning", "es")
	var refusal: String = CrossingText.pick(CrossingText.standard().raft_refused, "es")
	assert_eq(refusal, "La balsa no aguanta otro viaje: remiéndala por el lao de tierra.")
	assert_eq(CrossingText.pick(CrossingText.standard().raft_refused, "en"), "The raft won't take another trip: mend it from the land side.")
	raft.integrity = 50.0
	var lines: PackedStringArray = InteractPrompt.raft_lines(raft, words, "es")
	assert_false(lines.has(warning), "50 does not warn")
	assert_false(lines.has(refusal))
	raft.integrity = 49.0
	lines = InteractPrompt.raft_lines(raft, words, "es")
	assert_true(lines.has(warning), "49 warns")
	assert_false(lines.has(refusal))
	raft.integrity = 29.0
	lines = InteractPrompt.raft_lines(raft, words, "es")
	assert_true(lines.has(refusal), "29 is refused")
	assert_false(lines.has(warning), "one line, not two")
	# A fitted raft reads the same lines: the rule is the integrity, not a share of the maximum.
	raft.max_integrity = 120.0
	raft.integrity = 55.0
	assert_false(InteractPrompt.raft_lines(raft, words, "es").has(warning), "55 of 120 no longer warns")


## The solo guarantee: a lone player whose raft arrives under 30 walks to the reef's driftwood and
## rope, mends at the work point and launches.
func test_a_lone_player_with_a_refused_raft_mends_and_launches() -> void:
	var raft := _on_the_reef(CrossingTuning.standard().worn(40.0, 1))
	assert_eq(raft.integrity, 5.0, "a raft that ended at 40 arrives at 5")
	assert_false(_launch(raft), "refused on arrival")
	body.global_position = IslandLayout.cell_center(island.built.landing_cells()[0])
	var mends: int = 0
	while IslandRoutes.too_loose(raft.integrity) and mends < 8:
		assert_true(_fetch(&"driftwood"), "driftwood can be reached on foot")
		assert_true(_fetch(&"rope"), "rope can be reached on foot")
		assert_true(_mend(raft), "the mend is worked at the work point")
		mends += 1
	# Re-pinned 2026-12-10 (tuning-pass-1): a mend gives +35, it was +20 (two mends: 5, 25, 45).
	assert_eq(mends, 1, "one mend: 5, 40")
	assert_eq(raft.integrity, 40.0)
	assert_true(_launch(raft), "the mended raft launches")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


## Every generated reef holds what one player needs to take a raft from 1 to the launch line (2
## mends), within walking reach of the landing.
func test_every_reef_holds_two_mends_a_lone_player_can_reach() -> void:
	for run_seed: int in range(1, 21):
		var generated: GeneratedIsland = ReefSamples.island(run_seed)
		var nav := CreatureNav.build(generated.built.terrain, generated.built.size)
		var from: Vector2 = IslandLayout.cell_center(generated.built.landing_cells()[0])
		var reach: Dictionary[StringName, int] = {&"driftwood": 0, &"rope": 0}
		for spec: Dictionary in generated.built.pickups:
			if reach.has(spec["item_id"]) and not nav.land.get_id_path(CreatureNav.cell_of(from), spec["cell"]).is_empty():
				reach[spec["item_id"]] += spec["count"]
		assert_gte(reach[&"driftwood"], 2, "seed %d driftwood in reach" % run_seed)
		assert_gte(reach[&"rope"], 2, "seed %d rope in reach" % run_seed)


# --- tuning-pass-2 "Las amarras aguantan" ---------------------------------------------------------

func test_a_raft_that_set_out_whole_is_never_lost_to_the_wear() -> void:
	var tuning := CrossingTuning.standard()
	assert_eq(tuning.lashing_wear_floor, 10.0)
	assert_eq(tuning.lashing_hold_fraction, 0.9)
	assert_true(tuning.held_whole(90.0, 100.0))
	assert_true(tuning.held_whole(104.0, 115.0), "a fitted raft: 90% of its own maximum")
	assert_false(tuning.held_whole(103.0, 115.0))
	assert_false(tuning.held_whole(89.0, 100.0))
	assert_false(tuning.held_whole(100.0, 0.0), "no maximum known: not held")
	# One rock and a squall took 70 of a whole raft; the wear (45 at stage 3) would have lost it.
	assert_eq(tuning.worn(30.0, 3, 100.0, 100.0), 10.0, "held at the floor")
	assert_eq(tuning.worn(30.0, 3, 80.0, 100.0), 0.0, "a raft that set out at 80 is lost as before")
	assert_eq(tuning.worn(30.0, 3), 0.0, "and so is one whose start is not known")
	assert_eq(tuning.worn(4.0, 0, 100.0, 100.0), 4.0, "never more than the sea left")
	assert_eq(tuning.worn(100.0, 0, 100.0, 100.0), 70.0, "above the floor the wear is the wear")


func test_a_crossing_result_carries_what_the_raft_set_out_with() -> void:
	var integrity := VesselIntegrity.create(95.0, 100.0)
	integrity.hit(40.0)
	assert_eq(integrity.started, 95.0, "hits do not change it")
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = integrity.value
	result.maximum = integrity.maximum
	result.launched = integrity.started
	var back := CrossingResult.from_dict(result.to_dict())
	assert_not_null(back)
	assert_eq(back.launched, 95.0)
	var old: Dictionary = result.to_dict()
	old.erase("launched")
	assert_eq(CrossingResult.from_dict(old).launched, 0.0, "an older result reads as not whole")


func test_solo_the_prompt_says_when_the_raft_would_set_out_whole() -> void:
	var raft := _on_the_reef(100.0)
	var words := HudText.load_default()
	var whole: String = words.line(&"raft_whole", "es")
	assert_eq(whole, "Entera: las amarras aguantan.")
	assert_eq(words.line(&"raft_whole", "en"), "Whole: the lashings will hold.")
	assert_true(InteractPrompt.raft_lines(raft, words, "es").has(whole), "100 of 100")
	raft.integrity = 90.0
	assert_true(InteractPrompt.raft_lines(raft, words, "es").has(whole), "90 of 100")
	raft.integrity = 89.0
	assert_false(InteractPrompt.raft_lines(raft, words, "es").has(whole), "89 is not whole")
	raft.integrity = 40.0
	assert_false(InteractPrompt.raft_lines(raft, words, "es").has(whole), "a warning, not both")
