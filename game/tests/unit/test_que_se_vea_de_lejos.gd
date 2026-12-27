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


## A boss's window, for whoever asks where it is.
class FakeBoss extends Node:
	var place: Rect2 = Rect2()

	func drawn_rect() -> Rect2:
		return place


## A crossing's HUD, for whoever asks where its danger's flag hangs.
class FakeSea extends Node:
	var flag: Rect2 = Rect2()

	func shown_to_viewer() -> bool:
		return true

	func flag_rect() -> Rect2:
		return flag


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
		block.show_teammate(LONG_NAMES[i], 80.0, TeammateBlock.DROPPED_WORD, i + 1)
	await wait_process_frames(2)
	var box: Rect2 = (hud.get_node(^"%TeammatesPanel") as Control).get_global_rect()
	assert_eq(box.size.x, 114.0)
	assert_eq(box.end.x, VIEW.end.x - 4.0, "against the right edge")
	for words: String in _weathers():
		hud.weather_label.text = words
		hud.weather_panel.visible = true
		hud._dress_weather()
		await wait_process_frames(1)
		assert_lt(hud.weather_panel.get_global_rect().end.x, box.position.x, "%s stands beside it, window and all" % words)
		assert_lte(hud.weather_label.get_line_count(), 2, words)
		for word: String in words.split(" "):
			assert_lte(Letra.width_px(word), RunHud.LARGE_WEATHER_PX, "%s is not broken" % word)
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


# segunda-lectura: the friends' window says each name and each word whole: 14 letters of a name of 16 were seen.
func test_a_friends_name_and_what_is_said_of_them_are_whole() -> void:
	var block := TEAMMATE_SCENE.instantiate() as TeammateBlock
	add_child_autofree(block)
	var said: Array[String] = ["Murió", "Cayó", "%s 54 s" % Habla.t(TeammateBlock.TAKEN_WORD)]
	said.append_array([TeammateBlock.DROPPED_WORD, TeammateBlock.AWAY_WORD, TeammateBlock.SILENT_WORD, TeammateBlock.RESTING_WORD, TeammateBlock.IDLE_WORD, TeammateBlock.AT_SEA_WORD, TeammateBlock.ACROSS_WORD])
	for language: String in ["es", "en"]:
		Habla.set_locale(language)
		for shown_name: String in LONG_NAMES + (["Yusnavy", "M".repeat(12)] as Array[String]):
			for word: String in said:
				block.show_teammate(shown_name, 80.0, word, 1)
				await wait_process_frames(1)
				_assert_whole(block.name_label)
				_assert_whole(block.state_label)
				assert_eq(block.get_combined_minimum_size().x, TeammateBlock.WIDE_PX[Letra.Size.LARGE], "the window is as wide as ever")
		for id: StringName in (GameState.content.get_entry(&"recipes", &"raft") as RecipeData).inputs:
			block.show_teammate("Yusnavy", 80.0, "", 1, (GameState.content.get_entry(&"items", id) as ItemData).count_name(language))
			_assert_whole(block.state_label)
	assert_eq(block.name_label.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX, "a short one is large")
	block.show_teammate("Dayana Caridad R", 80.0, "", 1)
	assert_eq(block.name_label.get_theme_font_size(&"font_size"), HudStyle.FONT_PX)
	block.show_teammate("Papo", 80.0, "", 1)
	assert_eq(block.name_label.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX, "and large again after it")


func _assert_whole(label: Label) -> void:
	var words: String = label.atr(label.text)
	assert_lte(HudStyle.text_px(words, label.get_theme_font(&"font"), label.get_theme_font_size(&"font_size")), label.custom_minimum_size.x, "%s is whole" % words)


# What the window says of the weather, in both languages.
func _weathers() -> PackedStringArray:
	var all: PackedStringArray = ["Ciclón 2:00", "Hurricane 2:00", "Marea 2:30", "Tide 2:30", "Sube la marea 2:30", "Tide rising 2:30", "Se fue el banco", "Sandbar gone"]
	var norte := load("res://resources/norte_tuning.tres") as NorteTuning
	all.append_array(norte.hints_es)
	all.append_array(norte.hints_en)
	# segunda-lectura: a flood's last word, the sandbar's and the buoy's; its other words are said to nobody with friends
	# (FloodWatch.hint).
	for hints: PackedStringArray in _flood_hints():
		if not hints.is_empty():
			all.append(hints[-1])
	for id: StringName in GameState.content.list_ids(&"weather"):
		for locale: String in ["es", "en"]:
			var named: String = RunHud.weather_name(id, locale)
			all.append(named if not named.is_empty() else RunHud.wind_name(id, locale))
	return PackedStringArray(Array(all).filter(func(said: String) -> bool: return not said.is_empty()))


