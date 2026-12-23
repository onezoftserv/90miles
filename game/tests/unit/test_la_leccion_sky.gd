extends GutTest
## la-leccion (npcs-dialogue "The night sky panel"): the sky Caridad's lesson shows. Polaris sits at
## the pole and is not the brightest star; every other star turns round it, 30° in two in-game hours;
## the horizon hides a star under it (the Dipper may drown); the run's faint stars keep clear of the
## pole and of the named stars; each opening puts the pole elsewhere on the panel; the guide runs
## from the Dipper's pointers or, with them under the sea, from Cassiopeia's middle star; the
## shapes never draw the Little Dipper. The panel: the highlight starts on the brightest star in view
## that is not Polaris, the arrows move it to the nearest star that way, interact points and closes,
## pause closes with nothing picked, and the sky keeps turning while it is open.

const FIELD_SEED: int = 4242
const VIEW: int = 17

var tuning: LeccionTuning = LeccionTuning.standard()


# The turn at which `id` stands straight above the pole (upper culmination).
func _turn_with_above(id: StringName) -> float:
	return fposmod(DEG_PER_HOUR * tuning.stars[id].x, 360.0)


const DEG_PER_HOUR: float = 15.0


# The angle of `at` round `pole`, counter-clockwise from the right, in degrees (0 to 360).
static func _angle(at: Vector2, pole: Vector2) -> float:
	return fposmod(rad_to_deg(atan2(-(at.y - pole.y), at.x - pole.x)), 360.0)


func test_polaris_sits_at_the_pole_and_is_not_the_brightest() -> void:
	var sky := PolarisSky.make(tuning, FIELD_SEED, VIEW)
	var polaris := sky.star(tuning.pole_star)
	assert_not_null(polaris, "Polaris is in the catalogue")
	for turn: float in [0.0, 47.0, 180.0, 300.0]:
		assert_eq(sky.place(polaris, turn), sky.pole, "Polaris at the pole at %d°" % turn)
		assert_true(sky.visible(polaris, turn), "and always above the sea")
	for id: StringName in [&"capella", &"vega", &"deneb", &"dubhe", &"alioth", &"alkaid"]:
		assert_lt(sky.star(id).mag, polaris.mag, "%s outshines Polaris" % id)
	assert_almost_eq(sky.star(&"kochab").mag, polaris.mag, 0.15, "Kochab nearly matches it")
	for id: String in tuning.bright_stars:
		assert_true(sky.has_star(StringName(id)), "%s is a named star" % id)
	for id: String in tuning.guardians:
		assert_true(sky.has_star(StringName(id)), "%s is a named star" % id)


func test_every_other_star_turns_round_polaris() -> void:
	var sky := PolarisSky.make(tuning, FIELD_SEED, VIEW)
	var two_hours: float = tuning.turn_deg_per_hour * 2.0
	assert_eq(two_hours, 30.0, "the sky turns 30° in two in-game hours")
	for each: PolarisSky.Star in sky.stars:
		if each.id == tuning.pole_star:
			continue
		var before: Vector2 = sky.place(each, 100.0)
		var after: Vector2 = sky.place(each, 100.0 + two_hours)
		assert_almost_eq(after.distance_to(sky.pole), before.distance_to(sky.pole), 0.01, "%s keeps its distance" % each.id)
		var turned: float = fposmod(_angle(after, sky.pole) - _angle(before, sky.pole), 360.0)
		assert_almost_eq(turned, 30.0, 0.01, "%s turned 30° counter-clockwise" % each.id)
	# The clock's turn: two in-game hours later the sky has turned 30°, a day adds one more degree.
	var at_nine: float = PolarisSky.turn_at(tuning, FIELD_SEED, 2, 450.0)
	assert_almost_eq(fposmod(PolarisSky.turn_at(tuning, FIELD_SEED, 2, 510.0) - at_nine, 360.0), 30.0, 0.001)
	assert_almost_eq(fposmod(PolarisSky.turn_at(tuning, FIELD_SEED, 3, 450.0) - at_nine, 360.0), 1.0, 0.001)
	assert_ne(PolarisSky.turn_at(tuning, FIELD_SEED, 2, 450.0), PolarisSky.turn_at(tuning, FIELD_SEED + 1, 2, 450.0), "the run's season sets the start")


