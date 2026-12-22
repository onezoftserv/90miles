extends GutTest
## los-gemelos with exactly 1 player, offline, through the game shell (island-generation "The twin
## bars"; creatures-ai "Hazards in the shallows"; ui-shell "Telling the twin bars"). The run's island 1
## is pinned to the twin bars: the lone player starts by the hut on the north bar, says the twin bars'
## line once and the map page names them, finds the inner tubes and the raft's build site across the
## channel on the south bar, reads the ford's sign, walks the ford dry at low tide (and swims it at high
## tide), and in the channel a buried stingray stings a plain swim onto it while a crouch held through
## the water shuffles past another. Nothing needs a teammate, and no port is opened.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MAP_PAGE_SCENE: PackedScene = preload("res://scenes/shell/map_page.tscn")
const SANDBAR: StringName = &"sandbar"
const TWINS: StringName = &"gemelos"
const LINE_ES: String = "Dos bancos y un canal por el medio... Aquí alguien se va a mojar."
const FORD_ES: String = "Por aquí se cruza seco cuando la marea 'tá baja. Si 'tá alta, arrastra los pies, que el canal 'tá lleno de rayas."
## The hut's roofed block on the north bar, the ford's sign on the ford's north spit, the ford's two
## rows of shallows between the spits, and a column straight across it from spit to spit.
const HUT: Rect2i = Rect2i(38, 24, 4, 3)
const FORD_SIGN: Vector2i = Vector2i(75, 29)
const FORD: Rect2i = Rect2i(73, 31, 5, 2)
const FORD_NORTH: Vector2i = Vector2i(75, 30)
const FORD_SOUTH: Vector2i = Vector2i(75, 33)
## The stingrays' cells (the layout's `R` glyphs), in reading order.
const RAYS: Array[Vector2i] = [Vector2i(26, 31), Vector2i(39, 31), Vector2i(46, 31), Vector2i(53, 31)]
## Times of day: inside the first low tide (90-270 s), and inside the high tide after it.
const LOW_S: float = 150.0
const HIGH_S: float = 330.0
const STEP_S: float = 0.1

