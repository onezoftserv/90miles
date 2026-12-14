extends GutTest
## la-ruta-marcada with exactly 1 player, offline, through the game shell (ui-shell "The route's
## forks"): on a journey whose island 2 is the lighthouse key and whose islands 3 and 4 fork, the lone
## player lands on the lighthouse; the libreta page lists island 3's fork with the heading in ink and
## nothing of island 4; they climb the tower and island 4's fork is listed, faded, and kept in the
## libreta; a turn of the heading moves the ink; they cross to island 3, whose fork now inks the island
## taken while island 4's inks its heading. No port is opened.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PAGE_SCENE: PackedScene = preload("res://scenes/shell/libreta_page.tscn")
const CHAIN: StringName = &"lighthouse_caridad"
const RUN_SEED: int = 3
const LAND_S: float = 30.0
var settings_path: String = UserTmp.path("test_la_ruta_marcada_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(fork_journey())


func after_each() -> void:
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


## The sandbar, the lighthouse key, a fork of the reef and the mangrove, a fork of the reef and the
## rocky key, then the final bar.
static func fork_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps", &"reef_traps", &"final_sandbar"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 20, 35, 52, 70])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [
		_stop([&"sandbar"] as Array[StringName]),
		_stop([CHAIN] as Array[StringName]),
		_stop([&"reef_traps", &"mangrove_maze"] as Array[StringName]),
		_stop([&"reef_traps", &"rock_colony"] as Array[StringName]),
		_stop([&"final_sandbar"] as Array[StringName]),
	] as Array[JourneyStopData]
	return journey


static func _stop(options: Array[StringName]) -> JourneyStopData:
	var stop := JourneyStopData.new()
	stop.options = options
	stop.offered = options.size()
	return stop


# The names the page lists at `stop`, with their ink.
static func _names(page: LibretaPage, stop: int) -> Array:
	var names: Array = []
	for entry: Dictionary in page.fork_names(stop):
		names.append([entry["name"], entry["inked"]])
	return names


static func _short(id: StringName) -> String:
	return (GameState.content.get_entry(&"chains", id) as ChainData).short_name("es")


func _solo_shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


static func _on(shell: GameShell, index: int) -> bool:
	return shell.travel != null and shell.travel.history.current_index() == index and is_instance_valid(shell.island) \
		and shell.island.layout != null and shell.island.layout.id == StringName("%s_%d" % [shell.travel.history.current_id(), index])


func test_solo_reads_the_next_fork_climbs_the_lighthouse_and_keeps_what_it_showed() -> void:
	var shell := _solo_shell()
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(CHAIN)
	await wait_until(func() -> bool: return _on(shell, 2), LAND_S)
	assert_true(_on(shell, 2), "on the lighthouse key")
	if not _on(shell, 2):
		return
	var page := PAGE_SCENE.instantiate() as LibretaPage
	add_child_autofree(page)
	page.bind(shell.session, shell.hud)
	var three: Array[StringName] = Journey.offers(3, RUN_SEED)
	var four: Array[StringName] = Journey.offers(4, RUN_SEED)
	assert_eq(three.size(), 2, "island 3 forks")
	assert_eq(four.size(), 2, "island 4 forks")
	assert_eq(_names(page, 3), [[_short(three[0]), true], [_short(three[1]), false]], "the next fork, its heading in ink")
	assert_eq(_names(page, 4), [], "island 4 not known yet")
	# The climb: the top shows every stop left, and the libreta keeps it.
	var lookout := shell.session.get_node_or_null("Lookout_lighthouse_tower") as Lookout
	assert_not_null(lookout, "the tower stands")
	if lookout == null:
		return
	lookout.use(shell.session.body(1))
	var book: Libreta = LibretaKeeper.of(shell.session).book()
	assert_eq(book.seen_to, Journey.island_count(), "every stop left was shown")
	page.follow()
	assert_eq(_names(page, 4), [[_short(four[0]), false], [_short(four[1]), false]], "island 4 from the top, faded")
	# A turn of the heading moves the ink.
	assert_true(shell.travel.turn_heading(1), "the lone player turns the arrow")
	page.follow()
	assert_eq(_names(page, 3), [[_short(three[0]), false], [_short(three[1]), true]], "the turned heading")
	# The crossing to island 3: its fork inks the island taken; island 4 is the next stop now.
	var taken: StringName = shell.travel.next_id()
	assert_eq(taken, three[1], "the party heads where it turned")
	shell.island.with_creatures = false
	shell.travel.travel(taken)
	await wait_until(func() -> bool: return _on(shell, 3), LAND_S)
	assert_true(_on(shell, 3), "on island 3")
	if not _on(shell, 3):
		return
	page.follow()
	assert_eq(_names(page, 3), [[_short(three[0]), false], [_short(three[1]), true]], "the island taken")
	assert_eq(_names(page, 4), [[_short(four[0]), true], [_short(four[1]), false]], "island 4's heading")
	assert_eq(LibretaKeeper.of(shell.session).book().seen_to, Journey.island_count(), "still kept on the next island")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")
