extends GutTest
## que-se-vea-de-lejos (ui-shell "Large letters reach the run's windows"), with exactly 1 player, offline, and with
## three more for the crew's list: with "Grande" the meters, the clock, the goal, the weather, the friends, the raft and
## what a slot holds are read across a room, whole in both languages and with nothing over anything else; the warnings
## over somebody's head are two pixels thick whatever the size of the letters.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const TEAMMATE_SCENE: PackedScene = preload("res://scenes/ui/teammate_block.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const LONG_NAMES: Array[String] = ["Dayana Caridad R", "Ñico de la Loma1", "Papo"]

var session: CoopSession
var hud: RunHud


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(200.0)
	Letra.size = Letra.Size.LARGE


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	Habla.set_locale("es")
	TouchNames.on = false
	WeatherManager.stop()
	NetManager.leave()


func _alone(on: SandbarIsland = null) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	session.climate = WeatherManager.sky.climate
	if on != null:
		session.terrain = on.terrain
		session.climate = on.climate
		session.spawn_points = on.spawn_points(true)
	add_child_autofree(session)
	if on != null:
		on.with_creatures = false
		on.furnish(session)
	session.start()
	session.body(1).player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)


# Every meter and every status on show.
func _in_a_bad_way() -> void:
	var meters: SurvivalMeters = session.body(1).meters
	meters.heat = 60.0
	meters.morale = 40.0
	meters.thirst = 40.0
	meters.hunger = 20.0
	meters.set_status(DataEnums.Status.BLEEDING, true)
	meters.set_wetness(1.0)
	hud.meters.step(0.1)


func _clock_box() -> Rect2:
	return (hud.get_node(^"PhasePanel") as Control).get_global_rect()


func _box_of(node: Control) -> Rect2:
	return node.get_global_rect()


func _assert_apart(boxes: Dictionary[String, Rect2], about: String) -> void:
	var names: Array = boxes.keys()
	for i: int in names.size():
		assert_true(VIEW.encloses(boxes[names[i]]), "%s %s inside the view, %s" % [names[i], boxes[names[i]], about])
		for j: int in range(i + 1, names.size()):
			assert_false(boxes[names[i]].intersects(boxes[names[j]]), "%s %s clear of %s %s, %s" % [names[i], boxes[names[i]], names[j], boxes[names[j]], about])


func test_solo_the_top_of_the_view_is_large_and_nothing_is_over_anything() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		_alone()
		WeatherManager.sky.weather.start_weather(&"squall")
		WeatherManager.sky.advance(0.01)
		session.body(1).inventory.add(&"brujula_rota", 1)
		hud.needle.step(0.1)
		hud.objective_row.show_line(HudText.load_default().objective_line(&"gather", locale) % [6, 6, "cámaras" if locale == "es" else "tubes"])
		_in_a_bad_way()
		await wait_process_frames(3)
		assert_true(hud.weather_panel.visible, "the squall names itself")
		assert_true(hud.needle.visible)
		for label: Label in [hud.clock.day_label, hud.clock.left_label, hud.weather_label, hud.meters.bar_for(DataEnums.Meter.HEALTH).label, hud.meters.bar_for(DataEnums.Meter.HEALTH).value_label]:
			assert_eq(label.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX, "%s in large letters" % label.text)
		_assert_apart({
			"meters": hud.meters.panel_rect(),
			"clock": _clock_box(),
			"compass": _box_of(hud.needle),
			"goal": _box_of(hud.objective_row),
			"weather": _box_of(hud.weather_panel),
		}, locale)
		hud.free()
		session.free()


func test_solo_every_word_of_the_meters_has_its_room() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		_alone()
		_in_a_bad_way()
		await wait_process_frames(2)
		for bar: MeterBar in hud.meters.bars():
			assert_lte(Letra.width_px(bar.atr(bar.label.text)), MeterBar.WORD_PX[Letra.Size.LARGE], "%s, %s" % [bar.atr(bar.label.text), locale])
			assert_eq(bar.bar.size, MeterBar.LARGE_FILL_SIZE)
		assert_eq(hud.meters.panel_rect().size.x, 132.0, "as wide as ever")
		hud.free()
		session.free()


