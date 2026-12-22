extends GutTest
## la-leccion with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell on a journey whose second island is the lighthouse key (restored after each test; never a
## pinned seed): at night Caridad's talk ends with her ask and, when it runs to its end, the sky panel
## opens on the player's screen with the guide; the arrows walk the highlight to Polaris and interact
## points: her charts. Two hours on, "Mirar el cielo" opens the sky anywhere; too soon, the player
## says so; a third find two hours later lifts Navegación two levels, made their own, with the notice;
## after it Polaris counts nothing. By day the use is refused with its words, and under a grey norte
## the player says the sky is covered.

const CARIDAD: StringName = &"caridad"
const CHAIN: StringName = &"lighthouse_caridad"
const CHARTS: StringName = &"cartas_de_caridad"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const NIGHT_9PM: float = 450.0
const MORNING_10AM: float = 120.0
const ASK: Array[StringName] = [&"caridad_leccion_ask_1", &"caridad_leccion_ask_2"]
const FOUND_1: Array[StringName] = [&"caridad_leccion_found_1", &"caridad_leccion_found_1_charts"]
const ARROWS: Dictionary[StringName, Vector2] = {&"list_up": Vector2.UP, &"list_down": Vector2.DOWN, &"list_left": Vector2.LEFT, &"list_right": Vector2.RIGHT}

var rig: PeopleRig = PeopleRig.new(self, "test_la_leccion_solo")
var tuning: LeccionTuning = LeccionTuning.standard()


