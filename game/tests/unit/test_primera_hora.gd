extends GutTest
## primera-hora (the 2026-12-12 harsh review's first hour), with exactly 1 player, offline, the real
## shell on the sandbar: the goal row asks for what the raft's stage being worked needs, as the site's
## prompt does; "Zarpar" in the boat's sight is a warning on the first press and the launch the boat
## sees only on a second; the boat's first lesson and the soldier's hint tell the real rules; the
## patrol's stay clock holds while the game says to wait for the dark; and the second level's call
## announces the search, not a false "every departure will be intercepted".

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const HOUR_S: float = 30.0
## 14:00 and 22:00, seconds after 06:00.
const AFTERNOON_S: float = 8.0 * HOUR_S
const NIGHT_S: float = 16.0 * HOUR_S

var settings_path: String = UserTmp.path("test_primera_hora_settings.cfg")
var text: HudText = HudText.load_default()
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var routes: IslandRoutes
var spawner: CreatureSpawner
var boat: Creature
var seen: Array = []
var refused: Array = []
var alerts: Array[StringName] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	seen = []
	refused = []
	alerts = []


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _start(at_s: float) -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	WeatherManager.sky.weather.rolls_enabled = false
	await wait_physics_frames(3)
	WeatherManager.stop()
	WeatherManager.sky.start_at(at_s)
	routes = session.get_node("Routes") as IslandRoutes
	routes.launch_seen.connect(func(id: StringName, peer: int) -> void: seen.append([id, peer]))
	session.route_refused.connect(func(id: StringName, key: StringName, _ref: StringName, _amount: int) -> void: refused.append([id, key]))
	spawner = session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.apply_phase(WeatherManager.phase())
	boat = spawner.creatures(&"patrol_boat")[0]
	boat.patrol_alerted.connect(func(cause: StringName, _at: Vector2) -> void: alerts.append(cause))
	for index: int in body.inventory.slots.size():
		body.inventory.slots[index].clear()


func _site() -> BuildSite:
	return session.get_node("RaftSite") as BuildSite


func _goal(locale: String = "es") -> String:
	return Objective.from(session, CoopSession.HOST_ID, shell.island.layout, text, locale).line


# The raft built from a full site, the player beside it.
func _built_raft() -> Raft:
	var site := _site()
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id]
	site.work(1.0)
	var raft := session.get_node("Raft") as Raft
	body.global_position = raft.global_position
	return raft


func _launch(raft: Raft) -> void:
	raft.interactable.interacted.emit(body)


func test_solo_the_goal_row_asks_for_what_the_stage_being_worked_needs() -> void:
	await _start(AFTERNOON_S)
	var site := _site()
	assert_eq(_goal(), "Arma la balsa: 0/2 cámaras", "the first stage lashes the tubes, so the row asks for them")
	assert_true(InteractPrompt.site_lines(site, text, "es")[0].contains("Cámara"), "as the site's prompt does")
	body.inventory.add(&"driftwood", 6)
	assert_eq(_goal(), "Arma la balsa: 0/2 cámaras", "wood in hand does not skip the stage")
	site.deposited[&"inner_tube"] = 2
	site.deposited[&"rope"] = 1
	assert_eq(_goal(), "Dale a la balsa: 0%", "the stage's makings are in: work it")
	site.work(1.0)
	assert_almost_eq(site.progress(), site.stage_end(0), 0.0001, "the work stops at the end of the first stage")
	assert_eq(_goal(), "Arma la balsa: 1/2 sogas", "the deck takes a second rope; the wood is in hand")
	assert_eq(_goal("en"), "Build the raft: 1/2 ropes")
	body.inventory.add(&"rope", 1)
	assert_eq(_goal(), "Lleva to' pa' la balsa", "everything the deck needs is in hand")


func test_solo_zarpar_in_the_boats_sight_by_day_warns_first() -> void:
	await _start(AFTERNOON_S)
	var raft := _built_raft()
	_launch(raft)
	assert_eq(seen, [], "the first press is only the warning")
	assert_eq(alerts, [] as Array[StringName], "no spot")
	assert_eq(refused, [[&"raft", RouteRefusal.SEEN_DAY]], "it says what a launch now brings")
	assert_eq(RouteRefusal.line(RouteRefusal.SEEN_DAY, &"", 0, text, "es"), "Si zarpas ahora, te ve la lancha y viene.")
	assert_false(routes.has_left(1))
	assert_eq(raft.integrity, 100.0, "nothing is spent")
	_launch(raft)
	assert_eq(seen, [[&"raft", 1]], "a second press within the window is the launch the boat sees")
	assert_eq(alerts, [&"launch"] as Array[StringName], "and the spot that follows")
	assert_false(routes.has_left(1), "a seen launch still does not start")


