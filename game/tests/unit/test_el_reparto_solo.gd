extends GutTest
## el-reparto with exactly 1 player, offline, through the game shell, on the shipped journey (journey
## "The island 3 fork", "The rocky key at island 4"; npcs-dialogue "Ramón on the rocky key"). On a seed
## whose island 3 offers the rocky key, the lone player turns the coast cay's post to it and lands on
## island 3 `rock_colony` at mile 20, where Ramón and El Loco stand, and island 4's post never offers
## the rocky key again. On a seed whose island 4 offers the mangrove, they turn island 3's post to it
## and land on island 4 `mangrove_maze` at mile 35, stage 2, where Ramón does not stand. Nothing needs
## a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ROCK: StringName = &"rock_colony"
const MANGROVE: StringName = &"mangrove_maze"
const RAMON: StringName = &"ramon"
const LAND_S: float = 25.0
var settings_path: String = UserTmp.path("test_el_reparto_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(null)


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed from 1 whose island `index` offers `id`, or 0.
static func _seed_offering(index: int, id: StringName) -> int:
	for seed_value: int in range(1, 500):
		if Journey.offers(index, seed_value).has(id):
			return seed_value
	return 0


# A solo shell on the sandbar for `run_seed`, creatures off and the lone player's input off.
func _solo(run_seed: int) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return run_seed
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


# Sails `shell` on to island `index` of `id`; true once it has landed there.
func _sail(shell: GameShell, index: int, id: StringName) -> bool:
	shell.travel.travel(id)
	var landed := func() -> bool: return shell.travel.history.current_index() == index and is_instance_valid(shell.island) and IslandSource.source_id(shell.island.layout) == id
	await wait_until(landed, LAND_S)
	return landed.call()


# Turns the island's post until the fork ahead heads for `id`; true when it does.
func _turn_to(shell: GameShell, id: StringName) -> bool:
	var post: RumboPost = RumboKeeper.of(shell.session).post()
	assert_not_null(post, "the island's post stands")
	if post == null:
		return false
	var ahead: int = shell.travel.history.current_index() + 1
	for i: int in shell.travel.next_offers().size():
		if shell.travel.heading_for(ahead) == id:
			break
		post.use(shell.session.body(1))
	return shell.travel.heading_for(ahead) == id and shell.travel.next_id() == id


func test_a_lone_player_sails_to_the_rocky_key_as_island_3_and_meets_ramon() -> void:
	var run_seed: int = _seed_offering(3, ROCK)
	assert_gt(run_seed, 0, "a seed whose island 3 offers the rocky key")
	if run_seed == 0:
		return
	ChainVariants.pin(ROCK, &"")
	var shell := _solo(run_seed)
	assert_true(await _sail(shell, 2, &"coast_cay"), "the lone player lands on the coast cay")
	assert_eq(shell.travel.next_offers(), Journey.offers(3, run_seed), "island 3's fork, dealt from the run seed")
	assert_true(_turn_to(shell, ROCK), "the coast cay's post turns to the rocky key")
	assert_true(await _sail(shell, 3, ROCK), "the lone player lands on the rocky key as island 3")
	assert_eq(Journey.mile_at(shell.travel.history.current_index()), 20, "at mile 20")
	assert_true(shell.travel.on_journey(), "on the journey")
	assert_false(shell.travel.next_offers().has(ROCK), "island 4 does not offer the rocky key again")
	assert_eq(shell.travel.next_offers().size(), 2, "and is still a fork")
	var keeper := NpcKeeper.of(shell.session)
	assert_not_null(keeper.body_of(RAMON), "Ramón stands on island 3, the rocky key")
	assert_not_null(keeper.body_of(&"el_loco"), "El Loco keeps his cave")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_a_lone_player_sails_to_the_mangrove_as_island_4_where_ramon_does_not_stand() -> void:
	var run_seed: int = _seed_offering(4, MANGROVE)
	assert_gt(run_seed, 0, "a seed whose island 4 offers the mangrove")
	if run_seed == 0:
		return
	assert_false(Journey.offers(3, run_seed).has(MANGROVE), "island 3 did not offer it on that seed")
	var shell := _solo(run_seed)
	assert_true(await _sail(shell, 2, &"coast_cay"), "the lone player lands on the coast cay")
	var third: StringName = shell.travel.next_id()
	assert_true(await _sail(shell, 3, third), "and on island 3, %s" % third)
	assert_true(_turn_to(shell, MANGROVE), "island 3's post turns to the mangrove")
	assert_true(await _sail(shell, 4, MANGROVE), "the lone player lands on the mangrove as island 4")
	var index: int = shell.travel.history.current_index()
	assert_eq([Journey.mile_at(index), Journey.stage(index)], [35, 2], "at mile 35, stage 2")
	assert_true(shell.travel.on_journey(), "on the journey")
	assert_null(NpcKeeper.of(shell.session).body_of(RAMON), "Ramón is not on island 4")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
