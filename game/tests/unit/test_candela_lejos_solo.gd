extends GutTest
## candela-lejos (guardacostas-stealth "The guard drawn by your own fire"), with exactly 1 player, offline,
## on the real sandbar by day with its patrol boat: the player's own fire far from the raft, seen by the
## boat's own smoke rule, brings the squad ashore and nobody sees a launch until it is back aboard; a fire
## near the raft, a player spotted and a squad out for a seen launch hide nothing; a noise does as smoke
## does. The player reads each line.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RUN_SEED: int = 7
const TILE: float = 16.0
## Two in the afternoon, by day (DayClock: 06:00 at 0 s, 30 s an hour).
const DAY_S: float = 240.0

var words: HudText = HudText.load_default()
var settings_path: String = UserTmp.path("test_candela_lejos_settings.cfg")
var shell: GameShell
var session: CoopSession
var me: PlayerBody
var boat: Creature
var brain: PatrolRoute
var watch: LureWatch
var raft_px: Vector2


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DAY_S)
	await wait_physics_frames(3)
	me.set_physics_process(false)
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	boat = spawner.creatures(&"patrol_boat")[0]
	brain = boat.brain as PatrolRoute
	boat.set_physics_process(false)
	watch = shell.hud.lure_watch
	raft_px = Objective.launch_point(session)


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A cell of the sandbar where a fire fits near the sea, the farthest from the raft (`far`) or the nearest.
func _fire_cell(far: bool) -> Vector2i:
	var recipe := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	var triggers: PatrolTriggers = PatrolTriggers.build(session.terrain, Vector2i(80, 80), boat.data.patrol)
	var best: Vector2i = Vector2i(-1, -1)
	var best_px: float = 0.0
	for cell: Vector2i in triggers.sea_distance:
		if not triggers.smoke_qualifies(cell, DataEnums.DayPhase.DAY) or not SitePlacer.ground_fits(cell, recipe, session.terrain, [] as Array[Vector2]):
			continue
		var gap: float = IslandLayout.cell_center(cell).distance_to(raft_px)
		if best.x < 0 or (gap > best_px if far else gap < best_px):
			best = cell
			best_px = gap
	return best


# The player's own fire lit on `cell`, and the boat on its lap looking for smoke as it does each second.
func _light(cell: Vector2i) -> Fire:
	var fire := session.spawn_structure(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, IslandLayout.cell_center(cell)) as Fire
	assert_not_null(fire, "a fire")
	brain.enter(PatrolRoute.State.LAP)
	brain._watch_smoke(PatrolRoute.SMOKE_CHECK_S)
	watch.step()
	return fire


func test_solo_a_fire_far_from_the_raft_opens_the_sea_until_the_squad_is_back() -> void:
	assert_ne(raft_px, Vector2.ZERO, "the island has a raft site")
	assert_same(LaunchSight.seen_in(session, raft_px), boat, "by day the guard sees every launch")
	var cell: Vector2i = _fire_cell(true)
	assert_gt(IslandLayout.cell_center(cell).distance_to(raft_px), boat.data.patrol.lure_beyond_tiles * TILE, "the sandbar has room for it")
	_light(cell)
	assert_true(brain.squad_ashore(), "the smoke brought the squad")
	assert_eq(boat.called_to, cell, "for that fire")
	assert_null(LaunchSight.seen_in(session, raft_px), "nobody watches the raft")
	assert_false(Objective.launch_waits(session), "the objective row reads the same rule")
	assert_same(LaunchSight.seen_in(session, IslandLayout.cell_center(cell)), boat, "beside the fire they would")
	assert_eq(watch.said, [LureWatch.SMOKE_LINE] as Array[StringName], "the player reads it")
	brain._squad_gone()
	watch.step()
	assert_same(LaunchSight.seen_in(session, raft_px), boat, "back aboard, they see it again")
	assert_eq(watch.said.back(), LureWatch.WATCHING_LINE)


# que-cuadre: a friend's screen gets the squad's return and the sweep that follows in one word from the host, and the
# host may miss the frame between them too.
func test_solo_back_aboard_and_off_on_its_sweep_in_one_frame_is_no_sighting() -> void:
	_light(_fire_cell(true))
	assert_eq(watch.said, [LureWatch.SMOKE_LINE] as Array[StringName])
	brain._squad_gone()
	brain.enter(PatrolRoute.State.LAP)
	brain._sweep_due = true
	brain._try_sweep()
	assert_ne(boat.squad_state, PatrolRoute.Squad.NONE, "they row in again")
	watch.step()
	assert_eq(watch.said.back(), LureWatch.WATCHING_LINE, "nobody was seen")


