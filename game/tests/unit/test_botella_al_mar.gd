extends GutTest
## botella-al-mar (crossing "Bottle with a note"; island-generation "The bottle's wreck") through
## the shell with exactly 1 player, offline (no hosting, no port, no second peer), plus the pure
## rules: the bottle is a flotsam piece that is no item and that only the bottle's own chance puts
## in a plan; fishing it out opens its note in the sign-note card and the libreta keeps a line; the
## next island holds the wreck (a pole with a rag, a heavy find and pick-ups) and the libreta says
## which way; a run finds at most one; and solo sends nothing.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const K := CrossingBeat.Kind
const REEF: StringName = &"reef_traps"
const RUN_SEED: int = 7

var settings_path: String = UserTmp.path("test_botella_al_mar_settings.cfg")
var tuning: BottleTuning


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = BottleTuning.standard()


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


func _piece() -> int:
	return CrossingBottle.piece(CrossingTuning.standard())


# A crossing in the shell's session whose plan holds a bottle at 40 s in lane 3.
func _crossing_with_a_bottle(shell: GameShell) -> Crossing:
	var beats: Array[RefCounted] = [CrossingBeat.create(40.0, K.FLOTSAM, 3, _piece())]
	return CrossingRig.launch_on(shell.session, &"raft", [1] as Array[int], 100.0, 60.0, beats)


func _pickups_at(shell: GameShell, at: Vector2, radius_px: float) -> Array[StringName]:
	var found: Array[StringName] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.global_position.distance_to(at) <= radius_px:
			found.append(item.item_id)
	return found


func test_the_numbers_and_words_live_in_data() -> void:
	assert_between(tuning.chance, 0.01, 0.3, "a rare find")
	assert_eq(tuning.per_run, 1)
	assert_gte(_piece(), 0, "the bottle is a piece of the flotsam table")
	assert_null(GameState.content.get_entry(&"items", BottleTuning.PIECE_ID), "and no item")
	assert_not_null((GameState.content.get_entry(&"items", tuning.icon_item) as ItemData).sprite, "it floats with an icon the kit has")
	assert_true(HeavyLoads.is_heavy(tuning.wreck_heavy_id), "the wreck's heavy find is one")
	for id: StringName in tuning.wreck_loot:
		assert_not_null(GameState.content.get_entry(&"items", id), String(id))
	assert_eq(tuning.notes_es.size(), tuning.notes_en.size())
	for index: int in tuning.notes_es.size():
		assert_lte(SignNote.wrap_count(tuning.notes_es[index]), SignNote.MAX_LINES, "the note fits its card (es %d)" % index)
		assert_lte(SignNote.wrap_count(tuning.notes_en[index]), SignNote.MAX_LINES, "the note fits its card (en %d)" % index)
	assert_lte(tuning.fished[0].length(), 38)
	assert_lte(tuning.fished[1].length(), 38)
	assert_eq(tuning.ways_es.size(), 4)
	assert_eq(tuning.ways_en.size(), 4)
	assert_true(tuning.libreta_wreck[0].contains("%s") and tuning.libreta_wreck[1].contains("%s"))
	assert_eq(tuning.note(0, "es"), tuning.notes_es[0])
	assert_eq(tuning.note(1, "en"), tuning.notes_en[1])


func test_only_the_bottles_own_chance_puts_it_in_a_plan() -> void:
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var crossing_tuning := CrossingTuning.standard()
	var with_bottle: int = 0
	var plans: int = 200
	for seed_value: int in plans:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var plan := CrossingPlan.roll(route, DataEnums.DistanceBand.COAST, WeatherManager.sky, rng, crossing_tuning, 1)
		var bottles: int = 0
		for item: RefCounted in plan.events:
			var beat := item as CrossingBeat
			if beat.kind == K.FLOTSAM and beat.extra == _piece():
				bottles += 1
				assert_between(absi(beat.lane), crossing_tuning.flotsam_lanes.x, crossing_tuning.flotsam_lanes.y, "in a lane a rider can reach by paddling")
		assert_lte(bottles, 1)
		with_bottle += bottles
	assert_between(with_bottle, 5, int(plans * 0.3), "rare, but it happens: %d of %d" % [with_bottle, plans])
	var one := CrossingPlan.create(60.0, [CrossingBeat.create(40.0, K.FLOTSAM, 3, _piece()), CrossingBeat.create(20.0, K.ROCK, 1)] as Array[RefCounted])
	assert_eq(one.find_piece(_piece()), 1)
	var none := one.without_piece(_piece())
	assert_eq(none.events.size(), 1)
	assert_eq(none.find_piece(_piece()), -1)