# el-faro-apagado: these cases need Caridad's lighthouse, so the lighthouse key is pinned to its
# standard variant for the whole file (a run seed's own draw may give the dark lighthouse, which has no Caridad).
func before_all() -> void:
	ChainVariants.pin(&"lighthouse_caridad", &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	rig.before()
	Journey.use(_faro_journey())


func after_each() -> void:
	Journey.use(null)
	rig.after()


static func _faro_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


func _on_the_lighthouse() -> GameShell:
	var shell := rig.shell(RUN_SEED)
	shell.travel.travel(CHAIN)
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	await wait_process_frames(2)
	shell.session.body(1).player_input.enabled = false
	LibretaKeeper.of(shell.session).card.clear()
	return shell


static func _at(seconds: float, day: int = 0) -> void:
	var sky := WeatherManager.sky
	sky.clock.set_time(seconds, day if day > 0 else sky.clock.day)
	sky.advance(0.0)


# Talks to her and lets the talk panel run to its end (the press of a player reading on).
func _talk_through(shell: GameShell) -> Array[StringName]:
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	var npc := keeper.body_of(CARIDAD)
	body.global_position = npc.global_position + Vector2(8.0, 0.0)
	keeper.last_heard = []
	npc.interactable.use(body)
	var heard: Array[StringName] = keeper.last_heard.duplicate()
	for press: int in 40:
		if not keeper.panel.is_open():
			break
		keeper.panel.press()
		await wait_process_frames(1)
	return heard


func _press(panel: SkyPanel, action: StringName) -> void:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	panel._input(press)


# The arrow presses that walk the highlight from where it is to `target` (a search over the stars
# each arrow reaches), or none when it cannot be reached.
static func _path(panel: SkyPanel, target: StringName) -> Array[StringName]:
	var from: StringName = panel.highlighted
	var came: Dictionary[StringName, Array] = {from: []}
	var queue: Array[StringName] = [from]
	while not queue.is_empty():
		var here: StringName = queue.pop_front()
		if here == target:
			var keys: Array[StringName] = []
			keys.assign(came[here])
			return keys
		for action: StringName in ARROWS:
			var next: StringName = panel.sky.nearest_toward(here, ARROWS[action], panel.turn)
			if next.is_empty() or came.has(next):
				continue
			var keys: Array = came[here].duplicate()
			keys.append(action)
			came[next] = keys
			queue.append(next)
	return [] as Array[StringName]


# Walks the open panel's highlight to Polaris with the arrows and points. Returns whether it did.
func _point_at_polaris(panel: SkyPanel) -> bool:
	var keys: Array[StringName] = _path(panel, tuning.pole_star)
	assert_false(keys.is_empty() and panel.highlighted != tuning.pole_star, "the arrows reach Polaris")
	for action: StringName in keys:
		_press(panel, action)
	assert_eq(panel.highlighted, tuning.pole_star, "the highlight on Polaris")
	panel.step(0.3)
	_press(panel, &"interact")
	return panel.picked == tuning.pole_star


func _charts_slot(body: PlayerBody) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == CHARTS:
			return index
	return -1


func test_solo_the_whole_lesson_from_her_ask_to_navegacion_two() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell, "the lone player lands on the lighthouse key")
	if shell == null:
		return
	assert_true(shell.session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "offline: no port, no second peer")
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	var leccion := keeper.leccion
	if keeper.body_of(CARIDAD) == null:
		fail_test("Caridad stands at her house")
		return
	var practica := Practica.of(body)
	var nav_before: int = practica.level(DataEnums.Skill.NAVIGATION)
	var said: Array[StringName] = []
	leccion.line_said.connect(func(moment: StringName) -> void: said.append(moment))
	_at(NIGHT_9PM)
	await _talk_through(shell)
	assert_false(leccion.panel.is_open(), "no sky at the first meeting")
	# Her ask: the talk runs to its end and the sky opens, with the shapes and the guide.
	var asked: Array[StringName] = await _talk_through(shell)
	assert_eq(asked.slice(-2), ASK, "her ask ends the talk")
	var panel := leccion.panel
	assert_true(panel.is_open(), "the sky panel opens on the player's screen")
	assert_true(shell.hud.list_open, "the HUD knows a window is open")
	assert_eq(panel.mode, LeccionTuning.SkyMode.GUIDED)
	assert_true(panel.view.guided and panel.view.shapes, "the guide and the shapes")
	assert_ne(panel.highlighted, tuning.pole_star, "the highlight starts elsewhere")
	assert_true(panel.row_texts()[0].begins_with("Caridad"), "she asks: %s" % panel.row_texts()[0])
	keeper.last_heard = []
	assert_true(_point_at_polaris(panel), "pointed at Polaris")
	assert_false(panel.is_open(), "the panel closes")
	# The clock runs in the shell: the next times count from this find.
	var found_at: float = WeatherManager.sky.clock.time_of_day_s
	await wait_process_frames(2)
	assert_eq(keeper.last_heard, FOUND_1, "her answer and her charts")
	keeper.panel.close()
	assert_false(shell.hud.list_open, "no window holds the HUD")
	assert_eq(leccion.finds_of(body), 1)
	var slot: int = _charts_slot(body)
	assert_gte(slot, 0, "her charts in the pack")
	if slot < 0:
		return
	# Too soon with her charts: the player says so and no sky opens.
	_at(found_at + DayClock.HOUR_S)
	assert_true(shell.session.use_for(1, slot, 0, 0), "the use runs")
	assert_eq(said, [&"wait"] as Array[StringName], "too soon")
	assert_false(panel.is_open())
	# Two hours after the first: "Mirar el cielo" opens the sky where they stand, nothing drawn.
	_at(found_at + 2.0 * DayClock.HOUR_S + 1.0)
	body.global_position += Vector2(10.0 * IslandLayout.TILE, 0.0)
	assert_true(shell.session.use_for(1, slot, 0, 0))
	assert_true(panel.is_open(), "the charts open the sky anywhere")
	assert_eq(panel.mode, LeccionTuning.SkyMode.CHARTS)
	assert_false(panel.view.shapes or panel.view.guided, "the charts draw nothing")
	assert_true(_point_at_polaris(panel))
	found_at = WeatherManager.sky.clock.time_of_day_s
	assert_eq(leccion.finds_of(body), 2)
	assert_eq(said.back(), &"found_2", "the player says it")
	assert_eq(practica.level(DataEnums.Skill.NAVIGATION), nav_before, "no lift yet")
	# The third, two hours later: Navegación two levels up, their own, with the notice.
	_at(found_at + 2.0 * DayClock.HOUR_S + 1.0)
	assert_true(shell.session.use_for(1, slot, 0, 0))
	assert_true(_point_at_polaris(panel))
	assert_eq(leccion.finds_of(body), 3)
	assert_eq(said.back(), &"found_3")
	assert_eq(practica.level(DataEnums.Skill.NAVIGATION), nav_before + 2, "two levels at once")
	assert_true(practica.is_own(DataEnums.Skill.NAVIGATION), "made their own")
	assert_eq(practica.cap(DataEnums.Skill.NAVIGATION), 5, "so it grows to five")
	await wait_process_frames(2)
	# On a slow machine a found route's hint is still on the row, and the news waits its turn (HudNotice.Priority).
	assert_true(shell.hud.notice.has_line(practica.gained_line(DataEnums.Skill.NAVIGATION, nav_before + 2, "es")), "the notice says so")
	# After the third: they may still look, and know where it is.
	_at(WeatherManager.sky.clock.time_of_day_s + 0.5 * DayClock.HOUR_S)
	assert_true(shell.session.use_for(1, slot, 0, 0))
	assert_true(panel.is_open(), "still free to look")
	assert_true(_point_at_polaris(panel))
	assert_eq(said.back(), &"found_known")
	assert_eq(leccion.finds_of(body), 3)
	assert_eq(practica.level(DataEnums.Skill.NAVIGATION), nav_before + 2)
	# The bubbles each line replaced are freed at the end of the frame.
	await wait_process_frames(2)