func test_the_dipper_drowns_under_the_horizon() -> void:
	var sky := PolarisSky.make(tuning, FIELD_SEED, VIEW)
	var dubhe := sky.star(&"dubhe")
	var high: float = _turn_with_above(&"dubhe")
	var low: float = high + 180.0
	assert_true(sky.visible(dubhe, high), "Dubhe above the pole shows")
	assert_gt(sky.place(dubhe, low).y, sky.horizon_y(), "below the pole it is under the sea")
	assert_false(sky.visible(dubhe, low), "and does not show")
	assert_false(sky.in_view(low).has(dubhe), "nor is it in view")
	assert_almost_eq(sky.horizon_y() - sky.pole.y, tuning.latitude_deg * tuning.deg_px, 0.001, "the horizon 24° under the pole")
	# A star nearer the pole than the latitude never sets.
	var kochab := sky.star(&"kochab")
	for turn: float in range(0, 360, 15):
		assert_true(kochab.pole_deg < tuning.latitude_deg and sky.place(kochab, turn).y < sky.horizon_y(), "Kochab never sets (%d°)" % turn)


func test_the_faint_field_keeps_clear_of_the_pole_and_the_named_stars() -> void:
	for field_seed: int in [1, 2, 99, 123456]:
		var sky := PolarisSky.make(tuning, field_seed, VIEW)
		var faint: Array[PolarisSky.Star] = []
		var named: Array[PolarisSky.Star] = []
		for each: PolarisSky.Star in sky.stars:
			if each.faint:
				faint.append(each)
			else:
				named.append(each)
		assert_eq(named.size(), tuning.stars.size(), "every named star")
		assert_gt(faint.size(), tuning.faint_count / 2, "most faint stars find a place")
		assert_lte(faint.size(), tuning.faint_count)
		for each: PolarisSky.Star in faint:
			assert_true(String(each.id).begins_with(LeccionTuning.FAINT_PREFIX), "a faint id")
			assert_lt(int(String(each.id).trim_prefix(LeccionTuning.FAINT_PREFIX)), tuning.faint_count)
			assert_gte(each.pole_deg, tuning.faint_clear_pole_deg, "%s clear of the pole" % each.id)
			assert_lte(each.pole_deg, tuning.faint_max_deg)
			assert_between(each.mag, tuning.faint_mag.x, tuning.faint_mag.y)
			for other: PolarisSky.Star in named:
				var apart: float = PolarisSky._flat(each.ra_h, each.pole_deg).distance_to(PolarisSky._flat(other.ra_h, other.pole_deg))
				assert_gte(apart, tuning.faint_clear_star_deg, "%s clear of %s" % [each.id, other.id])
	var one := PolarisSky.make(tuning, 7, 1)
	var again := PolarisSky.make(tuning, 7, 30)
	var other_run := PolarisSky.make(tuning, 8, 1)
	assert_eq(_faint_places(one), _faint_places(again), "one run, one faint field, whatever the opening")
	assert_ne(_faint_places(one), _faint_places(other_run), "another run, another field")


func _faint_places(sky: PolarisSky) -> PackedVector2Array:
	var places := PackedVector2Array()
	for each: PolarisSky.Star in sky.stars:
		if each.faint:
			places.append(Vector2(each.ra_h, each.pole_deg))
	return places


func test_each_opening_puts_the_pole_elsewhere() -> void:
	var middle: Vector2 = tuning.sky_size * 0.5
	for view: int in range(0, 60):
		var here: Vector2 = PolarisSky.view_pole(tuning, view)
		var next: Vector2 = PolarisSky.view_pole(tuning, view + 1)
		assert_ne(here, next, "openings %d and %d differ" % [view, view + 1])
		assert_lte(absf(here.x - middle.x), tuning.view_offset_px.x + 0.5)
		assert_lte(absf(here.y - middle.y), tuning.view_offset_px.y + 0.5)
	# The pointers and Cassiopeia's middle star stay inside the panel wherever the pole sits.
	for view: int in range(0, 20):
		var sky := PolarisSky.make(tuning, FIELD_SEED, view)
		for turn: float in range(0, 360, 15):
			for id: StringName in [&"merak", &"dubhe", &"navi"]:
				var at: Vector2 = sky.place(sky.star(id), turn)
				if at.y < sky.horizon_y():
					assert_true(sky.visible(sky.star(id), turn), "%s inside the panel (view %d, %d°)" % [id, view, turn])


