extends GutTest
## island-generation "The reef cay's POIs", "A solo reef's contents", "Where a solo reef's pieces
## lie", "The reef's landing", "A generated island builds like a handmade one" and "A reef with no
## grove is sound", over 200 run seeds.
## Re-pinned 2026-12-08 (island-zones): five zones on every reef (traps, flotsam, grove, cave, the
## empty raft) and the sea grape thicket on some, anchors 16 tiles apart; two traps hold a lobster;
## the 8 driftwood are 3 on the beach, 2 on the rock shore and 3 at the empty raft; rope is 6 at the
## traps, 2 on the flotsam line and 1 at the empty raft.
## Re-pinned 2026-12-08 (fire-anywhere): every reef also holds 2 dry grass on scrub cells (group
## "scrub"), the tinder of a fire made without a workbench.
## Re-pinned 2026-12-10 (reef-growth): island 3 is the journey's first reef (growth stage 1): four
## zones on every one (traps, flotsam, grove, the empty raft) and on about half a fifth, the cave or
## the thicket, so the seep and the shade are the cave's when it is there and absent otherwise. The
## raft's materials (8 driftwood, 9 rope, 2 inner tubes) and the coconuts do not move. The palm-less
## case runs on the template with the growth table set aside.
## Re-pinned 2026-12-12 (la-tabla, el-almendron): a reef that rolls the board has the rental shack
## (group "caseta": 1–2 boards, a tarp, hardwood, 2 rope; a workbench; 3×3 shade), and one that rolls
## the almendrón has the beached car (group "almendron_varado": pliers, propeller, 6 nails, 2 drums,
## 2 rope; 3×3 shade). Their pieces and shade are counted apart; nothing else moves.

const T := DataEnums.Terrain
const R := DataEnums.RespawnTrigger

var islands: Array[GeneratedIsland] = []


func before_all() -> void:
	islands = ReefSamples.islands()


func _anchor(island: GeneratedIsland, poi_id: StringName) -> Vector2i:
	for placed: Dictionary in island.pois:
		if placed["id"] == poi_id:
			return placed["anchor"]
	# 2026-12-12 (la-tabla, el-almendron on la-red-fantasma): the shack and the car are starter POIs,
	# kept off the island's POIs and recorded as their route's start.
	for route_id: StringName in island.layout.route_start_pois:
		if island.layout.route_start_pois[route_id] == poi_id:
			return island.layout.route_starts[route_id]
	return Vector2i(-1, -1)


func _pieces(island: GeneratedIsland, group: StringName) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for pickup: Dictionary in island.built.pickups:
		if pickup["group"] == group:
			found.append(pickup)
	return found


func _units(pieces: Array[Dictionary], item_id: StringName) -> int:
	var units: int = 0
	for pickup: Dictionary in pieces:
		if pickup["item_id"] == item_id:
			units += pickup["count"]
	return units


func _of(pieces: Array[Dictionary], item_id: StringName) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for pickup: Dictionary in pieces:
		if pickup["item_id"] == item_id:
			found.append(pickup)
	return found


func _beside(built: IslandLayout, cell: Vector2i, kind: int) -> bool:
	for step: Vector2i in IslandLayout.STEPS:
		if built.terrain.terrain_at(cell + step) == kind:
			return true
	return false


func _apart(pieces: Array[Dictionary], tiles: int, what: String) -> void:
	for a: int in pieces.size():
		for b: int in range(a + 1, pieces.size()):
			var d: float = Vector2(pieces[a]["cell"]).distance_to(Vector2(pieces[b]["cell"]))
			assert_gte(d, float(tiles), "%s: two pieces %.1f tiles apart" % [what, d])


