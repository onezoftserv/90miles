extends GutTest
## lo-pesao-no-estorba (player-movement "Delivering a heavy find"), with exactly 1 player, offline, through
## the real game: a heavy find that rode in beside the raft lies clear of the spot she is mended from, still
## near enough to go on her and to sail again; whatever part of the raft it is left beside, it sails, the
## nearest first; and a raft the cutter rams takes it with her, sound or not.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"
const REEF: StringName = &"reef_traps"
const MOTOR: StringName = &"wreck_motor"
const BATTERY: StringName = &"wreck_battery"
const CHAINS: Array[StringName] = [&"reef_traps", &"mangrove_maze", &"rock_colony", &"lighthouse_caridad", &"storm_family", &"wreck_freighter"]
const SEEDS: int = 6

var settings_path: String = UserTmp.path("test_lo_pesao_no_estorba.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false


# The party's crossing over with the raft at 90 of 100 and `item` beside her, and the party on `island_id`.
func _sail_to(island_id: StringName, item: StringName = MOTOR, caught: bool = false) -> void:
	shell.session.set_meta(HeavyLoads.CARGO_META, {"items": [item] as Array[StringName]})
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.launched = 100.0
	result.maximum = 100.0
	result.integrity = 90.0
	result.caught = caught
	shell.travel._results.append(result)
	if caught:
		shell.travel._relocate(island_id, 2)
	else:
		shell.travel.travel(island_id)
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_id(), island_id)


func _raft() -> Raft:
	return shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_NAME)) as Raft


func _brought(item: StringName = MOTOR) -> Array[HeavyLoad]:
	return HeavyLoads.of(shell.session).loads.filter(func(find: HeavyLoad) -> bool: return find.brought and find.item_id == item)


func _pressed_at(at: Vector2) -> Interactable:
	var things: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		things.append(node as Interactable)
	return InteractionPicker.pick(at, things, shell.session.body(1))


func test_on_every_kind_of_island_it_lies_clear_of_the_raft() -> void:
	var tuning := HeavyTable.standard()
	var islands: int = 0
	var clear: int = 0
	for chain: StringName in CHAINS:
		for run: int in SEEDS:
			var data: IslandLayoutData = IslandSource.resolve(chain, 3 + run % 3, 700 + run, null, {})["layout"]
			var built := IslandLayout.build(data)
			if built.raft_site.x < 0:
				continue
			islands += 1
			var where: String = "%s, run %d" % [chain, 700 + run]
			var cells: Array[Vector2i] = HeavyLoads.cargo_cells(built, tuning.cargo_reach_tiles)
			var work: Vector2i = built.raft_site + Raft.work_side(built.terrain, built.raft_site, built.palms)
			assert_false(cells.has(work), "%s: never on the cell she is mended from" % where)
			if cells.is_empty():
				continue
			var first: Vector2i = cells[0]
			assert_false(TerrainQuery.is_water(built.terrain.terrain_at(first)), "%s: dry" % where)
			assert_ne(first, RumboKeeper.cell_near_site(built), "%s: not on the arrow post" % where)
			if not IslandLayout.raft_berth(built.raft_site, StructureArt.land_side(built.terrain, built.raft_site)).has(first):
				clear += 1
	assert_gt(islands, 30)
	assert_gt(float(clear) / islands, 0.95, "off the raft's berth on nearly every island: %d of %d" % [clear, islands])
	print("LOPESAO %d of %d" % [clear, islands])


func test_solo_the_raft_is_mended_with_the_motor_lying_there() -> void:
	_start()
	for island: StringName in [COAST, REEF, &"lighthouse_caridad"]:
		await _sail_to(island)
		var raft := _raft()
		assert_not_null(raft)
		var motor: HeavyLoad = _brought()[0]
		assert_eq(_pressed_at(raft.work_point.global_position), raft.work_point, "%s: at her work point the press is the raft's" % island)
		assert_eq(_pressed_at(motor.global_position), motor.handle, "%s: over the motor it is the motor's" % island)
		assert_eq(HeavyLoads.of(shell.session).cargo_for(raft), [motor] as Array[HeavyLoad], "%s: left there, it sails again" % island)