func test_solo_the_clock_says_every_part_of_every_day_whole() -> void:
	_alone()
	await wait_process_frames(2)
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		session.locale = locale
		for day: int in [1, 28]:
			for hour: int in 24:
				WeatherManager.sky.start_at(hour * DayClock.HOUR_S + 1.0)
				WeatherManager.sky.climate.day = day
				hud.refresh()
				var said: float = Letra.width_px(hud.clock.day_label.text) + Letra.width_px(hud.phase_label.text) + Letra.width_px(hud.clock.left_label.text)
				var room: float = hud.clock.size.x - 7.0 - 5.0 - 4.0 - 2.0
				assert_lte(said, room, "%s %s %s, %s" % [hud.clock.day_label.text, hud.phase_label.text, hud.clock.left_label.text, locale])
	await wait_process_frames(2)
	assert_eq(_clock_box().size.x, RunHud.CLOCK_SPAN[Letra.Size.LARGE].y, "and its window stays as it is")


func test_solo_the_meters_make_room_for_the_list_over_their_last_rows() -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	_alone(island)
	_in_a_bad_way()
	await wait_process_frames(2)
	var tall: float = hud.meters.panel_rect().size.y
	var place: Rect2 = CraftList.window()
	assert_true(hud.meters.panel_rect().intersects(place), "every row in large letters goes down to where the list stands")
	var bench := session.get_node(^"HutWorkbench") as Workbench
	session.body(1).global_position = bench.global_position + Vector2(0.0, 16.0)
	hud.craft_list.open(bench)
	assert_true(hud.craft_list.is_open())
	hud.meters.step(0.1)
	await wait_process_frames(2)
	assert_lt(hud.meters.panel_rect().size.y, tall)
	assert_eq(hud.meters.bar_for(DataEnums.Meter.THIRST).letters, Letra.Size.NORMAL, "small while it is open")
	assert_eq(hud.meters.bar_for(DataEnums.Meter.THIRST).bar.size, MeterBar.FILL_SIZE)
	hud.craft_list.close()
	hud.meters.step(0.1)
	await wait_process_frames(2)
	assert_eq(hud.meters.panel_rect().size.y, tall, "and large again")


func test_solo_normal_letters_put_everything_back() -> void:
	Letra.size = Letra.Size.NORMAL
	_alone()
	_in_a_bad_way()
	await wait_process_frames(3)
	var before: Array[Rect2] = [hud.meters.panel_rect(), _clock_box(), _box_of(hud.objective_row), _box_of(hud.weather_panel), _box_of(hud.clock.strip)]
	Letra.size = Letra.Size.LARGE
	hud.meters.step(0.1)
	await wait_process_frames(3)
	assert_ne(hud.meters.panel_rect(), before[0])
	Letra.size = Letra.Size.NORMAL
	hud.meters.step(0.1)
	await wait_process_frames(3)
	var after: Array[Rect2] = [hud.meters.panel_rect(), _clock_box(), _box_of(hud.objective_row), _box_of(hud.weather_panel), _box_of(hud.clock.strip)]
	assert_eq(after, before)
	assert_eq(hud.clock.strip.get_parent(), hud.clock, "the day's strip is in its row again")


func test_solo_what_a_slot_holds_is_counted_from_afar() -> void:
	var digits := HudDigits.new()
	add_child_autofree(digits)
	digits.grows = true
	digits.right_aligned = true
	digits.show_text("25")
	assert_eq(digits.glyph_rects()[0].size, HudDigits.GLYPH * 2.0)
	var small: Array[Rect2] = digits.glyph_rects(1.0)
	assert_eq(digits.glyph_rects()[1].end, small[1].end, "it grows up and to the left from its last pixel")
	digits.grows = false
	assert_eq(digits.glyph_rects()[0].size, HudDigits.GLYPH, "a slot's key stays: it is on the keyboard")


func test_a_boss_is_read_in_its_own_window() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		for id: StringName in [&"el_tigre", &"el_viejo"]:
			var data := GameState.content.get_entry(&"creatures", id) as CreatureData
			var name_px: float = Letra.width_px(data.get_display_name(locale))
			var box: Vector2 = BossPlate.size_of(data.get_display_name(locale))
			assert_lte(BossPlate.COLUMN_X + name_px + BossPlate.END_PAD, box.x)
			assert_lt(box.x, 372.0, "between the meters and the friends")
			assert_eq(box.y, BossPlate.LARGE_HEIGHT)