var settings_path: String = UserTmp.path("test_los_gemelos_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	# The pre-run hook holds every test on the crescent; this one wants the twin bars.
	ChainVariants.pin(SANDBAR, TWINS)


func after_each() -> void:
	_key(KEY_E, false)
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo run started on the twin bars, the lone player's input off. Run seed 0: the twin bars as
# drawn, every cell where the layout puts it.
func _on_the_bars() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 0
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	await wait_process_frames(2)
	return shell


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


# One 0.1 s frame of the lone player's own input, prompt and sign note.
func _frame(shell: GameShell) -> void:
	var body := shell.session.body(1)
	body.intent = body.player_input.build_intent()
	body.advance(STEP_S)
	shell.hud.prompt.tick(STEP_S)
	shell.hud.sign_note._process(STEP_S)


static func _cell_of(node: Node2D) -> Vector2i:
	return Vector2i(floori(node.global_position.x / IslandLayout.TILE), floori(node.global_position.y / IslandLayout.TILE))


# The island's clock at `seconds` of the day, and the tide read at once (no frame between, so the sky
# cannot move it on).
static func _tide_at(shell: GameShell, seconds: float) -> void:
	shell.session.climate.time_of_day_s = seconds
	var keeper := TideKeeper.of(shell.session)
	if keeper != null:
		keeper.step()


func _rays(shell: GameShell) -> Array:
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	return spawner.creatures(&"raya")


func _ray_at(shell: GameShell, cell: Vector2i) -> Creature:
	for ray: Creature in _rays(shell):
		if ray.cell() == cell:
			return ray
	return null


# Real steps of the lone player along `direction` (crouch held or not) for `seconds`, the stingray
# stepped after each; returns every movement state the body went through.
static func _go(body: PlayerBody, direction: Vector2, crouch: bool, seconds: float, ray: Creature = null) -> Array[MovementStep.Move]:
	var states: Array[MovementStep.Move] = []
	for i: int in roundi(seconds / STEP_S):
		body.intent = MoveIntent.create(direction, false, crouch, false)
		body.advance(STEP_S)
		if ray != null:
			ray.advance(STEP_S)
		states.append(body.movement_state)
	return states


func test_a_lone_player_starts_on_the_twin_bars_by_the_hut() -> void:
	var shell: GameShell = await _on_the_bars()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var layout: IslandLayoutData = shell.island.layout
	assert_eq(layout.id, SANDBAR, "the sandbar's place")
	assert_eq(ChainVariants.variant_id(layout), TWINS, "the twin bars")
	assert_eq(layout.get_display_name("es"), "Los bancos gemelos")
	assert_eq(layout.get_display_name("en"), "The twin sandbars")
	var body := shell.session.body(1)
	var start: Vector2i = body.cell()
	var nearest: float = INF
	for y: int in range(HUT.position.y, HUT.end.y):
		for x: int in range(HUT.position.x, HUT.end.x):
			nearest = minf(nearest, Vector2(start).distance_to(Vector2(x, y)))
	assert_lte(nearest, 4.0, "the solo start is within 4 tiles of the hut: %s" % start)
	assert_lt(start.y, FORD.position.y, "on the north bar")
	# The hut is drawn over its block, as on the crescent.
	var hut := shell.island.get_node_or_null(NodePath(SandbarIsland.SHELTER_NAME)) as Node2D
	assert_not_null(hut, "the hut is drawn")
	if hut != null:
		assert_eq(hut.position, Vector2((HUT.position.x * 2 + HUT.size.x) * IslandLayout.TILE / 2.0, HUT.position.y * IslandLayout.TILE), "over its own block")
	assert_true(shell.session.terrain.is_sheltered(HUT.get_center()), "the hut's roof shelters")
	# The inner tubes and the raft's site are across the channel, on the south bar.
	var tubes: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == &"inner_tube":
			tubes += item.count
			assert_gt(_cell_of(item).y, FORD.end.y, "a tube on the south bar: %s" % _cell_of(item))
	assert_eq(tubes, 2, "the crescent's two tubes")
	var site := shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_SITE_NAME)) as Node2D
	assert_not_null(site, "the raft's build site")
	if site != null:
		assert_gt(_cell_of(site).y, FORD.end.y, "on the south bar: %s" % _cell_of(site))
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_the_lone_player_says_the_twin_bars_line_once_and_the_map_names_them() -> void:
	var shell: GameShell = await _on_the_bars()
	var body := shell.session.body(1)
	var watch: VariantWatch = shell.hud.variant_watch
	assert_not_null(watch, "the run HUD watches the island's variant")
	if watch == null:
		return
	# el-parte-del-ciclon: the line waits for whatever they are saying (an animal's sight line, here).
	var earlier: Node = body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
	if earlier != null:
		watch.step(VariantWatch.DELAY_S + 0.1)
		assert_eq(watch.told.size(), 0, "not over their own words")
		earlier.free()
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told, [TWINS] as Array[StringName], "told once")
	assert_eq(watch.last_line, LINE_ES)
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "the lone player says it")
	if bubble != null:
		assert_eq(bubble.text, LINE_ES)
	watch.step(60.0)
	assert_eq(watch.told.size(), 1, "once only")
	var page := MAP_PAGE_SCENE.instantiate() as MapPage
	add_child_autofree(page)
	page.bind(shell.session)
	assert_true(page.where_line().begins_with("Los bancos gemelos · "), "the map page names them: %s" % page.where_line())


func test_a_lone_player_reads_the_fords_sign() -> void:
	var shell: GameShell = await _on_the_bars()
	var ford_sign: IslandSign = null
	for node: Node in shell.session.get_children():
		var sign_node := node as IslandSign
		if sign_node != null and sign_node.line_es == FORD_ES:
			ford_sign = sign_node
	assert_not_null(ford_sign, "a sign tells the ford")
	if ford_sign == null:
		return
	assert_eq(_cell_of(ford_sign), FORD_SIGN, "on the ford's north spit")
	assert_string_contains(ford_sign.line_en, "stingrays")
	var body := shell.session.body(1)
	body.global_position = ford_sign.global_position
	_frame(shell)
	assert_same(shell.hud.prompt.target, ford_sign, "the sign is the candidate")
	_key(KEY_E, true)
	_frame(shell)
	_key(KEY_E, false)
	_frame(shell)
	var note := shell.hud.sign_note
	assert_true(note.is_open(), "E opens the note")
	assert_eq(note.text_shown(), FORD_ES, "the whole sign, in Spanish")


