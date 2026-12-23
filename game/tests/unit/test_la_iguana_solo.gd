extends GutTest
## la-iguana with exactly 1 player, offline, through the game shell (creatures-ai "The iguana",
## "Iguanas on the rocky key and the storm key"; ui-shell "The iguana in the album and the libreta").
## On a journey whose second stop is the rocky key, standard or quarry, two or three iguanas stand on
## its rock, dune or scrub, on the island's world, and so they do on the storm key. At noon the lone
## player walks up behind one, holds the interact button through the session's own interaction path
## and has a raw iguana; one cornered against the water turns at bay and bites them. The album says
## its line once, the libreta writes it after 10 s of watching it unseen, and the note then marks a
## basking iguana. The run-bot table's switch that leaves the iguanas out stands none and moves no
## other creature. A minute on the storm key prints no error.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const ROCK: StringName = &"rock_colony"
const STORM: StringName = &"storm_family"
const QUARRY: StringName = &"cantera"
const IGUANA: StringName = &"iguana"
const RAW: StringName = &"iguana_raw"
const T := DataEnums.Terrain
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const STEP_S: float = 0.1
## 11:00 on the island's clock.
const NOON_S: float = 150.0
## Longer than any line of the album is up.
const LINE_S: float = 10.0
var settings_path: String = UserTmp.path("test_la_iguana_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	# el-hotel: the family's storm key, whatever the run seed draws (one in three is the resort).
	ChainVariants.pin(&"storm_family", &"")


func after_each() -> void:
	CreaturePosts.left_out.clear()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell landed on the second stop of `journey` (`chain`), creatures standing, the sky's clock
# stopped at noon and the lone player's input off. Null when the travel did not land there.
func _land(journey: JourneyData, chain: StringName) -> GameShell:
	Journey.use(journey)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = true
	assert_eq(shell.travel.next_id(), chain)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == chain and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % chain), LAND_S)
	if shell.travel.history.current_id() != chain:
		return null
	WeatherManager.stop()
	WeatherManager.sky.clock.set_time(NOON_S, WeatherManager.sky.clock.day)
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	return shell


func _on_the_rock(variant_id: StringName) -> GameShell:
	ChainVariants.pin(ROCK, variant_id)
	return await _land(PIEDRA_SOLO._piedra_journey(), ROCK)


static func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner


static func _clear(body: PlayerBody) -> void:
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)


# The iguanas stand where the posts put them: 2 or 3, on rock, dune or scrub, on the island's world.
func _assert_iguanas(shell: GameShell, what: String) -> Array[Creature]:
	var spawner := _spawner(shell)
	assert_not_null(spawner, "%s: creatures stand" % what)
	if spawner == null:
		return [] as Array[Creature]
	var found: Array[Creature] = spawner.creatures(IGUANA)
	assert_between(found.size(), 2, 3, "%s: two or three iguanas" % what)
	var built: IslandLayout = shell.island.built
	for iguana: Creature in found:
		var ground: int = built.terrain.terrain_at(CreatureNav.cell_of(iguana.position))
		assert_true([T.ROCK, T.DUNE, T.SCRUB].has(ground), "%s: on rock, dune or scrub (%d)" % [what, ground])
		assert_eq(iguana.world, spawner.world, "%s: on the island's world" % what)
	return found


# Every creature but the iguanas, by kind and the cell it was stood on, sorted.
static func _others(shell: GameShell) -> PackedStringArray:
	var found := PackedStringArray()
	for creature: Creature in _spawner(shell).creatures():
		if creature.data.id != IGUANA:
			found.append("%s@%s" % [creature.data.id, CreatureNav.cell_of(creature.nest)])
	found.sort()
	return found


