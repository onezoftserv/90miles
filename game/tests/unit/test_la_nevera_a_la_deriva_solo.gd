extends GutTest
## la-nevera-a-la-deriva with exactly 1 player, offline, through the game shell (island-generation "The
## floating cooler"; creatures-ai "A home range given by a set piece"; crafting-inventory "A can of
## beer"). On a line of the sandbar, the rocky key and a reef, the floating cooler's set piece pinned to
## stand: it floats off the rocky key with its two reef sharks round it, posted at it; the lone player
## reads the first-sight line coming within sight of it; swims out to it, is offered "Agarrar la
## nevera" and holds it 1 s: the closed cooler with its food and one beer is in their strip, the run
## flag is set and it is gone from the water. Ashore they open it and drink the beer alone: a little
## thirst and the Ánimo. On the next island it never floats again. With a full strip the hold takes
## nothing, they read why and it keeps floating. Nothing needs a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const CHAIN: StringName = &"rock_colony"
const NEXT_CHAIN: StringName = &"reef_traps"
const PIECE: StringName = &"floating_cooler"
const FLAG: StringName = &"set_piece:floating_cooler:agarrar"
const COOLER: StringName = &"nevera_cerrada"
const BEER: StringName = &"cerveza"
const SHARK: StringName = &"reef_shark"
const CONTENTS: Array[StringName] = [&"canned_food", &"pescado_salao", &"compota", &"cerveza"]
const COUNTS: Array[int] = [2, 2, 1, 1]
const M := DataEnums.Meter
## Island 2 of the test's line is the rocky key on this seed, as in test_la_piedra_solo.gd.
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const TILE: float = 16.0
var settings_path: String = UserTmp.path("test_la_nevera_a_la_deriva_solo_settings.cfg")
var words: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(PIEDRA_SOLO._piedra_journey())
	ChainVariants.pin(CHAIN, &"")
	ChainVariants.pin(NEXT_CHAIN, &"")
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the rocky key with the sky's clock stopped, the lone player's input and frames off
# and the cooler's frames off (the test steps them); creatures on, so its sharks come. Null when the
# travel did not land there.
func _on_the_rock() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	assert_null(NeveraDeriva.of(shell.session), "no cooler off the sandbar (a drawn island)")
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return _on_island_now(shell, CHAIN, 2), LAND_S)
	if not _on_island_now(shell, CHAIN, 2):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	var keeper := NeveraDeriva.of(shell.session)
	if keeper != null:
		keeper.set_physics_process(false)
	return shell


static func _on_island_now(shell: GameShell, chain: StringName, index: int) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == chain and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_%d" % [chain, index])


# One step of STEP_S for the lone player, the cooler and the prompt, as the host's frames would.
static func _step(shell: GameShell, keeper: NeveraDeriva) -> void:
	shell.session.body(1).advance(STEP_S)
	keeper.step(STEP_S)
	shell.hud.prompt.tick(STEP_S)


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


# The lone player swims half a tile east of the cooler, rested.
static func _swim_beside(shell: GameShell, keeper: NeveraDeriva) -> PlayerBody:
	var body := shell.session.body(1)
	body.meters.set_value(M.ENERGY, 100.0)
	body.global_position = keeper.spot() + Vector2(TILE * 0.5, 0.0)
	_step(shell, keeper)
	return body


