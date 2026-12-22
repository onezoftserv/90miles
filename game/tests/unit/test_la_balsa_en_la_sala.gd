extends GutTest
## la-balsa-en-la-sala, the pure parts (island-generation "Set pieces on a drawn island", "The
## living-room raft"; ui-shell "The set-piece panel"; content-data "Set-piece choices as data"; art-pass
## "The living-room raft's house"): the piece's data and words, the village's cell over its middle house,
## the roll (none at run seed 0 or on island 1, its own dice, pins), the run flag, the whole raft's
## parts, the panel's rows, the look's pictures, the lines every player reads, and the content check's
## reports. The 1-player run is in test_la_balsa_en_la_sala_solo.gd, host and client in
## test_la_balsa_en_la_sala_net.gd.

const PIECE: StringName = &"balsa_en_la_sala"
const COAST: StringName = &"coast_cay"
const VILLAGE: StringName = &"caserio"
const CELL: Vector2i = Vector2i(61, 30)
const MIDDLE_HOUSE: Rect2i = Rect2i(59, 30, 3, 3)
const CHOICES: Array[StringName] = [&"desarmarla", &"tumbar_la_pared", &"por_la_ventana"]
const BALSA_ART: String = "res://assets/art/structures/casa_pescador_balsa.png"
const TUMBADA_ART: String = "res://assets/art/structures/casa_pescador_tumbada.png"
const HOUSE_ART: String = "res://assets/art/structures/casa_pescador.png"


func after_each() -> void:
	EffectApplier.roll = Callable()


func _piece() -> SetPieceData:
	return GameState.content.get_entry(&"set_pieces", PIECE) as SetPieceData


func _village() -> IslandLayoutData:
	var coast := GameState.content.get_entry(&"islands", COAST) as IslandLayoutData
	var variant: ChainVariantData = coast.variant(VILLAGE) if coast != null else null
	return variant.layout if variant != null else null


func _choice(piece: SetPieceData, id: StringName) -> ChoiceData:
	for choice: ChoiceData in piece.choices:
		if choice.id == id:
			return choice
	return null


func _effect(choice: ChoiceData, kind: EffectData.Kind) -> Array[EffectData]:
	var found: Array[EffectData] = []
	for effect: EffectData in choice.effects:
		if effect.kind == kind:
			found.append(effect)
	return found


# The variant the coast cay draws at island 2 for `run_seed` (empty: the standard).
static func _drawn_id(coast: IslandLayoutData, run_seed: int) -> StringName:
	var drawn: ChainVariantData = ChainVariants.pick_layout(coast, 2, run_seed)
	return drawn.id if drawn != null else &""


# A deep copy of the piece, to break in a test.
func _copy() -> SetPieceData:
	return _piece().duplicate(true) as SetPieceData


func test_the_piece_is_data_with_three_choices_in_both_languages() -> void:
	var piece := _piece()
	assert_not_null(piece)
	if piece == null:
		return
	assert_eq(piece.get_display_name("es"), "La balsa en la sala")
	assert_eq(piece.get_display_name("en"), "The living-room raft")
	assert_false(piece.description_es.is_empty())
	assert_false(piece.description_en.is_empty())
	assert_eq(piece.min_island, 2, "never on island 1")
	assert_almost_eq(piece.chance, 0.6, 0.0001)
	assert_true(piece.once_per_run)
	assert_true(piece.animo_aura_id.is_empty(), "no aura: the morale places never pick it")
	assert_almost_eq(piece.party_radius_tiles, 5.0, 0.0001)
	assert_not_null(piece.scene, "its look")
	var ids: Array[StringName] = []
	for choice: ChoiceData in piece.choices:
		ids.append(choice.id)
		for words: String in [choice.label_es, choice.label_en, choice.outcome_es, choice.outcome_en]:
			assert_false(words.strip_edges().is_empty(), "%s has its words in both languages" % choice.id)
	assert_eq(ids, CHOICES)
	for locale: String in ["es", "en"]:
		assert_true(SetPieceRows.fits(piece, locale), "the panel holds it whole in %s" % locale)


