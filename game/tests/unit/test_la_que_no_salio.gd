extends GutTest
## la-que-no-salio (island-generation "Something left far inland"; art-pass "What was left inland, drawn"):
## which thing somebody left on islands 3 and 4 of a run, where it stands on the islands as the game builds
## them, and what its words and its drawing say. The player's side, alone and with others, is in
## test_la_que_no_salio_solo.gd and test_la_que_no_salio_net.gd.

const SEEDS: int = 200
## What hangs from the rag's pole for whoever gets there.
const COCOS: int = 2
## Islands read as the game builds them: a run seed for each chain at the index it is dealt.
const ISLANDS: Array[Array] = [
	[&"reef_traps", 3, 11], [&"reef_traps", 4, 12], [&"mangrove_maze", 3, 13], [&"mangrove_maze", 4, 14],
	[&"rock_colony", 3, 15], [&"rock_colony", 4, 16], [&"lighthouse_caridad", 4, 17], [&"lighthouse_caridad", 4, 18],
]
const KINDS_ES: Dictionary[StringName, String] = {
	&"tarp": "lona", &"rope": "soga", &"nails": "clavos", &"chismosa": "chismosa", &"inner_tube": "cámaras",
	&"canned_food": "latas", &"suero_casero": "suero", &"aloe": "sábilas", &"cloth": "trapos",
	&"flare": "bengalas", &"lighter": "fosforera", &"torch": "mechones",
}

var tuning: InlandPiecesTuning = InlandPiecesTuning.standard()


func before_each() -> void:
	SetPieceSites.unpin_all()


func after_each() -> void:
	SetPieceSites.hold_off()


func _piece(id: StringName) -> SetPieceData:
	return GameState.content.get_entry(&"set_pieces", id) as SetPieceData


func test_a_run_never_deals_the_same_one_twice_and_every_one_comes() -> void:
	for index: int in [3, 4]:
		var times: Dictionary[StringName, int] = {}
		for run_seed: int in range(1, SEEDS + 1):
			var id: StringName = InlandPieces.piece_id(run_seed, index)
			times[id] = times.get(id, 0) + 1
			for roomy: bool in [true, false]:
				assert_ne(InlandPieces.piece_id(run_seed, 3, roomy), InlandPieces.piece_id(run_seed, 4, roomy), "run %d" % run_seed)
				assert_ne(InlandPieces.piece_id(run_seed, 3, roomy), InlandPieces.piece_id(run_seed, 4, not roomy), "run %d" % run_seed)
			assert_false(tuning.wide.has(InlandPieces.piece_id(run_seed, index, false)), "run %d: no raft where there is no room" % run_seed)
		assert_eq(times.size(), tuning.pieces.size())
		for id: StringName in times:
			assert_gt(times[id], SEEDS / 4, "%s on island %d" % [id, index])


func test_only_the_middle_islands_and_never_run_zero() -> void:
	for index: int in [1, 2, 5, 6]:
		assert_eq(InlandPieces.piece_id(7, index), &"", "island %d" % index)
	assert_eq(InlandPieces.piece_id(0, 3), &"", "run seed 0 is the island as drawn")
	SetPieceSites.hold_off()
	assert_eq(InlandPieces.piece_id(7, 3), &"", "the GUT hook keeps it off")
	SetPieceSites.pin(&"la_maleta", true)
	assert_eq(InlandPieces.piece_id(0, 3), &"la_maleta", "and a pin brings it")