func test_four_zones_on_every_first_reef_and_a_fifth_on_some() -> void:
	var groves: int = 0
	var caves: int = 0
	for k: int in islands.size():
		var island: GeneratedIsland = islands[k]
		var what: String = "run seed %d" % (k + 1)
		var kinds: Array[StringName] = []
		for placed: Dictionary in island.pois:
			assert_false(kinds.has(placed["id"]), "%s: %s once" % [what, placed["id"]])
			kinds.append(placed["id"])
		for poi_id: StringName in [&"lobster_traps", &"flotsam_line", &"palm_grove", &"balsa_vacia"]:
			assert_true(kinds.has(poi_id), "%s has %s" % [what, poi_id])
		if kinds.has(&"uvero"):
			groves += 1
		if kinds.has(&"limestone_cave"):
			caves += 1
		assert_false(kinds.has(&"uvero") and kinds.has(&"limestone_cave"), "%s: one rolled zone at most" % what)
		assert_between(kinds.size(), 4, 5, "%s POI count" % what)
		for a: int in island.pois.size():
			for b: int in range(a + 1, island.pois.size()):
				var d: float = Vector2(island.pois[a]["anchor"]).distance_to(Vector2(island.pois[b]["anchor"]))
				assert_gte(d, 16.0, "%s: %s and %s anchors" % [what, island.pois[a]["id"], island.pois[b]["id"]])
	# None or one of the two is drawn, at equal weights; one that fits nowhere in its band is skipped.
	gut.p("first reefs with a thicket: %d of %d; with a cave: %d" % [groves, islands.size(), caves])
	assert_between(float(groves) / islands.size(), 0.05, 0.4, "share of first reefs with a thicket")
	assert_between(float(caves) / islands.size(), 0.05, 0.4, "share of first reefs with a cave")


func test_a_solo_reefs_contents() -> void:
	var drums: int = 0
	var flares: int = 0
	for k: int in islands.size():
		var island: GeneratedIsland = islands[k]
		var what: String = "run seed %d" % (k + 1)
		var traps: Array[Dictionary] = _pieces(island, &"traps")
		var flotsam: Array[Dictionary] = _pieces(island, &"flotsam")
		var beach: Array[Dictionary] = _pieces(island, &"beach")
		var rocks: Array[Dictionary] = _pieces(island, &"rocks")
		var wreck: Array[Dictionary] = _pieces(island, &"wreck")
		var thicket: Array[Dictionary] = _pieces(island, &"uvero")
		var seep: Array[Dictionary] = _pieces(island, &"limestone_cave")
		var scrub: Array[Dictionary] = _pieces(island, &"scrub")
		var shack: Array[Dictionary] = _pieces(island, &"caseta")
		var car: Array[Dictionary] = _pieces(island, &"almendron_varado")
		assert_eq(not shack.is_empty(), island.layout.route_ids.has(&"tabla"), "%s: the shack only with the board" % what)
		assert_eq(not car.is_empty(), island.layout.route_ids.has(&"almendron"), "%s: the car only with the almendrón" % what)
		assert_eq(_units(scrub, &"dry_grass"), 2, "%s dry grass" % what)
		assert_eq(scrub.size(), 2, "%s: one dry grass per cell, nothing else in the scrub group" % what)
		assert_eq(_units(traps, &"rope"), 6, "%s trap rope" % what)
		assert_eq(_units(traps, &"lobster"), 2, "%s: two traps hold a lobster" % what)
		assert_eq(traps.size(), 8, "%s: one rope per trap and two lobsters" % what)
		assert_eq(_units(flotsam, &"inner_tube"), 2, "%s inner tubes" % what)
		assert_between(_units(flotsam, &"plastic_jug"), 2, 3, "%s plastic jugs" % what)
		assert_eq(_units(flotsam, &"rope"), 2, "%s flotsam rope" % what)
		# lo-que-flota: the tide sometimes leaves a fuel drum or a flare, one at most of each.
		assert_between(_units(flotsam, &"bidon"), 0, 1, "%s: a drum on the flotsam line at most" % what)
		assert_between(_units(flotsam, &"flare"), 0, 1, "%s: a flare on the flotsam line at most" % what)
		drums += _units(flotsam, &"bidon")
		flares += _units(flotsam, &"flare")
		assert_eq(_units(beach, &"driftwood"), 3, "%s beach driftwood" % what)
		assert_eq(_units(rocks, &"driftwood"), 2, "%s rock-shore driftwood" % what)
		assert_eq(_units(wreck, &"driftwood"), 3, "%s: the empty raft's planks" % what)
		assert_eq(_units(wreck, &"rope"), 1, "%s: the empty raft's rope" % what)
		assert_eq(_units(wreck, &"chismosa_seca"), 1, "%s: the empty raft's dry lamp (lo-que-flota)" % what)
		# la-balsa-encalla: sometimes one of its tubes and a jug, one at most of each.
		assert_between(_units(wreck, &"inner_tube"), 0, 1, "%s: a tube at the empty raft at most" % what)
		assert_between(_units(wreck, &"plastic_jug"), 0, 1, "%s: a jug at the empty raft at most" % what)
		assert_eq(wreck.size(), 5 + _units(wreck, &"inner_tube") + _units(wreck, &"plastic_jug"), "%s: nothing else at the empty raft" % what)
		assert_eq(_units(island.built.pickups, &"driftwood"), 8, "%s driftwood in all" % what)
		assert_eq(_units(island.built.pickups, &"rope"), 9 + _units(shack, &"rope") + _units(car, &"rope"), "%s rope in all" % what)
		if _anchor(island, &"uvero").x >= 0:
			assert_eq(_units(thicket, &"sea_grapes"), 4, "%s sea grapes" % what)
		assert_eq(thicket.size(), 4 if _anchor(island, &"uvero").x >= 0 else 0, "%s: grapes only with a thicket" % what)
		assert_eq(seep.size(), 1 if _anchor(island, &"limestone_cave").x >= 0 else 0, "%s: one seep pick-up with a cave, none without" % what)
		if seep.size() == 1:
			assert_eq(seep[0]["item_id"], &"rain_cup")
			assert_eq(seep[0]["count"], 2, "%s: two cups" % what)
			assert_eq(seep[0]["respawn"], R.DAILY)
			assert_eq(seep[0]["cell"], _anchor(island, &"limestone_cave"), "%s: on the cave's anchor" % what)
		# la-pelota: a ball may lie by the empty raft, laid after the island on its own dice.
		assert_eq(island.built.pickups.size() - _units(island.built.pickups, &"pelota"), traps.size() + flotsam.size() + beach.size() + rocks.size() + wreck.size() + thicket.size() + seep.size() + scrub.size() + shack.size() + car.size(), "%s: nothing else lies there" % what)

	gut.p("first reefs with a drum on the flotsam line: %d of %d; with a flare: %d" % [drums, islands.size(), flares])
	assert_between(drums, 1, islands.size() - 1, "some first reefs, not all, have a drum on the flotsam line")
	assert_between(flares, 1, islands.size() - 1, "some first reefs, not all, have a flare on the flotsam line")