func test_taking_it_apart_lays_its_parts_on_the_floor() -> void:
	var apart := _choice(_piece(), &"desarmarla")
	assert_true(apart.needs.is_empty(), "anyone can")
	var laid: Dictionary[StringName, int] = {}
	for effect: EffectData in _effect(apart, EffectData.Kind.GIVE_ITEM):
		assert_eq(effect.target, EffectData.Target.POSITION, "on the floor, never in a bag")
		laid[effect.ref_id] = effect.count
	assert_eq(laid, {&"inner_tube": 3, &"rope": 2, &"driftwood": 2} as Dictionary[StringName, int])
	assert_eq(apart.effects.size(), 3, "nothing else")


func test_the_wall_lays_the_raft_whole_loudly_and_may_be_reported() -> void:
	var wall := _choice(_piece(), &"tumbar_la_pared")
	assert_true(wall.needs.is_empty(), "anyone can")
	var vessel := _effect(wall, EffectData.Kind.LAY_VESSEL)
	assert_eq(vessel.size(), 1)
	assert_eq(vessel[0].ref_id, &"raft")
	assert_eq(vessel[0].param, &"raft_relleno", "with the third tube under the deck")
	var noise := _effect(wall, EffectData.Kind.NOISE)
	assert_eq(noise.size(), 1)
	assert_almost_eq(noise[0].radius_tiles, 20.0, 0.0001, "heard 20 tiles off")
	var report := _effect(wall, EffectData.Kind.ALERT_PATROL)
	assert_eq(report.size(), 1)
	assert_almost_eq(report[0].chance, 0.4, 0.0001)
	assert_eq(report[0].roll_group, 1, "rolled on its own: 4 times in 10")
	EffectApplier.roll = func() -> float: return 0.39
	assert_eq(EffectApplier.rolled(wall.effects).size(), 3, "reported")
	EffectApplier.roll = func() -> float: return 0.4
	assert_eq(EffectApplier.rolled(wall.effects).size(), 2, "not reported")


func test_the_window_needs_two_hands_or_a_mechanic_and_lifts_the_party() -> void:
	var window := _choice(_piece(), &"por_la_ventana")
	assert_eq(window.needs.size(), 1)
	var hands: ConditionData = window.needs[0]
	assert_eq(hands.kind, ConditionData.Kind.ANY_OF)
	var kinds: Array[ConditionData.Kind] = []
	for part: DataPart in hands.children:
		var condition := part as ConditionData
		kinds.append(condition.kind)
		if condition.kind == ConditionData.Kind.BACKGROUND_PRESENT:
			assert_eq(condition.ref_id, &"mecanico")
			assert_eq(condition.scope, ConditionData.Scope.PARTY, "a Mecánico among the hands")
		else:
			assert_eq(condition.kind, ConditionData.Kind.PLAYERS_AT_LEAST)
			assert_eq(roundi(condition.amount), 2)
	assert_eq(kinds.size(), 2)
	assert_false(window.refusal_es.is_empty())
	assert_false(window.refusal_en.is_empty())
	assert_eq(_effect(window, EffectData.Kind.LAY_VESSEL).size(), 1)
	var morale := _effect(window, EffectData.Kind.METER_ADD)
	assert_eq(morale.size(), 1)
	assert_eq(morale[0].target, EffectData.Target.NEARBY_PLAYERS)
	assert_eq(morale[0].meter, DataEnums.Meter.MORALE)
	assert_almost_eq(morale[0].amount, 5.0, 0.0001)
	assert_almost_eq(morale[0].radius_tiles, 5.0, 0.0001)
	assert_eq(_effect(window, EffectData.Kind.NOISE).size(), 0, "not a sound")


