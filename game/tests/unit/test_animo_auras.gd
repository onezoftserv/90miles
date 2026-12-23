extends GutTest
## animo-auras (survival-meters "Ánimo auras"), with exactly 1 player, offline unless a test says
## otherwise: an aura is a row of data that a creature, a structure's recipe or a set piece names;
## company and a lit fire are two such rows (a fire lifts it since al-lao-de-la-candela); a place lifts or
## sinks Ánimo only within its radius; auras of one id count once; the HUD's trend mark shows it;
## and an island's set piece stands on the same cell wherever it is worked out.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const SECRET_CAY: IslandLayoutData = preload("res://resources/islands/cayo_sin_norte.tres")
const TILE: float = 16.0
const DT: float = 0.5
const P := DataEnums.DayPhase

var table: AnimoAuraTable


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	table = AnimoAuraTable.standard()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _spawn(at: Vector2 = Vector2.ZERO) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	body.position = at
	add_child_autofree(body)
	body.player_input.enabled = false
	body.climate = _climate(P.DAY)
	body.meters.morale = 50.0
	return body


func _climate(phase: DataEnums.DayPhase) -> ClimateState:
	var climate := ClimateState.new()
	climate.phase = phase
	return climate


func _step(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / DT):
		body._physics_process(DT)


func _place(aura_id: StringName, at: Vector2) -> AnimoPlace:
	var place := AnimoPlace.new()
	place.piece_id = &"test_place"
	place.animo_aura_id = aura_id
	place.position = at
	add_child_autofree(place)
	return place


func _piece(id: StringName) -> SetPieceData:
	return GameState.content.get_entry(&"set_pieces", id) as SetPieceData


# --- the data -------------------------------------------------------------------------------------

func test_company_and_fire_are_rows_with_the_numbers_they_always_had() -> void:
	var tuning := load("res://resources/survival_tuning.tres") as SurvivalTuning
	var company := table.aura(table.company_id)
	var fire := table.aura(table.fire_id)
	assert_not_null(company)
	assert_not_null(fire)
	assert_almost_eq(company.morale_per_s, tuning.morale_company_per_s, 0.000001, "+2 a minute")
	assert_eq(company.radius_tiles, tuning.company_radius_tiles, "within 5 tiles")
	assert_true(company.keeps_company)
	assert_almost_eq(fire.morale_per_s * 60.0, 4.0, 0.001, "al-lao-de-la-candela: sitting by a fire lifts it")
	assert_eq(fire.radius_tiles, tuning.company_radius_tiles)
	assert_true(fire.keeps_company)
	assert_null(table.aura(&""), "no id, no aura")
	assert_null(table.aura(&"no_such_aura"))


func test_every_aura_named_in_content_is_a_row_of_the_table() -> void:
	var named: int = 0
	for type: StringName in [&"creatures", &"recipes", &"set_pieces"]:
		for id: StringName in GameState.content.list_ids(type):
			var entry := GameState.content.get_entry(type, id)
			var aura_id: StringName = entry.get(&"animo_aura_id")
			if aura_id.is_empty():
				continue
			named += 1
			assert_not_null(table.aura(aura_id), "%s/%s names %s" % [type, id, aura_id])
	assert_gte(named, 5, "the fires, a creature and the two set pieces")
	var ids: Array[StringName] = []
	for row: AnimoAura in table.auras:
		assert_false(ids.has(row.id), "%s is listed once" % row.id)
		ids.append(row.id)
		assert_gt(row.radius_tiles, 0.0, String(row.id))
	assert_eq((GameState.content.get_entry(&"recipes", &"fire") as RecipeData).animo_aura_id, table.fire_id)
	assert_eq((GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData).animo_aura_id, table.fire_id)