# What a flood says of itself, on every island that has words of its own for it.
func _flood_hints() -> Array[PackedStringArray]:
	var tides := TideTuning.standard()
	var all: Array[PackedStringArray] = [tides.flood_hints_es, tides.flood_hints_en]
	for file: String in DirAccess.get_files_at("res://resources/chains"):
		for variant: ChainVariantData in (load("res://resources/chains/%s" % file.trim_suffix(".remap")) as ChainData).variants:
			all.append_array([variant.flood_hints_es, variant.flood_hints_en])
	return all


# segunda-lectura: alone, the longest of them and its count still take two rows, clear of a sign's card under the strip.
func test_solo_no_weather_takes_three_rows() -> void:
	_alone()
	hud.set_process(false)
	hud.weather_panel.visible = true
	assert_false(hud.teammates_panel.visible, "nobody in the friends' window")
	var said: PackedStringArray = _weathers()
	for hints: PackedStringArray in _flood_hints():
		for hint: String in hints:
			said.append("%s 2:30" % hint)
	assert_true(said.has("Swell over the rim 2:30") and said.has("Marejada en la orilla 2:30"))
	for words: String in said:
		hud.weather_label.text = words
		hud._dress_weather()
		await wait_process_frames(1)
		assert_lte(hud.weather_label.get_line_count(), 2, words)
		var box: Rect2 = hud.weather_panel.get_global_rect()
		assert_lte(box.end.y, 37.0, "%s: its window is no taller than its rows" % words)
		assert_true(VIEW.encloses(hud.weather_panel.get_global_rect()), words)


# segunda-lectura: a goal that names three friends, beside a weather of two rows: it is whole and stands where it does
# with no weather, and the weather is read in one row of small letters.
func test_a_long_goal_and_a_long_weather_are_both_read() -> void:
	_alone()
	hud.set_process(false)
	var row: ObjectiveRow = hud.objective_row
	hud.weather_panel.visible = true
	hud.weather_label.text = "Sube la marea 2:30"
	row.show_line("Busca agua")
	hud._dress_weather()
	await wait_process_frames(1)
	assert_eq(hud.weather_label.get_line_count(), 2)
	row.show_line("En la orilla. Esperando a: %s, %s (desconectado), %s" % LONG_NAMES)
	hud._dress_weather()
	await wait_process_frames(1)
	assert_eq(hud.weather_label.get_line_count(), 1, "the weather gives way")
	assert_eq(hud.weather_label.get_theme_font_size(&"font_size"), HudStyle.FONT_PX)
	assert_false(row.get_rect().intersects(hud.weather_panel.get_rect()))
	assert_false(row.get_rect().intersects(_clock_box()))
	_assert_between_the_windows(row)
	row.show_line("Busca agua")
	hud._dress_weather()
	await wait_process_frames(1)
	assert_eq(hud.weather_label.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX, "large again after it")


# A goal's row, clear of the meters and of where the friends' window stands, and its words whole.
func _assert_between_the_windows(row: ObjectiveRow) -> void:
	assert_gte(row.get_rect().position.x, hud.meters.panel_rect().end.x, "clear of the meters")
	assert_lte(row.get_rect().end.x, VIEW.end.x - 118.0, "and of the friends")
	assert_lte(row.label.get_line_count(), 2)
	assert_eq(row.label.get_visible_line_count(), row.label.get_line_count(), "every row of it is drawn")