func test_the_village_names_its_cell_on_the_middle_house_s_floor() -> void:
	var village := _village()
	assert_not_null(village)
	if village == null:
		return
	assert_eq(village.set_piece_cells.get(PIECE), CELL)
	assert_true(MIDDLE_HOUSE.has_point(CELL), "on the middle house's floor")
	assert_eq(village.rows[CELL.y][CELL.x], "K", "a free floor cell, nothing drawn on it")
	var built := IslandLayout.build(village)
	var blocks: Array[Array] = SandbarIsland.roof_blocks(SandbarIsland.shelter_block(built))
	assert_eq(blocks.size(), 3)
	assert_true(blocks[1].has(CELL), "under the second roof: the building Shelter2")
	var coast := GameState.content.get_entry(&"islands", COAST) as IslandLayoutData
	assert_true(coast.set_piece_cells.is_empty(), "the standard coast cay stands no set piece")


func test_the_roll_never_stands_it_at_seed_0_or_on_island_1_and_keeps_its_own_dice() -> void:
	var piece := _piece()
	SetPieceSites.unpin_all()
	assert_false(SetPieceSites.rolled(piece, 0, 2), "run seed 0: the island as drawn")
	var stood: int = 0
	for run_seed: int in range(1, 401):
		assert_false(SetPieceSites.rolled(piece, run_seed, 1), "never before its first island")
		if SetPieceSites.rolled(piece, run_seed, 2):
			stood += 1
			assert_true(SetPieceSites.rolled(piece, run_seed, 2), "the same roll on a revisit")
	assert_between(stood, 200, 280, "about 3 villages in 5 (%d of 400)" % stood)
	var village := _village()
	var on: int = -1
	var off: int = -1
	for run_seed: int in range(1, 41):
		if on < 0 and SetPieceSites.rolled(piece, run_seed, 2):
			on = run_seed
		elif off < 0 and not SetPieceSites.rolled(piece, run_seed, 2):
			off = run_seed
	assert_eq(SetPieceSites.standing(village, on, 2), {PIECE: CELL} as Dictionary[StringName, Vector2i])
	assert_eq(SetPieceSites.standing(village, off, 2), {} as Dictionary[StringName, Vector2i])
	SetPieceSites.pin(PIECE, true)
	assert_true(SetPieceSites.rolled(piece, 0, 1), "a pin wins")
	SetPieceSites.pin(PIECE, false)
	assert_false(SetPieceSites.rolled(piece, on, 2))
	SetPieceSites.hold_off()
	assert_false(SetPieceSites.rolled(piece, on, 2), "held off: none stands")
	SetPieceSites.unpin_all()
	assert_true(SetPieceSites.rolled(piece, on, 2))


func test_the_roll_moves_no_other_dice_of_the_island() -> void:
	SetPieceSites.unpin_all()
	var coast := GameState.content.get_entry(&"islands", COAST) as IslandLayoutData
	ChainVariants.unpin(&"coast_cay")
	var before: Array[StringName] = []
	for run_seed: int in range(1, 41):
		before.append(_drawn_id(coast, run_seed))
	for run_seed: int in range(1, 41):
		SetPieceSites.rolled(_piece(), run_seed, 2)
	var after: Array[StringName] = []
	for run_seed: int in range(1, 41):
		after.append(_drawn_id(coast, run_seed))
	assert_eq(after, before, "the village is drawn as before")
	assert_true(before.has(VILLAGE), "and some of those seeds draw it")


func test_a_taken_choice_leaves_its_run_flag_and_closes_the_piece_for_the_run() -> void:
	var piece := _piece()
	assert_eq(SetPieceSites.flag_of(PIECE, &"desarmarla"), &"set_piece:balsa_en_la_sala:desarmarla")
	var record := RunRecord.new()
	assert_eq(SetPieceSites.taken(record, piece), &"")
	record.set_flag(SetPieceSites.flag_of(PIECE, &"tumbar_la_pared"))
	assert_eq(SetPieceSites.taken(record, piece), &"tumbar_la_pared")
	var again := _copy()
	again.once_per_run = false
	assert_eq(SetPieceSites.taken(record, again), &"", "a piece that may stand again is never closed by its flag")
	assert_eq(SetPieceSites.taken(null, piece), &"")


