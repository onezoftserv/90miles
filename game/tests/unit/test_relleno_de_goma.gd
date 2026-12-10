extends GutTest
## relleno-de-goma (island-stop "Rubber padding", crossing "A tube on the body"), solo and offline
## unless a test says two: one inner tube is one decision. Lashed to the raft it is a fitting that
## raises the maximum; slung on the body (the item in hand) it halves what the water takes from a
## swimmer and the hold to come back aboard, and slows the swim. A tube spent on the raft is on nobody.

const TUBE: StringName = &"inner_tube"
const RELLENO: StringName = &"raft_relleno"


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _row() -> FloatRow:
	return FloatTable.standard().row_for(TUBE)


func _slot_of(body: PlayerBody) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == TUBE:
			return index
	return -1


# Puts a tube in `body`'s inventory and in its hand.
func _sling(body: PlayerBody) -> void:
	body.inventory.add(TUBE, 1)
	body.held_slot = _slot_of(body)


func test_the_tube_row_is_a_trade() -> void:
	var row := _row()
	assert_not_null(row, "the inner tube floats you")
	if row == null:
		return
	for factor: float in [row.swim_speed_factor, row.sea_drain_factor, row.drown_factor, row.board_hold_factor]:
		assert_gt(factor, 0.0)
		assert_lt(factor, 1.0)
	assert_null(FloatTable.standard().row_for(&"rope"))
	var tube := GameState.content.get_entry(&"items", TUBE) as ItemData
	assert_true(tube.kept_overboard, "a tube slung on the body does not float away in a fall")
	assert_false(tube.description_es.is_empty())
	assert_false(tube.description_en.is_empty())


func test_the_fitting_is_data_and_takes_one_tube() -> void:
	var recipe := GameState.content.get_entry(&"recipes", RELLENO) as RecipeData
	assert_not_null(recipe)
	assert_eq(recipe.output_kind, RecipeData.OutputKind.VESSEL_UPGRADE)
	assert_eq(recipe.inputs, {TUBE: 1, &"rope": 1} as Dictionary[StringName, int])
	assert_eq(recipe.station, RecipeData.Station.NONE)
	assert_gt(recipe.integrity_delta, 0.0)
	assert_eq(VesselFittings.bonus([RELLENO] as Array[StringName]), recipe.integrity_delta)
	assert_eq(VesselFittings.checked([String(RELLENO)], VesselFittings.MAX), [RELLENO] as Array[StringName])
	assert_true(RaftFittingsLook.PIECES.has(RELLENO), "it shows on the raft")
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains(String(RELLENO)), line)


func test_one_player_pads_the_raft_with_the_spare_tube() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var raft := (load("res://scenes/structures/raft.tscn") as PackedScene).instantiate() as Raft
	raft.position = Vector2(400, 200)
	session.add_child(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)
	var recipe := GameState.content.get_entry(&"recipes", RELLENO) as RecipeData
	var before: float = raft.max_integrity
	body.global_position = raft.work_point.global_position
	_sling(body)
	body.inventory.add(&"rope", 1)
	assert_not_null(Flotador.worn(body))
	assert_true(raft.open_job_for(body, recipe))
	raft.job.deposit(body)
	assert_true(raft.job.inputs_complete())
	assert_true(body.crafter.start_work(raft.job))
	body.crafter.advance(recipe.time_s + 1.0)
	assert_true(raft.fittings.has(RELLENO))
	assert_eq(raft.max_integrity, before + recipe.integrity_delta)
	assert_eq(raft.integrity, raft.max_integrity)
	assert_eq(body.inventory.count_id(TUBE), 0)
	assert_null(Flotador.worn(body), "one tube, one use: on the raft it floats nobody")
	assert_false(raft.open_job_for(body, recipe), "once per raft")


func test_one_player_wears_it_only_while_it_is_in_hand() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	assert_null(Flotador.worn(body))
	body.inventory.add(TUBE, 1)
	body.held_slot = -1
	assert_null(Flotador.worn(body), "carried in the pack, it floats nobody")
	assert_eq(Flotador.sea_drain_factor(body), 1.0)
	body.held_slot = _slot_of(body)
	assert_eq(Flotador.worn(body), _row())
	assert_eq(Flotador.swim_speed_factor(body), _row().swim_speed_factor)
	# One tube, one use: lashed to the raft it is gone from the body.
	var recipe := GameState.content.get_entry(&"recipes", RELLENO) as RecipeData
	assert_true(body.inventory.remove_id(TUBE, recipe.inputs[TUBE]))
	assert_null(Flotador.worn(body), "the tube on the raft is on nobody")
	assert_null(Flotador.worn(null))


func test_a_solo_swimmer_with_the_tube_tires_half_as_fast() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 60.0, 90.0)
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	var before: float = body.meters.energy
	CrossingRig.run(crossing, 5.0)
	var bare: float = before - body.meters.energy
	assert_gt(bare, 0.0)
	_sling(body)
	before = body.meters.energy
	CrossingRig.run(crossing, 5.0)
	assert_almost_eq(before - body.meters.energy, bare * _row().sea_drain_factor, 0.01)


func test_a_solo_swimmer_with_no_energy_drowns_slower_with_the_tube() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 60.0, 90.0)
	var body := crossing.body_of(1)
	_sling(body)
	body.meters.energy = 0.0
	crossing.throw_in(1)
	CrossingRig.run(crossing, 5.0)
	var lost: float = crossing.tuning.drown_health_per_s * 5.0 * _row().drown_factor
	assert_almost_eq(body.meters.health, 100.0 - lost, 0.01)


func test_solo_climbs_back_in_half_the_hold() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 60.0, 90.0)
	var body := crossing.body_of(1)
	_sling(body)
	crossing.throw_in(1)
	assert_eq(body.inventory.count_id(TUBE), 1, "the fall does not take the tube")
	CrossingRig.put_beside_deck(crossing, body, 8.0)
	var hold_s: float = crossing.tuning.climb_hold_s * _row().board_hold_factor
	CrossingRig.hold(crossing, body, hold_s - 0.2)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER)
	CrossingRig.hold(crossing, body, 0.2)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD)


func test_a_teammate_pulls_a_swimmer_with_a_tube_in_half_the_hold() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 60.0, 90.0)
	_sling(crossing.body_of(2))
	crossing.throw_in(2)
	CrossingRig.put_beside_deck(crossing, crossing.body_of(2), 1.0)
	crossing.body_of(1).global_position = crossing.body_of(2).global_position - Vector2(6.0, 0.0)
	var hold_s: float = crossing.tuning.pull_hold_s * _row().board_hold_factor
	CrossingRig.hold(crossing, crossing.body_of(1), hold_s - 0.1)
	assert_eq(crossing.rider_state(2), Crossing.Rider.IN_WATER)
	CrossingRig.hold(crossing, crossing.body_of(1), 0.1)
	assert_eq(crossing.rider_state(2), Crossing.Rider.ABOARD)


func test_the_tube_slows_the_swim_and_not_the_walk() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 60.0, 90.0)
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	CrossingRig.put_beside_deck(crossing, body, 8.0)
	assert_true(TerrainQuery.is_water(body.terrain.terrain_at(body.cell())))
	assert_eq(body._float_factor(body.cell()), 1.0)
	_sling(body)
	assert_eq(body._float_factor(body.cell()), _row().swim_speed_factor)
	var island := CrossingRig.make_session(self, 1).body(1)
	_sling(island)
	assert_false(TerrainQuery.is_water(island.terrain.terrain_at(island.cell())))
	assert_eq(island._float_factor(island.cell()), 1.0, "on land it is only something in your hand")