func test_the_two_set_pieces_ship_with_text_in_both_languages() -> void:
	var shrine := _piece(&"virgen_del_cayo")
	var wreck := _piece(&"balsa_rota")
	assert_not_null(shrine)
	assert_not_null(wreck)
	assert_gt(table.aura(shrine.animo_aura_id).morale_per_s, 0.0, "the Virgencita lifts")
	assert_lt(table.aura(wreck.animo_aura_id).morale_per_s, 0.0, "the wreck sinks")
	assert_true(wreck.memorial, "and the rite can be held beside it")
	assert_false(shrine.memorial)
	for piece: SetPieceData in [shrine, wreck]:
		assert_false(piece.description_es.is_empty())
		assert_false(piece.description_en.is_empty())
		assert_lte(SignNote.wrap_count(piece.description_es), SignNote.MAX_LINES, "it fits a sign note")
		assert_lte(SignNote.wrap_count(piece.description_en), SignNote.MAX_LINES)


# --- what a place does, 1 player ------------------------------------------------------------------

func test_a_place_lifts_animo_only_within_its_radius() -> void:
	var body := _spawn()
	var aura := table.aura(&"virgen")
	var shrine := _place(&"virgen", Vector2((aura.radius_tiles - 1.0) * TILE, 0.0))
	_step(body, 60.0)
	assert_almost_eq(body.meters.morale, 50.0 + aura.morale_per_s * 60.0, 0.01, "a minute beside her")
	shrine.position = Vector2((aura.radius_tiles + 1.0) * TILE, 0.0)
	var before: float = body.meters.morale
	_step(body, 60.0)
	assert_eq(body.meters.morale, before, "a tile too far: nothing")


func test_a_wreck_sinks_animo_and_two_of_a_kind_count_once() -> void:
	var body := _spawn()
	var aura := table.aura(&"balsa_rota")
	_place(&"balsa_rota", Vector2(TILE, 0.0))
	_place(&"balsa_rota", Vector2(-TILE, 0.0))
	var sum := AnimoAuras.around(body)
	assert_eq(sum.ids, [&"balsa_rota"] as Array[StringName])
	assert_almost_eq(sum.morale_per_s, aura.morale_per_s, 0.000001, "one wreck's worth, not two")
	_step(body, 60.0)
	assert_almost_eq(body.meters.morale, 50.0 + aura.morale_per_s * 60.0, 0.01)


func test_different_auras_add_up() -> void:
	var body := _spawn()
	_place(&"balsa_rota", Vector2(TILE, 0.0))
	_place(&"virgen", Vector2(-TILE, 0.0))
	var sum := AnimoAuras.around(body)
	assert_almost_eq(sum.morale_per_s, table.aura(&"balsa_rota").morale_per_s + table.aura(&"virgen").morale_per_s, 0.000001)
	assert_true(sum.keeps_company, "one of them keeps you company")


func test_a_place_that_keeps_company_stops_the_night_drain_for_a_lone_player() -> void:
	var body := _spawn()
	body.climate = _climate(P.NIGHT)
	var cross := _place(&"cruz", Vector2(TILE, 0.0))
	_step(body, 60.0)
	assert_almost_eq(body.meters.morale, 50.0 + table.aura(&"cruz").morale_per_s * 60.0, 0.01, "no -5 a minute beside it")
	cross.animo_aura_id = &""
	var before: float = body.meters.morale
	_step(body, 60.0)
	assert_almost_eq(body.meters.morale, before - body.meters.tuning.morale_alone_night_per_s * 60.0, 0.01, "alone again")


func test_a_lit_fire_is_an_aura_and_its_embers_are_not() -> void:
	var body := _spawn()
	body.climate = _climate(P.NIGHT)
	var fire := Node2D.new()
	fire.position = Vector2(2.0 * TILE, 0.0)
	add_child_autofree(fire)
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	assert_eq(AnimoAuras.around(body).ids, [table.fire_id] as Array[StringName])
	assert_eq(SurvivalRules.morale_rate(body._meter_context(), body.meters.tuning), table.aura(table.fire_id).morale_per_s, "the fire holds the night off, and lifts")
	fire.remove_from_group(PlayerBody.FIRE_GROUP)
	assert_true(AnimoAuras.around(body).ids.is_empty())
	assert_almost_eq(SurvivalRules.morale_rate(body._meter_context(), body.meters.tuning), -body.meters.tuning.morale_alone_night_per_s, 0.000001)