func test_solo_by_day_or_under_the_norte_her_charts_show_no_sky() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var leccion := NpcKeeper.of(shell.session).leccion
	var said: Array[StringName] = []
	leccion.line_said.connect(func(moment: StringName) -> void: said.append(moment))
	body.inventory.add(CHARTS, 1)
	var slot: int = _charts_slot(body)
	_at(MORNING_10AM)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "refused by day")
	assert_eq(shell.hud.strip.refusal_line(ItemUser.Reason.CONDITION, slot, 0), "Las estrellas salen de noche.")
	assert_false(shell.session.use_for(1, slot, 0, 0))
	assert_false(leccion.panel.is_open())
	# A night of rain: the clear-sky condition refuses with its own words.
	_at(NIGHT_9PM)
	WeatherManager.sky.weather.apply(&"squall", 60.0, &"", -1.0)
	WeatherManager.sky.advance(0.0)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "refused in a squall")
	assert_eq(shell.hud.strip.refusal_line(ItemUser.Reason.CONDITION, slot, 0), "Con el cielo tapado no se ve na'.")
	WeatherManager.sky.weather.apply(&"calm", 60.0, &"", -1.0)
	WeatherManager.sky.advance(0.0)
	# The norte's grey sky: no condition reads it, so the player says it.
	WeatherManager.sky.norte = NorteTuning.standard().cloud_from_level
	assert_true(shell.session.use_for(1, slot, 0, 0))
	assert_eq(said, [&"cloudy"] as Array[StringName], "se nubló")
	assert_false(leccion.panel.is_open(), "no sky under it")
	WeatherManager.sky.norte = 0
	assert_true(shell.session.use_for(1, slot, 0, 0))
	assert_true(leccion.panel.is_open(), "a clear night opens it")
	assert_eq(leccion.finds_of(body), 0, "a teammate's charts teach one who never met her")
	assert_true(_point_at_polaris(leccion.panel))
	assert_eq(leccion.finds_of(body), 1)
	assert_eq(said.back(), &"found_1")
	assert_false(leccion.charts_given(), "no second charts from a find away from her")
	assert_eq(body.inventory.count_id(CHARTS), 1)
	await wait_process_frames(2)
