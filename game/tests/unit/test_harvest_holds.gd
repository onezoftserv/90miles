extends GutTest
## tuning-pass-1 "Harvest holds" and "The tour with its holds": a pick-up that is work to get is
## taken with a hold (a lobster out of its trap, rope cut off a trap or the empty raft, a plank
## dragged off the rocks, a bunch picked in the thicket); what lies on the sand by the landing is
## still a press. The collect-everything tour of a reef, walking plus holds, is about 150 s (the
## design review's target; walking alone is 73–102 s). The session cases have exactly 1 player,
## offline (no hosting, no port, no second peer).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const TUNING: CraftingTuning = preload("res://resources/crafting_tuning.tres")
const SEEDS: int = 20
## Seconds of the tour with its holds on the first reef of 20 runs (island 3: nothing thinned).
## Measured 2026-12-10 on Linux, Godot 4.7.2: 131–164 s, median 150 (walking 73–102, median 93;
## holds 57–63, median 57: 47 s of pick-ups, 10 s of climbing, 6 s more with a thicket).
## Re-pinned 2026-12-10 (reef-growth): island 3 is now the journey's first, smallest reef (96×72,
## four or five zones), so its tour is shorter on purpose: measured 105–130 s, median 118 (walking
## 48–70, median 61; holds unchanged). It was (120, 175) with a median in (140, 160); the later
## reefs' longer tours (medians 150, 173 and 196 s) are pinned in test_reef_growth.gd.
## Re-pinned 2026-12-11 (islas-grandes): island 3 grew to 112×84 with 1,900 to 2,300 land cells
## (owner, 2026-12-11), so its tour is longer again: measured 105–148 s, median 131 (walking 48–85,
## median 74; holds unchanged). It was (90, 140) with a median in (108, 130); the target for the
## first reef is now 130 to 170 s (test_reef_growth.gd).
const TOUR_BAND_S: Vector2 = Vector2(95.0, 175.0)
const TOUR_MEDIAN_BAND_S: Vector2 = Vector2(125.0, 170.0)

var island: GeneratedIsland


func before_all() -> void:
	island = ReefSamples.island(1)


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()


# `layout` furnished as island `journey_index` of the journey (1 is the sandbar).
func _placed(layout: IslandLayoutData, journey_index: int) -> SandbarIsland:
	var session := CrossingRig.make_session(self, 1)
	var scene := ISLAND_SCENE.instantiate() as SandbarIsland
	scene.layout = layout
	scene.journey_index = journey_index
	scene.with_creatures = false
	session.get_parent().add_child(scene)
	autofree(scene)
	session.terrain = scene.terrain
	scene.furnish(session)
	scene.place_pickups(session)
	return scene


func _group_of(scene: SandbarIsland, item: WorldItem) -> StringName:
	for pickup: Dictionary in scene.built.pickups:
		if IslandLayout.cell_center(pickup["cell"]).distance_to(item.position) < 1.0 and pickup["item_id"] == item.item_id:
			return pickup["group"]
	return &""


func test_the_shipped_holds() -> void:
	assert_eq(TUNING.harvest_hold(&"traps", &"lobster"), 5.0, "a lobster out of its trap")
	assert_eq(TUNING.harvest_hold(&"traps", &"rope"), 3.0, "rope cut off a trap")
	assert_eq(TUNING.harvest_hold(&"wreck", &"rope"), 4.0, "rope cut off the empty raft")
	assert_eq(TUNING.harvest_hold(&"wreck", &"driftwood"), 3.0, "a plank off the empty raft")
	assert_eq(TUNING.harvest_hold(&"rocks", &"driftwood"), 3.0, "driftwood dragged off the far rocks")
	assert_eq(TUNING.harvest_hold(&"uvero", &"sea_grapes"), 1.5, "a bunch picked in the thicket")
	# la-medida (2026-12-12): the late reefs' far arms.
	assert_eq(TUNING.harvest_hold(&"monte", &"dry_grass"), 1.5, "a sheaf pulled out of the far scrub")
	assert_eq(TUNING.harvest_hold(&"monte", &"hicaco"), 1.0, "hicacos picked off the far bushes")
	for group: StringName in [&"beach", &"flotsam", &"scrub", &"limestone_cave", &"hut", &"dune", &"post", &"cache", &""]:
		assert_eq(TUNING.harvest_hold(group, &"driftwood"), 0.0, "%s: a press" % group)
		assert_eq(TUNING.harvest_hold(group, &"rope"), 0.0, "%s: a press" % group)


func test_an_item_entry_wins_over_its_group_and_a_negative_hold_is_none() -> void:
	var tuning := CraftingTuning.new()
	tuning.harvest_hold_s = {"traps": 2.0, "traps/lobster": 6.0, "wreck": -3.0}
	assert_eq(tuning.harvest_hold(&"traps", &"lobster"), 6.0)
	assert_eq(tuning.harvest_hold(&"traps", &"rope"), 2.0)
	assert_eq(tuning.harvest_hold(&"wreck", &"rope"), 0.0)
	assert_eq(tuning.harvest_hold(&"beach", &"rope"), 0.0)