func test_solo_the_bottle_is_fished_out_read_and_kept_in_the_libreta() -> void:
	var shell := _shell()
	var keeper := BotellaKeeper.of(shell.session)
	assert_not_null(keeper, "the run has its bottle keeper")
	var crossing := _crossing_with_a_bottle(shell)
	var body := shell.session.body(1)
	var slots_used: int = 0
	for slot: InventorySlot in body.inventory.slots:
		slots_used += 0 if slot.is_empty() else 1
	assert_eq(crossing.flotsam_name(0, "es"), tuning.piece_name[0], "the prompt names the bottle")
	var hazards := crossing.get_node(^"Hazards") as CrossingHazards
	CrossingRig.run(crossing, 39.0)
	assert_false(hazards.piece_look(crossing.plan.beat_at(0)).is_empty(), "it is drawn on the sea")
	assert_true(crossing.take_flotsam(0, 1))
	var after: int = 0
	for slot: InventorySlot in body.inventory.slots:
		after += 0 if slot.is_empty() else 1
	assert_eq(after, slots_used, "nothing goes in the inventory")
	assert_eq(crossing.bottle.taker, 1)
	assert_eq((crossing.get_node(^"Hud") as CrossingHud).current_line("es"), tuning.fished[0])
	assert_true(keeper.owed, "the next island owes a wreck")
	assert_true(keeper.spent())
	assert_true(shell.hud.sign_note.is_open(), "the note opens in the sign-note card")
	assert_eq(shell.hud.sign_note.text_shown(), tuning.note(shell.travel.run_seed(), "es"))
	var libreta := LibretaKeeper.of(shell.session)
	assert_false(libreta.book().has_note(BotellaKeeper.NOTE_KEY), "not written while the note is open")
	await wait_process_frames(2)
	assert_true(shell.hud.sign_note.is_open(), "it stays open on the moving sea")
	shell.hud.sign_note.close()
	assert_true(libreta.book().has_note(BotellaKeeper.NOTE_KEY), "the libreta keeps a line")
	assert_false(keeper.is_reading())
	assert_eq(keeper.sent_count, 0, "solo sends nothing")
	crossing.queue_free()


# la-tropa-entera: a friend fished it out and read the letter: this player hears of it all the same, in other words.
func test_whoever_did_not_read_the_letter_is_told_whose_it_was() -> void:
	var shell := _shell()
	var keeper := BotellaKeeper.of(shell.session)
	keeper.tuning = tuning.duplicate() as BottleTuning
	keeper.tuning.arrival_note_s = 0.0
	keeper.found(1)
	shell.travel.travel(REEF)
	await wait_seconds(0.3)
	assert_true(keeper.on_wreck_island())
	assert_false(keeper.knows_of_wreck(), "nobody showed them a bottle")
	var way: int = BotellaKeeper.way(shell.travel.island.built, keeper.wreck_cell)
	var entry: Dictionary = LibretaKeeper.of(shell.session).book().entries.back()
	assert_eq(entry["es"], tuning.libreta_wreck_friend[0] % tuning.ways_es[way])
	assert_eq(entry["en"], tuning.libreta_wreck_friend[1] % tuning.ways_en[way])
	keeper.read_note()
	assert_true(keeper.knows_of_wreck())
	shell.hud.sign_note.close()


func test_solo_the_next_island_holds_the_wreck_and_the_libreta_says_which_way() -> void:
	var shell := _shell()
	var keeper := BotellaKeeper.of(shell.session)
	keeper.tuning = tuning.duplicate() as BottleTuning
	keeper.tuning.arrival_note_s = 0.0
	var crossing := _crossing_with_a_bottle(shell)
	CrossingRig.run(crossing, 39.0)
	assert_true(crossing.take_flotsam(0, 1))
	shell.hud.sign_note.close()
	crossing.finished = true
	crossing.queue_free()
	await wait_process_frames(2)
	assert_null(keeper.marker(), "nothing on the island the party is leaving")
	shell.travel.travel(REEF)
	await wait_process_frames(3)
	assert_false(keeper.owed, "the wreck is laid")
	assert_eq(keeper.wreck_index, shell.travel.history.current_index())
	var built: IslandLayout = shell.travel.island.built
	var cell: Vector2i = keeper.wreck_cell
	assert_eq(built.terrain.terrain_at(cell), DataEnums.Terrain.BEACH, "on the sand")
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(built.landing_cells()[0])
	assert_true(walk.has(cell), "reachable on foot")
	assert_gte(walk[cell], BuriedCacheTable.standard().min_walk_tiles, "away from the landing")
	var pole := keeper.marker()
	assert_not_null(pole, "a pole with a rag marks it")
	assert_eq(pole.position, IslandLayout.cell_center(cell))
	var around: float = IslandLayout.TILE * 1.6
	var heavy := HeavyLoads.of(shell.session)
	assert_eq(heavy.loads_near(pole.position, tuning.wreck_heavy_id, around).size(), 1, "the heavy find lies beside it")
	var loot: Array[StringName] = _pickups_at(shell, pole.position, around)
	for id: StringName in tuning.wreck_loot:
		assert_true(loot.has(id), "%s lies beside it: %s" % [id, loot])
	await wait_seconds(0.2)
	var book := LibretaKeeper.of(shell.session).book()
	assert_true(book.has_note(BotellaKeeper.WRECK_KEY), "the libreta says which way")
	var entry: Dictionary = book.entries.back()
	var way: int = BotellaKeeper.way(built, cell)
	assert_true(String(entry["es"]).contains(tuning.ways_es[way]), entry["es"])
	assert_true(String(entry["en"]).contains(tuning.ways_en[way]), entry["en"])
	assert_eq(keeper.sent_count, 0, "solo sends nothing")
	assert_eq(keeper.lay(), cell, "an island that loads again gets its wreck again, on the same cell")


