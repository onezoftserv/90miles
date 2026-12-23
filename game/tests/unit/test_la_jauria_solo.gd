extends GutTest
## la-jauria with exactly 1 player, offline, through the game shell (creatures-ai "The feral dog",
## "The den by day", "The night hunt", "Water, fire and the raft are safe at night", "Meat instead of
## a bite", "A broken pack keeps to its den", "Feral dogs at the resort"; libreta "A broken pack in
## the libreta"; ui-shell "The feral dog in the album and the libreta"). On a line of the sandbar, the
## storm key and the final bar, pinned to the resort: three to five feral dogs lie by the generator
## shed, on the island's world. By day one growls at the lone player 4 tiles from its den, and the
## dogs bite them off a den they press, then lie down again once they are off. By night the pack
## hunts and bites them, and the shallows end the hunt. A dart takes the fish in their hand instead of
## a bite; the dog killed with it drops the fish and nothing else, and a second kill breaks the pack:
## the libreta writes the feat once and the rest lie cowed at their dens and never bite. The album
## says the dog's line once; its note is written after 10 s of watching dogs lie at their dens, and
## then the mark shows over a crouching dog and over no dog that circles. The run-bot table's switch
## that leaves the dogs out stands none and moves no other creature. Nothing needs a teammate.

# The player's scene first: a test that loads the fire's script before the player's leaks scripts at
# exit (the two name each other), as test_a_la_brasa.gd's order shows.
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const CHAIN: StringName = &"storm_family"
const HOTEL: StringName = &"hotel"
const SHED: StringName = &"planta_electrica"
const DOG: StringName = &"perro_jibaro"
const FISH: StringName = &"fish_raw"
const T := DataEnums.Terrain
const PHASE := DataEnums.DayPhase
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const TILE: float = 16.0
## A knife's blow: two kill a feral dog (15 health).
const KNIFE: float = 10.0
var settings_path: String = UserTmp.path("test_la_jauria_solo_settings.cfg")
## What the watches saw since the landing: when the lone player lost health (s), how much and to
## what, and how many steps had two dogs crouching or darting at once.
var _bite_times: Array[float] = []
var _bite_sizes: Array[float] = []
var _bite_causes: Array[StringName] = []
var _overlaps: int = 0
var _clock_s: float = 0.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON_SOLO.storm_journey())
	ChainVariants.pin(CHAIN, HOTEL)
	_bite_times.clear()
	_bite_sizes.clear()
	_bite_causes.clear()
	_overlaps = 0
	_clock_s = 0.0


func after_each() -> void:
	CreaturePosts.left_out.clear()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the resort at dawn, creatures standing, the sky's clock stopped, the lone player's
