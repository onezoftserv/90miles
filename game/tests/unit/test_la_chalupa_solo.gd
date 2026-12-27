extends GutTest
## la-chalupa with exactly 1 player, offline, through the game shell: no hosting, no port, no second
## peer (island-generation "The patrol dinghy"; escape-routes "Steal the guard's dinghy";
## guardacostas-stealth "Rodríguez remembers the dinghy", "Persuasion check"). The run starts on the
## sandbar; with the patrol dinghy's set piece pinned to stand, the lone player crosses to the coast cay
## (island 2), whose boat docks for smoke and lands its squad, the soldiers held far off by hand. The
## player reads where the dinghy lies, walks there, holds 1 s on "Robar la chalupa de la guardia", rows
## away alone and lands on island 3 with the patrol's logbook page, nothing beached. In a run that stole
## it, a lone Médico at 70 caught on the coast cay hears Rodríguez open with the dinghy and refuse the
## plea, and is sent back to the sandbar; caught again on that visit, the second acta still sets them
## down there. Caridad's letter still lets them go; the almendrón still gets the car lines. Nothing needs
## a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PIECE: StringName = &"patrol_dinghy"
const ROUTE: StringName = &"chalupa"
const FLAG: StringName = &"set_piece:patrol_dinghy:robada"
const PAGE: StringName = &"bitacora_guardia"
const LETTER: StringName = &"carta_de_caridad"
const COAST: StringName = &"coast_cay"
const SANDBAR: StringName = &"sandbar"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const TILE: float = 16.0
## Two in the afternoon (DayClock: 06:00 at 0 s, 30 s an hour).
const DAY_S: float = 240.0

var settings_path: String = UserTmp.path("test_la_chalupa_solo_settings.cfg")
var words: HudText = HudText.load_default()
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var scene: CaptureScene
var patrol: PatrolData
var lines: Array[StringName] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DAY_S)
	ChainVariants.pin(COAST, &"")
	lines = []
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol


func after_each() -> void:
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# --- the theft -------------------------------------------------------------------------------------

# A solo shell landed on the coast cay at 14:00, the patrol dinghy pinned to stand from the crossing on,
# the lone player's input and frames off, the island's boats held still (no frames of their own) and the
# keeper's frames off (the test steps it). False when it did not land there.
func _on_the_coast_cay() -> bool:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	session.body(1).player_input.enabled = false
	assert_null(Chalupa.of(session), "nothing on the sandbar: the pin comes with the crossing")
	SetPieceSites.pin(PIECE, true)
	assert_eq(shell.travel.next_id(), COAST)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return _on_the_coast_now(), LAND_S)
	if not _on_the_coast_now():
		return false
	WeatherManager.stop()
	WeatherManager.sky.start_at(DAY_S)
	body = session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(3)
	body.set_physics_process(false)
	for boat: Creature in LaunchSight.boats_of(session):
		boat.set_physics_process(false)
		(boat.brain as PatrolRoute).enter(PatrolRoute.State.AWAY)
	var keeper := Chalupa.of(session)
	if keeper != null:
		keeper.set_physics_process(false)
	return true


func _on_the_coast_now() -> bool:
	return shell.travel != null and shell.travel.history.current_index() == 2 and is_instance_valid(shell.island) and shell.island.layout.chain_family == DataEnums.ChainFamily.COAST and shell.session.body(1) != null


# One step of STEP_S for the lone player, the keeper and the prompt, as the host's frames would.
func _step(keeper: Chalupa) -> void:
	body.advance(STEP_S)
	keeper.step(STEP_S)
	shell.hud.prompt.tick(STEP_S)


# The centre of the land cell of the island farthest from `landing`.
func _far_land_px(landing: Vector2i) -> Vector2:
	var best := Vector2i(-1, -1)
	var best_d: float = -1.0
	var size: Vector2i = shell.island.built.size
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			if TerrainQuery.is_water(session.terrain.terrain_at(cell)):
				continue
			var d: float = Vector2(cell - landing).length()
			if d > best_d:
				best_d = d
				best = cell
	return IslandLayout.cell_center(best)