func test_the_guide_runs_from_the_pointers_or_from_cassiopeia() -> void:
	var sky := PolarisSky.make(tuning, FIELD_SEED, VIEW)
	var high: float = _turn_with_above(&"dubhe")
	var line: PackedVector2Array = sky.guide(high)
	assert_eq(line.size(), 2, "a guide with the Dipper up")
	assert_false(sky.guide_from_cassiopeia(high))
	var merak: Vector2 = sky.place(sky.star(&"merak"), high)
	var dubhe: Vector2 = sky.place(sky.star(&"dubhe"), high)
	assert_eq(line[0], merak, "from Merak")
	var end: Vector2 = line[1]
	assert_lt(end.distance_to(sky.pole), dubhe.distance_to(sky.pole), "on past Dubhe toward the pole")
	assert_gt(end.distance_to(sky.pole), 1.0, "stopping short of it")
	assert_lt(absf((dubhe - merak).normalized().cross((end - dubhe).normalized())), 0.01, "in line with the pointers")
	# The real pointers miss the pole by a degree or so: the line passes within about 3°.
	assert_lt(absf((end - dubhe).normalized().cross((sky.pole - dubhe).normalized())), 0.07, "aimed at the pole")
	var low: float = high + 180.0
	assert_false(sky.visible(sky.star(&"dubhe"), low))
	assert_true(sky.guide_from_cassiopeia(low), "the Dipper under the sea")
	var from_w: PackedVector2Array = sky.guide(low)
	var navi: Vector2 = sky.place(sky.star(tuning.cassiopeia_middle), low)
	assert_eq(from_w.size(), 2)
	assert_eq(from_w[0], navi, "from Cassiopeia's middle star")
	assert_almost_eq(from_w[1].distance_to(navi), navi.distance_to(sky.pole) * tuning.guide_reach, 0.01, "toward Polaris, short of it")


func test_the_shapes_are_the_dipper_and_the_w_never_the_little_dipper() -> void:
	var little: Array[String] = ["polaris", "yildun", "epsilon_umi", "zeta_umi", "eta_umi", "kochab", "pherkad"]
	assert_eq(tuning.shapes.size(), 11, "seven segments of the Dipper, four of the W")
	for shape: String in tuning.shapes:
		var ends: PackedStringArray = shape.split(":")
		assert_eq(ends.size(), 2, shape)
		for end: String in ends:
			assert_true(tuning.stars.has(StringName(end)), "%s names a star" % shape)
			assert_false(little.has(end), "%s is not the Little Dipper" % shape)
	var sky := PolarisSky.make(tuning, FIELD_SEED, VIEW)
	var high: float = _turn_with_above(&"dubhe")
	assert_gt(sky.shape_segments(high).size(), 0, "segments to draw")
	assert_lt(sky.shape_segments(high + 180.0).size(), tuning.shapes.size(), "a drowned Dipper draws less")


func test_the_highlight_moves_to_the_nearest_star_that_way() -> void:
	var sky := PolarisSky.make(tuning, FIELD_SEED, VIEW)
	var turn: float = 210.0
	var start: StringName = sky.brightest(turn)
	assert_ne(start, tuning.pole_star, "never Polaris first")
	var start_mag: float = sky.star(start).mag
	for each: PolarisSky.Star in sky.in_view(turn):
		if each.id != tuning.pole_star:
			assert_gte(each.mag, start_mag, "the brightest in view")
	for direction: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		var next: StringName = sky.nearest_toward(start, direction, turn)
		if next.is_empty():
			continue
		var from: Vector2 = sky.place(sky.star(start), turn)
		var offset: Vector2 = sky.place(sky.star(next), turn) - from
		assert_lte(absf(rad_to_deg(direction.angle_to(offset))), PolarisSky.CONE_DEG, "%s lies that way" % next)
		for each: PolarisSky.Star in sky.in_view(turn):
			var other: Vector2 = sky.place(each, turn) - from
			if each.id != start and other.length() > 0.0 and absf(rad_to_deg(direction.angle_to(other))) <= PolarisSky.CONE_DEG:
				assert_gte(other.length(), offset.length() - 0.001, "none nearer that way than %s" % next)