# input off and every frame of theirs and the creatures' off (the test steps the dogs and the player
# as the host's frames would). Null when the travel did not land there.
func _at_the_resort() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = true
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON_SOLO.on_the_key(shell), LAND_S)
	if not CICLON_SOLO.on_the_key(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	_freeze_creatures(shell)
	return shell


static func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner


static func _world(shell: GameShell) -> CreatureWorld:
	return _spawner(shell).world


static func _dogs(shell: GameShell) -> Array[Creature]:
	var spawner := _spawner(shell)
	return spawner.creatures(DOG) if spawner != null else [] as Array[Creature]


static func _brain(dog: Creature) -> PackHunt:
	return dog.brain as PackHunt


static func _freeze_creatures(shell: GameShell) -> void:
	for creature: Creature in _spawner(shell).creatures():
		creature.set_physics_process(false)


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


# Turns the sky's clock across the start of the phase that begins `start_s` seconds after dawn, as a
# run's clock would (the spawner hears the phase change), and keeps every creature's frames off.
static func _to_phase(shell: GameShell, start_s: float) -> void:
	var clock: DayClock = WeatherManager.sky.clock
	clock.set_time(start_s - 0.5, clock.day)
	clock.advance(1.0)
	_freeze_creatures(shell)


# One step of 0.1 s for the dogs and the lone player; notes a bite on them and two dogs crouching or
# darting at once.
func _step(shell: GameShell, body: PlayerBody) -> void:
	var before: float = body.meters.health
	var dogs := _dogs(shell)
	for dog: Creature in dogs:
		dog.advance(STEP_S)
	body.advance(STEP_S)
	_clock_s += STEP_S
	if body.meters.health < before:
		_bite_times.append(_clock_s)
		_bite_sizes.append(before - body.meters.health)
		_bite_causes.append(body.meters._last_harm)
	var springing: int = 0
	for dog: Creature in dogs:
		if is_instance_valid(dog) and not dog.slain and _brain(dog).springing():
			springing += 1
	if springing > 1:
		_overlaps += 1


func _watch(shell: GameShell, body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		_step(shell, body)


# Steps until `done` holds or `seconds` pass; true if it held.
func _until(shell: GameShell, body: PlayerBody, seconds: float, done: Callable) -> bool:
	for i: int in roundi(seconds / STEP_S):
		_step(shell, body)
		if done.call():
			return true
	return false


static func _hunting(shell: GameShell, body: PlayerBody) -> int:
	var count: int = 0
	for dog: Creature in _dogs(shell):
		if _brain(dog).hunts(body):
			count += 1
	return count


static func _at_den(dog: Creature) -> bool:
	return dog.position.distance_to(dog.nest) <= PackHunt.DEN_TILES * TILE


# Tiles from `at` to the nearest den of `dogs` other than `but`'s.
static func _den_tiles(dogs: Array[Creature], at: Vector2, but: Creature = null) -> float:
	var nearest: float = INF
	for dog: Creature in dogs:
		if dog != but:
			nearest = minf(nearest, dog.nest.distance_to(at) / TILE)
	return nearest


# How many cells within `tiles` (Chebyshev) of `cell` the dogs can stand on.
static func _room(world: CreatureWorld, cell: Vector2i, tiles: int) -> int:
	var grid: AStarGrid2D = world.nav.dry()
	var count: int = 0
	for dy: int in range(-tiles, tiles + 1):
		for dx: int in range(-tiles, tiles + 1):
			if CreatureNav.is_open(grid, cell + Vector2i(dx, dy)):
				count += 1
	return count


# The dry cell the dogs and the lone player can stand on, out of the raft's and any light's reach,
# whose centre `fits` and which scores highest by `score` (both Callables on the centre); (-1, -1)
# if none fits.
static func _spot(shell: GameShell, fits: Callable, score: Callable) -> Vector2i:
	var world := _world(shell)
	var grid: AStarGrid2D = world.nav.dry()
	var best := Vector2i(-1, -1)
	var best_score: float = -INF
	for y: int in grid.region.size.y:
		for x: int in grid.region.size.x:
			var cell := Vector2i(x, y)
			var at: Vector2 = IslandLayout.cell_center(cell)
			if not CreatureNav.is_open(grid, cell) or world.in_water(at) or world.on_raft(at):
				continue
			if world.fire_covering(at) != null or RaidLights.covering(world, at) != null:
				continue
			if not fits.call(at):
				continue
			var value: float = score.call(at)
			if value > best_score:
				best_score = value
				best = cell
	return best


# A roomy dry cell 4 to 7 tiles from the nearest den: a night's dogs find a player there.
static func _hunt_spot(shell: GameShell) -> Vector2i:
	var dogs := _dogs(shell)
	var world := _world(shell)
	var fits := func(at: Vector2) -> bool: return _den_tiles(dogs, at) >= 4.0 and _den_tiles(dogs, at) <= 7.0
	var roomy := func(at: Vector2) -> float: return float(_room(world, CreatureNav.cell_of(at), 4))
	return _spot(shell, fits, roomy)


# A dry cell more than `tiles` from every den, the nearest such to the dens.
static func _off_spot(shell: GameShell, tiles: float) -> Vector2i:
	var dogs := _dogs(shell)
	var fits := func(at: Vector2) -> bool: return _den_tiles(dogs, at) > tiles
	var nearest := func(at: Vector2) -> float: return -_den_tiles(dogs, at)
	return _spot(shell, fits, nearest)


# The shallows cell nearest `cell` with dry land beside it; (-1, -1) if none.
static func _shallows_near(shell: GameShell, cell: Vector2i) -> Vector2i:
	var world := _world(shell)
	var grid: AStarGrid2D = world.nav.dry()
	var best := Vector2i(-1, -1)
	var best_d: float = INF
	for y: int in grid.region.size.y:
		for x: int in grid.region.size.x:
			var here := Vector2i(x, y)
			if world.terrain.terrain_at(here) != T.SHALLOWS:
				continue
			var shore: bool = false
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				shore = shore or CreatureNav.is_open(grid, here + step)
			var d: float = Vector2(here - cell).length()
			if shore and d < best_d:
				best_d = d
				best = here
	return best


# Puts `count` of `id` in `body`'s bag and in their hand.
static func _hold(body: PlayerBody, id: StringName, count: int) -> void:
	body.inventory.add(id, count)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index


static func _feats(session: CoopSession) -> Array[StringName]:
	var found: Array[StringName] = []
	for entry: Dictionary in LibretaKeeper.of(session).book().entries:
		var note: StringName = entry.get("note", &"")
		if String(note).begins_with("feat_"):
			found.append(note)
	return found


# Every creature but the dogs, by kind and the cell it was stood on, sorted.
static func _others(shell: GameShell) -> PackedStringArray:
	var found := PackedStringArray()
	for creature: Creature in _spawner(shell).creatures():
		if creature.data.id != DOG:
			found.append("%s@%s" % [creature.data.id, CreatureNav.cell_of(creature.nest)])
	found.sort()
	return found


func _assert_bites_by_dogs(what: String) -> void:
	for k: int in _bite_times.size():
		assert_eq(_bite_causes[k], DOG, "%s: bitten by a feral dog" % what)
		assert_almost_eq(_bite_sizes[k], 6.0, 0.01, "%s: 6 health a bite" % what)
		if k > 0:
			assert_gte(_bite_times[k] - _bite_times[k - 1], 0.6, "%s: never two bites within 0.6 s" % what)
	assert_eq(_overlaps, 0, "%s: never two dogs crouching or darting at once" % what)


func test_three_to_five_feral_dogs_lie_by_the_resort_shed() -> void:
	var shell: GameShell = await _at_the_resort()
	assert_not_null(shell, "the lone player lands on the resort")
	if shell == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
	assert_eq(ChainVariants.variant_id(shell.island.layout), HOTEL, "the resort")
	var built: IslandLayout = shell.island.built
	assert_true(built.poi_cells.has(SHED), "the generator shed stands")
	var dogs := _dogs(shell)
	assert_between(dogs.size(), 3, 5, "three to five feral dogs")
	if not built.poi_cells.has(SHED) or dogs.is_empty():
		return
	var shed: Vector2i = built.poi_cells[SHED]
	for dog: Creature in dogs:
		var cell: Vector2i = CreatureNav.cell_of(dog.nest)
		assert_lte(_chebyshev(cell, shed), 4, "within 4 tiles of the shed")
		assert_true([T.SCRUB, T.DUNE, T.BEACH].has(built.terrain.terrain_at(cell)), "on scrub, dune or beach")
		assert_eq(dog.world, _world(shell), "on the island's world")
	# At dawn, with the lone player far off, each lies at its den.
	var body := shell.session.body(1)
	var far: Vector2i = _off_spot(shell, 8.0)
	assert_ne(far, Vector2i(-1, -1), "a spot 8 tiles from every den")
	body.global_position = IslandLayout.cell_center(far)
	_watch(shell, body, 1.0)
	for dog: Creature in dogs:
		assert_eq(dog.state_name(), &"DEN", "it lies at its den")
		assert_true(_at_den(dog))


func test_by_day_a_dog_growls_at_four_tiles_and_a_pressed_den_bites_the_player_off_it() -> void:
	var shell: GameShell = await _at_the_resort()
	assert_not_null(shell)
	if shell == null:
		return
	_to_phase(shell, DayClock.DAY_START_S)
	assert_eq(_world(shell).phase, PHASE.DAY, "08:00")
	var body := shell.session.body(1)
	var dogs := _dogs(shell)
	if dogs.is_empty():
		return
	var dog: Creature = dogs[0]
	# 4 tiles from its den and more than 3 from every other: growled at, not pressed.
	var four_off := func(at: Vector2) -> bool: return absf(dog.nest.distance_to(at) / TILE - 4.0) <= 0.5 and _den_tiles(dogs, at, dog) > 3.0
	var nearest_four := func(at: Vector2) -> float: return -absf(dog.nest.distance_to(at) / TILE - 4.0)
	var growl: Vector2i = _spot(shell, four_off, nearest_four)
	assert_ne(growl, Vector2i(-1, -1), "a spot 4 tiles from its den")
	if growl.x < 0:
		return
	body.global_position = IslandLayout.cell_center(growl)
	var health: float = body.meters.health
	_watch(shell, body, 1.0)
	assert_eq(dog.state_name(), &"GROWL", "it stands and growls")
	assert_gt(dog.facing.dot(body.global_position - dog.global_position), 0.0, "facing the player")
	assert_eq(body.meters.health, health, "and has not bitten them")
	# Within 2 tiles of its den: the dogs drive the player off.
	var world := _world(shell)
	var by_den := func(at: Vector2) -> bool: return dog.nest.distance_to(at) <= 2.0 * TILE and dog.nest.distance_to(at) >= TILE
	var roomy := func(at: Vector2) -> float: return float(_room(world, CreatureNav.cell_of(at), 2))
	var press: Vector2i = _spot(shell, by_den, roomy)
	assert_ne(press, Vector2i(-1, -1), "a spot within 2 tiles of its den")
	if press.x < 0:
		return
	body.global_position = IslandLayout.cell_center(press)
	_watch(shell, body, 15.0)
	assert_gte(_bite_times.size(), 1, "bitten within 15 s")
	_assert_bites_by_dogs("pressing the den")
	# Off more than 6 tiles from every den: no more bites, and every dog goes back and lies down.
	var off: Vector2i = _off_spot(shell, 6.0)
	assert_ne(off, Vector2i(-1, -1))
	body.global_position = IslandLayout.cell_center(off)
	_watch(shell, body, 3.0)
	var bitten: int = _bite_times.size()
	_watch(shell, body, 20.0)
	assert_eq(_bite_times.size(), bitten, "no bite once they are off")
	for each: Creature in dogs:
		assert_eq(each.state_name(), &"DEN", "back at its den, lying")
		assert_true(_at_den(each))


func test_at_night_the_pack_hunts_and_bites_the_lone_player_and_the_shallows_end_it() -> void:
	var shell: GameShell = await _at_the_resort()
	assert_not_null(shell)
	if shell == null:
		return
	_to_phase(shell, DayClock.NIGHT_START_S)
	assert_eq(_world(shell).phase, PHASE.NIGHT, "nightfall")
	var body := shell.session.body(1)
	var spot: Vector2i = _hunt_spot(shell)
	assert_ne(spot, Vector2i(-1, -1), "a roomy spot 4 to 7 tiles from the dens")
	if spot.x < 0:
		return
	body.global_position = IslandLayout.cell_center(spot)
	assert_true(_until(shell, body, 30.0, func() -> bool: return not _bite_times.is_empty()), "the pack finds and bites them within 30 s")
	assert_gte(_hunting(shell, body), 2, "the pack hunts together")
	_watch(shell, body, 10.0)
	_assert_bites_by_dogs("the night hunt")
	# Into the shallows: the hunt ends and nobody bites.
	var water: Vector2i = _shallows_near(shell, spot)
	assert_ne(water, Vector2i(-1, -1), "shallows by the shore")
	if water.x < 0:
		return
	body.global_position = IslandLayout.cell_center(water)
	_watch(shell, body, 3.0)
	assert_eq(_hunting(shell, body), 0, "the dogs give the hunt up")
	var bitten: int = _bite_times.size()
	_watch(shell, body, 30.0)
	assert_eq(_bite_times.size(), bitten, "no bite in the shallows")
	assert_true(body.meters.health > 0.0 and not body.meters.last_stand, "on their feet")


func test_at_night_a_dart_takes_the_fish_in_the_lone_players_hand_instead_of_a_bite() -> void:
	var shell: GameShell = await _at_the_resort()
	assert_not_null(shell)
	if shell == null:
		return
	_to_phase(shell, DayClock.NIGHT_START_S)
	var body := shell.session.body(1)
	var spot: Vector2i = _hunt_spot(shell)
	if spot.x < 0:
		fail_test("no spot to be hunted on")
		return
	body.global_position = IslandLayout.cell_center(spot)
	_hold(body, FISH, 2)
	var health: float = body.meters.health
	var eating := func() -> bool:
		for dog: Creature in _dogs(shell):
			if dog.carried.get(FISH, 0) > 0:
				return true
		return false
	assert_true(_until(shell, body, 30.0, eating), "a dog took the fish")
	assert_eq(body.inventory.count_id(FISH), 1, "one fish gone from the hand")
	assert_eq(body.meters.health, health, "instead of a bite")
	var eaters: int = 0
	for dog: Creature in _dogs(shell):
		eaters += 1 if dog.carried.get(FISH, 0) > 0 else 0
	assert_eq(eaters, 1, "one dog eats it")
	_watch(shell, body, 1.0)
	assert_eq(_hunting(shell, body), 0, "the pack drops the hunt for the meal")


func test_the_dog_killed_with_the_fish_drops_it_and_a_second_kill_breaks_the_pack() -> void:
	var shell: GameShell = await _at_the_resort()
	assert_not_null(shell)
	if shell == null:
		return
	_to_phase(shell, DayClock.NIGHT_START_S)
	var session := shell.session
	var body := session.body(1)
	var spot: Vector2i = _hunt_spot(shell)
	if spot.x < 0:
		fail_test("no spot to be hunted on")
		return
	body.global_position = IslandLayout.cell_center(spot)
	_hold(body, FISH, 1)
	var eater: Array[Creature] = []
	var took := func() -> bool:
		for dog: Creature in _dogs(shell):
			if dog.carried.get(FISH, 0) > 0:
				eater.append(dog)
				return true
		return false
	assert_true(_until(shell, body, 30.0, took), "a dog took the fish")
	if eater.is_empty():
		return
	var dogs := _dogs(shell)
	var record: RunRecord = _world(shell).record
	assert_eq(record.kill_count(DOG), 0)
	# Two knife blows kill the eater; the fish falls where it died, and nothing else.
	var lying: Array[Node] = session.pickups.get_children()
	var died_at: Vector2 = eater[0].position
	assert_false(eater[0].struck(KNIFE, body), "one blow leaves it 5 health")
	assert_true(eater[0].struck(KNIFE, body), "the second kills it")
	assert_eq(record.kill_count(DOG), 1, "the run counts one feral dog")
	var dropped: Array[WorldItem] = []
	for node: Node in session.pickups.get_children():
		if not lying.has(node):
			dropped.append(node as WorldItem)
	assert_eq(dropped.size(), 1, "one thing falls")
	if dropped.size() == 1:
		assert_eq(dropped[0].item_id, FISH, "the fish it took")
		assert_eq(dropped[0].count, 1)
		assert_lte(dropped[0].position.distance_to(died_at), 2.0 * TILE, "where it died")
	_step(shell, body)
	assert_eq(_feats(session).size(), 0, "one kill is no feat")
	# A second kill breaks the pack: the libreta writes it once.
	var second: Creature = null
	for dog: Creature in _dogs(shell):
		second = dog
		break
	if second == null:
		return
	second.struck(KNIFE, body)
	assert_true(second.struck(KNIFE, body), "a second dog killed")
	_step(shell, body)
	assert_eq(_feats(session), [&"feat_break_perro_jibaro"] as Array[StringName], "the broken pack's line")
	session.tell_feat(&"break_perro_jibaro")
	assert_eq(_feats(session).size(), 1, "once a run")
	# The rest go to their dens and lie cowed; pressed, they only growl.
	var living := _dogs(shell)
	assert_eq(living.size(), dogs.size() - 2)
	var off: Vector2i = _off_spot(shell, 6.0)
	body.global_position = IslandLayout.cell_center(off)
	_watch(shell, body, 20.0)
	for dog: Creature in living:
		assert_true(_brain(dog).cowed, "cowed")
		assert_eq(dog.state_name(), &"COWED", "lying cowed")
		assert_true(_at_den(dog), "at its den")
	if living.is_empty():
		return
	var den: Creature = living[0]
	var by_den := func(at: Vector2) -> bool: return den.nest.distance_to(at) <= 2.0 * TILE and den.nest.distance_to(at) >= TILE
	var press: Vector2i = _spot(shell, by_den, func(at: Vector2) -> float: return -den.nest.distance_to(at))
	body.global_position = IslandLayout.cell_center(press)
	var bitten: int = _bite_times.size()
	_watch(shell, body, 60.0)
	assert_eq(_bite_times.size(), bitten, "a broken pack never bites")
	assert_eq(den.state_name(), &"GROWL", "it growls at a player by its den")


func test_the_album_says_its_line_once_and_with_its_note_in_use_a_crouching_dog_is_marked() -> void:
	var shell: GameShell = await _at_the_resort()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var album := AlbumKeeper.of(shell.session)
	var notes := ApuntesKeeper.of(shell.session)
	album.set_process(false)
	notes.set_process(false)
	# una-a-la-vez: nothing is said under the fade, nor over another line.
	ScreenFade.over(album).fade_in(0.0)
	album.perfil.album_seen = PackedStringArray()
	# The resort's other creatures (a gull colony may stand in sight of the dens on some layouts)
	# count as seen already, so the look below is the dog's alone: the album says one kind a look.
	for node: Node in shell.get_tree().get_nodes_in_group(Creature.GROUP):
		var other := node as Creature
		if other != null and other.data != null and other.data.id != DOG:
			album.perfil.keep_seen(other.data.id)
	album.step(AlbumKeeper.GAP_S + AlbumKeeper.LOOK_S)
	album.said.clear()
	_to_phase(shell, DayClock.DAY_START_S)
	# By day, standing still 5.5 to 8 tiles from the dens: in sight, out of their growling reach.
	var dogs := _dogs(shell)
	var in_sight := func(at: Vector2) -> bool: return _den_tiles(dogs, at) > 5.5 and _den_tiles(dogs, at) <= 8.0
	var watch: Vector2i = _spot(shell, in_sight, func(at: Vector2) -> float: return -_den_tiles(dogs, at))
	assert_ne(watch, Vector2i(-1, -1), "a spot to watch the dens from")
	if watch.x < 0:
		return
	body.global_position = IslandLayout.cell_center(watch)
	body.velocity = Vector2.ZERO
	_watch(shell, body, 0.5)
	for dog: Creature in dogs:
		assert_eq(dog.state_name(), &"DEN", "lying at its den")
	var data := GameState.content.get_entry(&"creatures", DOG) as CreatureData
	album.step(AlbumKeeper.LOOK_S)
	assert_eq(album.said.count(data.sight_line_es), 1, "the album says its line: %s" % [album.said])
	album.step(AlbumKeeper.GAP_S + AlbumKeeper.LOOK_S)
	assert_eq(album.said.count(data.sight_line_es), 1, "once")
	notes.step(5.0)
	assert_false(notes.apuntes.has(DOG), "5 s is not enough")
	notes.step(5.1)
	assert_true(notes.apuntes.has(DOG), "the libreta writes it after 10 s watched")
	assert_true(notes.apuntes.is_in_use(DOG), "and the note goes in use")
	# By night the pack circles the player: the dog that crouches is marked, a circling one is not.
	_to_phase(shell, DayClock.NIGHT_START_S)
	var spot: Vector2i = _hunt_spot(shell)
	if spot.x < 0:
		fail_test("no spot to be hunted on")
		return
	body.global_position = IslandLayout.cell_center(spot)
	var crouched: int = 0
	var circled: int = 0
	for i: int in 400:
		_step(shell, body)
		notes.step(STEP_S)
		for dog: Creature in _dogs(shell):
			var marked: bool = notes.aware_marks.has(dog.global_position)
			match dog.state_name():
				&"SET":
					crouched += 1
					assert_true(marked, "a crouching dog is marked")
				&"STALK":
					circled += 1
					assert_false(marked, "a circling dog is not")
				_:
					assert_false(marked, "nor one %s" % dog.state_name())
		if crouched >= 3 and circled >= 3:
			break
	assert_gte(crouched, 3, "a dog crouched to spring")
	assert_gte(circled, 3, "and others circled")


func test_the_bands_switch_stands_no_dog_and_moves_no_other_creature() -> void:
	var shell: GameShell = await _at_the_resort()
	assert_not_null(shell)
	if shell == null:
		return
	var others: PackedStringArray = _others(shell)
	assert_false(others.is_empty(), "the resort's other creatures stand")
	shell.queue_free()
	await wait_process_frames(2)
	# The run-bot table's --posts-off=perro_jibaro.
	CreaturePosts.left_out = [DOG] as Array[StringName]
	var again: GameShell = await _at_the_resort()
	assert_not_null(again)
	if again == null:
		return
	assert_eq(_dogs(again).size(), 0, "no feral dog stands")
	assert_eq(_others(again), others, "every other creature stands where it stood")