func test_where_a_solo_reefs_pieces_lie() -> void:
	for k: int in islands.size():
		var island: GeneratedIsland = islands[k]
		var built: IslandLayout = island.built
		var what: String = "run seed %d" % (k + 1)
		var traps: Vector2i = _anchor(island, &"lobster_traps")
		assert_eq(built.terrain.terrain_at(traps), T.ROCK, "%s: the traps' anchor is rock" % what)
		for pickup: Dictionary in _pieces(island, &"traps"):
			var cell: Vector2i = pickup["cell"]
			assert_eq(built.terrain.terrain_at(cell), T.SHALLOWS, "%s trap piece in the shallows" % what)
			assert_true(_beside(built, cell, T.ROCK), "%s trap piece beside rock" % what)
			assert_lte(Vector2(cell).distance_to(Vector2(traps)), 10.0, "%s trap piece near the traps" % what)
			assert_eq(pickup["respawn"], R.NEVER)
		for item_id: StringName in [&"rope", &"lobster"]:
			_apart(_of(_pieces(island, &"traps"), item_id), 3, "%s traps %s (apart within one entry)" % [what, item_id])
		var wreck: Vector2i = _anchor(island, &"balsa_vacia")
		assert_eq(built.terrain.terrain_at(wreck), T.ROCK, "%s: the empty raft's anchor is rock" % what)
		assert_true(_beside(built, wreck, T.SHALLOWS), "%s: the empty raft touches the shallows" % what)
		for pickup: Dictionary in _pieces(island, &"wreck"):
			assert_eq(built.terrain.terrain_at(pickup["cell"]), T.ROCK, "%s wreck piece on rock" % what)
			assert_lte(Vector2(pickup["cell"]).distance_to(Vector2(wreck)), 4.0, "%s wreck piece near the raft" % what)
			assert_eq(pickup["respawn"], R.NEVER)
		_apart(_of(_pieces(island, &"wreck"), &"driftwood"), 2, "%s wreck planks" % what)
		var thicket: Vector2i = _anchor(island, &"uvero")
		for pickup: Dictionary in _pieces(island, &"uvero"):
			assert_eq(built.terrain.terrain_at(pickup["cell"]), T.SCRUB, "%s sea grapes in the scrub" % what)
			assert_lte(Vector2(pickup["cell"]).distance_to(Vector2(thicket)), 4.0, "%s sea grapes near the thicket" % what)
			assert_eq(pickup["respawn"], R.NEVER)
		_apart(_pieces(island, &"uvero"), 2, "%s sea grapes" % what)
		for pickup: Dictionary in _pieces(island, &"rocks"):
			assert_eq(built.terrain.terrain_at(pickup["cell"]), T.ROCK, "%s rock-shore driftwood on rock" % what)
			assert_true(_beside(built, pickup["cell"], T.SHALLOWS), "%s rock-shore driftwood beside the shallows" % what)
			assert_eq(pickup["respawn"], R.SQUALL)
		_apart(_pieces(island, &"rocks"), 30, "%s rock-shore driftwood" % what)
		var flotsam: Vector2i = _anchor(island, &"flotsam_line")
		assert_eq(built.terrain.terrain_at(flotsam), T.BEACH, "%s: the flotsam's anchor is beach" % what)
		for pickup: Dictionary in _pieces(island, &"flotsam"):
			assert_eq(built.terrain.terrain_at(pickup["cell"]), T.BEACH, "%s flotsam on beach" % what)
			assert_lte(Vector2(pickup["cell"]).distance_to(Vector2(flotsam)), 6.0, "%s flotsam near its line" % what)
			# lo-que-flota: a drum or a flare is laid once; the rest comes back after a squall.
			var once: bool = [&"bidon", &"flare"].has(pickup["item_id"])
			assert_eq(pickup["respawn"], R.NEVER if once else R.SQUALL, "%s flotsam %s's respawn" % [what, pickup["item_id"]])
		for item_id: StringName in [&"inner_tube", &"plastic_jug", &"rope"]:
			_apart(_of(_pieces(island, &"flotsam"), item_id), 2, "%s flotsam %s (apart within one entry)" % [what, item_id])
		for pickup: Dictionary in _pieces(island, &"beach"):
			assert_eq(built.terrain.terrain_at(pickup["cell"]), T.BEACH, "%s driftwood on beach" % what)
			assert_eq(pickup["respawn"], R.SQUALL)
		_apart(_pieces(island, &"beach"), 6, "%s driftwood" % what)
		for glyph: IslandGlyphData in island.layout.pickups:
			var scaled: float = 0.8 if glyph.group in [&"beach", &"rocks"] else 1.0
			assert_eq(glyph.party_scaling_per_extra_player, scaled, "%s %s scaling" % [what, glyph.item_id])