func test_it_stands_a_good_walk_away_with_room_and_clear_of_everything() -> void:
	for row: Array in ISLANDS:
		var chain: StringName = row[0]
		var index: int = row[1]
		var layout: IslandLayoutData = IslandSource.resolve(chain, index, row[2])["layout"]
		var built := IslandLayout.build(layout)
		var where: String = "%s, island %d, run %d" % row
		var cell: Vector2i = built.inland_cell()
		var walk: int = built.walk_distances_from(built.solo_spawn).get(cell, -1)
		assert_gte(walk, tuning.walk_tiles.x - 5, where)
		assert_lte(walk, tuning.walk_tiles.y, where)
		assert_true(built.taken_cells().has(cell), "%s: nothing rolled later lies on it" % where)
		assert_true(InlandPieces.has_room(built, cell, tuning.small_room), where)
		assert_eq(InlandPieces.has_room(built, cell, tuning.room), chain != &"mangrove_maze", "%s: room for a raft" % where)
		for poi: StringName in built.poi_cells:
			assert_gt(_apart(cell, built.poi_cells[poi]), tuning.place_tiles, "%s: %s" % [where, poi])
		for route: StringName in tuning.kept_routes:
			if built.route_starts.has(route):
				assert_gt(_apart(cell, built.route_starts[route]), tuning.kept_routes[route], "%s: away from who keeps the %s" % [where, route])
		for pickup: Dictionary in built.pickups:
			assert_gt(_apart(cell, pickup["cell"]), tuning.clear_tiles, "%s: %s" % [where, pickup["item_id"]])
		assert_eq(IslandLayout.build(layout).inland_cell(), cell, "%s: every peer reads the same" % where)
		var standing: Dictionary[StringName, Vector2i] = InlandPieces.standing(built, row[2], index)
		assert_eq(standing.values(), [cell], where)


func test_other_islands_keep_no_cell() -> void:
	for id: StringName in [&"sandbar", &"coast_cay"]:
		var built := IslandLayout.build(GameState.content.get_entry(&"islands", id) as IslandLayoutData)
		assert_eq(built.inland_cell(), InlandPieces.NO_CELL, String(id))


## What a choice says it gives, in its own words, is what it gives.
func test_every_choice_counts_what_it_gives() -> void:
	for id: StringName in tuning.pieces:
		var piece := _piece(id)
		assert_eq(piece.choices.size(), 3, String(id))
		assert_string_contains(piece.description_es, "%d cocos" % COCOS)
		assert_string_contains(piece.description_en, "%d coconuts" % COCOS)
		for choice: ChoiceData in piece.choices:
			assert_false(choice.outcome_es.is_empty() or choice.outcome_en.is_empty(), "%s/%s says what happened" % [id, choice.id])
			var drinks: Array[EffectData] = choice.effects.filter(func(effect: EffectData) -> bool: return effect.ref_id == &"coco")
			assert_eq(drinks.map(func(effect: EffectData) -> int: return effect.count), [COCOS], "%s/%s: the walk's own water, whatever is chosen" % [id, choice.id])
			for effect: EffectData in choice.effects:
				if effect.ref_id == &"coco":
					continue
				var where: String = "%s/%s" % [id, choice.id]
				if effect.kind == EffectData.Kind.GIVE_ITEM:
					assert_eq(effect.target, EffectData.Target.POSITION, "%s: it lies there for whoever wants it" % where)
					assert_true(GameState.content.has_entry(&"items", effect.ref_id), where)
					assert_string_contains(choice.label_es.to_lower(), KINDS_ES[effect.ref_id], where)
					assert_string_contains(choice.label_es, str(effect.count), where)
					assert_string_contains(choice.label_en, str(effect.count), where)
				else:
					assert_string_contains(choice.label_es, "+%d de Ánimo" % int(effect.amount), where)
					assert_string_contains(choice.label_en, "+%d Morale" % int(effect.amount), where)


func test_a_drawing_for_each_choice() -> void:
	for id: StringName in tuning.pieces:
		var piece := _piece(id)
		var look := piece.scene.instantiate() as SetPieceProp
		autofree(look)
		assert_eq(look.choices, piece.choices.map(func(choice: ChoiceData) -> StringName: return choice.id), String(id))
		var sheet: Image = look.texture.get_image()
		var width: int = sheet.get_width() / look.hframes
		var seen: Dictionary[int, bool] = {}
		for now: StringName in [&""] + look.choices:
			look.show_state(now)
			seen[hash(sheet.get_region(Rect2i(look.frame * width, 0, width, sheet.get_height())).get_data())] = true
		assert_eq(seen.size(), 4, "%s: untouched, and without each of its three things" % id)


func _apart(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))