# segunda-lectura: whatever names three friends have, connected or not, their goal is on nobody's window, in either size
# of letters, and a note stands under it.
func test_a_goal_that_names_friends_who_lost_their_connection_takes_two_rows() -> void:
	_alone()
	hud.set_process(false)
	var row: ObjectiveRow = hud.objective_row
	for letters: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = letters
		hud._dress()
		row.show_line("Busca agua")
		var usual: float = ObjectiveRow.drop_px()
		for line: String in [
				"En la orilla. Esperando a: %s, %s (desconectado), %s" % LONG_NAMES,
				"En la orilla. Esperando a: %s (desconectada), %s (desconectado), %s (desconectado)" % LONG_NAMES,
				"On the shore. Waiting for: %s (disconnected), %s (disconnected), %s" % LONG_NAMES]:
			row.show_line(line)
			await wait_process_frames(1)
			_assert_between_the_windows(row)
			assert_eq(row.label.get_line_count(), 2, line)
			hud.note_label.show_text("Sube la marea.")
			assert_gte(hud.note_label.get_rect().position.y, row.get_rect().end.y, "a note stands under it")
		row.show_line("En la orilla. Esperando a: %s, %s, %s" % LONG_NAMES)
		await wait_process_frames(1)
		_assert_between_the_windows(row)
		assert_eq(row.label.get_line_count(), 1, "with all three here one row holds them")
		assert_eq(ObjectiveRow.drop_px(), usual)


# segunda-lectura: a note that is up as the goal breaks, or is whole again, goes with it; and it counts every row, three
# where three friends with long names have all lost their connection.
func test_a_note_that_is_up_goes_down_with_the_goals_rows_and_back() -> void:
	_alone()
	hud.set_process(false)
	hud.note_label.set_process(false)
	var row: ObjectiveRow = hud.objective_row
	for letters: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = letters
		hud._dress()
		row.show_line("Busca agua")
		hud.note_label.show_text("Sube la marea.")
		var was: Vector2 = hud.note_label.position
		for gone: Array in [
				[2, "En la orilla. Esperando a: %s, %s (desconectado), %s" % LONG_NAMES],
				[3, "En la orilla. Esperando a: ElGuajiroDeYagua (desconectado), LaNegraTomasaCUB (desconectado), CamagueyanoXXL99 (desconectado)"]]:
			row.show_line(gone[1] as String)
			await wait_process_frames(1)
			hud.note_label.step(0.016)
			assert_eq(row.label.get_line_count(), gone[0] as int, gone[1] as String)
			assert_gte(hud.note_label.get_rect().position.y, row.get_rect().end.y, "under every row of it")
			assert_eq(hud.note_label.position.x, was.x)
		row.show_line("Busca agua")
		hud.note_label.step(0.016)
		assert_eq(hud.note_label.position, was, "and back up")


# segunda-lectura: every goal that ends before a weather in two rows is clear of the meters: its edges, its mark and the
# gap to it count too.
func test_solo_no_goal_before_a_weather_reaches_the_meters() -> void:
	_alone()
	hud.set_process(false)
	var row: ObjectiveRow = hud.objective_row
	hud.weather_panel.visible = true
	hud.weather_label.text = "Sube la marea 2:30"
	for letters: int in range(10, 60):
		row.show_line("En la orilla. Esperando a que se seque la madera y venga el sol".left(letters).strip_edges())
		hud._dress_weather()
		assert_gte(row.get_rect().position.x, hud.meters.panel_rect().end.x, row.label.text)
		if hud.weather_label.autowrap_mode != TextServer.AUTOWRAP_OFF:
			assert_lte(row.get_rect().end.x, hud.weather_panel.position.x - RunHud.CLEAR_PX + 1.0, row.label.text)


# segunda-lectura: the friends' window comes and goes with the weather up, and the goal's line changes: the weather is
# laid out again without a word of it changing.
func test_the_weather_is_laid_out_again_for_what_is_beside_it() -> void:
	_alone()
	hud.set_process(false)
	WeatherManager.sky.start_at(200.0)
	WeatherManager.sky.weather.start_weather(&"squall")
	hud.refresh_weather()
	var laid: Array = hud._weather_for.duplicate()
	assert_eq(laid[0], hud.weather_label.text)
	hud.teammates_panel.visible = true
	hud.refresh_weather()
	assert_ne(hud._weather_for, laid, "with friends in their window")
	laid = hud._weather_for.duplicate()
	hud.objective_row.show_line("En la orilla. Esperando a: %s, %s (desconectado), %s" % LONG_NAMES)
	hud.refresh_weather()
	assert_ne(hud._weather_for, laid, "with another goal")