func test_the_cave_is_the_only_shade_and_its_nine_cells_are_land() -> void:
	for k: int in islands.size():
		var island: GeneratedIsland = islands[k]
		var built: IslandLayout = island.built
		var cave: Vector2i = _anchor(island, &"limestone_cave")
		var what: String = "run seed %d" % (k + 1)
		# la-tabla, el-almendron: the shack's and the car's 3×3 shade are counted apart.
		var other_shade: int = 0
		for poi_id: StringName in [&"caseta_alquiler", &"almendron_varado"]:
			var at: Vector2i = _anchor(island, poi_id)
			if at.x >= 0:
				other_shade += 9
				for dy: int in range(-1, 2):
					for dx: int in range(-1, 2):
						assert_true(built.terrain.is_shaded(at + Vector2i(dx, dy)), "%s: %s's shade" % [what, poi_id])
		if cave.x < 0:
			assert_eq(built.terrain.shaded.size(), other_shade, "%s: no cave, no shade but the shack's or the car's" % what)
			continue
		assert_eq(built.terrain.terrain_at(cave), T.ROCK, "%s: the cave is in rock" % what)
		assert_eq(built.terrain.shaded.size(), 9 + other_shade, "%s: nine shaded cells" % what)
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				var cell := cave + Vector2i(dx, dy)
				assert_true(built.terrain.is_shaded(cell), "%s: %s is shaded" % [what, cell])
				assert_true(built.terrain.terrain_at(cell) in [T.BEACH, T.SCRUB, T.ROCK], "%s: %s is land" % [what, cell])


func test_three_palms_with_five_coconuts() -> void:
	for k: int in islands.size():
		var island: GeneratedIsland = islands[k]
		var built: IslandLayout = island.built
		var what: String = "run seed %d" % (k + 1)
		var grove: Vector2i = _anchor(island, &"palm_grove")
		assert_true(grove.x >= 0, "%s: the grove is guaranteed" % what)
		assert_eq(built.palms.size(), 3, "%s palms" % what)
		var coconuts: int = 0
		for count: int in built.palm_coconuts:
			coconuts += count
		assert_eq(coconuts, 5, "%s coconuts" % what)
		for palm: Vector2i in built.palms:
			assert_eq(built.terrain.terrain_at(palm), T.BEACH)
			assert_lte(Vector2(palm).distance_to(Vector2(grove)), 5.0, "%s palm near the grove" % what)
		for a: int in 3:
			for b: int in range(a + 1, 3):
				assert_gte(Vector2(built.palms[a]).distance_to(Vector2(built.palms[b])), 2.0, "%s palms apart" % what)
		assert_eq(island.layout.climb_effects.size(), 1, "%s: the grove's climb" % what)
		assert_eq(island.layout.climb_effects[0].amount, -5.0)
		assert_eq(island.layout.climb_hold_s, 2.0)