func test_the_whole_raft_s_parts_are_the_raft_and_its_padding() -> void:
	var raft := GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	assert_eq(VesselLay.parts_of(raft, &"raft_relleno"), {&"driftwood": 6, &"inner_tube": 3, &"rope": 4} as Dictionary[StringName, int])
	assert_eq(VesselLay.parts_of(raft, &""), raft.inputs)
	assert_eq(VesselLay.parts_of(null, &"raft_relleno"), {} as Dictionary[StringName, int])
	var padding := GameState.content.get_entry(&"recipes", &"raft_relleno") as RecipeData
	assert_almost_eq(raft.vessel_integrity + padding.integrity_delta, 115.0, 0.0001, "115 of 115 once laid whole")


func test_the_panel_s_rows_name_it_then_its_words_then_each_choice() -> void:
	assert_eq(SetPieceRows.ROWS, HudHoldPanel.PANEL_LINES, "the hold panel's rows")
	assert_eq(SetPieceRows.ROW_WIDTH_PX, HudHoldPanel.row_width(), "and their room")
	Letra.size = Letra.Size.LARGE
	assert_eq(SetPieceRows.LARGE_ROW_WIDTH_PX, HudHoldPanel.row_width(), "with large letters too")
	Letra.size = Letra.Size.NORMAL
	var piece := _piece()
	for locale: String in ["es", "en"]:
		var entry_rows: Array[int] = []
		var rows: PackedStringArray = SetPieceRows.rows_for(piece, piece.choices, locale, entry_rows)
		assert_eq(rows[0], piece.get_display_name(locale))
		assert_lte(rows.size(), SetPieceRows.ROWS - 1, "the keys keep the last row")
		assert_eq(entry_rows.size(), 3)
		assert_eq(rows[entry_rows[0] - 1], "", "a blank row before the choices")
		for row: String in rows:
			assert_lte(Letra.width_px(row), SetPieceRows.row_width())
			assert_false(row.ends_with(SetPieceRows.CUT), "nothing cut: %s" % row)
		var words: PackedStringArray = []
		for index: int in range(1, entry_rows[0] - 1):
			words.append(rows[index])
		assert_eq(" ".join(words), SetPieceRows.words_of(piece, locale), "the words whole")
		for entry: int in entry_rows.size():
			var last: int = entry_rows[entry + 1] - 1 if entry + 1 < entry_rows.size() else rows.size() - 1
			var label: PackedStringArray = []
			for index: int in range(entry_rows[entry], last + 1):
				assert_eq(SetPieceRows.entry_at(index, entry_rows), entry)
				label.append(rows[index])
			assert_eq(" ".join(label), SetPieceRows.label_of(piece.choices[entry], locale))
		assert_eq(SetPieceRows.entry_at(0, entry_rows), -1, "the name is no choice")
		assert_eq(SetPieceRows.entry_at(entry_rows[0] - 1, entry_rows), -1, "nor the blank row")


func test_a_choice_too_long_for_two_rows_is_cut_and_reported() -> void:
	var piece := _copy()
	piece.choices[0].label_es = "Desarmarla toda con calma: tres cámaras, dos sogas, dos maderas, un montón de clavos y lo que quede del sofá de la abuela"
	assert_false(SetPieceRows.fits(piece, "es"))
	assert_true(SetPieceRows.fits(piece, "en"), "the English is the same")
	var entry_rows: Array[int] = []
	var rows: PackedStringArray = SetPieceRows.rows_for(piece, piece.choices, "es", entry_rows)
	assert_eq(entry_rows[1] - entry_rows[0], SetPieceRows.CHOICE_ROWS, "two rows at most")
	assert_true(rows[entry_rows[1] - 1].ends_with(SetPieceRows.CUT))
	assert_eq(ContentValidator._check_set_pieces(GameState.content, "set_pieces/x", piece).size(), 1)


