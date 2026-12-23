extends GutTest
## la-desembocadura with exactly 1 player, offline, through the game shell (island-generation "The
## river mouth"; creatures-ai "Bull shark in the river"; ui-shell "The bull shark in the album and the
## libreta"). On a line of the sandbar, the mangrove key and a reef, pinned to the river mouth: the
## lone player lands with the passenger launch on the river's bank, drawn upright from its own picture
## with its loot beside it, and two bull sharks in the river by it; says the river mouth's line once
## and the map page names it; swimming alone in the river they are circled and struck for 30 and
## bleed; climbing onto the bank before the circle ends, they are given up and never struck; a guamo
## blown while it circles sends it off, and nothing strikes for the next 15 s. The album says the
## bull shark's line once; its note is written after 10 s of watching it from the bank, and then the
## mark shows over a bull shark that circles and over none that patrols. Nothing needs a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MAP_PAGE_SCENE: PackedScene = preload("res://scenes/shell/map_page.tscn")
const MANGLAR_SOLO: GDScript = preload("res://tests/unit/test_el_manglar_solo.gd")
const T := DataEnums.Terrain
const CHAIN: StringName = &"mangrove_maze"
const RIO: StringName = &"rio"
const LAUNCH: StringName = &"lancha_de_pasaje"
const SHARK: StringName = &"tiburon_toro"
const HORN: StringName = &"conch_horn"
const LOOT: Dictionary[StringName, int] = {
	&"life_vest": 3, &"inner_tube": 2, &"rope": 2, &"tarp": 1, &"driftwood": 2,
}
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const STEP_S: float = 0.1
var settings_path: String = UserTmp.path("test_la_desembocadura_solo_settings.cfg")
var rio: ChainVariantData
## What the watch saw since it began: how much health the lone player lost at each loss, to what,
## and every state the stepped bull shark was in.
var _hurt_sizes: Array[float] = []
var _hurt_causes: Array[StringName] = []
var _states: Array[StringName] = []


func before_all() -> void:
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	rio = chain.variant(RIO)


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(MANGLAR_SOLO._manglar_journey())
	ChainVariants.pin(CHAIN, RIO)
	_hurt_sizes.clear()
	_hurt_causes.clear()
	_states.clear()


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