func test_a_lone_player_sunk_at_night_gets_the_color_back_beside_a_fire() -> void:
	var body := _spawn()
	body.climate = _climate(P.NIGHT)
	body.meters.morale = 15.0
	_step(body, DT)
	assert_true(body.meters.hallucinating, "as low as it goes")
	var fire := Node2D.new()
	fire.position = Vector2(2.0 * TILE, 0.0)
	add_child_autofree(fire)
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	body.meters.morale_event(SurvivalMeters.MoraleEvent.FIRE_LIT)
	assert_true(body.meters.hallucinating, "lighting it is not enough")
	_step(body, 76.0)
	assert_gt(body.meters.morale, 25.0)
	assert_false(body.meters.hallucinating, "a minute and a quarter beside it is")


func test_a_built_structure_carries_its_recipes_aura_only_while_lit() -> void:
	var body := _spawn()
	var fire := (load("res://scenes/structures/fire.tscn") as PackedScene).instantiate() as Fire
	fire.set_meta(SitePlacer.RECIPE_META, &"fire")
	fire.position = Vector2(TILE, 0.0)
	add_child_autofree(fire)
	fire.add_to_group(PlayerBody.STRUCTURE_GROUP)
	assert_true(AnimoAuras.around(body).ids.is_empty(), "embers give nothing")
	fire.lit = true
	assert_eq(AnimoAuras.around(body).ids, [table.fire_id] as Array[StringName], "lit: its recipe's aura")
	fire.lit = false
	assert_true(AnimoAuras.around(body).ids.is_empty())
	# A structure that cannot be lit carries its recipe's aura as long as it stands.
	var plain := Node2D.new()
	plain.set_meta(SitePlacer.RECIPE_META, &"small_fire")
	plain.position = Vector2(-TILE, 0.0)
	add_child_autofree(plain)
	plain.add_to_group(PlayerBody.STRUCTURE_GROUP)
	assert_eq(AnimoAuras.around(body).ids, [table.fire_id] as Array[StringName])


func test_a_creature_carries_the_aura_its_data_names() -> void:
	var body := _spawn()
	var soldier := GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData
	assert_eq(soldier.animo_aura_id, &"miedo")
	var creature := Creature.SCENE.instantiate() as Creature
	creature.data = soldier
	creature.position = Vector2(2.0 * TILE, 0.0)
	add_child_autofree(creature)
	var sum := AnimoAuras.around(body)
	assert_true(sum.has(&"miedo"), "a soldier this close wears on you")
	assert_lt(sum.morale_per_s, 0.0)
	creature.position = Vector2((table.aura(&"miedo").radius_tiles + 1.0) * TILE, 0.0)
	assert_false(AnimoAuras.around(body).has(&"miedo"))


func test_the_trend_mark_is_the_cue() -> void:
	var tuning := load("res://resources/survival_tuning.tres") as SurvivalTuning
	for aura_id: StringName in [&"virgen", &"balsa_rota"]:
		var trend := MeterTrend.for_meter(DataEnums.Meter.MORALE, tuning)
		var rate: float = table.aura(aura_id).morale_per_s
		var value: float = 50.0
		for i: int in 240:
			value += rate / 60.0
			trend.observe(value, 1.0 / 60.0)
		assert_eq(trend.mark(), MeterTrend.Mark.UP if rate > 0.0 else MeterTrend.Mark.DOWN, String(aura_id))


# --- company, in one session with no network ------------------------------------------------------

