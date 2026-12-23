extends GutTest
## se-queda-escrito (libreta "What somebody who knows shows stays written") with exactly 1 player, offline:
## the lone player climbs the lighthouse and reads each way off in the notice row; from then on the libreta
## has them written too, and no longer says to go on looking for another.

const FARO: GDScript = preload("res://tests/unit/test_el_faro_solo.gd")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHAIN: StringName = &"lighthouse_caridad"

var settings_path: String = UserTmp.path("test_se_queda_escrito_settings.cfg")


func before_each() -> void:
	ChainVariants.pin(CHAIN, &"")
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(FARO._faro_journey())


func after_each() -> void:
	Journey.use(null)
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_solo_what_the_tower_shows_stays_in_the_libreta() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	assert_true(await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and shell.session.get_node_or_null("Lookout_lighthouse_tower") != null, 20.0), "on the lighthouse key")
	var lookout := shell.session.get_node_or_null("Lookout_lighthouse_tower") as Lookout
	if lookout == null:
		return
	var routes := shell.session.get_node(WayOut.ROUTES_PATH) as IslandRoutes
	var more: String = HudText.load_default().line(&"way_out_more", "es")
	assert_true(shell.hud.way_out_lines().has(more), "before the climb there is a way off to look for")
	watch_signals(shell.session)
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.global_position = lookout.global_position
	lookout.use(body)
	var hints: int = 0
	for route: RouteData in routes.offered:
		var hint: String = routes.hint_of(route.id, "es")
		if route.starts_discovered or hint.is_empty():
			continue
		hints += 1
		assert_true(shell.hud.way_out_lines().has(hint), "%s stays written" % route.id)
	assert_gt(hints, 0, "the tower showed something")
	assert_false(shell.hud.way_out_lines().has(more), "and nobody says to look for another")
	assert_signal_not_emitted(shell.session, "route_found", "the tower's own pages said it: no second notice")