static func on_the_river(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


# A solo shell at the river mouth at dawn, creatures standing, the sky's clock stopped, the lone
# player's input off and every frame of theirs and the creatures' off (the test steps one bull shark
# and the player as the host's frames would). Null when the travel did not land there.
func _at_the_river() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = true
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return on_the_river(shell), LAND_S)
	if not on_the_river(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	for creature: Creature in _spawner(shell).creatures():
		creature.set_physics_process(false)
	return shell


static func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner


static func _world(shell: GameShell) -> CreatureWorld:
	return _spawner(shell).world


static func _sharks(shell: GameShell) -> Array[Creature]:
	var spawner := _spawner(shell)
	return spawner.creatures(SHARK) if spawner != null else [] as Array[Creature]


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


static func _beside(built: IslandLayout, cell: Vector2i, kind: int) -> bool:
	for step: Vector2i in CreatureNav.STEPS_4:
		if built.terrain.terrain_at(cell + step) == kind:
			return true
	return false


# A dry cell within two cells of `cell` that the lone player can stand on, the nearest first (ties in
# reading order); (-1, -1) if none. The ground is read as it is now: at high water the tide has the
# river's edge under a cell of shallows.
static func _bank_beside(shell: GameShell, cell: Vector2i) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_d: int = 1 << 30
	for dy: int in range(-2, 3):
		for dx: int in range(-2, 3):
			var kind: int = shell.session.terrain.terrain_at(cell + Vector2i(dx, dy))
			if not IslandLayout.WALKABLE.has(kind) or TerrainQuery.is_water(kind):
				continue
			if dx * dx + dy * dy < best_d:
				best_d = dx * dx + dy * dy
				best = cell + Vector2i(dx, dy)
	return best


# A river cell 3 to 5 tiles from `shark`, in water it swims to, with the bank within two cells (a
# swimmer a stroke or two from land); the nearest such to 4 tiles, or (-1, -1).
static func _swim_spot(shell: GameShell, shark: Creature) -> Vector2i:
	var world := _world(shell)
	var from := CreatureNav.cell_of(shark.position)
	var best := Vector2i(-1, -1)
	var best_off: float = INF
	for dy: int in range(-5, 6):
		for dx: int in range(-5, 6):
			var cell := from + Vector2i(dx, dy)
			var tiles: float = Vector2(dx, dy).length()
			if tiles < 3.0 or tiles > 5.0 or shell.island.built.terrain.terrain_at(cell) != T.BRACKISH:
				continue
			if not world.nav.joined(shark.data.keep_off_shore_tiles, from, cell) or _bank_beside(shell, cell).x < 0:
				continue
			if absf(tiles - 4.0) < best_off:
				best_off = absf(tiles - 4.0)
				best = cell
	return best


# The pick-ups lying within `tiles` of `cell`, counted by item.
static func _items_near(shell: GameShell, cell: Vector2i, tiles: float) -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.is_queued_for_deletion():
			continue
		if Vector2(CreatureNav.cell_of(item.global_position) - cell).length() <= tiles + 0.01:
			found[item.item_id] = found.get(item.item_id, 0) + item.count
	return found


# Puts `count` of `id` in `body`'s bag and in their hand; the slot it is in.
static func _hold(body: PlayerBody, id: StringName, count: int) -> int:
	body.inventory.add(id, count)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return index
	return -1


# One step of 0.1 s for `shark` and the lone player; notes each loss of health and its cause, and
# the shark's state.
func _step(shark: Creature, body: PlayerBody) -> void:
	var before: float = body.meters.health
	shark.advance(STEP_S)
	body.advance(STEP_S)
	if body.meters.health < before:
		_hurt_sizes.append(before - body.meters.health)
		_hurt_causes.append(body.meters._last_harm)
	if not _states.has(shark.state_name()):
		_states.append(shark.state_name())


func _watch(shark: Creature, body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		_step(shark, body)


# Steps until `done` holds or `seconds` pass; true if it held.
func _until(shark: Creature, body: PlayerBody, seconds: float, done: Callable) -> bool:
	for i: int in roundi(seconds / STEP_S):
		_step(shark, body)
		if done.call():
			return true
	return false


# The lone player swimming clean at energy 80 a stroke or two from the bank, 3 to 5 tiles from the first
# bull shark, until it circles them; that shark, or null (the test has failed).
func _circled(shell: GameShell) -> Creature:
	var sharks := _sharks(shell)
	if sharks.is_empty():
		fail_test("no bull shark in the river")
		return null
	var shark: Creature = sharks[0]
	var spot := _swim_spot(shell, shark)
	if spot.x < 0:
		fail_test("no stretch of river to swim in by the bull shark")
		return null
	var body := shell.session.body(1)
	body.global_position = IslandLayout.cell_center(spot)
	body.velocity = Vector2.ZERO
	body.meters.energy = 80.0
	assert_true(TerrainQuery.is_water(shell.session.terrain.terrain_at(CreatureNav.cell_of(body.global_position))), "the lone player swims")
	assert_eq(_world(shell).company_near(body, shark.data.alone_radius_tiles), 0, "alone: no teammate, no companion")
	if not _until(shark, body, 5.0, func() -> bool: return shark.state_name() == &"CIRCLE"):
		fail_test("the bull shark never circled the lone swimmer (%s)" % [_states])
		return null
	return shark


func test_a_lone_player_lands_with_two_bull_sharks_in_the_river_by_the_launch() -> void:
	var shell: GameShell = await _at_the_river()
	assert_not_null(shell, "the lone player lands on the river mouth")
	if shell == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
	var layout: IslandLayoutData = shell.island.layout
	assert_eq(ChainVariants.variant_id(layout), RIO, "the river mouth")
	assert_eq(IslandSource.source_id(layout), CHAIN, "still the mangrove key")
	assert_eq(layout.get_display_name("es"), "La desembocadura", "its name")
	var built: IslandLayout = shell.island.built
	assert_true(built.poi_cells.has(LAUNCH), "the passenger launch stands")
	assert_false(built.poi_cells.has(&"lancha_turistica"), "in place of the eco-tour boat")
	if not built.poi_cells.has(LAUNCH):
		return
	var launch: Vector2i = built.poi_cells[LAUNCH]
	assert_true(_beside(built, launch, T.BRACKISH), "on the river's bank")
	var view := shell.island.get_node_or_null(^"Decor") as DecorView
	assert_not_null(view)
	if view != null:
		var piece: Dictionary = view.piece_for({"decor_id": LAUNCH, "cell": launch})
		assert_eq(piece["kind"], DecorView.PIECE_UPRIGHT, "the launch is drawn upright")
		var look := piece["look"] as DecorLook
		assert_true(look != null and look.texture != null and look.texture.resource_path.ends_with("%s.png" % LAUNCH), "from its own picture")
	var loot := _items_near(shell, launch, 3.0)
	for id: StringName in LOOT:
		assert_gte(loot.get(id, 0), LOOT[id], "%s by the launch (%s)" % [id, loot])
	var sharks := _sharks(shell)
	assert_eq(sharks.size(), 2, "two bull sharks")
	for shark: Creature in sharks:
		var cell := CreatureNav.cell_of(shark.nest)
		assert_eq(built.terrain.terrain_at(cell), T.BRACKISH, "in the river")
		assert_lte(_chebyshev(cell, launch), 12, "within 12 tiles of the launch")
		assert_eq(shark.world, _world(shell), "on the island's world")


func test_the_lone_player_says_the_river_mouths_line_once_and_the_map_names_it() -> void:
	var shell: GameShell = await _at_the_river()
	assert_not_null(shell)
	if shell == null:
		return
	var watch: VariantWatch = shell.hud.variant_watch
	assert_not_null(watch, "the run HUD watches the island's variant")
	if watch == null:
		return
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told, [RIO] as Array[StringName], "told once")
	assert_eq(watch.last_line, rio.landing_line_es)
	var bubble := shell.session.body(1).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "the lone player says it")
	if bubble != null:
		assert_eq(bubble.text, rio.landing_line_es)
	watch.step(60.0)
	assert_eq(watch.told.size(), 1, "once only")
	var page := MAP_PAGE_SCENE.instantiate() as MapPage
	add_child_autofree(page)
	page.bind(shell.session)
	assert_true(page.where_line().begins_with("La desembocadura · "), "the map page names it: %s" % page.where_line())