func test_the_look_shows_the_house_as_each_choice_left_it() -> void:
	var look := _piece().scene.instantiate() as SetPieceLook
	add_child_autofree(look)
	var house := Sprite2D.new()
	house.texture = load(HOUSE_ART) as Texture2D
	add_child_autofree(house)
	look.bind(house)
	look.show_state(&"")
	assert_eq(house.texture.resource_path, BALSA_ART, "the raft jammed in the door")
	look.show_state(&"desarmarla")
	assert_eq(house.texture.resource_path, HOUSE_ART, "taken apart: the house as drawn")
	look.show_state(&"por_la_ventana")
	assert_eq(house.texture.resource_path, HOUSE_ART, "out the window: not a scratch")
	look.show_state(&"tumbar_la_pared")
	assert_eq(house.texture.resource_path, TUMBADA_ART, "the front wall down")
	var bare := SetPieceLook.new()
	autofree(bare)
	bare.bind(null)
	bare.show_state(&"")
	assert_eq(bare.state, &"", "no building, nothing drawn")


func test_the_lines_say_the_outcome_then_the_raft_then_the_report() -> void:
	var piece := _piece()
	var text := HudText.load_default()
	var wall := _choice(piece, &"tumbar_la_pared")
	var plain: Array[String] = SetPieceSite.lines(_choice(piece, &"desarmarla"), false, VesselLay.Result.NONE)
	assert_eq(plain[0], _choice(piece, &"desarmarla").outcome_es)
	assert_eq(plain[1], _choice(piece, &"desarmarla").outcome_en)
	var whole: Array[String] = SetPieceSite.lines(wall, true, VesselLay.Result.WHOLE)
	assert_eq(whole[0], " ".join([wall.outcome_es, text.line(&"set_piece_vessel_laid", "es"), text.line(&"set_piece_reported", "es")]))
	assert_eq(whole[1], " ".join([wall.outcome_en, text.line(&"set_piece_vessel_laid", "en"), text.line(&"set_piece_reported", "en")]))
	var parts: Array[String] = SetPieceSite.lines(wall, false, VesselLay.Result.PARTS)
	assert_eq(parts[0], " ".join([wall.outcome_es, text.line(&"set_piece_vessel_parts", "es")]))
	for key: StringName in [&"set_piece_vessel_laid", &"set_piece_vessel_parts", &"set_piece_reported", &"set_piece_foot"]:
		assert_false(text.line(key, "es").is_empty(), String(key))
		assert_false(text.line(key, "en").is_empty(), String(key))
	assert_eq(text.prompt_verb(SetPieceSite.PROMPT_ID, "es"), "Mirar")
	assert_eq(text.prompt_label(&"look_set_piece.balsa_en_la_sala", "es"), "adentro de la casa", "the prompt does not give it away")


func test_the_content_check_passes_the_piece_and_the_village() -> void:
	assert_eq(ContentValidator._check_set_pieces(GameState.content, "set_pieces/balsa_en_la_sala", _piece()), PackedStringArray())
	var coast := GameState.content.get_entry(&"islands", COAST) as IslandLayoutData
	assert_eq(ContentValidator._check_set_pieces(GameState.content, "islands/coast_cay", coast), PackedStringArray())
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("set_piece") or line.contains("coast_cay"), line)
	for ground: DataEnums.Terrain in ContentValidator.SET_PIECE_GROUND:
		assert_true(IslandLayout.WALKABLE.has(ground), "a site stands on walkable ground")
	assert_false(ContentValidator.SET_PIECE_GROUND.has(DataEnums.Terrain.SHALLOWS), "never in the water")
	var effect := EffectData.new()
	effect.kind = EffectData.Kind.LAY_VESSEL
	effect.ref_id = &"raft"
	assert_eq(effect.get_reference_fields().get(&"ref_id", &""), &"recipes", "its vessel is a recipe the reference check reads")