func test_solo_the_job_on_the_raft_takes_it_from_the_ground() -> void:
	_start()
	await _sail_to(COAST)
	var raft := _raft()
	var me := shell.session.body(1)
	me.global_position = raft.work_point.global_position
	assert_true(raft.open_job_for(me, GameState.content.get_entry(&"recipes", &"raft_fuera_borda") as RecipeData))
	var motor: HeavyLoad = _brought()[0]
	raft.job.deposit(me)
	assert_true(motor.consumed, "within a hand of the job")


func test_solo_beside_any_part_of_the_raft_it_sails_and_the_nearest_first() -> void:
	_start()
	await _sail_to(COAST, BATTERY)
	var raft := _raft()
	var keeper := HeavyLoads.of(shell.session)
	keeper.consume(_brought(BATTERY)[0])
	var far: Vector2 = Raft.length_from(shell.session.terrain, shell.island.built.raft_site)
	assert_gt(far.length(), 32.0)
	var beyond := keeper.lay(BATTERY, raft.position + far * 2.7)
	assert_true(keeper.cargo_for(raft).is_empty(), "well past her far end")
	# lo-dicho-dicho: she is six tiles long, so the cell just past her is beside her.
	var past_her := keeper.lay(MOTOR, raft.position + far.normalized() * IslandLayout.TILE * 6.0)
	assert_eq(keeper.cargo_for(raft), [past_her] as Array[HeavyLoad], "beside her far end, as she is drawn")
	keeper.consume(past_her)
	assert_false("".join(InteractPrompt.raft_lines(raft, HudText.load_default(), "en")).contains("Goes on"))
	var at_the_end := keeper.lay(BATTERY, raft.position + far + Vector2(0.0, 24.0))
	assert_eq(keeper.cargo_for(raft), [at_the_end] as Array[HeavyLoad], "by her far end")
	var nearer := keeper.lay(MOTOR, raft.position + Vector2(0.0, 16.0))
	assert_eq(keeper.cargo_for(raft), [nearer] as Array[HeavyLoad], "the nearest, not the first in the list")
	var words := HudText.load_default()
	assert_true(InteractPrompt.raft_lines(raft, words, "es").has(words.line(&"raft_takes", "es") % nearer.display_name("es")), "the launch says which one goes")
	keeper.load_cargo(raft)
	assert_true(nearer.consumed)
	assert_false(at_the_end.consumed or beyond.consumed, "one at a crossing")


func test_solo_a_raft_the_cutter_rams_takes_it_all() -> void:
	_start()
	var rope := InventorySlot.new()
	rope.item_id = &"rope"
	rope.count = 2
	shell.travel.stow_cargo(&"raft", [rope] as Array[InventorySlot])
	await _sail_to(COAST, MOTOR, true)
	assert_null(_raft(), "no raft comes ashore")
	assert_true(_brought().is_empty(), "nor what rode beside her")
	assert_false(shell.session.has_meta(HeavyLoads.CARGO_META), "and it does not wait for a later one")
	assert_true(shell.travel.brought_pickups.is_empty(), "nor what was in her box")


# Two on the raft were rammed; the third had swum: the captives' raft was laid on the swimmer's shore.
func test_the_raft_of_taken_friends_does_not_land_for_who_swam() -> void:
	_start()
	var rammed := CrossingResult.new()
	rammed.route_id = &"raft"
	rammed.launched = 100.0
	rammed.maximum = 100.0
	rammed.integrity = 90.0
	assert_eq(shell.travel.arrival_integrity(), 0.0)
	shell.travel._results.append(rammed)
	assert_gt(shell.travel.arrival_integrity(), 0.0)
	rammed.caught = true
	assert_eq(shell.travel.arrival_integrity(), 0.0, "the cutter has her")
	assert_true(shell.travel.salvage_kit().is_empty(), "and no planks of hers are on the beach")
