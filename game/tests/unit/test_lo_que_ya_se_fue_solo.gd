extends GutTest
## lo-que-ya-se-fue (escape-routes "A way off whose carrier has left") with exactly 1 player, offline: once
## the hurricane has taken the family's boat, walking by where it lay finds nothing, nobody who knows the
## ways out names it, and the libreta drops it, whether it was found before or not.

const BOTE := preload("res://tests/unit/test_el_bote_amarrado_solo.gd")
const CICLON := preload("res://tests/unit/test_el_ciclon_solo.gd")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHAIN: StringName = &"storm_family"
const BOAT: StringName = &"bote_familia"

var settings_path: String = UserTmp.path("test_lo_que_ya_se_fue_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON.storm_journey())
	ChainVariants.pin(CHAIN, &"")


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The lone player on the storm key, far from everything, with the island's clock stopped.
func _on_the_key() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return BOTE.RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON.on_the_key(shell), BOTE.LAND_S)
	assert_true(CICLON.on_the_key(shell), "on the storm key")
	WeatherManager.stop()
	shell.session.body(1).player_input.enabled = false
	return shell


func test_solo_a_boat_the_storm_took_is_not_found_afterwards() -> void:
	var shell: GameShell = await _on_the_key()
	var routes := BOTE._routes(shell)
	var boat := BOTE._boat(shell)
	assert_not_null(boat, "the family's boat floats off the key")
	if boat == null or routes.is_discovered(BOAT):
		fail_test("the boat must be there and not seen yet")
		return
	assert_eq(routes.storm_came_in(), [BOAT] as Array[StringName], "the storm takes the loose boat")
	watch_signals(shell.session)
	shell.session.body(1).global_position = boat.global_position
	routes.discover_check()
	assert_false(routes.is_discovered(BOAT), "there is no boat to see")
	assert_signal_not_emitted(shell.session, "route_found", "and no word of tying it down")
	assert_false(routes.reveal_hidden(9).has(BOAT), "nobody shows it as a way out")
	assert_false(routes.reveal_all().has(BOAT), "nor names it")
	var hint: String = routes.hint_of(BOAT, "es")
	assert_false(hint.is_empty())
	assert_false(shell.hud.way_out_lines().has(hint), "the libreta does not send them to it")
	assert_false(shell.hud.way_out_lines().has(HudText.load_default().line(&"way_out_more", "es")), "nor to look for one that is not there")


func test_solo_the_libreta_drops_a_boat_the_storm_took() -> void:
	var shell: GameShell = await _on_the_key()
	var routes := BOTE._routes(shell)
	var boat := BOTE._boat(shell)
	if boat == null:
		fail_test("the family's boat floats off the key")
		return
	shell.session.body(1).global_position = boat.global_position
	routes.discover_check()
	var hint: String = routes.hint_of(BOAT, "es")
	assert_true(shell.hud.way_out_lines().has(hint), "found, it is written")
	routes.storm_came_in()
	assert_false(shell.hud.way_out_lines().has(hint), "taken, it is struck off")
