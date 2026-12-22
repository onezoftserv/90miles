extends GutTest
## el-ahogado (island-generation "Set pieces on a ship's shore", "The drowned man"; npcs-dialogue "The
## letters from la Yuma"; endings-progression "The door in Hialeah"): on every seed the drowned man lies on the
## free shore nearest the freighter's camp, within a walk of it, the same from the island's text, and on no
## island without her; his letters are five pages read in order that fit the card in both languages; what the
## run did for him says which line the ending has; the watch is given once a run, by a page or by him. The
## 1-player cases through the shell are in test_el_ahogado_solo.gd.

const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const PIECE: StringName = &"el_ahogado"
const LETTERS: StringName = &"cartas_de_la_yuma"
const WATCH: StringName = &"reloj_del_tio"
const SEEDS: Array[int] = [1, 2, 3, 5, 7, 9, 14, 40]
const INDEX: int = 5

var chain: ChainData
var _made: Dictionary[int, GeneratedIsland] = {}


func before_all() -> void:
	chain = GameState.content.get_entry(&"chains", CHAIN) as ChainData


func before_each() -> void:
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	SetPieceSites.hold_off()


func _island(seed_value: int) -> GeneratedIsland:
	if not _made.has(seed_value):
		_made[seed_value] = IslandGenerator.generate(seed_value, INDEX, chain)
	return _made[seed_value]


func test_he_lies_on_the_shore_by_her_bow_on_every_seed() -> void:
	for seed_value: int in SEEDS:
		var built: IslandLayout = _island(seed_value).built
		var cells: Dictionary[StringName, Vector2i] = SetPieceSites.ashore(built, seed_value, INDEX)
		assert_true(cells.has(PIECE), "seed %d has him" % seed_value)
		if not cells.has(PIECE):
			continue
		var at: Vector2i = cells[PIECE]
		var ship := Rect2i(chain.hull.origin_from(built.poi_cells[HULL]), chain.hull.size())
		assert_false(ship.grow(SetPieceSites.SHIP_CLEAR_TILES).has_point(at), "seed %d: ashore, clear of her wall" % seed_value)
		assert_true(SetPieceSites.SHORE_GROUND.has(built.terrain.terrain_at(at)), "on dry ground")
		var wet: int = 0
		for step: Vector2i in SetPieceSites.STEPS_4:
			wet += 1 if TerrainQuery.is_water(built.terrain.terrain_at(at + step)) else 0
		assert_gt(wet, 0, "seed %d: where the sea left him" % seed_value)
		var steps: Dictionary[Vector2i, int] = built.walk_distances_from(built.poi_cells[HULL])
		gut.p("seed %d: %s, %d steps" % [seed_value, at - ship.position, steps.get(at, -1)])
		assert_true(steps.has(at), "seed %d: reached on foot" % seed_value)
		assert_lte(steps.get(at, 999), 24, "seed %d: a short walk from the camp" % seed_value)
		for pickup: Dictionary in built.pickups:
			assert_false(Rect2i(at + Vector2i.LEFT, Vector2i(3, 1)).has_point(pickup["cell"]), "seed %d: nothing lies under him" % seed_value)


func test_a_client_works_out_the_same_shore_from_the_text() -> void:
	var island: GeneratedIsland = _island(3)
	var back: IslandLayoutData = IslandLayoutWriter.parse(IslandLayoutWriter.write(island.layout), GameState.content)
	assert_not_null(back)
	if back != null:
		assert_eq(SetPieceSites.ashore(IslandLayout.build(back), 3, INDEX), SetPieceSites.ashore(island.built, 3, INDEX))


func test_no_ship_no_drowned_man() -> void:
	assert_eq(SetPieceSites.ashore(ReefSamples.island(1).built, 1, INDEX).size(), 0, "not on the reef")
	SetPieceSites.pin(PIECE, false)
	assert_eq(SetPieceSites.ashore(_island(1).built, 1, INDEX).size(), 0, "nor when his dice say no")


func test_the_letters_are_five_pages_in_order_and_fit_the_card() -> void:
	var text := GameState.content.get_entry(&"items", LETTERS) as TextData
	assert_not_null(text)
	if text == null:
		return
	assert_eq(text.pick_mode, TextData.PickMode.ALL_IN_ORDER, "read whole, in order")
	assert_eq(text.presentation, TextData.Presentation.LETTER)
	var ids: Array[StringName] = []
	for entry: TextEntryData in text.entries:
		ids.append(entry.id)
		for locale: String in ["es", "en"]:
			var page: String = Lectura.page_text(entry, locale)
			assert_false(page.is_empty())
			assert_lte(SignNote.wrap_count(page), SignNote.MAX_LINES, "%s fits the card (%s)" % [entry.id, locale])
	assert_eq(ids, [&"enero", &"mayo", &"agosto", &"noviembre", &"al_dorso"] as Array[StringName])
	assert_string_contains(text.entries[3].body_es, "amárrate", "she told him to")
	assert_eq(text.uses[0].action, ItemUseData.UseAction.READ)
	assert_false(text.uses[0].spends_use, "a read spends nothing")


func test_his_two_choices() -> void:
	var piece := GameState.content.get_entry(&"set_pieces", PIECE) as SetPieceData
	assert_eq(piece.choices.size(), 2)
	for choice: ChoiceData in piece.choices:
		var gives: Array[StringName] = []
		for effect: EffectData in choice.effects:
			if effect.kind == EffectData.Kind.GIVE_ITEM:
				gives.append(effect.ref_id)
				if effect.ref_id == WATCH:
					assert_eq(effect.conditions.size(), 2, "the watch only while Yunior travels, and once")
		assert_eq(gives, [LETTERS, WATCH] as Array[StringName], "%s: the letters go with whoever chose" % choice.id)
	assert_gt(piece.choices[0].after_s, 0.0, "stones take a while")
	assert_eq(piece.choices[1].after_s, 0.0, "a pocket does not")
	for locale: String in ["es", "en"]:
		assert_true(SetPieceRows.fits(piece, locale), "its words fit the panel (%s)" % locale)
	assert_string_contains(piece.choices[0].label_es, "hora y media", "the clock's 45 s, said before the pick")
	assert_string_contains(piece.choices[0].label_es, "Energía", "and what it takes")


func test_the_door_in_hialeah_remembers_what_was_done() -> void:
	var buried: Dictionary[StringName, bool] = {SetPieceSites.flag_of(PIECE, &"enterrar"): true}
	var searched: Dictionary[StringName, bool] = {SetPieceSites.flag_of(PIECE, &"registrar"): true}
	var said := func(ending: int, flags: Dictionary[StringName, bool]) -> String:
		var out := PackedStringArray()
		for line: DialogueLineData in EndingScene.slot_lines(ending, &"credits", {}, GameState.content, flags):
			out.append(line.text_es)
		return "\n".join(out)
	assert_string_contains(said.call(DataEnums.Ending.SOLO, buried), "una cruz y su gorra")
	assert_string_contains(said.call(DataEnums.Ending.SOLO, searched), "ella no preguntó más")
	assert_false((said.call(DataEnums.Ending.SOLO, {} as Dictionary[StringName, bool]) as String).contains("Hialeah"), "nobody who never found him")
	assert_false((said.call(DataEnums.Ending.DEVUELTO, buried) as String).contains("Hialeah"), "nor from Cuba")


func test_no_page_lays_the_watch_by_the_hull_any_more() -> void:
	for page: FoundPage in FoundPageTable.standard().pages:
		assert_false(page.item_id == WATCH and page.poi_id == HULL, "he has it on him")
