extends GutTest
## con-nombre-y-apellido: a hurt teammate's name and health over their head can be read on sand, in the rain and
## at night (art-pass "Head anchor", ui-shell "HUD layout"), and the wait before a run has the raft on it. One
## player offline has no tag over anybody and the same wait.

const TAG_SCENE: PackedScene = preload("res://scenes/ui/name_tag.tscn")


func _tag(health: float) -> NameTag:
	var body := Node2D.new()
	add_child_autofree(body)
	var meters := SurvivalMeters.new()
	body.add_child(meters)
	meters.set_physics_process(false)
	meters.health = health
	var tag := TAG_SCENE.instantiate() as NameTag
	tag.player_name = "Ñico de la Loma1"
	tag.meters = meters
	body.add_child(tag)
	return tag


func _fill(tag: NameTag) -> ColorRect:
	return tag.strip.get_node(^"Fill") as ColorRect


func test_the_strip_turns_where_the_salud_row_does() -> void:
	assert_eq(NameTag.color_at(99.0), HudStyle.GREEN)
	assert_eq(NameTag.color_at(MeterBar.WARN_LOW), HudStyle.ORANGE)
	assert_eq(NameTag.color_at(MeterBar.CRITICAL_LOW), HudStyle.ALERT)


func test_a_sliver_of_health_is_a_pixel_and_none_is_none() -> void:
	var fill: ColorRect = _fill(_tag(1.0))
	assert_eq(fill.size, Vector2(1.0, 2.0))
	assert_eq(fill.color, HudStyle.ALERT)
	assert_eq(_fill(_tag(0.0)).size.x, 0.0)
	assert_eq(_fill(_tag(50.0)).size.x, NameTag.STRIP_WIDTH / 2.0)


func test_the_name_has_its_dark_line_and_its_own_light() -> void:
	var tag := _tag(40.0)
	assert_eq(tag.label.get_theme_constant(&"outline_size"), 2)
	assert_eq(tag.label.get_theme_color(&"font_outline_color"), HudStyle.OUTLINE)


# The night is a dark sheet over the world, on a layer of its own: a light of its own did not save the name from it.
func test_the_night_does_not_lie_on_the_name() -> void:
	var tag := _tag(40.0)
	assert_gt(tag.over.layer, NightDarkness.LAYER, "over the dark")
	assert_lt(tag.over.layer, CrossingHud.LAYER, "under the HUD")
	assert_true(tag.over.follow_viewport_enabled, "it goes with the world")
	var body := tag.get_parent() as Node2D
	body.position = Vector2(120.0, 48.0)
	tag.refresh()
	assert_eq(tag.over.offset, tag.global_position, "over the friend's head wherever they go")
	assert_true(tag.over.visible)
	body.hide()
	tag.refresh()
	assert_false(tag.over.visible, "and gone with them")
	body.show()
	tag.meters.health = SurvivalMeters.MAX_VALUE
	tag.refresh()
	assert_false(tag.over.visible, "nothing over a healthy friend")


func test_the_name_stands_clear_of_the_strip_and_the_strip_of_the_hair() -> void:
	var tag := _tag(40.0)
	var strip: ColorRect = tag.strip
	assert_eq(tag.label.position.y, NameTag.LABEL_TOP_PX, "where the prompt measures from")
	assert_lte(tag.label.get_rect().end.y, strip.position.y + 0.5)
	assert_eq(strip.get_rect().end.y, NameTag.ANCHOR_GAP_PX, "the strip ends on the head's anchor")
	assert_lte(HudStyle.text_px(tag.label.text), tag.label.size.x, "the longest name fits")


