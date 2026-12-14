extends GutTest
## el-alisio with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell on the real reef: the run's seed seeds the morning rolls; no sandbar morning brings the trade
## wind; on the reef the morning roll brings it on the mornings the run's dice say, the weather window
## names it, and with the vela de lona fitted the raft's own launch hands over to the tarp sail.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const REEF: StringName = &"reef_traps"
const REEF_INDEX: int = 3
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const VELA: StringName = &"raft_vela"
const F := DataEnums.ChainFamily
## Found with the deterministic seeding (WeatherCycle.roll_seed, 2026-12-12): run seed 2's reef
## (island 3) rolls the tarp sail. Re-pinned 2026-12-13 (el-caloron): the heat dome joined the reef
## roll, so the test finds that reef's first calm morning and first trade-wind morning itself.
const RUN_SEED: int = 2
const DAYS: int = 30

var settings_path: String = UserTmp.path("test_el_alisio_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	WeatherManager.sky.start_at(200.0)
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo run from the title, under RUN_SEED.
func _start() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	return body


# The morning roll of `day` on the run's own sky: open sky a breath before the day phase, then over
# its line. Returns the weather it leaves.
func _morning(sky: WorldSky, day: int) -> StringName:
	sky.weather.apply(WeatherCycle.DEFAULT_ID, 0.0, &"", -1.0)
	sky.clock.set_time(DayClock.DAY_START_S - 1.0, day)
	sky.advance(2.0)
	return sky.weather.current.id


# The first day from 1 to DAYS whose morning roll on `sky` is `weather_id`, or 0.
func _first_morning(sky: WorldSky, weather_id: StringName) -> int:
	for day: int in range(1, DAYS + 1):
		if _morning(sky, day) == weather_id:
			return day
	return 0


func _fit(ids: Array) -> Array[StringName]:
	var fitted: Array[StringName] = []
	fitted.assign(ids)
	return fitted


func _route(id: StringName) -> RouteData:
	return GameState.content.get_entry(&"routes", id) as RouteData


func test_solo_sandbar_mornings_never_bring_the_trade_wind() -> void:
	_start()
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")
	assert_eq(shell.session.world_state.get("run_seed"), RUN_SEED)
	assert_true(WeatherManager.sky.weather.is_seeded(), "the run's seed seeds its rolls")
	assert_eq(shell.island.layout.chain_family, F.SANDBAR)
	assert_eq(WeatherManager.sky.weather.chain_family(), F.SANDBAR, "the roll reads the island the run is on")
	var winds: int = 0
	var reef_winds: int = 0
	# The same run's dice on a reef with as many islands reached: the sandbar is what keeps it off.
	var reef_sky := WorldSky.from_catalog(GameState.content)
	reef_sky.weather.family_source = func() -> int: return F.REEF
	reef_sky.start_at(0.0, RUN_SEED)
	for day: int in range(1, DAYS + 1):
		if _morning(WeatherManager.sky, day) == &"brisa":
			winds += 1
		if _morning(reef_sky, day) == &"brisa":
			reef_winds += 1
	assert_eq(winds, 0, "no sandbar morning brings it")
	assert_gt(reef_winds, 0, "the same dice on a reef would have")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_solo_reef_morning_brings_the_trade_wind_and_the_sail() -> void:
	var body := _start()
	var reef: GeneratedIsland = ReefSamples.dressed(shell.travel.run_seed(), REEF_INDEX)
	shell.session.travel_to(String(REEF), REEF_INDEX, reef.island_hash, {1: ARRIVAL}, 100.0)
	await wait_process_frames(2)
	assert_eq(shell.island.layout.chain_family, F.REEF, "on the reef")
	assert_eq(shell.travel.islands_reached, REEF_INDEX)
	assert_eq(WeatherManager.sky.weather.chain_family(), F.REEF, "the roll reads the reef")
	assert_true(shell.island.layout.route_ids.has(&"tarp_sail"), "this reef offers the sail")
	shell.island.refit_raft(_fit([VELA]))
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft, "the raft lies on its site")
	if raft == null:
		return
	assert_eq(raft.fittings, _fit([VELA]), "the vela de lona fitted")
	body.global_position = raft.global_position
	var routes := shell.session.get_node("Routes") as IslandRoutes
	var calm_day: int = _first_morning(WeatherManager.sky, &"calm")
	var wind_day: int = _first_morning(WeatherManager.sky, &"brisa")
	assert_gt(calm_day, 0, "the reef has a calm morning")
	assert_gt(wind_day, 0, "and a trade-wind morning")
	assert_eq(_morning(WeatherManager.sky, calm_day), &"calm", "day %d: a calm morning" % calm_day)
	routes.discover_check()
	assert_eq(routes.launch_route(_route(&"raft"), body).id, &"raft", "calm: the raft, sail or no sail")
	shell.hud.refresh()
	assert_false(shell.hud.weather_panel.visible, "calm: nothing named")
	assert_eq(_morning(WeatherManager.sky, wind_day), &"brisa", "day %d: the reef's morning brings the trade wind" % wind_day)
	shell.hud.refresh()
	assert_true(shell.hud.weather_panel.visible, "the weather window opens")
	assert_eq(shell.hud.weather_label.text, "Brisa", "and names it")
	routes.discover_check()
	assert_true(routes.is_discovered(&"tarp_sail"), "the wind is felt")
	assert_eq(routes.launch_route(_route(&"raft"), body).id, &"tarp_sail", "sail fitted, trade wind: the tarp sail")
	raft.interactable.interacted.emit(body)
	assert_true(routes.has_left(1), "gone under sail")
	assert_eq(routes.route_left_by(1), &"tarp_sail")
	assert_eq(shell.crossings.size(), 1)
	if shell.crossings.size() == 1:
		var crossing := shell.crossings[0] as Crossing
		assert_eq(crossing.route.id, &"tarp_sail")
		assert_eq(crossing.sail.state, CrossingSail.State.SET, "the sail is set")
	await wait_process_frames(1)
	assert_null(shell.session.get_node_or_null("Raft"), "the raft left with its sailor")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