func test_a_lone_swimmer_in_the_river_is_circled_and_struck_for_thirty() -> void:
	var shell: GameShell = await _at_the_river()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var shark := _circled(shell)
	if shark == null:
		return
	assert_eq(_hurt_sizes.size(), 0, "nothing yet while it circles")
	var struck := _until(shark, body, 10.0, func() -> bool: return not _hurt_sizes.is_empty())
	assert_true(struck, "the circle ends in a strike (%s)" % [_states])
	if not struck:
		return
	assert_almost_eq(_hurt_sizes[0], 30.0, 0.01, "for 30")
	assert_eq(_hurt_causes[0], SHARK, "a bull shark's bite")
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING), "and the lone swimmer bleeds")
	_step(shark, body)
	assert_eq(shark.state_name(), &"RETREAT", "then it pulls back")


func test_a_lone_swimmer_who_climbs_onto_the_bank_before_the_circle_ends_is_given_up() -> void:
	var shell: GameShell = await _at_the_river()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var shark := _circled(shell)
	if shark == null:
		return
	var bank := _bank_beside(shell, CreatureNav.cell_of(body.global_position))
	body.global_position = IslandLayout.cell_center(bank)
	assert_false(TerrainQuery.is_water(shell.session.terrain.terrain_at(bank)), "on the bank")
	_watch(shark, body, 12.0)
	assert_eq(_hurt_sizes.size(), 0, "never struck on the bank")
	assert_true(_states.has(&"GIVE_UP"), "the bull shark gives them up with its tell (%s)" % [_states])
	assert_ne(shark.state_name(), &"CIRCLE", "and circles no more")