func _panel_on(sky: PolarisSky, mode: LeccionTuning.SkyMode, turn: float = 210.0) -> SkyPanel:
	var anchor := Node2D.new()
	add_child_autofree(anchor)
	var panel := SkyPanel.new()
	add_child_autofree(panel)
	assert_true(panel.show_sky(sky, turn, mode, anchor, 48.0, "Caridad"), "the panel opens")
	return panel


func _press(panel: SkyPanel, action: StringName) -> void:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	panel._input(press)


func test_the_panel_points_with_the_arrows_and_closes() -> void:
	var sky := PolarisSky.make(tuning, FIELD_SEED, VIEW)
	var panel := _panel_on(sky, LeccionTuning.SkyMode.GUIDED)
	var said: Array[StringName] = []
	panel.pointed.connect(func(star_id: StringName) -> void: said.append(star_id))
	assert_eq(panel.highlighted, sky.brightest(panel.turn), "it starts on the brightest star")
	var before: StringName = panel.highlighted
	var expected: StringName = sky.nearest_toward(before, Vector2.RIGHT, panel.turn)
	_press(panel, &"list_right")
	if not expected.is_empty():
		assert_eq(panel.highlighted, expected, "right moves to the nearest star on the right")
		assert_gt(sky.place(sky.star(panel.highlighted), panel.turn).x, sky.place(sky.star(before), panel.turn).x, "it lies right")
	_press(panel, &"interact")
	assert_true(said.is_empty(), "the press that opened it points at nothing")
	panel.step(0.3)
	var pointed_at: StringName = panel.highlighted
	_press(panel, &"interact")
	assert_eq(said, [pointed_at] as Array[StringName], "interact points at the highlighted star")
	assert_false(panel.is_open(), "and closes")
	var second := _panel_on(sky, LeccionTuning.SkyMode.CHARTS)
	second.pointed.connect(func(star_id: StringName) -> void: said.append(star_id))
	second.step(0.3)
	_press(second, &"pause")
	assert_false(second.is_open(), "pause closes it")
	assert_eq(said.size(), 1, "with nothing picked")


func test_the_pad_and_arrow_keys_reach_every_direction() -> void:
	assert_true(InputMap.has_action(&"list_left") and InputMap.has_action(&"list_right"))
	var left_keys: Array[int] = []
	for event: InputEvent in InputMap.action_get_events(&"list_left"):
		var key := event as InputEventKey
		assert_not_null(key, "the arrow keys only: the pad's left and right are the slot actions")
		if key != null:
			left_keys.append(key.physical_keycode)
	assert_eq(left_keys, [KEY_LEFT] as Array[int])
	var right_event := InputMap.action_get_events(&"list_right")[0] as InputEventKey
	assert_eq(right_event.physical_keycode, KEY_RIGHT)
	var sky := PolarisSky.make(tuning, FIELD_SEED, VIEW)
	var panel := _panel_on(sky, LeccionTuning.SkyMode.TEACHER)
	var start: StringName = panel.highlighted
	_press(panel, &"slot_prev")
	assert_eq(panel.highlighted, sky.nearest_toward(start, Vector2.LEFT, panel.turn) if not sky.nearest_toward(start, Vector2.LEFT, panel.turn).is_empty() else start, "the pad's left moves left")
	var here: StringName = panel.highlighted
	_press(panel, &"list_up")
	var up: StringName = sky.nearest_toward(here, Vector2.UP, panel.turn)
	assert_eq(panel.highlighted, up if not up.is_empty() else here, "up moves up")


func test_the_sky_turns_while_the_panel_is_open() -> void:
	var sky := PolarisSky.make(tuning, FIELD_SEED, VIEW)
	var panel := _panel_on(sky, LeccionTuning.SkyMode.TEACHER, 100.0)
	panel.step(2.0)
	assert_almost_eq(panel.turn, 101.0, 0.001, "half a degree a second, as the clock turns it")
	assert_true(sky.visible(sky.star(panel.highlighted), panel.turn), "the highlight stays on a star in view")


