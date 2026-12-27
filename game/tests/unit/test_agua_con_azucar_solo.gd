extends GutTest
## agua-con-azucar (guardacostas-stealth "Capture outcome"), with exactly 1 player, offline, through the
## shell on the real sandbar: whoever Rodríguez sends back has drunk and eaten at the station and carries
## the cook's jabita, and reads it on the beach; the raft and the fire sources are still gone; nobody is
## fed for being caught again on the same visit, for a good plea, or by the Americans, who fed them aboard.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
var settings_path: String = UserTmp.path("test_agua_con_azucar_settings.cfg")
const COAST: StringName = &"coast_cay"
const SANDBAR: StringName = &"sandbar"

var shell: GameShell
var session: CoopSession
var body: PlayerBody
var keeper: CaptureScene
var patrol: PatrolData
var words: SinGasolinaTuning
var told: int = 0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	words = SinGasolinaTuning.standard()
	told = 0


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			if FileAccess.file_exists(path + end):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path + end))


func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	WeatherManager.sky.weather.rolls_enabled = false
	keeper = CaptureScene.of(session)
	SinGasolina.of(session).back_from_the_station.connect(func() -> void: told += 1)
	await wait_physics_frames(3)
	body.meters.thirst = 40.0
	body.meters.hunger = 30.0
	body.meters.energy = 18.0


# A capture of the solo player, the scene played to its end and the island that follows begun.
func _caught(scene_id: StringName = &"") -> void:
	if not scene_id.is_empty():
		keeper.play_next(scene_id)
	CaptureRules.capture(body, body, patrol)
	keeper.on_captured(body, null)
	await wait_process_frames(2)
	assert_true(keeper.playing)
	var guard: int = 0
	while keeper.playing and guard < 40:
		keeper.skip()
		guard += 1
	await wait_physics_frames(3)


func _carries_the_jabita() -> bool:
	for id: StringName in words.jabita:
		if body.inventory.count_id(id) != words.jabita[id]:
			return false
	return not words.jabita.is_empty()


func _carries_none_of_it() -> bool:
	return words.jabita.keys().all(func(id: StringName) -> bool: return body.inventory.count_id(id) == 0)


func test_sent_back_they_have_drunk_eaten_and_carry_the_jabita() -> void:
	await _start()
	body.inventory.add(&"lighter", 1)
	body.inventory.add(&"rope", 3)
	# What a run left here would go on with: the bag as the party lands.
	var bag_at_landing: Array[bool] = []
	shell.travel.landing_due.connect(func(_landing: Dictionary) -> void: bag_at_landing.append(_carries_the_jabita()))
	await _caught()
	assert_eq(shell.island.layout.id, SANDBAR, "island 1 restarts island 1")
	assert_almost_eq(body.meters.thirst, words.thirst_to, 1.0, "they drank")
	assert_almost_eq(body.meters.hunger, words.hunger_to, 1.0, "and ate")
	assert_lt(body.meters.energy, 30.0, "but nobody slept well there")
	assert_true(_carries_the_jabita())
	assert_eq(bag_at_landing, [true] as Array[bool], "a run left on that beach goes on with it")
	assert_eq(body.inventory.count_id(&"lighter"), 0, "the fire sources still go")
	assert_eq(body.inventory.count_id(&"rope"), 3)
	assert_eq(told, 1)
	var locale: String = CoopSession.locale_of(session)
	assert_string_contains(shell.hud.notice.shown_text(), "Fosforera" if locale == "es" else "Lighter", "what was taken is read first")
	assert_eq(shell.hud._return_lines, [words.of_party(locale), words.of_jabita(locale)] as Array[String], "then what was given")
	assert_true(await wait_until(func() -> bool: return shell.hud.notice.shown_text() == words.of_party(locale), 8.0), "in its turn")


func test_whoever_was_better_off_loses_nothing() -> void:
	await _start()
	body.meters.thirst = 95.0
	body.meters.hunger = 90.0
	await _caught()
	assert_gt(body.meters.thirst, 90.0)
	assert_gt(body.meters.hunger, 85.0)


func test_with_no_room_in_the_bag_it_lies_on_the_beach_they_are_sent_to() -> void:
	await _start()
	for slot: InventorySlot in body.inventory.slots:
		slot.item_id = &"compass"
		slot.count = 1
	assert_eq(body.inventory.add(&"milordo", 1), 0, "the bag is full")
	await _caught()
	var lying: Dictionary[StringName, int] = {}
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.position.distance_to(body.position) < 3.0 * IslandLayout.TILE:
			lying[item.item_id] = lying.get(item.item_id, 0) + item.count
	for id: StringName in words.jabita:
		assert_eq(lying.get(id, 0), words.jabita[id], "%s at their feet" % id)


func test_caught_again_on_the_same_visit_nobody_is_fed() -> void:
	await _start()
	await _caught()
	for id: StringName in words.jabita:
		body.inventory.remove_id(id, words.jabita[id])
	body.meters.thirst = 40.0
	await _caught()
	assert_lt(body.meters.thirst, 41.0, "they never left the beach")
	assert_true(_carries_none_of_it())
	assert_eq(told, 1)


func test_let_go_on_the_next_cay_they_never_saw_the_station() -> void:
	await _start()
	FixtureBackgrounds.give(body, &"medico")
	body.meters.morale = 65.0
	await _caught()
	assert_eq(shell.island.layout.id, COAST)
	assert_lt(body.meters.thirst, 41.0)
	assert_true(_carries_none_of_it())
	assert_eq(told, 0)


func test_the_americans_feed_them_aboard_and_send_no_jabita() -> void:
	await _start()
	await _caught(&"beat_captura_us")
	assert_eq(shell.island.layout.id, SANDBAR)
	assert_almost_eq(body.meters.thirst, 70.0, 1.0, "the lieutenant's 30")
	assert_true(_carries_none_of_it())
	assert_eq(told, 0)


func test_the_line_is_in_both_languages_and_fits() -> void:
	assert_ne(words.of_party("es"), words.of_party("en"))
	for locale: String in ["es", "en"]:
		for line: String in [words.of_party(locale), words.of_jabita(locale)]:
			assert_false(line.is_empty())
			# letra-entera: the row breaks a long line in two.
			assert_lte(Letra.wrap(line, HudNotice.TEXT_PX).size(), HudNotice.ROWS_MAX, line)
