extends GutTest
## por-que-vinieron (guardacostas-stealth "Alert", "The capture scene"), with exactly 1 player, offline:
## the boat's loudhailer says what it is answering (a sighting, a swimmer, a launch, smoke, noise, a
## flare, a search), each in its own words in both languages; what brought the boat stays what it was
## when a soldier sees the player later; and the act read at the capture says how they were found.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PATROL_BOAT: CreatureData = preload("res://resources/creatures/patrol_boat.tres")
const NIGHT_S: float = 430.0

var settings_path: String = UserTmp.path("test_por_que_vinieron_settings.cfg")
var shell: GameShell = null
var body: PlayerBody = null
var boat: Creature = null
var brain: PatrolRoute = null
var look: PatrolLook = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.rolls_enabled = false


func after_each() -> void:
	shell = null
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo night on the sandbar with its boat in sight on its lap.
func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	body = shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	await wait_physics_frames(3)
	WeatherManager.stop()
	WeatherManager.sky.start_at(NIGHT_S)
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.apply_phase(WeatherManager.phase())
	spawner.set_physics_process(false)
	boat = spawner.creatures(&"patrol_boat")[0]
	boat.set_physics_process(false)
	brain = boat.brain as PatrolRoute
	brain.set_clock(boat.data.patrol.horizon_warning_s + 5.0)
	boat.advance(0.0)
	look = boat.get_node(^"PatrolLook") as PatrolLook
	look.step(0.0)


func test_every_cause_but_the_crew_has_a_line_of_its_own_in_both_languages() -> void:
	for locale: String in ["es", "en"]:
		var seen: Dictionary[String, bool] = {}
		for index: int in range(1, PatrolData.ALERT_CAUSES.size()):
			var line: String = PATROL_BOAT.patrol.cause_line(index, locale)
			if PatrolData.ALERT_CAUSES[index] == &"crew":
				assert_eq(line, "", "swimming men have no loudhailer")
				continue
			assert_ne(line, "", "%s in %s" % [PatrolData.ALERT_CAUSES[index], locale])
			assert_false(seen.has(line), "said of one cause only")
			seen[line] = true
	assert_eq(PATROL_BOAT.patrol.cause_line(0, "es"), "")
	assert_eq(PATROL_BOAT.patrol.cause_line(99, "es"), "", "a number from nowhere")


func test_a_cause_without_a_line_and_a_give_up_say_what_they_always_did() -> void:
	var patrol: PatrolData = PATROL_BOAT.patrol
	var crew: int = PatrolData.ALERT_CAUSES.find(&"crew")
	var smoke: int = PatrolData.ALERT_CAUSES.find(&"smoke")
	assert_eq(PatrolLook.line_for(patrol, "es", true, 1, crew), patrol.alert_lines_es[1])
	assert_eq(PatrolLook.line_for(patrol, "es", false, 1, smoke), patrol.give_up_lines_es[0])


func test_solo_a_fire_by_the_shore_is_named_and_a_later_sighting_does_not_change_what_brought_them() -> void:
	await _start()
	brain.call(&"_raise", &"smoke", body.global_position, null)
	look.step(0.0)
	assert_eq(look.last_line, boat.data.patrol.cause_lines_es[&"smoke"])
	assert_eq(boat.state_name(), &"DOCKED", "and the squad lands")
	brain.spot(body, &"sight")
	look.step(0.0)
	assert_eq(look.last_line, boat.data.patrol.cause_lines_es[&"sight"], "now it sees them")
	assert_eq(brain.brought_by, &"smoke", "the smoke is still what brought it")


func test_solo_the_act_says_how_they_were_found() -> void:
	await _start()
	brain.call(&"_raise", &"smoke", body.global_position, null)
	var keeper := CaptureScene.of(shell.session)
	var said: Array[StringName] = []
	keeper.line_changed.connect(func() -> void: said.append(keeper.current_line_id))
	CaptureRules.capture(body, body, boat.data.patrol)
	keeper.on_captured(body, boat)
	await wait_process_frames(2)
	assert_true(keeper.playing)
	while keeper.playing and said.size() < 40:
		keeper.skip()
	var act: int = said.find(&"captura_act_singular_acta")
	assert_gt(act, -1)
	assert_eq(said[act + 1], &"captura_found_smoke", "right after the act's heading")
	assert_eq(said.count(&"captura_found_smoke"), 1)


func test_the_act_has_a_line_for_every_cause() -> void:
	var scene := GameState.content.get_entry(&"dialogue", CaptureScene.DEFAULT_SCENE_ID) as DialogueData
	var states: Array[StringName] = []
	for entry: DialogueStateData in scene.states:
		states.append(entry.state)
	for index: int in range(1, PatrolData.ALERT_CAUSES.size()):
		assert_has(states, StringName(CaptureScene.FOUND_PREFIX + String(PatrolData.ALERT_CAUSES[index])))