# palabra-de-balsero: a squall sends the boat to port and fog blinds it, so nobody "watches the sea again".
func test_solo_nobody_watches_the_sea_after_a_squall_or_in_fog() -> void:
	for weather: StringName in [&"squall", &"neblina"]:
		WeatherManager.sky.weather.start_weather(&"calm")
		watch.said.clear()
		_light(_fire_cell(true)).queue_free()
		assert_eq(watch.said, [LureWatch.SMOKE_LINE] as Array[StringName], String(weather))
		WeatherManager.sky.weather.start_weather(weather)
		brain._squad_gone()
		watch.step()
		assert_null(LaunchSight.seen_in(session, raft_px), "no boat sees a launch: %s" % weather)
		assert_eq(watch.said, [LureWatch.SMOKE_LINE] as Array[StringName], "and nothing says one does: %s" % weather)
		await wait_physics_frames(2)


# Nor does a fire beside the raft bring "from there they see the raft" in fog.
func test_solo_in_fog_a_fire_by_the_raft_shows_no_one_the_raft() -> void:
	(session.get_node(Objective.RAFT_SITE_NAME) as BuildSite).built = true
	assert_true(Objective.raft_built(session))
	for weather: StringName in [&"calm", &"neblina"]:
		WeatherManager.sky.weather.start_weather(weather)
		watch.said.clear()
		_light(_fire_cell(false)).queue_free()
		assert_eq(watch.said.has(LureWatch.NEAR_LINE), weather == &"calm", String(weather))
		brain._squad_gone()
		watch.step()
		await wait_physics_frames(2)


func test_solo_a_fire_by_the_raft_hides_nothing() -> void:
	_light(_fire_cell(false))
	assert_true(brain.squad_ashore())
	assert_same(LaunchSight.seen_in(session, raft_px), boat, "the raft is in plain sight from there")
	assert_does_not_have(watch.said, LureWatch.SMOKE_LINE)
	assert_does_not_have(watch.said, LureWatch.NEAR_LINE, "with no raft built it is not mentioned")


func test_solo_being_spotted_ends_it() -> void:
	_light(_fire_cell(true))
	assert_null(LaunchSight.seen_in(session, raft_px))
	brain.soldier_spotted(boat)
	watch.step()
	assert_same(LaunchSight.seen_in(session, raft_px), boat, "they know somebody is there")
	assert_eq(watch.said.back(), LureWatch.SPOTTED_LINE)
	assert_true(brain.squad_ashore(), "and they are still ashore")


func test_solo_a_noise_does_the_same_and_a_seen_launch_does_not() -> void:
	var far_px: Vector2 = IslandLayout.cell_center(_fire_cell(true))
	# The Músico's maracas (12 tiles), with the boat passing within earshot.
	brain.enter(PatrolRoute.State.LAP)
	boat.position = far_px + Vector2(6.0, 0.0) * TILE
	session.events.make_noise(far_px, 12.0, &"maracas")
	watch.step()
	assert_true(brain.squad_ashore(), "the noise brought the squad")
	assert_null(LaunchSight.seen_in(session, raft_px))
	assert_eq(watch.said.back(), LureWatch.NOISE_LINE)
	brain._squad_gone()
	watch.step()
	brain._raise(&"launch", far_px, me)
	watch.step()
	assert_eq(boat.called_to, SquadPlan.NO_CELL, "a squad that saw somebody is no lure")
	assert_same(LaunchSight.seen_in(session, raft_px), boat)


# la-ultima-lectura: nor does a far fire "open the sea" that the fog has already hidden, though it does draw them.
func test_solo_in_fog_a_far_fire_opens_no_sea() -> void:
	WeatherManager.sky.weather.start_weather(&"neblina")
	_light(_fire_cell(true))
	assert_true(brain.squad_ashore(), "fog hides no smoke")
	assert_null(LaunchSight.seen_in(session, raft_px))
	assert_eq(watch.said, [] as Array[StringName])
