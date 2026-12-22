extends GutTest
## island-generator design §7 ("Dawn refill") and la-travesia "Per head" and "The ramp": the host
## lays what the party it reads gets (the way the creature spawner reads it) and puts the seep's cups
## back when a dawn begins. Each case runs one offline session; the solo cases have exactly 1 player.
## Re-pinned 2026-12-08 (la-travesia): the reef's driftwood no longer shrinks ×0.8 per extra player
## (8, 6, 6, 6); the raft asks 2 more driftwood and 1 more rope per extra player, so an island with a
## raft site holds that many more (8, 10, 12, 14), handmade islands included, and the seep gives 2,
## 3, 4, 5 cups.
## Re-pinned 2026-12-08 (island-zones): a solo reef holds 9 rope (6 at the traps, 2 on the flotsam
## line, 1 at the empty raft), not 8, and two lobsters; the 8 driftwood lie in three places, and
## every reef has a grove.
## Re-pinned 2026-12-08 (fire-anywhere): a reef also holds 2 dry grass in the scrub, the tinder of
## a fire made without a workbench.
## Re-pinned 2026-12-10 (reef-growth): island 3 is the journey's first reef, and a first reef has
## the cave (and so the seep) only when it draws it, so the cases run on the first run seed whose
## island 3 has a cave. The counts themselves do not move.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")

var island: GeneratedIsland


func before_all() -> void:
	island = _with_cave()
	assert_not_null(island, "a first reef with a cave among run seeds 1-40")


# The first of run seeds 1-40 whose island 3 has the limestone cave.
func _with_cave() -> GeneratedIsland:
	for run_seed: int in range(1, 41):
		for placed: Dictionary in ReefSamples.island(run_seed).pois:
			if placed["id"] == &"limestone_cave":
				return ReefSamples.island(run_seed)
	return null


func before_each() -> void:
	# The counts here are at Experiencia level 0 (la-experiencia adds island extras per level).
	GameState.experiencia_level = 0
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()


# An offline session of `players` with the island `layout` furnished and its pick-ups placed.
func _placed(players: int, layout: IslandLayoutData = island.layout) -> SandbarIsland:
	var session := CrossingRig.make_session(self, players)
	var scene := ISLAND_SCENE.instantiate() as SandbarIsland
	scene.layout = layout
	scene.with_creatures = false
	session.get_parent().add_child(scene)
	autofree(scene)
	session.terrain = scene.terrain
	scene.furnish(session)
	scene.place_pickups(session)
	return scene