func test_the_lone_player_steals_the_dinghy_and_lands_with_the_page() -> void:
	var landed: bool = await _on_the_coast_cay()
	assert_true(landed, "the lone player lands on the coast cay")
	if not landed:
		return
	var keeper := Chalupa.of(session)
	assert_not_null(keeper, "the patrol dinghy's keeper stands on the coast cay")
	if keeper == null:
		return
	var boats: Array[Creature] = LaunchSight.boats_of(session)
	assert_false(boats.is_empty(), "the coast cay's patrol")
	if boats.is_empty():
		return
	var boat: Creature = boats[0]
	var brain := boat.brain as PatrolRoute
	# The boat docks for smoke at the raft site and its squad steps ashore; the soldiers search far off.
	brain._raise(&"smoke", IslandLayout.cell_center(shell.island.built.raft_site), null)
	brain._beach()
	var landing: Vector2i = brain.landing_cell()
	var far_px: Vector2 = _far_land_px(landing)
	for soldier: Creature in brain.soldiers:
		soldier.set_physics_process(false)
		soldier.position = far_px
	keeper.step(STEP_S)
	assert_true(keeper.was_left(), "the dinghy left alone")
	var line: StringName = Chalupa.alone_line(keeper.dinghy_px - body.position)
	assert_eq(keeper.said, [line] as Array[StringName], "they read where it lies")
	assert_eq(shell.hud.note_label.shown_text(), words.line(line, "es"), "on their note label")
	var routes := session.get_node("Routes") as IslandRoutes
	var sighting := routes.sightings.get(ROUTE) as RouteSighting
	assert_not_null(sighting, "its carrier on the shore water")
	if sighting == null:
		return
	# There, holding 1 s.
	body.global_position = IslandLayout.cell_center(landing)
	_step(keeper)
	assert_same(shell.hud.prompt.target, sighting, "the prompt offers the dinghy")
	assert_eq(" ".join(InteractPrompt.head_parts(sighting, body, "E", words, "es")), "[E] Robar la chalupa de la guardia")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 14:
		_step(keeper)
		if session.has_left(1):
			break
	body.intent = MoveIntent.new()
	assert_true(session.has_left(1), "gone in the guard's dinghy, alone")
	assert_true(session.run_record.has_flag(FLAG), "the run flag")
	assert_eq(shell.hud.note_label.shown_text(), words.flag_line(FLAG, "es"), "the flag's line")
	assert_eq(body.inventory.count_id(PAGE), 1, "the patrol's logbook page")
	assert_true(boat.dinghy_stolen, "the boat lost its dinghy")
	assert_eq(shell.crossings.size(), 1)
	if shell.crossings.is_empty():
		return
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, ROUTE)
	assert_eq(crossing.integrity.value, 120.0, "a boat of integrity 120")
	crossing.plan = CrossingPlan.create(60.0)
	CrossingRig.run(crossing, 60.0)
	await wait_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone rower lands")
	assert_eq(shell.travel.history.current_index(), 3, "on island 3")
	assert_eq(body.inventory.count_id(PAGE), 1, "with the page")
	assert_null(session.get_node_or_null("Raft"), "nothing beached, and no raft came along")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


# --- Rodríguez remembers -----------------------------------------------------------------------------

# A solo run on the sandbar with an empty bag, the capture scene's lines recorded.
func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	scene = CaptureScene.of(session)
	scene.line_changed.connect(func() -> void: lines.append(scene.current_line_id))


func _go(id: StringName) -> void:
	shell.travel.travel(id)
	await wait_process_frames(2)


# A soldier's capture of the lone player (the whole party), played to its end.
func _capture() -> void:
	lines.clear()
	CaptureRules.capture(body, body, patrol)
	scene.on_captured(body, null)
	await wait_process_frames(2)
	var guard: int = 0
	while scene.playing and guard < 40:
		scene.skip()
		guard += 1
	await wait_process_frames(3)


func _index() -> int:
	return shell.travel.history.current_index()


# A lone Médico at 70 on the coast cay of a run that stole a dinghy.
func _medico_on_the_coast_after_the_theft() -> void:
	_start()
	await _go(COAST)
	assert_eq(_index(), 2)
	session.run_record.set_flag(FLAG)
	FixtureBackgrounds.give(body, &"medico")
	body.meters.morale = 70.0
	body.inventory.add(&"lighter", 1)