# Three hurt friends round a fire read "DayÑico de la LomPapo".
func test_friends_side_by_side_have_their_names_one_over_another() -> void:
	var tags: Array[NameTag] = [_tag(40.0), _tag(60.0), _tag(12.0)]
	for i: int in tags.size():
		(tags[i].get_parent() as Node2D).position = Vector2(200.0 + 24.0 * i, 100.0 + 4.0 * i)
	for tag: NameTag in tags:
		tag.refresh()
	assert_lt(tags[2].raised_px(), HudStyle.ROW_PX, "whoever stands in front keeps their place, but for a strip that would lie on their name")
	assert_lt(tags[2].raised_px(), tags[1].raised_px())
	assert_lt(tags[1].raised_px(), tags[0].raised_px())
	for i: int in tags.size():
		for tag: NameTag in tags:
			assert_false(tags[i].name_rect(tags[i].raised_px()).intersects(tag.strip_rect()), "como-lo-traes: no strip on a name")
		assert_eq(tags[i].strip.position.y, tags[2].strip.position.y, "every strip stays on its own head")
		for j: int in i:
			assert_false(tags[i].name_rect(tags[i].raised_px()).intersects(tags[j].name_rect(tags[j].raised_px())), "%d on %d" % [i, j])
	(tags[0].get_parent() as Node2D).position.x = 20.0
	(tags[1].get_parent() as Node2D).hide()
	for tag: NameTag in tags:
		tag.refresh()
	assert_eq([tags[0].raised_px(), tags[2].raised_px()], [0.0, 0.0], "alone, each over their own head")


# At the sea's north edge and in an island's top rows a raised name still touched, by a rounding, the one it had been
# set on: it was raised to the same place for ever, and the game stood still.
func test_no_two_places_keep_the_names_climbing() -> void:
	var tags: Array[NameTag] = [_tag(40.0), _tag(60.0)]
	var dice := RandomNumberGenerator.new()
	dice.seed = 90
	for top: float in [-4096.0, 0.0, -512.0]:
		for i: int in 400:
			var y: float = top + dice.randf_range(4.0, 44.0)
			(tags[0].get_parent() as Node2D).position = Vector2(200.0 + dice.randf(), y)
			(tags[1].get_parent() as Node2D).position = Vector2(210.0 + dice.randf(), y + dice.randf_range(0.0, 10.0))
			for tag: NameTag in tags:
				tag.refresh()
			var gap: float = tags[0].name_rect(tags[0].raised_px()).end.y - tags[1].name_rect(tags[1].raised_px()).position.y
			if gap > 0.01:
				fail_test("%f on %f" % [tags[0].global_position.y, tags[1].global_position.y])
	assert_gt(tags[0].raised_px(), 0.0, "it got here, and the one behind stands higher")


# "Space" stood in the middle of the Spanish, and the controls card called the same key "Espacio".
func test_a_named_key_has_one_name_in_the_whole_game() -> void:
	for physical: Key in InputLabels.NAMED_KEYS:
		assert_eq(InputLabels.key_label(physical), InputLabels.NAMED_KEYS[physical])
		assert_eq(ControlsCard.key_word(physical), InputLabels.key_label(physical))
	assert_eq(InputLabels.label_for(&"attack", InputLabels.Device.KEYBOARD), "Espacio")
	Habla.set_locale("en")
	assert_eq(InputLabels.label_for(&"attack", InputLabels.Device.KEYBOARD), "Space")
	assert_eq(InputLabels.key_label(KEY_SHIFT), "Shift")
	Habla.set_locale("es")


func test_the_raft_rides_over_the_line_while_a_run_is_made() -> void:
	var wait := LoadWait.new()
	add_child_autofree(wait)
	var busy: Array[bool] = [true]
	wait.cover(func() -> bool: return busy[0])
	var raft: LoadWait.WaitRaft = wait._raft
	assert_true(raft.is_visible_in_tree())
	wait._dots_s = LoadWait.DOT_S * 1.5
	wait._process(0.0)
	assert_eq(raft.beat, 1, "it moves with the dots")
	assert_eq(raft.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	busy[0] = false
	await wait_seconds(1.0)
	assert_false(wait.visible)


# The three hands had their keys as bare letters in the middle of the words, on the notice's own row, while the
# line under them still said that the same key gives the coconut away.
func test_a_dare_s_keys_are_drawn_as_keys_and_nothing_else_claims_them() -> void:
	var text := HudText.load_default()
	for locale: String in ["es", "en"]:
		assert_string_starts_with(text.line(&"suertes_dare", locale) % ["G", "Tita"], "[G] ")
		assert_string_contains(text.line(&"suertes_dared", locale) % ["Tita", "G"], "[G] ")
		assert_eq((text.line(&"suertes_hands", locale) % ["E", "F", "G"]).count("["), 3)