func test_three_friends_end_over_the_phones_buttons() -> void:
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.set_process(false)
	var list := hud.get_node(^"%Teammates") as VBoxContainer
	for i: int in LONG_NAMES.size():
		var block := TEAMMATE_SCENE.instantiate() as TeammateBlock
		list.add_child(block)
		block.show_teammate(LONG_NAMES[i], 80.0, "Desconectado", i + 1)
	await wait_process_frames(2)
	var box: Rect2 = (hud.get_node(^"%TeammatesPanel") as Control).get_global_rect()
	assert_eq(box.size.x, 114.0)
	assert_eq(box.end.x, VIEW.end.x - 4.0, "against the right edge")
	var weather: float = RunHud.WEATHER_AT[Letra.Size.LARGE].x + RunHud.LARGE_WEATHER_PX
	assert_lt(weather, box.position.x, "the weather stands beside it")
	for screen: Vector2 in [Vector2(1920.0, 1080.0), Vector2(1280.0, 720.0)]:
		var controls := TouchControls.new()
		add_child_autofree(controls)
		controls.set_process(false)
		controls.lay_out(PhoneFit.new(screen))
		controls.set_mode(TouchControls.Mode.PLAY)
		assert_false(controls.fit.has_bars(), "the picture fills it")
		for id: StringName in [&"menu", &"rest", &"map", &"chat"]:
			var button: TouchButton = controls.button(id)
			assert_gte(button.center.y - button.radius, controls.fit.over_picture() + box.end.y, "%s under the friends" % id)


# seguir-sin: "Esperando a: ..." with three long names goes past any place between the meters and the friends.
func test_a_goal_that_names_three_friends_is_read_whole() -> void:
	_alone()
	var row: ObjectiveRow = hud.objective_row
	row.show_line("Busca madera pa' la balsa")
	assert_eq(row.label.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX)
	row.show_line("En la orilla. Esperando a: %s, %s (desconectado), %s" % LONG_NAMES)
	assert_eq(row.label.get_theme_font_size(&"font_size"), HudStyle.FONT_PX, "too long for large letters")
	assert_almost_eq(row.get_rect().get_center().x, VIEW.get_center().x, 1.0)
	assert_gte(row.label.size.x, HudStyle.text_px(row.label.text, HudStyle.FONT, HudStyle.FONT_PX))
	assert_true(VIEW.encloses(row.get_rect()))
	row.show_line("Busca agua")
	assert_eq(row.label.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX, "and the next one is large again")


func test_whoever_left_the_keyboard_is_called_in_large_letters() -> void:
	_alone()
	var moon := LunaCall.new()
	moon.hud = hud
	add_child_autofree(moon)
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		for what: LunaCall.Shows in [LunaCall.Shows.CALL, LunaCall.Shows.BROUGHT] as Array[LunaCall.Shows]:
			moon._show(what)
			await wait_process_frames(2)
			assert_eq(moon.words.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX)
			assert_true(VIEW.encloses(moon.panel.get_rect()), "%s, %s" % [moon.words.text, locale])
			assert_gte(moon.panel.size.y, moon.title.size.y + moon.words.get_line_count() * Letra.row_px())
		# What the friends who wait read over their keys, with two names as long as a name may be.
		var said: String = HudText.load_default().line(&"go_on_calling", locale) % [RouteStay.said(PackedStringArray(LONG_NAMES.slice(0, 2)), locale), 30]
		gut.p("%s %d px" % [said, Letra.width_px(said)])
		assert_lt(Letra.width_px(said) + 12.0, VIEW.size.x)


func test_the_warnings_over_a_head_are_two_pixels_thick() -> void:
	Letra.size = Letra.Size.NORMAL
	assert_gte(CreatureTell.MARK_SIZE.x - 2.0, 2.0, "an exclamation mark inside its outline")
	assert_gte(CreatureTell.DOT_SIZE.x - 2.0, 2.0, "a dot inside its own")
	assert_gte(CreatureTell.DOT_GAP_PX, CreatureTell.DOT_SIZE.x + 1.0, "the dots stay apart")
	assert_gte(BleedDrops.DROP_SIZE.x, 2.0)
	assert_gte(BodyMarks.BAR_PX, 2.0, "how much of you a soldier has seen")
	assert_gte(RopePoint.BAR_SIZE.y - 2.0, 2.0, "the rope's pull inside its outline")
	assert_gte(TrollPoint.BAR_SIZE.y, 4.0)