func test_the_reefs_landing() -> void:
	for k: int in islands.size():
		var built: IslandLayout = islands[k].built
		var what: String = "run seed %d" % (k + 1)
		var landing: Array[Vector2i] = built.landing_cells()
		assert_eq(landing.size(), 4, "%s landing cells" % what)
		assert_eq(built.solo_spawn, landing[0], "%s: a lone arrival stands on the first" % what)
		for cell: Vector2i in landing:
			assert_eq(built.terrain.terrain_at(cell), T.BEACH, "%s: %s is beach" % [what, cell])
			assert_true(_beside(built, cell, T.SHALLOWS), "%s: %s is beside shallows" % [what, cell])
		for a: int in 4:
			for b: int in range(a + 1, 4):
				assert_lte(Vector2(landing[a]).distance_to(Vector2(landing[b])), 5.0, "%s: landing cells within 5 tiles" % what)
		assert_eq(built.terrain.terrain_at(built.raft_site), T.BEACH, "%s: the raft site is beach" % what)
		assert_false(landing.has(built.raft_site), "%s: the raft site is off the landing" % what)


func test_a_generated_island_builds_like_a_handmade_one() -> void:
	for k: int in islands.size():
		var island: GeneratedIsland = islands[k]
		var layout: IslandLayoutData = island.layout
		var what: String = "run seed %d" % (k + 1)
		assert_eq(layout.id, &"reef_traps_3", what)
		assert_eq(layout.chain_family, DataEnums.ChainFamily.REEF)
		assert_eq(layout.next_island, &"")
		# Re-pinned 2026-12-11 (dolphins, fishing-boat): the raft first, then one or two different rolled
		# rows of the reef's table. Re-pinned 2026-12-12 (turtle-route): the turtle is one of them.
		# Re-pinned 2026-12-12 (tarp-sail, wreck-repair, gulf-stream): so are the last three routes.
		# Re-pinned 2026-12-12 (la-tabla, el-almendron): so are the board and the car, and the shack's
		# bench is the island's workbench when the board is rolled.
		assert_eq(layout.route_ids[0], &"raft", "%s routes start with the raft" % what)
		assert_between(layout.route_ids.size(), 2, 3, "%s route count" % what)
		var rolled: Array[StringName] = layout.route_ids.slice(1)
		for id: StringName in rolled:
			assert_true([&"binoculars_swim", &"dolphins", &"fishing_boat", &"turtle", &"tarp_sail", &"wreck_repair", &"gulf_stream", &"tabla", &"almendron"].has(id), "%s: %s is a reef route" % [what, id])
		assert_true(rolled.size() < 2 or rolled[0] != rolled[1], "%s: no route twice" % what)
		assert_eq(layout.workbench_glyph, "=" if rolled.has(&"tabla") else "", "%s: a workbench only with the shack" % what)
		assert_eq(layout.drink_glyph, "", "%s: no drinking spot" % what)
		assert_eq(layout.tide_pool_glyph, "", "%s: no tide pool" % what)
		assert_eq(layout.signs.size(), 0, "%s: no sign" % what)
		assert_eq(layout.name_es, "El cayo del arrecife")
		assert_eq(IslandLayout.build(layout).problems(), PackedStringArray(), "%s reads with no problems" % what)


func test_a_reef_with_no_grove_is_sound() -> void:
	# island-zones: the reef's grove is guaranteed now, so the palm-less island is made from a copy
	# of the template without it.
	IslandGrowth.use(IslandGrowthData.new())
	var bare := ReefSamples.chain().duplicate() as ChainData
	bare.guaranteed_poi_ids = [&"flotsam_line", &"limestone_cave", &"balsa_vacia"] as Array[StringName]
	bare.poi_count = Vector2i(4, 6)
	var without: int = 0
	for run_seed: int in [1, 2, 3]:
		var island: GeneratedIsland = IslandGenerator.generate(run_seed, 3, bare)
		assert_false(island.fallback, "run seed %d: accepted" % run_seed)
		assert_eq(island.built.palms.size(), 0, "no grove, no palms")
		assert_eq(island.layout.palm_glyph, "")
		assert_eq(island.built.problems(), PackedStringArray(), "a palm-less reef reads with no problems")
		without += 1
	IslandGrowth.use(null)
	assert_gt(without, 0, "some reefs have no grove")