func test_the_lone_player_swims_out_takes_the_cooler_and_drinks_the_beer_ashore() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell, "the lone player lands on the rocky key")
	if shell == null:
		return
	var keeper := NeveraDeriva.of(shell.session)
	assert_not_null(keeper, "the cooler floats off the rocky key")
	if keeper == null:
		return
	var built: IslandLayout = shell.island.built
	assert_eq(built.terrain.terrain_at(keeper.cell), DataEnums.Terrain.DEEP, "in deep water")
	assert_eq(keeper.cell, NeveraDeriva.cell_for(keeper.piece, built, RUN_SEED, 2), "on its own dice")
	# Its two sharks, spawned by the host after the island's own, posted at it.
	assert_eq(keeper.sharks.size(), 2, "two reef sharks")
	for shark: Creature in keeper.sharks:
		assert_true(is_instance_valid(shark), "alive")
		if not is_instance_valid(shark):
			continue
		assert_eq(shark.data.id, SHARK)
		assert_eq(shark.nest, keeper.spot(), "posted at the cooler")
		assert_eq(shark.prowl_range(), 4.0, "keeping 4 tiles round it")
		assert_lte(_chebyshev(shark.cell(), keeper.cell), 5, "round it")
	var spawner := shell.session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	assert_not_null(spawner, "the island's creature spawner")
	var island_sharks: Array[Creature] = spawner.creatures(SHARK) if spawner != null else ([] as Array[Creature])
	for shark: Creature in keeper.sharks:
		assert_true(island_sharks.has(shark), "the island's creatures, as any other")
	# The first sight (already read if they landed within sight of it).
	var body := shell.session.body(1)
	var read_landing: bool = keeper.seen_said
	body.global_position = keeper.spot() + Vector2(9.0 * TILE, 0.0)
	keeper.step(STEP_S)
	assert_eq(keeper.said.count(NeveraDeriva.SEEN_LINE), 1, "they read it once, 9 tiles off at the latest")
	if not read_landing:
		assert_eq(shell.hud.note_label.shown_text(), words.line(NeveraDeriva.SEEN_LINE, "es"), "the first-sight line")
	# Out to it.
	body = _swim_beside(shell, keeper)
	assert_eq(body.movement_state, MovementStep.Move.SWIM, "swimming")
	assert_same(shell.hud.prompt.target, keeper.point, "the prompt offers the grab")
	var lines: PackedStringArray = shell.hud.prompt.lines()
	assert_false(lines.is_empty())
	if not lines.is_empty():
		assert_string_contains(lines[0], "Agarrar la nevera")
	# The lone player holds interact 1 s.
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 8:
		_step(shell, keeper)
	assert_true(keeper.afloat, "not before the hold's end")
	for i: int in 5:
		_step(shell, keeper)
	body.intent = MoveIntent.new()
	assert_false(keeper.afloat, "taken")
	assert_eq(keeper.grabs, 1)
	assert_true(shell.session.run_record.has_flag(FLAG), "the run flag")
	assert_false(keeper.view.visible, "gone from the water")
	var at: int = _slot_of(body, COOLER)
	assert_gt(at, -1, "the closed cooler in their strip")
	if at < 0:
		return
	var inside: Array[InventorySlot] = body.inventory.slots[at].bundle
	assert_eq(inside.size(), CONTENTS.size())
	for i: int in mini(inside.size(), CONTENTS.size()):
		assert_eq(inside[i].item_id, CONTENTS[i])
		assert_eq(inside[i].count, COUNTS[i])
	_step(shell, keeper)
	assert_ne(shell.hud.prompt.target, keeper.point, "nothing more is offered")
	# Ashore: open it and drink the beer alone.
	var ashore: Vector2i = built.solo_spawn if built.solo_spawn.x >= 0 else built.raft_site
	body.global_position = IslandLayout.cell_center(ashore)
	_step(shell, keeper)
	assert_eq(body.movement_state, MovementStep.Move.WALK, "on land")
	assert_true(ItemUser.use(body, at, 0), "opened")
	for i: int in CONTENTS.size():
		assert_eq(body.inventory.count_id(CONTENTS[i]), COUNTS[i], "%s out of it" % CONTENTS[i])
	assert_eq(body.inventory.count_id(&"nevera"), 1, "the empty cooler stays")
	body.meters.set_value(M.THIRST, 50.0)
	body.meters.set_value(M.MORALE, 50.0)
	assert_true(ItemUser.use(body, _slot_of(body, BEER), 0), "the beer drunk")
	assert_almost_eq(body.meters.value(M.THIRST), 55.0, 0.01, "a little thirst")
	assert_almost_eq(body.meters.value(M.MORALE), 60.0, 0.01, "10 Ánimo for the one who drank it")
	assert_eq(body.inventory.count_id(BEER), 0)
	# The next island: taken this run, it never floats again.
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return _on_island_now(shell, NEXT_CHAIN, 3), LAND_S)
	assert_true(_on_island_now(shell, NEXT_CHAIN, 3), "on to the reef")
	assert_null(NeveraDeriva.of(shell.session), "no cooler off the reef: the run took it")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
	# The rocky key's nodes go at the end of a frame.
	await wait_process_frames(2)


func test_with_a_full_strip_nothing_is_taken_and_it_keeps_floating() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell, "the lone player lands on the rocky key")
	if shell == null:
		return
	var keeper := NeveraDeriva.of(shell.session)
	assert_not_null(keeper, "the cooler floats off the rocky key")
	if keeper == null:
		return
	var body := shell.session.body(1)
	for slot: InventorySlot in body.inventory.slots:
		if slot.is_empty():
			slot.item_id = &"cloth"
			slot.count = 1
	body = _swim_beside(shell, keeper)
	assert_same(shell.hud.prompt.target, keeper.point, "offered all the same")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 13:
		_step(shell, keeper)
	body.intent = MoveIntent.new()
	assert_true(keeper.afloat, "it keeps floating")
	assert_eq(keeper.refusals, 1, "refused")
	assert_eq(body.inventory.count_id(COOLER), 0)
	assert_false(shell.session.run_record.has_flag(FLAG), "no flag")
	assert_eq(shell.hud.note_label.shown_text(), "No tienes dónde cargar la nevera.", "they read why")