func test_solo_a_run_that_found_its_bottle_meets_no_other() -> void:
	var shell := _shell()
	var keeper := BotellaKeeper.of(shell.session)
	var plan := CrossingPlan.create(60.0, [CrossingBeat.create(40.0, K.FLOTSAM, 3, _piece())] as Array[RefCounted])
	assert_same(CrossingBottle.allowed(plan, shell.session, CrossingTuning.standard()), plan, "a first bottle stays in the plan")
	keeper.found(1)
	assert_true(keeper.spent())
	var later := CrossingBottle.allowed(plan, shell.session, CrossingTuning.standard())
	assert_eq(later.find_piece(_piece()), -1, "the next plan loses its bottle")
	keeper.found(1)
	assert_eq(keeper.found_count, 1)


# sin-proxima-isla: its note sends the reader to the next island, and the last crossing has none after it.
func test_solo_the_last_crossing_brings_no_bottle() -> void:
	ShortJourney.use()
	var shell := _shell()
	shell.travel.travel(&"coast_cay")
	await wait_process_frames(2)
	assert_true(shell.travel.is_final_crossing(), "leaving the coast cay ends this journey")
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var band := DataEnums.DistanceBand.FAR
	var left: int = shell.travel.journey_index()
	var rng := RandomNumberGenerator.new()
	var bottled: int = -1
	for at: int in 300:
		rng.seed = at
		var plan := CrossingPlan.roll(raft, band, WeatherManager.sky, rng, CrossingTuning.standard(), 1, shell.travel.ramp_stage(), true, left)
		if plan.find_piece(_piece()) >= 0:
			bottled = at
			break
	assert_gte(bottled, 0, "the dice alone would put one there")
	rng.seed = bottled
	var crossing := Crossing.launch(shell.session, raft, [1] as Array[int], 100.0, band, rng)
	assert_eq(crossing.plan.find_piece(_piece()), -1, "the last crossing's plan holds none")
	assert_false(BotellaKeeper.of(shell.session).spent(), "and the run has found none")
	ShortJourney.restore()


func test_the_way_is_read_from_the_landing() -> void:
	var shell := _shell()
	var built: IslandLayout = shell.island.built
	var from: Vector2i = built.landing_cells()[0]
	assert_eq(BotellaKeeper.way(built, from + Vector2i(0, -5)), 0, "north")
	assert_eq(BotellaKeeper.way(built, from + Vector2i(1, 6)), 1, "south")
	assert_eq(BotellaKeeper.way(built, from + Vector2i(7, 2)), 2, "east")
	assert_eq(BotellaKeeper.way(built, from + Vector2i(-7, 2)), 3, "west")
	assert_eq(BotellaKeeper.pick_cell(null, 1), BotellaKeeper.NO_CELL)


func test_a_client_takes_the_hosts_wreck_only_when_it_is_shaped_like_one() -> void:
	var shell := _shell()
	var keeper := BotellaKeeper.of(shell.session)
	keeper.apply_wreck(0, Vector2i(3, 3))
	assert_eq(keeper.wreck_index, -1)
	keeper.apply_wreck(2, Vector2i(-1, 3))
	assert_eq(keeper.wreck_index, -1)
	keeper.apply_wreck(5, Vector2i(3, 3))
	assert_eq(keeper.wreck_index, 5)
	assert_null(keeper.marker(), "no pole on another island")


func test_a_crossing_with_no_keeper_still_lets_the_bottle_be_taken() -> void:
	NetManager.leave()
	var beats: Array[RefCounted] = [CrossingBeat.create(40.0, K.FLOTSAM, 3, _piece())]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	CrossingRig.run(crossing, 39.0)
	assert_true(crossing.take_flotsam(0, 1))
	assert_eq(crossing.bottle.taker, 1)
	assert_true(crossing.taken.has(0))
	var mirror := CrossingBottle.new()
	mirror.read(crossing.play_state()["bottle"], crossing)
	assert_eq(mirror.taker, 1)
	assert_eq(mirror.taken_at_s, crossing.bottle.taken_at_s, "fished when the host says, not when it was heard")
	mirror.read([77, 39.0], crossing)
	assert_eq(mirror.taker, 1)
	var other := CrossingBottle.new()
	for bad: Variant in [1, [1], [77, 39.0], [1, "x"], [1, INF], "x"]:
		other.read(bad, crossing)
		assert_eq(other.taker, 0, "%s is refused" % [bad])