# Steps `iguana` and the lone body by hand, 0.1 s at a time, as the host's frames would.
static func _step(iguana: Creature, body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		if is_instance_valid(iguana):
			iguana._physics_process(STEP_S)
		body.advance(STEP_S)


func test_a_lone_player_finds_iguanas_on_the_standard_rocky_key_and_on_the_quarry() -> void:
	var shell: GameShell = await _on_the_rock(&"")
	assert_not_null(shell, "the lone player lands on the rocky key")
	if shell == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_eq(ChainVariants.variant_id(shell.island.layout), &"", "the standard")
	_assert_iguanas(shell, "the standard")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
	shell.queue_free()
	await wait_process_frames(2)
	var quarry: GameShell = await _on_the_rock(QUARRY)
	assert_not_null(quarry, "and on the quarry")
	if quarry == null:
		return
	assert_eq(ChainVariants.variant_id(quarry.island.layout), QUARRY)
	_assert_iguanas(quarry, "the quarry")


func test_the_storm_key_stands_iguanas() -> void:
	var shell: GameShell = await _land(CICLON_SOLO.storm_journey(), STORM)
	assert_not_null(shell, "the lone player lands on the storm key")
	if shell == null:
		return
	_assert_iguanas(shell, "the storm key")


func test_at_noon_the_lone_player_walks_up_behind_one_and_catches_it_by_hand() -> void:
	var shell: GameShell = await _on_the_rock(&"")
	assert_not_null(shell)
	if shell == null:
		return
	var iguanas: Array[Creature] = _assert_iguanas(shell, "the standard")
	if iguanas.is_empty():
		return
	var iguana: Creature = iguanas[0]
	var body := shell.session.body(1)
	_clear(body)
	body.set_physics_process(false)
	iguana.set_physics_process(false)
	_step(iguana, body, STEP_S)
	assert_eq(iguana.state_name(), &"BASK", "at noon it basks")
	var home: Vector2 = iguana.position
	var tail: float = -signf(iguana.facing.x)
	assert_ne(tail, 0.0, "it rests facing a side")
	# A walker comes up on its tail's side, from 3 tiles to 0.8 of a tile.
	for gap: int in range(48, 12, -4):
		body.global_position = home + Vector2(tail * float(gap), 0.0)
		body.movement_state = MovementStep.Move.WALK
		if is_instance_valid(iguana):
			iguana._physics_process(STEP_S)
	assert_eq(iguana.state_name(), &"BASK", "unnoticed all the way in")
	assert_eq(iguana.position, home)
	var nearby: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		nearby.append(node as Interactable)
	assert_eq(InteractionPicker.pick(body.global_position, nearby, body), iguana.interactable, "a press reaches the iguana")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	_step(iguana, body, iguana.data.interact_hold_s + 0.3)
	body.intent = MoveIntent.create()
	_step(iguana, body, STEP_S)
	assert_eq(body.inventory.count_id(RAW), 1, "a 1 s hold: a raw iguana")
	await wait_process_frames(2)
	assert_false(is_instance_valid(iguana), "off the island")
	assert_eq(_spawner(shell).creatures(IGUANA).size(), iguanas.size() - 1, "one fewer")


# A dry cell the iguana can stand on with no dry cell east of it and a dry one west of it; (-1, -1)
# if none. Pressed from the west, it has no step left.
static func _pocket(world: CreatureWorld) -> Vector2i:
	var grid: AStarGrid2D = world.nav.dry()
	var size: Vector2i = grid.region.size
	for y: int in range(1, size.y - 1):
		for x: int in range(1, size.x - 1):
			var cell := Vector2i(x, y)
			if CreatureNav.is_open(grid, cell) and CreatureNav.is_open(grid, cell + Vector2i.LEFT) and not CreatureNav.is_open(grid, cell + Vector2i.RIGHT):
				return cell
	return Vector2i(-1, -1)


func test_cornered_against_the_water_it_turns_at_bay_and_bites_the_lone_player() -> void:
	var shell: GameShell = await _on_the_rock(&"")
	assert_not_null(shell)
	if shell == null:
		return
	var iguanas: Array[Creature] = _assert_iguanas(shell, "the standard")
	var pocket: Vector2i = _pocket(_spawner(shell).world)
	assert_ne(pocket, Vector2i(-1, -1), "a dry cell with water east of it")
	if iguanas.is_empty() or pocket.x < 0:
		return
	var iguana: Creature = iguanas[0]
	var body := shell.session.body(1)
	body.set_physics_process(false)
	iguana.set_physics_process(false)
	# 08:00: it notices the player on either side.
	WeatherManager.sky.clock.set_time(60.0, WeatherManager.sky.clock.day)
	iguana.position = IslandLayout.cell_center(pocket)
	body.global_position = iguana.global_position + Vector2(-14.4, 0.0)
	var health: float = body.meters.health
	_step(iguana, body, 0.6)
	assert_eq(iguana.state_name(), &"BAY", "no step left: at bay")
	# It backed up to the water's edge; the lone player steps within its reach.
	body.global_position = iguana.global_position + Vector2(-14.0, 0.0)
	_step(iguana, body, 0.6)
	assert_eq((iguana.brain as PassiveFlee).bites, 1, "a 0.5 s windup, then the bite")
	assert_almost_eq(body.meters.health, health - 8.0, 0.5, "8 health")
	assert_eq(body.meters._last_harm, IGUANA, "the cause is the iguana")
	body.global_position = iguana.global_position + Vector2(-3.0 * 16.0, 0.0)
	_step(iguana, body, 0.2)
	assert_eq(iguana.windup, 0.0, "out of its reach, no windup")
	assert_eq((iguana.brain as PassiveFlee).bites, 1, "and no bite")


func test_the_album_says_its_line_once_and_the_libreta_marks_it_basking() -> void:
	var shell: GameShell = await _on_the_rock(&"")
	assert_not_null(shell)
	if shell == null:
		return
	var iguanas: Array[Creature] = _assert_iguanas(shell, "the standard")
	if iguanas.is_empty():
		return
	var iguana: Creature = iguanas[0]
	var body := shell.session.body(1)
	var album := AlbumKeeper.of(shell.session)
	var notes := ApuntesKeeper.of(shell.session)
	album.set_process(false)
	notes.set_process(false)
	# una-a-la-vez: nothing is said under the fade, nor over another line.
	ScreenFade.over(album).fade_in(0.0)
	album.perfil.album_seen = PackedStringArray()
	album.step(AlbumKeeper.GAP_S + AlbumKeeper.LOOK_S)
	album.said.clear()
	body.set_physics_process(false)
	iguana.set_physics_process(false)
	_step(iguana, body, STEP_S)
	assert_eq(iguana.state_name(), &"BASK")
	# Three tiles behind it, standing still: unnoticed at noon, and in sight.
	body.global_position = iguana.position + Vector2(-signf(iguana.facing.x) * 48.0, 0.0)
	body.velocity = Vector2.ZERO
	_step(iguana, body, STEP_S)
	assert_eq(iguana.state_name(), &"BASK", "it has not noticed the watcher")
	var data := GameState.content.get_entry(&"creatures", IGUANA) as CreatureData
	album.step(LINE_S)
	assert_eq(album.said.count(data.sight_line_es), 1, "the album says its line: %s" % [album.said])
	album.step(AlbumKeeper.GAP_S + AlbumKeeper.LOOK_S)
	assert_eq(album.said.count(data.sight_line_es), 1, "once")
	notes.step(5.0)
	assert_false(notes.apuntes.has(IGUANA), "5 s is not enough")
	notes.step(5.1)
	assert_true(notes.apuntes.has(IGUANA), "the libreta writes it after 10 s watched")
	assert_true(notes.apuntes.is_in_use(IGUANA), "and the note goes in use")
	notes.step(STEP_S)
	assert_true(notes.aware_marks.has(iguana.global_position), "a basking iguana is marked")
	WeatherManager.sky.clock.set_time(60.0, WeatherManager.sky.clock.day)
	_step(iguana, body, STEP_S)
	assert_eq(iguana.state_name(), &"IDLE", "at 08:00 it rests in IDLE")
	notes.step(STEP_S)
	assert_false(notes.aware_marks.has(iguana.global_position), "and is not marked")


func test_the_bands_switch_stands_no_iguana_and_moves_no_other_creature() -> void:
	var shell: GameShell = await _on_the_rock(&"")
	assert_not_null(shell)
	if shell == null:
		return
	var others: PackedStringArray = _others(shell)
	assert_false(others.is_empty(), "the key's other creatures stand")
	shell.queue_free()
	await wait_process_frames(2)
	# The run-bot table's --posts-off=iguana.
	CreaturePosts.left_out = [IGUANA] as Array[StringName]
	var again: GameShell = await _on_the_rock(&"")
	assert_not_null(again)
	if again == null:
		return
	assert_eq(_spawner(again).creatures(IGUANA).size(), 0, "no iguana stands")
	assert_eq(_others(again), others, "every other creature stands where it stood")


func test_a_minute_on_the_storm_key_prints_no_error() -> void:
	var shell: GameShell = await _land(CICLON_SOLO.storm_journey(), STORM)
	assert_not_null(shell)
	if shell == null:
		return
	var count: int = _spawner(shell).creatures(IGUANA).size()
	var sky := WeatherManager.sky
	for second: int in 60:
		sky.advance(1.0)
		await wait_physics_frames(2)
	assert_true(is_instance_valid(shell.island), "still on the island")
	assert_eq(_spawner(shell).creatures(IGUANA).size(), count, "nobody caught one")
