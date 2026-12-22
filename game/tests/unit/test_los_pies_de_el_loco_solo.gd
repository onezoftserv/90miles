extends GutTest
## los-pies-de-el-loco with exactly 1 player, offline (island-generation "Heavy finds and the people"): on
## every rocky cay El Loco stood on the cell of his own truck battery, so nobody saw it and the interact
## button carried it off instead of talking to him. The lone player now finds him two tiles or more from it
## on both faces of the island, talks to him at his feet and takes the battery at its own.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const CHAIN: StringName = &"rock_colony"
const QUARRY: StringName = &"cantera"
const EL_LOCO: StringName = &"el_loco"
const BATTERY: StringName = &"wreck_battery"
const SEEDS: Array[int] = [2, 3]
const LAND_S: float = 20.0

var settings_path: String = UserTmp.path("test_los_pies_de_el_loco_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(PIEDRA_SOLO._piedra_journey())


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _on_the_rock(run_seed: int) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return run_seed
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(CHAIN)
	await wait_until(func() -> bool: return _landed(shell), LAND_S)
	WeatherManager.stop()
	var lone := shell.session.body(1)
	lone.player_input.enabled = false
	lone.set_physics_process(false)
	return shell if _landed(shell) else null


static func _landed(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and NpcKeeper.of(shell.session).body_of(EL_LOCO) != null


func test_solo_talks_to_him_at_his_feet_and_takes_the_battery_at_its_own() -> void:
	for face: StringName in [&"", QUARRY]:
		ChainVariants.pin(CHAIN, face)
		for run_seed: int in SEEDS:
			var tag: String = "%s seed %d" % [face if not face.is_empty() else &"colony", run_seed]
			var shell: GameShell = await _on_the_rock(run_seed)
			assert_not_null(shell, "%s lands with him on it" % tag)
			if shell == null:
				continue
			var lone := shell.session.body(1)
			var loco: NpcBody = NpcKeeper.of(shell.session).body_of(EL_LOCO)
			var battery: HeavyLoad = null
			for find: HeavyLoad in HeavyLoads.of(shell.session).loads:
				if find.item_id == BATTERY:
					battery = find
			assert_not_null(battery, "%s: his battery lies there" % tag)
			var apart: Vector2i = (CreatureNav.cell_of(loco.position) - CreatureNav.cell_of(battery.position)).abs()
			assert_gte(maxi(apart.x, apart.y), 2, "%s: %s apart" % [tag, apart])
			lone.global_position = loco.global_position
			await wait_physics_frames(2)
			assert_eq(_picked(lone), loco.interactable, "%s: E talks to him" % tag)
			lone.global_position = battery.global_position
			await wait_physics_frames(2)
			assert_eq(_picked(lone), battery.handle, "%s: E takes hold of the battery" % tag)
			remove_child(shell)
			shell.free()
			NetManager.leave()
			NetManager.start_solo()
			WeatherManager.sky.start_at(0.0)


# What the lone player's interact button goes to where they stand.
func _picked(lone: PlayerBody) -> Interactable:
	var around: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		around.append(node as Interactable)
	return InteractionPicker.pick(lone.global_position, around, lone)


func test_the_cells_kept_clear_are_the_cells_they_are_laid_on() -> void:
	var catalog: ContentCatalog = GameState.content
	for id: StringName in [CHAIN, &"reef_traps", &"wreck_freighter"]:
		var chain := catalog.get_entry(&"chains", id) as ChainData
		for run_seed: int in range(1, 6):
			var layout: IslandLayoutData = IslandSource.reef_island(chain, 4, run_seed, catalog).layout
			var built := IslandLayout.build(layout)
			var session := SESSION_SCENE.instantiate() as CoopSession
			var laid: Array[Vector2i] = []
			for find: HeavyLoad in _furnished(session, built, layout):
				laid.append(CreatureNav.cell_of(find.position))
			var said: Array[Vector2i] = HeavyLoads.laid_cells(built, layout, 4)
			laid.sort()
			said.sort()
			assert_eq(said, laid, "%s seed %d" % [id, run_seed])
			session.free()


func _furnished(session: CoopSession, built: IslandLayout, layout: IslandLayoutData) -> Array[HeavyLoad]:
	add_child(session)
	return HeavyLoads.furnish(session, built, layout, 4).loads