func test_three_teammates_are_one_company() -> void:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session._add_player(7)
	session._add_player(9)
	var me := session.body(CoopSession.HOST_ID)
	for peer_id: int in session.peer_ids():
		session.body(peer_id).player_input.enabled = false
		session.body(peer_id).global_position = Vector2(100.0 + 8.0 * float(peer_id), 100.0)
	var tuning: SurvivalTuning = me.meters.tuning
	assert_eq(AnimoAuras.around(me).ids, [table.company_id] as Array[StringName])
	assert_almost_eq(SurvivalRules.morale_rate(me._meter_context(), tuning), tuning.morale_company_per_s, 0.000001, "+2 a minute, once")
	session.body(7).meters._die(DeathCause.OTHER)
	session.body(9).left_island = true
	assert_true(AnimoAuras.around(me).ids.is_empty(), "the dead and the gone are no company")


# --- where a set piece stands ---------------------------------------------------------------------

func test_the_pick_follows_the_islands_number_and_its_seed() -> void:
	var found: Dictionary[StringName, int] = {}
	var none: int = 0
	for seed_value: int in 200:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var first := AnimoPlaces.pick_piece(GameState.content, 3, rng)
		rng.seed = seed_value
		assert_eq(AnimoPlaces.pick_piece(GameState.content, 3, rng), first, "the same roll, the same piece")
		if first == null:
			none += 1
		else:
			found[first.id] = found.get(first.id, 0) + 1
		rng.seed = seed_value
		assert_null(AnimoPlaces.pick_piece(GameState.content, 1, rng), "the sandbar has none")
	assert_gt(none, 40, "not every island has a place")
	assert_gt(found.get(&"virgen_del_cayo", 0), 20)
	assert_gt(found.get(&"balsa_rota", 0), 20)


func test_an_island_stands_its_place_on_the_same_free_cell_every_time() -> void:
	var cells: Array[Vector2] = []
	var stood: int = 0
	for round_number: int in 2:
		for index: int in range(2, 8):
			var session := SESSION_SCENE.instantiate() as CoopSession
			add_child_autofree(session)
			session.start()
			var built := IslandLayout.build(COAST_CAY)
			var keeper := AnimoPlaces.furnish(session, built, COAST_CAY, index)
			assert_eq(keeper.points.size() > 0 and keeper.points[0].memorial == null, true, "island %d has its shore" % index)
			var shore_cell := Vector2i(keeper.points[0].position / TILE)
			assert_eq(built.terrain.terrain_at(shore_cell), DataEnums.Terrain.BEACH)
			cells.append(keeper.points[0].position)
			if keeper.place != null:
				stood += 1
				cells.append(keeper.place.position)
				var cell := Vector2i(keeper.place.position / TILE)
				assert_eq(built.terrain.terrain_at(cell), DataEnums.Terrain.BEACH, "on sand")
				assert_gt(AnimoPlaces._apart(cell, shore_cell), keeper.auras.place_clear_tiles, "clear of the shore's flowers")
				assert_true(keeper.place.is_in_group(AnimoAuras.GROUP))
				assert_true(keeper.place.drawn_from_shapes())
			session.free()
	assert_gt(stood, 0, "some island of the six has a place")
	var half: int = cells.size() / 2
	assert_eq(cells.slice(0, half), cells.slice(half), "the second working-out matches the first")


func test_the_sandbar_and_the_secret_cay_get_nothing() -> void:
	for layout: IslandLayoutData in [SANDBAR, SECRET_CAY]:
		var session := SESSION_SCENE.instantiate() as CoopSession
		add_child_autofree(session)
		session.start()
		var keeper := AnimoPlaces.furnish(session, IslandLayout.build(layout), layout, 1 if layout == SANDBAR else 3)
		assert_null(keeper.place, String(layout.id))
		assert_true(keeper.points.is_empty(), String(layout.id))
		assert_eq(keeper.sent_count, 0, "and nothing is sent with 1 player")