func test_the_rows_say_who_asks_and_the_keys_and_fit() -> void:
	var sky := PolarisSky.make(tuning, FIELD_SEED, VIEW)
	var words := HudText.load_default()
	var room: float = SkyPanel.WINDOW_WIDTH - 2.0 * HudHoldPanel.PADDING.x
	for locale: String in ["es", "en"]:
		for mode: LeccionTuning.SkyMode in [LeccionTuning.SkyMode.CHARTS, LeccionTuning.SkyMode.TEACHER, LeccionTuning.SkyMode.GUIDED]:
			var panel := _panel_on(sky, mode)
			panel.locale = locale
			panel.step(0.0)
			var rows: PackedStringArray = panel.row_texts()
			assert_eq(rows.size(), SkyPanel.ROWS, "three rows")
			for row: String in rows:
				assert_false(row.contains("%"), "every blank filled: %s" % row)
				assert_lte(Letra.width_px(row), room, "fits the window: %s" % row)
			if mode == LeccionTuning.SkyMode.CHARTS:
				assert_eq(rows[0], words.line(&"sky_head_charts", locale))
			else:
				assert_eq(rows[0], words.line(&"sky_head_teacher", locale) % "Caridad")
			panel.close()


func test_the_view_draws_a_sky() -> void:
	var sky := PolarisSky.make(tuning, FIELD_SEED, VIEW)
	var panel := _panel_on(sky, LeccionTuning.SkyMode.GUIDED, _turn_with_above(&"dubhe"))
	await wait_process_frames(2)
	assert_eq(panel.view.sky, sky, "the view holds the sky")
	assert_true(panel.view.shapes and panel.view.guided, "her first ask draws the shapes and the guide")
	assert_eq(panel.view.size, tuning.sky_size)
	var window: Rect2 = panel.panel_rect()
	assert_true(window.encloses(Rect2(window.position + SkyPanel.SKY_AT, tuning.sky_size)), "the sky inside the window")


# lo-chiquito: with exactly 1 player, offline: at both sizes of letters the rows stand whole under the sky, in
# a window no taller than they need, over the strip.
func test_the_window_is_as_tall_as_the_sky_and_its_rows() -> void:
	var sky := PolarisSky.make(tuning, FIELD_SEED, VIEW)
	var words := HudText.load_default()
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		for locale: String in ["es", "en"]:
			for mode: LeccionTuning.SkyMode in [LeccionTuning.SkyMode.CHARTS, LeccionTuning.SkyMode.TEACHER, LeccionTuning.SkyMode.GUIDED]:
				var panel := _panel_on(sky, mode)
				panel.locale = locale
				panel.step(0.0)
				var window: Rect2 = panel.panel_rect()
				var last: Label = panel._rows[SkyPanel.ROWS - 1]
				assert_gte(panel._rows[0].position.y, window.position.y + SkyPanel.SKY_AT.y + tuning.sky_size.y, "under the sky")
				assert_between(window.end.y - last.position.y - Letra.list_row_px(), HudHoldPanel.PADDING.y, HudHoldPanel.PADDING.y + Letra.tail_px(), "no empty strip under the keys")
				assert_lt(window.end.y, 290.0, "over the strip and its rows")
				for row: String in panel.row_texts():
					assert_lte(Letra.width_px(row), SkyPanel.WINDOW_WIDTH - 2.0 * HudHoldPanel.PADDING.x, "%s fits" % row)
				assert_true(panel.row_texts()[2].contains("[%s]" % words.line(&"sky_arrows_keyboard", locale)), "the arrows are a key like the others")
				panel.close()
	Letra.size = Letra.Size.NORMAL


func test_the_night_turns_with_its_stars() -> void:
	var sky := PolarisSky.make(tuning, FIELD_SEED, VIEW)
	var panel := _panel_on(sky, LeccionTuning.SkyMode.CHARTS, 100.0)
	await wait_process_frames(2)
	var paint := panel.view.night.material as ShaderMaterial
	assert_eq(panel.view.night.size, tuning.sky_size, "it fills the window's sky")
	assert_eq(paint.get_shader_parameter(&"pole"), sky.pole, "round the same pole")
	assert_eq(paint.get_shader_parameter(&"horizon"), floorf(sky.horizon_y()), "down to the same sea")
	var before: float = paint.get_shader_parameter(&"turn")
	panel.step(4.0)
	await wait_process_frames(2)
	assert_almost_eq(float(paint.get_shader_parameter(&"turn")) - before, 2.0, SkyView.NIGHT_STEP_DEG, "and turns as they do")