func test_solo_a_reefs_pick_ups_carry_their_holds() -> void:
	# salpreso (2026-12-10): a reef (island 3 on) also has its salt crusts, host-laid outside the
	# layout's groups and scraped with the food tuning's hold (island-generation "Salt crusts and
	# the old net"); every other pick-up keeps the harvest table's hold.
	var food: FoodTuning = FoodTuning.standard()
	var scene := _placed(island.layout, 3)
	var held: Dictionary[String, int] = {}
	var seen: int = 0
	var crusts: int = 0
	for node: Node in scene._session.pickups.get_children():
		var item := node as WorldItem
		if item == null:
			continue
		seen += 1
		var group: StringName = _group_of(scene, item)
		var wanted: float = TUNING.harvest_hold(group, item.item_id)
		if group.is_empty() and item.item_id == food.salt_item_id:
			wanted = food.salt_hold_s
			crusts += 1
		assert_eq(item.harvest_hold_s, wanted, "%s in %s" % [item.item_id, group])
		assert_eq(item.interactable.hold_time_s, wanted, "the hold the player and the HUD's ring read")
		if wanted > 0.0:
			held["%s/%s" % [group, item.item_id]] = held.get("%s/%s" % [group, item.item_id], 0) + 1
	assert_gt(seen, 15)
	assert_between(crusts, 1, food.salt_spots, "the reef's salt crusts")
	assert_eq(food.salt_hold_s, 3.0, "a crust is scraped for 3 s from island 3")
	# el-recorte (2026-12-13): island 3 keeps 0.7 of its food, so the traps' 2 lobsters round to 1
	# (1.4; it was 2 at la-sequia's 0.8). Rope is the raft's and never thins.
	assert_eq(held.get("traps/lobster", 0), 1)
	assert_eq(held.get("traps/rope", 0), 6)
	assert_eq(held.get("wreck/driftwood", 0), 3)
	assert_eq(held.get("wreck/rope", 0), 1)
	assert_eq(held.get("rocks/driftwood", 0), 2)


func test_solo_nothing_on_the_first_two_islands_takes_a_hold() -> void:
	var layouts: Array[IslandLayoutData] = [SANDBAR, COAST_CAY]
	for at: int in layouts.size():
		var layout: IslandLayoutData = layouts[at]
		var scene := _placed(layout, at + 1)
		for node: Node in scene._session.pickups.get_children():
			var item := node as WorldItem
			if item != null and not item.concealed:
				assert_eq(item.interactable.hold_time_s, 0.0, "%s on %s is a press" % [item.item_id, layout.id])


func test_solo_a_lobster_comes_out_of_its_trap_after_the_hold_and_not_before() -> void:
	var scene := _placed(island.layout, 3)
	var session: CoopSession = scene._session
	var body: PlayerBody = session.body(CoopSession.HOST_ID)
	var lobster: WorldItem = null
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == &"lobster":
			lobster = item
			break
	assert_not_null(lobster)
	body.auto_advance = false
	body.player_input.enabled = false
	body.global_position = lobster.global_position
	body.intent = MoveIntent.new()
	body.advance(0.1)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for step: int in 45:
		body.advance(0.1)
	assert_eq(body.inventory.count_id(&"lobster"), 0, "4.5 s of 5")
	for step: int in 8:
		body.advance(0.1)
	assert_eq(body.inventory.count_id(&"lobster"), 1, "out after the hold")


func test_a_spawned_hold_is_bounded() -> void:
	var session := CrossingRig.make_session(self, 1)
	var item: WorldItem = session.spawn_pickup(&"rope", 1, Vector2(40, 40), 1000.0)
	assert_eq(item.harvest_hold_s, WorldItem.MAX_HARVEST_HOLD_S)
	var plain: WorldItem = session.spawn_pickup(&"rope", 1, Vector2(60, 40))
	assert_eq(plain.interactable.hold_time_s, 0.0)


func test_the_tour_with_its_holds_is_about_150_s() -> void:
	var tours: Array[float] = []
	var walks: Array[float] = []
	var holds: Array[float] = []
	for run_seed: int in range(1, SEEDS + 1):
		var built: IslandLayout = ReefSamples.island(run_seed).built
		var walk: float = ReefSamples.tour_seconds(built)
		var hold: float = ReefSamples.tour_hold_seconds(built, ReefSamples.island(run_seed).layout.climb_hold_s)
		walks.append(walk)
		holds.append(hold)
		tours.append(walk + hold)
		assert_between(walk + hold, TOUR_BAND_S.x, TOUR_BAND_S.y, "run seed %d: walking %.0f s and holds %.0f s" % [run_seed, walk, hold])
	tours.sort()
	walks.sort()
	holds.sort()
	gut.p("tour with holds %.0f-%.0f s (median %.0f); walking %.0f-%.0f (median %.0f); holds %.0f-%.0f (median %.0f)" % [
		tours[0], tours[-1], tours[tours.size() / 2], walks[0], walks[-1], walks[walks.size() / 2], holds[0], holds[-1], holds[holds.size() / 2]])
	assert_between(tours[tours.size() / 2], TOUR_MEDIAN_BAND_S.x, TOUR_MEDIAN_BAND_S.y, "the median tour")