func test_the_content_check_reports_a_choice_with_no_words_or_no_refusal() -> void:
	var piece := _copy()
	piece.choices[0].label_es = ""
	var errors := ContentValidator._check_set_pieces(GameState.content, "set_pieces/x", piece)
	assert_eq(errors.size(), 1, "%s" % [errors])
	assert_string_contains(errors[0] if errors.size() > 0 else "", "no words")
	piece = _copy()
	piece.choices[2].refusal_es = ""
	errors = ContentValidator._check_set_pieces(GameState.content, "set_pieces/x", piece)
	assert_eq(errors.size(), 1, "%s" % [errors])
	assert_string_contains(errors[0] if errors.size() > 0 else "", "refusal")
	piece = _copy()
	piece.choices[1].id = &"desarmarla"
	assert_eq(ContentValidator._check_set_pieces(GameState.content, "set_pieces/x", piece).size(), 1, "two choices, one id")


func test_the_content_check_reports_a_bad_vessel_or_fitting() -> void:
	var piece := _copy()
	_effect(piece.choices[1], EffectData.Kind.LAY_VESSEL)[0].ref_id = &"fire"
	var errors := ContentValidator._check_set_pieces(GameState.content, "set_pieces/x", piece)
	assert_eq(errors.size(), 1, "%s" % [errors])
	assert_string_contains(errors[0] if errors.size() > 0 else "", "not a vessel built at a site")
	piece = _copy()
	_effect(piece.choices[2], EffectData.Kind.LAY_VESSEL)[0].param = &"raft"
	errors = ContentValidator._check_set_pieces(GameState.content, "set_pieces/x", piece)
	assert_eq(errors.size(), 1, "%s" % [errors])
	assert_string_contains(errors[0] if errors.size() > 0 else "", "not a vessel fitting")
	piece = _copy()
	_effect(piece.choices[2], EffectData.Kind.LAY_VESSEL)[0].param = &""
	assert_eq(ContentValidator._check_set_pieces(GameState.content, "set_pieces/x", piece), PackedStringArray(), "a raft with no fitting is a raft")


func test_the_content_check_reports_a_bad_cell() -> void:
	var village := _village().duplicate(true) as IslandLayoutData
	village.set_piece_cells = {PIECE: Vector2i(500, 30)} as Dictionary[StringName, Vector2i]
	var errors := ContentValidator._check_set_pieces(GameState.content, "islands/x", village)
	assert_eq(errors.size(), 1, "%s" % [errors])
	assert_string_contains(errors[0] if errors.size() > 0 else "", "outside the rows")
	village.set_piece_cells = {PIECE: Vector2i(0, 0)} as Dictionary[StringName, Vector2i]
	errors = ContentValidator._check_set_pieces(GameState.content, "islands/x", village)
	assert_eq(errors.size(), 1, "%s" % [errors])
	assert_string_contains(errors[0] if errors.size() > 0 else "", "not dry walkable ground")
	village.set_piece_cells = {&"no_such_piece": CELL} as Dictionary[StringName, Vector2i]
	errors = ContentValidator._check_set_pieces(GameState.content, "islands/x", village)
	assert_eq(errors.size(), 1, "%s" % [errors])
	assert_string_contains(errors[0] if errors.size() > 0 else "", "not a set piece")
	# A drawn variant's cells are checked under its island.
	var coast := (GameState.content.get_entry(&"islands", COAST) as IslandLayoutData).duplicate() as IslandLayoutData
	var variant := coast.variant(VILLAGE).duplicate() as ChainVariantData
	variant.layout = village
	coast.variants = [variant] as Array[ChainVariantData]
	errors = ContentValidator._check_set_pieces(GameState.content, "islands/coast_cay", coast)
	assert_eq(errors.size(), 1, "%s" % [errors])
	assert_string_contains(errors[0] if errors.size() > 0 else "", "variant caserio")