func test_solo_a_long_goal_ends_before_a_weather_in_two_rows() -> void:
	_alone()
	hud.set_process(false)
	var row: ObjectiveRow = hud.objective_row
	row.show_line("En el suelo y sin na' que tomar · 72 s")
	var usual: Rect2 = row.get_global_rect()
	assert_gt(usual.end.x, RunHud.WEATHER_AT[Letra.Size.LARGE].x, "as wide as it takes")
	hud.weather_panel.visible = true
	hud.weather_label.text = "Sube la marea 2:30"
	hud._dress_weather()
	await wait_process_frames(1)
	assert_lt(row.get_global_rect().end.x, hud.weather_panel.get_global_rect().position.x)
	assert_gt(row.get_global_rect().position.x, hud.meters.panel_rect().end.x, "and clear of the meters")
	assert_eq(row.label.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX, "in large letters still")
	row.show_line("En la orilla. Esperando a: Dayana Caridad R y Papo")
	assert_lt(row.get_global_rect().end.x, hud.weather_panel.get_global_rect().position.x)
	assert_eq(row.label.get_theme_font_size(&"font_size"), HudStyle.FONT_PX, "one with no room there is read in the small ones")
	row.show_line("En el suelo y sin na' que tomar · 72 s")
	hud.weather_label.text = "Neblina"
	hud._dress_weather()
	assert_eq(row.get_global_rect(), usual, "one row of weather is in nobody's way")


# The word beside a row waits whole while something is written over its place, as it does for a note.
func test_solo_no_word_beside_a_row_is_cut_by_what_is_written() -> void:
	_alone()
	hud.set_process(false)
	hud.meters.set_process(false)
	_in_a_bad_way()
	await wait_process_frames(2)
	var tags: WhyTags = hud.meters.why_tags()
	tags.say(DataEnums.Meter.HEAT, "al sol", HudStyle.ORANGE)
	tags.say(DataEnums.Meter.ENERGY, "cogiendo aire", HudStyle.CREAM)
	hud.meters._place_why(0.0)
	assert_eq(tags.word_of(DataEnums.Meter.HEAT), "al sol")
	assert_eq(tags.word_of(DataEnums.Meter.ENERGY), "cogiendo aire")
	# The crossing's line, as wide as "¡Aleta por la izquierda! ..." (CrossingHud.line_rect).
	var line := Panel.new()
	line.position = Vector2(141.0, 87.0)
	line.size = Vector2(358.0, 16.0)
	line.add_to_group(RunHud.OUTSIDE_PANEL_GROUP)
	session.add_child(line)
	hud.meters._place_why(0.0)
	assert_true(tags.is_waiting(DataEnums.Meter.HEAT))
	assert_eq(tags.word_of(DataEnums.Meter.ENERGY), "cogiendo aire", "over the line")
	line.visible = false
	hud.meters._place_why(0.0)
	assert_eq(tags.word_of(DataEnums.Meter.HEAT), "al sol")
	# segunda-lectura: the flag that a danger hangs at its line's end, outside the line's own window ("¡Piedra al frente!
	# ¡Vete pa' la izquierda y rema!").
	var sea := FakeSea.new()
	sea.flag = Rect2(147.0, 87.0, 27.0, 16.0)
	sea.add_to_group(RunHud.CROSSING_HUD_GROUP)
	session.add_child(sea)
	hud.meters._place_why(0.0)
	assert_true(tags.is_waiting(DataEnums.Meter.HEAT), "under the flag")
	sea.flag = Rect2()
	hud.meters._place_why(0.0)
	assert_eq(tags.word_of(DataEnums.Meter.HEAT), "al sol")
	sea.free()
	var boss := FakeBoss.new()
	boss.place = BossBar.rect_of(VIEW.size.x, (GameState.content.get_entry(&"creatures", &"el_viejo") as CreatureData).get_display_name("es"), BossBar.TOP_PX + ObjectiveRow.drop_px())
	boss.place = boss.place.merge(Rect2(168.0, boss.place.position.y, 304.0, 45.0))
	boss.add_to_group(BossBar.GROUP)
	session.add_child(boss)
	hud.meters._place_why(0.0)
	assert_eq(tags.word_of(DataEnums.Meter.HEAT), "", "under the boss's window too")
	assert_true(tags.is_waiting(DataEnums.Meter.ENERGY))
	boss.place = Rect2()
	hud.meters._place_why(0.0)
	assert_eq(tags.word_of(DataEnums.Meter.HEAT), "al sol")
	assert_eq(tags.word_of(DataEnums.Meter.ENERGY), "cogiendo aire")