func test_a_guamo_blown_while_it_circles_sends_it_off() -> void:
	var shell: GameShell = await _at_the_river()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var shark := _circled(shell)
	if shark == null:
		return
	var slot := _hold(body, HORN, 1)
	assert_true(ItemUser.use(body, slot, 0), "the lone player blows the guamo in the water")
	_step(shark, body)
	var brain := shark.brain as PatrolCircleStrike
	assert_eq(brain.scares, 1, "the noise reached it")
	assert_eq(shark.state_name(), &"LEAVE", "it swims off")
	_states.clear()
	_watch(shark, body, 15.0)
	assert_eq(_hurt_sizes.size(), 0, "nothing strikes the lone swimmer for 15 s")
	assert_false(_states.has(&"CIRCLE") or _states.has(&"STRIKE"), "it keeps off (%s)" % [_states])
	assert_eq(body.inventory.count_id(HORN), 1, "the guamo is never used up")


func test_the_album_says_its_line_once_and_with_its_note_in_use_a_circling_bull_shark_is_marked() -> void:
	var shell: GameShell = await _at_the_river()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var album := AlbumKeeper.of(shell.session)
	var notes := ApuntesKeeper.of(shell.session)
	album.set_process(false)
	notes.set_process(false)
	var sharks := _sharks(shell)
	if sharks.is_empty():
		fail_test("no bull shark in the river")
		return
	var shark: Creature = sharks[0]
	var spot := _swim_spot(shell, shark)
	if spot.x < 0:
		fail_test("no stretch of river by the bull shark")
		return
	# On the bank by that stretch, standing still, 3 to 7 tiles from the bull shark at its post.
	var bank := _bank_beside(shell, spot)
	body.global_position = IslandLayout.cell_center(bank)
	body.velocity = Vector2.ZERO
	album.perfil.album_seen = PackedStringArray()
	album.said.clear()
	# una-a-la-vez: nothing is said under the fade.
	ScreenFade.over(album).fade_in(0.0)
	var data := GameState.content.get_entry(&"creatures", SHARK) as CreatureData
	for i: int in 12:
		album.step(AlbumKeeper.GAP_S + AlbumKeeper.LOOK_S)
	assert_eq(album.said.count(data.sight_line_es), 1, "the album says its line once: %s" % [album.said])
	notes.step(5.0)
	assert_false(notes.apuntes.has(SHARK), "5 s is not enough")
	notes.step(5.1)
	assert_true(notes.apuntes.has(SHARK), "the libreta writes it after 10 s watched from the bank")
	assert_true(notes.apuntes.is_in_use(SHARK), "and the note goes in use")
	# Into the river: the bull shark that patrols is not marked; once it circles, it is.
	body.global_position = IslandLayout.cell_center(spot)
	body.meters.energy = 80.0
	var circling: int = 0
	for i: int in 60:
		_step(shark, body)
		notes.step(STEP_S)
		var marked: bool = notes.aware_marks.has(shark.global_position)
		if shark.state_name() == &"CIRCLE":
			circling += 1
			assert_true(marked, "a circling bull shark is marked")
		else:
			assert_false(marked, "one that is %s is not" % shark.state_name())
		if circling >= 5:
			break
	assert_gte(circling, 5, "it circled the lone swimmer (%s)" % [_states])