func _lying(scene: SandbarIsland, item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in scene._session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion():
			found.append(item)
	return found


func _units(scene: SandbarIsland, item_id: StringName) -> int:
	var units: int = 0
	for item: WorldItem in _lying(scene, item_id):
		units += item.count
	return units


func test_the_reefs_driftwood_by_party_size() -> void:
	var expected: Array[int] = [8, 10, 12, 14]
	for players: int in range(1, 5):
		var scene := _placed(players)
		assert_eq(scene._session.island_difficulty().players, players, "%d living, connected players" % players)
		assert_eq(_units(scene, &"driftwood"), expected[players - 1], "driftwood for %d players" % players)
		assert_eq(_units(scene, &"rope"), 9 + players - 1, "6 trap rope, 2 flotsam rope and the empty raft's 1, and 1 per extra player")
		assert_eq(_units(scene, &"inner_tube"), 3, "the flotsam's 2 tubes and the empty raft's 1 (la-balsa-encalla, a 70% roll this seed has), the same for any party")
		assert_eq(_units(scene, &"rain_cup"), players + 1, "the seep gives 2, 3, 4, 5 cups")
		var crewed: RecipeData = DifficultyScaling.for_players(players).crewed(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)
		for item_id: StringName in crewed.inputs:
			assert_gte(_units(scene, item_id), crewed.inputs[item_id] + (1 if item_id != &"inner_tube" else 0), "%s for a %d-player raft and one mend" % [item_id, players])


func test_party_pickups_keep_every_cell_in_reading_order() -> void:
	var three: Array[Dictionary] = SandbarIsland.party_pickups(island.built.pickups, DifficultyScaling.for_players(3), 1)
	assert_eq(three.size(), island.built.pickups.size(), "one entry per layout pick-up")
	var added: Array[int] = []
	for i: int in three.size():
		assert_eq(three[i]["cell"], island.built.pickups[i]["cell"])
		if three[i]["item_id"] == &"driftwood":
			added.append(three[i]["count"] - island.built.pickups[i]["count"])
	assert_eq(added, [1, 1, 1, 1, 0, 0, 0, 0] as Array[int], "4 more driftwood, one on each of the first cells")
	assert_eq(island.built.pickups[0]["count"], 1, "the layout's own entries are untouched")


func test_a_solo_reef_keeps_every_driftwood() -> void:
	var scene := _placed(1)
	assert_eq(_units(scene, &"driftwood"), 8)
	assert_eq(_units(scene, &"lobster"), 2, "two traps hold a lobster")
	var lying: int = 0
	for item_id: StringName in [&"driftwood", &"rope", &"inner_tube", &"plastic_jug", &"rain_cup", &"lobster", &"sea_grapes", &"dry_grass", &"chismosa_seca", &"bidon", &"flare", &"camara_bici"]:
		lying += _lying(scene, item_id).size()
	assert_eq(lying, island.built.pickups.size(), "every pick-up lies there")


func test_four_players_never_lose_the_raft() -> void:
	var scene := _placed(4)
	assert_eq(_units(scene, &"driftwood"), 14)
	assert_eq(_units(scene, &"inner_tube"), 3, "the flotsam's 2 and the empty raft's 1")
	assert_eq(_units(scene, &"rope"), 12, "6 trap rope, 2 flotsam rope, the empty raft's 1 and 3 for the party")
	assert_eq(IslandSource.hash_of(scene.layout), island.island_hash, "the island hash is the 1-player one")
	assert_eq(IslandLayoutWriter.digest(scene.layout), island.island_hash)


func test_the_coast_cay_scales_for_four_players() -> void:
	var coast := GameState.content.get_entry(&"islands", &"coast_cay") as IslandLayoutData
	var solo := _placed(1, coast)
	var four := _placed(4, coast)
	assert_eq(four._placed.size(), four.built.pickups.size(), "every handmade pick-up for 4 players")
	assert_eq(_units(four, &"driftwood"), _units(solo, &"driftwood") + 6, "6 more driftwood for a 4-player raft")
	assert_eq(_units(four, &"rope"), _units(solo, &"rope") + 3, "3 more rope")
	assert_eq(_units(four, &"nails"), _units(solo, &"nails"), "what is neither food nor the raft's stays")
	var nuts: int = 0
	for palm: Palm in four.palms:
		nuts += palm.coconuts
	# 2026-12-12, la-sequia: a full share per extra player (it was 34, 10 × 3.4, and 28, 10 × 2.8,
	# before tuning-pass-2).
	assert_eq(nuts, 40, "10 coconuts × 4")
	nuts = 0
	for palm: Palm in solo.palms:
		nuts += palm.coconuts
	assert_eq(nuts, 10, "solo keeps the layout's 10")


func test_a_late_joiner_brings_their_share() -> void:
	var scene := _placed(1)
	assert_eq(_units(scene, &"driftwood"), 8)
	var early := scene._session.get_node("RaftSite") as BuildSite
	assert_eq(early.recipe.inputs[&"driftwood"], 6, "one player's site asks for the recipe")
	early.deposited[&"driftwood"] = 6
	scene._session._add_player(7)
	scene._on_party_check()
	assert_eq(_units(scene, &"driftwood"), 10, "2 more driftwood lie on the first cells")
	assert_eq(_units(scene, &"rain_cup"), 3)
	var site := scene._session.get_node("RaftSite") as BuildSite
	assert_eq(site.recipe.inputs, {&"driftwood": 8, &"inner_tube": 2, &"rope": 4} as Dictionary[StringName, int], "the site asks for 2 more driftwood and 1 more rope")
	assert_eq(site.party, 2)
	assert_eq(site.deposited[&"driftwood"], 6, "what was deposited stays")
	assert_eq(site.missing_items()[&"driftwood"], 2)
	scene._on_party_check()
	assert_eq(_units(scene, &"driftwood"), 10, "nothing is laid twice")


func test_a_solo_reef_thins_with_the_stage() -> void:
	var grove: GeneratedIsland = island if island != null and island.layout.coconut_total > 0 else null
	assert_not_null(grove, "a reef with a palm grove and a cave")
	if grove == null:
		return
	# el-recorte (2026-12-13): 0.3 a stage from stage 1, never under a fifth; it was [4, 3, 2, 1] and
	# [2, 1, 1, 1] at la-sequia's 0.2 from stage 1, [5, 4, 3, 2] and [2, 2, 1, 1] before it (and
	# [5, 5, 4, 4] and [2, 2, 2, 1] before run-bot's 0.2).
	var expected_nuts: Array[int] = [4, 2, 1, 1]
	var expected_cups: Array[int] = [1, 1, 1, 1]
	for index: int in range(3, 7):
		var session := CrossingRig.make_session(self, 1)
		var scene := ISLAND_SCENE.instantiate() as SandbarIsland
		scene.layout = grove.layout
		scene.with_creatures = false
		scene.journey_index = index
		session.get_parent().add_child(scene)
		autofree(scene)
		session.terrain = scene.terrain
		scene.furnish(session)
		scene.place_pickups(session)
		var nuts: int = 0
		for palm: Palm in scene.palms:
			nuts += palm.coconuts
		assert_eq(nuts, expected_nuts[index - 3], "coconuts on island %d" % index)
		assert_eq(_units(scene, &"rain_cup"), expected_cups[index - 3], "cups on island %d" % index)
		assert_eq(_units(scene, &"driftwood"), 8, "the raft's materials never thin")
		assert_eq(_units(scene, &"rope"), 9)


func test_a_solo_players_seep_fills_again() -> void:
	var scene := _placed(1)
	var body := scene._session.body(1)
	var cups: Array[WorldItem] = _lying(scene, &"rain_cup")
	assert_eq(cups.size(), 1, "one seep pick-up")
	var anchor: Vector2 = cups[0].global_position
	var trap_rope: int = _units(scene, &"rope")
	body.global_position = anchor
	cups[0].interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"rain_cup"), 2, "both cups taken")
	var rope := _lying(scene, &"rope")[0]
	body.global_position = rope.global_position
	rope.interactable.interacted.emit(body)
	await wait_process_frames(1)
	WeatherManager.phase_changed.emit(DataEnums.DayPhase.DAWN)
	var again: Array[WorldItem] = _lying(scene, &"rain_cup")
	assert_eq(again.size(), 1, "a pick-up lies on the anchor again")
	if again.size() == 1:
		assert_eq(again[0].count, 2, "two cups")
		assert_eq(again[0].global_position, anchor)
	assert_eq(_units(scene, &"rope"), trap_rope - 1, "the taken rope is not back")
	WeatherManager.phase_changed.emit(DataEnums.DayPhase.DAWN)
	assert_eq(_lying(scene, &"rain_cup").size(), 1, "a cup still lying is not doubled")
	WeatherManager.phase_changed.emit(DataEnums.DayPhase.NIGHT)
	assert_eq(_lying(scene, &"rain_cup").size(), 1, "only a dawn refills")