func test_solo_rodriguez_remembers_and_the_plea_releases_nobody() -> void:
	await _medico_on_the_coast_after_the_theft()
	await _capture()
	assert_eq(lines[0], &"captura_chalupa_open_singular", "he opens with the dinghy, to one player")
	assert_true(lines.has(&"captura_chalupa_open_acta"), "and its formal note")
	assert_true(lines.has(&"captura_plea_medico_singular"), "the Médico's plea is shown")
	assert_true(lines.has(&"captura_chalupa_no_singular"), "and refused")
	assert_false(lines.has(&"captura_release_singular_acta"), "no release")
	assert_false(lines.has(&"captura_return_singular"), "the refusal stands for the return's apology")
	# gente-con-memoria: with the act, and then his way out.
	assert_eq(lines.slice(-2), [&"captura_return_acta", &"captura_puerto"] as Array[StringName], "the scene ends as a failed check does")
	assert_eq(_index(), 1, "back to the sandbar")
	assert_eq(shell.island.layout.id, SANDBAR)
	assert_eq(body.inventory.count_id(&"lighter"), 0, "without fire sources")
	assert_true(session.run_record.has_flag(&"captura_previa"))
	assert_false(body.captive)
	# Caught again on that visit: the second acta still sets the player down where they stand.
	await _capture()
	assert_eq(lines[0], &"captura_chalupa_open_singular", "he still opens with the dinghy")
	assert_true(lines.has(&"captura_aqui_singular"), "the staying outcome")
	assert_false(lines.has(&"captura_chalupa_no_singular"), "not a second return")
	assert_eq(_index(), 1, "set down on the sandbar")
	assert_false(body.captive, "in play")


func test_solo_the_letter_still_lets_them_go() -> void:
	await _medico_on_the_coast_after_the_theft()
	body.inventory.add(LETTER, 1)
	await _capture()
	assert_eq(lines[0], &"captura_chalupa_open_singular")
	assert_true(lines.has(&"captura_trato_sobre"), "the plea the dinghy spoiled leaves the letter to speak")
	assert_false(lines.has(&"captura_plea_medico_singular"), "the favour, not the plea")
	assert_false(lines.has(&"captura_chalupa_no_singular"))
	assert_eq(_index(), 3, "let go to island 3")
	assert_true(session.run_record.has_flag(&"captura_trato"), "the favour is spent")
	assert_eq(body.inventory.count_id(&"lighter"), 1, "a release takes nothing")


func test_solo_after_the_almendron_the_car_lines_still_play() -> void:
	await _medico_on_the_coast_after_the_theft()
	session.run_record.set_flag(&"almendron_a_bordo")
	await _capture()
	assert_eq(lines[0], &"captura_chalupa_open_singular")
	assert_true(lines.has(&"captura_car_singular"), "the car variant, as a failed check gets")
	assert_false(lines.has(&"captura_chalupa_no_singular"))
	assert_eq(_index(), 1, "returned")


# cada-tabla-su-aleta: with the car at the bottom of the sea he answers the plea as he does without one.
func test_solo_after_the_sea_took_the_car_he_still_refuses() -> void:
	await _medico_on_the_coast_after_the_theft()
	session.run_record.set_flag(&"almendron_a_bordo")
	session.run_record.set_flag(&"almendron_hundido")
	await _capture()
	assert_false(lines.has(&"captura_car_singular"), "nobody claims what the sea did")
	assert_true(lines.has(&"captura_chalupa_no_singular"), "refused in his words")
	assert_false(lines.has(&"captura_return_singular"))


func test_without_the_theft_the_medico_still_talks_their_way_out() -> void:
	_start()
	await _go(COAST)
	FixtureBackgrounds.give(body, &"medico")
	body.meters.morale = 70.0
	await _capture()
	assert_false(lines.has(&"captura_chalupa_open_singular"), "nothing about a dinghy")
	assert_true(lines.has(&"captura_release_singular_acta"), "released")
	assert_eq(_index(), 3)


func test_the_plural_lines_wait_for_two_players() -> void:
	var data := GameState.content.get_entry(&"dialogue", &"beat_la_captura") as DialogueData
	var found: Dictionary[StringName, ConditionData] = {}
	for entry: DialogueStateData in data.states:
		for line: DialogueLineData in entry.lines:
			if String(line.id).begins_with("captura_chalupa_") and not line.conditions.is_empty():
				found[line.id] = line.conditions[0]
	for id: StringName in [&"captura_chalupa_open_singular", &"captura_chalupa_no_singular"]:
		assert_true(found.has(id), "%s" % id)
		if found.has(id):
			assert_eq(found[id].kind, ConditionData.Kind.PLAYERS_AT_LEAST)
			assert_true(found[id].negate, "%s: fewer than two" % id)
	for id: StringName in [&"captura_chalupa_open_plural", &"captura_chalupa_no_plural"]:
		assert_true(found.has(id), "%s" % id)
		if found.has(id):
			assert_eq(found[id].kind, ConditionData.Kind.PLAYERS_AT_LEAST)
			assert_eq(found[id].amount, 2.0)
			assert_false(found[id].negate, "%s: two or more" % id)