func test_solo_the_almendron_says_all_of_its_wood() -> void:
	var chip := RaftChip.new()
	chip.theme_type_variation = &"HudPanel"
	add_child_autofree(chip)
	for wood: float in [160.0, 99.0]:
		chip.show_readout(RaftReadout.of_vessel("Almendrón %d/160" % int(wood), wood, 160.0, [] as Array[StringName], false), self, Vector2(4.0, 120.0), 132.0)
		await wait_process_frames(1)
		var label := chip.find_child("Words", true, false) as Label
		assert_lte(HudStyle.text_px(label.text, label.get_theme_font(&"font"), label.get_theme_font_size(&"font_size")), label.size.x, "%s is whole" % label.text)


func test_solo_a_sign_is_read_under_the_days_strip() -> void:
	_alone()
	await wait_process_frames(2)
	assert_gte(SignNote.top(), _clock_box().end.y)
	Letra.size = Letra.Size.NORMAL
	assert_eq(SignNote.top(), SignNote.POSITION.y)


func test_a_crabs_name_follows_the_size_of_the_letters() -> void:
	Letra.size = Letra.Size.NORMAL
	var crab := CangrejoLook.make(CangrejoTuning.standard(), "Papo", Vector2(200.0, 200.0))
	add_child_autofree(crab)
	crab.set_process(false)
	crab.step(0.1)
	var small: Rect2 = Rect2(crab._name.position, crab._name.size)
	Letra.size = Letra.Size.LARGE
	crab.step(0.1)
	assert_eq(crab._name.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX)
	assert_gt(crab._name.size.x, small.size.x)
	assert_almost_eq(crab._name.position.x + crab._name.size.x / 2.0, 0.0, 1.0, "over the crab")
	Letra.size = Letra.Size.NORMAL
	crab.step(0.1)
	assert_eq(Rect2(crab._name.position, crab._name.size), small)


# seguir-sin: "Esperando a: ..." with three long names goes past any place between the meters and the friends.
func test_a_goal_that_names_three_friends_is_read_whole() -> void:
	_alone()
	var row: ObjectiveRow = hud.objective_row
	row.show_line("Busca madera pa' la balsa")
	assert_eq(row.label.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX)
	row.show_line("En la orilla. Esperando a: %s, %s (desconectado), %s" % LONG_NAMES)
	assert_eq(row.label.get_theme_font_size(&"font_size"), HudStyle.FONT_PX, "too long for large letters")
	assert_almost_eq(row.get_rect().get_center().x, VIEW.get_center().x, 1.0)
	# 2026-12-27, segunda-lectura: in two rows, where it lay on the meters and on the friends.
	assert_eq(row.label.get_visible_line_count(), row.label.get_line_count())
	assert_eq(row.label.get_line_count(), 2)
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
	assert_gte(CreatureTell.STROKE_PX, 2.0, "the strokes of one that rustles, a dog's bark, a crab's claws")
	assert_gte(CreatureTell.STROKE_LINE_PX, CreatureTell.STROKE_PX + 2.0, "inside theirs")
	assert_gte(CreatureTell.DOT_SIZE.x - 2.0, 2.0, "a dot inside its own")
	assert_gte(CreatureTell.DOT_GAP_PX, CreatureTell.DOT_SIZE.x + 1.0, "the dots stay apart")
	assert_gte(BleedDrops.DROP_SIZE.x, 2.0)
	assert_gte(BodyMarks.BAR_PX, 2.0, "how much of you a soldier has seen")
	assert_gte(RopePoint.BAR_SIZE.y - 2.0, 2.0, "the rope's pull inside its outline")
	assert_gte(TrollPoint.BAR_SIZE.y, 4.0)