func test_solo_a_second_press_after_the_window_is_a_new_warning() -> void:
	await _start(AFTERNOON_S)
	var raft := _built_raft()
	_launch(raft)
	routes._process(IslandRoutes.SEEN_CONFIRM_S + 0.5)
	_launch(raft)
	assert_eq(seen, [], "long after the warning, a press warns again")
	assert_eq(refused, [[&"raft", RouteRefusal.SEEN_DAY], [&"raft", RouteRefusal.SEEN_DAY]])


func test_solo_in_the_searchlight_the_warning_names_the_light() -> void:
	await _start(NIGHT_S)
	var brain := boat.brain as PatrolRoute
	brain.set_clock(boat.data.patrol.horizon_warning_s + 10.0)
	boat.advance(0.0)
	var raft := _built_raft()
	# The cone put on the player at the raft: the boat 4 tiles south, its beam pointing north.
	boat.position = body.global_position + Vector2(0.0, 4.0 * 16.0)
	boat.beam = -90.0
	boat.light_on = true
	_launch(raft)
	assert_eq(seen, [], "the first press in the light is only the warning")
	assert_eq(refused, [[&"raft", RouteRefusal.SEEN_LIGHT]])
	assert_eq(RouteRefusal.line(RouteRefusal.SEEN_LIGHT, &"", 0, text, "en"), "With the light on you they'd see and come. Wait.")


func test_solo_the_stay_clock_holds_while_the_game_says_wait_for_the_dark() -> void:
	await _start(AFTERNOON_S)
	_built_raft()
	var before: float = spawner.world.stay_s
	assert_eq(_goal(), text.objective_line(&"wait_dark", "es"), "the row says to wait for the dark")
	spawner._physics_process(5.0)
	assert_eq(spawner.world.stay_s, before, "so that wait is not counted against the party")
	WeatherManager.sky.start_at(NIGHT_S)
	spawner._physics_process(5.0)
	assert_almost_eq(spawner.world.stay_s, before + 5.0, 0.0001, "at night the party could leave: the stay counts")
	WeatherManager.sky.start_at(AFTERNOON_S)
	WeatherManager.sky.weather.apply(&"squall", 100.0, &"", -1.0)
	spawner._physics_process(5.0)
	assert_almost_eq(spawner.world.stay_s, before + 10.0, 0.0001, "a squall opens the window by day, so it counts too")


func test_the_boats_first_lesson_and_the_soldiers_hint_tell_the_real_rules() -> void:
	var boat_data := GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData
	assert_true(boat_data.sight_line_es.contains("De día vigila el agua"), "by day the boat watches the water, swimmers and smoke")
	assert_false(boat_data.sight_line_es.to_lower().contains("agáchate"), "crouching on open sand by day teaches a rule that fails at night")
	assert_true(boat_data.sight_line_en.contains("By day it watches the water"))
	var soldier := GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData
	assert_gt(boat_data.patrol.soldier_chase_tiles_s, MovementModel.RUN_SPEED, "a soldier on open ground is faster than a run")
	assert_true(soldier.hint_es.begins_with("No le ganas corriendo"), "so the hint never says to outrun him")
	assert_true(soldier.hint_es.contains("rastro"), "and it names the tracks he reads")
	assert_true(soldier.hint_en.contains("tracks"))


func test_the_second_level_call_announces_the_search() -> void:
	var patrol := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	assert_eq(patrol.vigil_sweep_level, 2, "the second level brings the squad's sweep")
	assert_false(patrol.vigil_lines_es[1].contains("salida"), "a launch out of the light still leaves: no false warning")
	assert_true(patrol.vigil_lines_es[1].contains("registrar la costa"), "it says the coast will be searched")
	assert_true(patrol.vigil_lines_en[1].contains("searched"))