func test_the_ford_is_a_dry_walk_at_low_tide_and_a_swim_at_high() -> void:
	var shell: GameShell = await _on_the_bars()
	var body := shell.session.body(1)
	var terrain: TerrainQuery = shell.session.terrain
	assert_eq(terrain.terrain_at(FORD_NORTH), DataEnums.Terrain.BEACH, "the north spit")
	assert_eq(terrain.terrain_at(FORD_SOUTH), DataEnums.Terrain.BEACH, "the south spit")
	_tide_at(shell, LOW_S)
	terrain = shell.session.terrain
	assert_same(body.terrain, terrain, "the player walks the tide's ground")
	for y: int in range(FORD.position.y, FORD.end.y):
		assert_eq(terrain.terrain_at(Vector2i(FORD_NORTH.x, y)), DataEnums.Terrain.BEACH, "low tide: the ford's row %d is beach" % y)
	body.global_position = IslandLayout.cell_center(FORD_NORTH)
	var states: Array[MovementStep.Move] = _go(body, Vector2.DOWN, false, 1.0)
	assert_false(states.has(MovementStep.Move.SWIM), "across without a swim: %s" % [states])
	assert_gte(body.cell().y, FORD_SOUTH.y, "on the south bar: %s" % body.cell())
	_tide_at(shell, HIGH_S)
	for y: int in range(FORD.position.y, FORD.end.y):
		assert_eq(shell.session.terrain.terrain_at(Vector2i(FORD_NORTH.x, y)), DataEnums.Terrain.SHALLOWS, "high tide: the ford's row %d is water" % y)
	states = _go(body, Vector2.UP, false, 1.2)
	assert_true(states.has(MovementStep.Move.SWIM), "back across, a swim")
	assert_lte(body.cell().y, FORD_NORTH.y, "on the north bar again: %s" % body.cell())


func test_a_stingray_in_the_channel_stings_a_swim_and_spares_a_crouch() -> void:
	var shell: GameShell = await _on_the_bars()
	var body := shell.session.body(1)
	_tide_at(shell, HIGH_S)
	var rays := _rays(shell)
	assert_eq(rays.size(), 4, "four stingrays in the channel")
	var cells: Array[Vector2i] = []
	for ray: Creature in rays:
		cells.append(ray.cell())
	cells.sort()
	assert_eq(cells, RAYS, "on their own cells")
	var first := _ray_at(shell, RAYS[1])
	var second := _ray_at(shell, RAYS[2])
	assert_not_null(first)
	assert_not_null(second)
	if first == null or second == null:
		return
	assert_eq(shell.session.terrain.terrain_at(first.cell()), DataEnums.Terrain.SHALLOWS, "buried in the shallows")
	# A plain swim onto the first: stung.
	var health: float = body.meters.health
	body.global_position = first.position + Vector2(0.0, -1.5 * IslandLayout.TILE)
	var states: Array[MovementStep.Move] = _go(body, Vector2.DOWN, false, 0.5, first)
	assert_true(states.has(MovementStep.Move.SWIM), "swimming the channel")
	var brain := first.brain as StaticHazard
	assert_eq(brain.pricks, 1, "the tail whips a plain swim")
	assert_lt(body.meters.health, health, "and it hurts")
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING), "the tail cuts")
	# The same lone player holding crouch over the second: a dive, the shuffle, spared.
	body.meters.set_status(DataEnums.Status.BLEEDING, false)
	health = body.meters.health
	body.global_position = second.position + Vector2(0.0, -1.5 * IslandLayout.TILE)
	states = _go(body, Vector2.DOWN, true, 0.5, second)
	assert_true(states.has(MovementStep.Move.DIVE), "crouching in the water is a dive")
	var other := second.brain as StaticHazard
	assert_eq(other.pricks, 0, "the shuffle scares it off")
	assert_eq(other.negated, 1)
	assert_eq(body.meters.health, health, "unhurt")
