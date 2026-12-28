extends GutTest
## las-letras-en-su-sitio with exactly 1 player, offline: a meter's row comes for a reason and stays; the lines of a
## sleeper come and go with the dark; what changed is written once, in one place; a bubble keeps its side and its rows,
## waits while something hunts, and lets the hunter be seen; the prompt does not hop; a ring stops with its thing; the
## bars and the calls step out of the way.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const M := DataEnums.Meter
const FRAME: float = 1.0 / 60.0
const TILE: float = 16.0
const LINE: String = "Dos bancos y un canal por el medio... Aquí alguien se va a mojar."

var session: CoopSession
var hud: RunHud
var me: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	if is_instance_valid(hud):
		hud.free()
	hud = null
	Letra.size = Letra.Size.NORMAL
	# The sky is the whole suite's.
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.set_norte(0)
	WeatherManager.stop()
	NetManager.leave()


func _start() -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	session.spawn_points = [Vector2(320.0, 180.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	_watch(session)


func _watch(run: CoopSession) -> void:
	session = run
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	hud.prompt.set_physics_process(false)
	hud.floats.set_process(false)


func _dog(tiles: Vector2, state: PackHunt.State) -> Creature:
	var dog: Creature = session.spawn_creature(GameState.content.get_entry(&"creatures", &"perro_jibaro") as CreatureData, session.to_local(me.global_position + tiles * TILE))
	dog.set_physics_process(false)
	dog.state_id = state
	return dog


func _bubble() -> SpeechBubble:
	return me.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble


# --- the meters --------------------------------------------------------------------------------------

func test_a_small_loss_of_animo_from_the_top_opens_no_row() -> void:
	var meters_hud := (load("res://scenes/ui/meters_hud.tscn") as PackedScene).instantiate() as MetersHud
	add_child_autofree(meters_hud)
	meters_hud.set_process(false)
	var meters := SurvivalMeters.new()
	add_child_autofree(meters)
	meters_hud.bind(meters)
	var row: MeterBar = meters_hud.bar_for(M.MORALE)
	for _step: int in 60:
		meters.morale -= 0.08
		meters_hud.step(FRAME)
	assert_between(meters.morale, MetersHud.MORALE_FULL, 96.0)
	assert_false(row.visible, "five points from the top are no news")
	for _step: int in 60:
		meters.morale -= 0.08
		meters_hud.step(FRAME)
	assert_true(row.visible, "under 95 and falling it comes")
	meters.morale = 100.0
	for _step: int in roundi((MetersHud.ROW_STAY_S - 1.5) / FRAME):
		meters_hud.step(FRAME)
	assert_true(row.visible, "and it is there to be read, whatever the meter does next")
	for _step: int in roundi((MetersHud.MORALE_LINGER_S + 4.0) / FRAME):
		meters_hud.step(FRAME)
	assert_false(row.visible, "for its time, and the last seconds after it came to rest")


func test_two_friends_one_down_opens_the_row_from_the_top() -> void:
	_start()
	session.climate = ClimateState.new()
	session.climate.phase = DataEnums.DayPhase.DAY
	session._add_player(2)
	var friend: PlayerBody = session.body(2)
	friend.player_input.enabled = false
	friend.set_physics_process(false)
	friend.meters.solo = false
	friend.meters.add(M.HEALTH, -friend.meters.health)
	assert_true(friend.meters.downed)
	friend.global_position = me.global_position + Vector2(7.0 * TILE, 0.0)
	me.set_physics_process(false)
	hud.meters.set_process(false)
	for _step: int in 60:
		me._tick_meters(0.1)
		hud.meters.step(0.1)
	assert_gt(me.meters.morale, MetersHud.MORALE_FULL)
	assert_eq(hud.meters.why_key(M.MORALE), MeterWhy.FALLEN)
	assert_true(hud.meters.bar_for(M.MORALE).visible, "that is no small loss")


# --- going to sleep ----------------------------------------------------------------------------------

func test_the_sleepers_lines_come_and_go_with_the_dark() -> void:
	var holder := Node.new()
	add_child_autofree(holder)
	var fade := FADE_SCENE.instantiate() as ScreenFade
	holder.add_child(fade)
	fade.set_process(false)
	var overlay := RestOverlay.new()
	holder.add_child(overlay)
	overlay.set_process(false)
	fade.fade_out(Color.BLACK, 0.6)
	overlay.show_resting("Durmiendo…", "", "Despertar")
	var title := overlay._title as Label
	var seen: Array[float] = []
	for _step: int in 40:
		fade.advance(FRAME)
		overlay._process(FRAME)
		assert_almost_eq(title.modulate.a, fade.drawn_alpha(), 0.001, "as strong as the dark behind them")
		if seen.is_empty() or seen[seen.size() - 1] != title.modulate.a:
			seen.append(title.modulate.a)
	assert_almost_eq(title.modulate.a, 1.0, 0.001, "whole once it is dark")
	assert_between(seen.size(), 4, ScreenFade.SHADE_STEPS + 1, "in the fade's steps: %s" % [seen])
	fade.fade_in(0.5)
	overlay.open_eyes()
	assert_false(overlay.resting_shown(), "awake at once, to whoever asks")
	overlay.hint("[R] Echar una siesta")
	fade.advance(0.2)
	overlay._process(FRAME)
	assert_true(title.visible, "still drawn")
	assert_eq(overlay.line_shown(), "", "and the standing hint waits for the light")
	assert_almost_eq(title.modulate.a, fade.drawn_alpha(), 0.001, "going down with the dark")
	for _step: int in 40:
		fade.advance(FRAME)
		overlay._process(FRAME)
	assert_false(title.visible, "and put away with the light")
	assert_eq(overlay.line_shown(), "[R] Echar una siesta")
	assert_almost_eq(title.modulate.a, 1.0, 0.001)


# Lies down at noon in the shade as the game has it (the shell's fade, the island's keeper, its lines beside the
# fade), all stepped by hand, and sleeps until it is dark.
func _siesta() -> RestKeeper:
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(2, 2, 1, 1))
	var holder := Node.new()
	add_child_autofree(holder)
	var fade := FADE_SCENE.instantiate() as ScreenFade
	holder.add_child(fade)
	fade.set_process(false)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	session.climate.phase = DataEnums.DayPhase.DAY
	session.climate.time_of_day_s = 200.0
	session.climate.midday = true
	holder.add_child(session)
	session.start()
	await wait_process_frames(2)
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.set_physics_process(false)
	me.global_position = session.to_global(IslandLayout.cell_center(Vector2i(2, 2)))
	me.meters.energy = 40.0
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.set_process(false)
	keeper.setup(session, [])
	keeper.overlay.set_process(false)
	assert_eq(keeper.rest_for(CoopSession.HOST_ID), RestKeeper.Note.NONE)
	for _step: int in 60:
		_blink(keeper)
	assert_true(fade.is_opaque() and keeper.overlay.resting_shown())
	return keeper


# One frame of `delta`, in the order of the tree.
func _blink(keeper: RestKeeper, delta: float = FRAME) -> void:
	keeper._fade().advance(delta)
	keeper._process(delta)
	keeper.overlay._process(delta)


func test_on_the_screen_the_lines_go_down_with_the_dark_as_the_eyes_open() -> void:
	var keeper: RestKeeper = await _siesta()
	var fade: ScreenFade = keeper._fade()
	var overlay: RestOverlay = keeper.overlay
	var title := overlay._title as Label
	keeper.ask_wake()
	keeper.show_note(RestKeeper.Note.WOKE_THREAT)
	var steps: Dictionary[float, bool] = {}
	for _step: int in 60:
		_blink(keeper)
		if fade.drawn_alpha() <= 0.0:
			break
		assert_true(overlay.visible and title.visible, "on the screen while it is %.2f dark" % fade.drawn_alpha())
		assert_almost_eq(title.modulate.a, fade.drawn_alpha(), 0.001, "and as strong as the dark")
		assert_eq(overlay._line_panel.modulate.a, 0.0, "what woke them is read with the light")
		steps[title.modulate.a] = true
	assert_gte(steps.size(), 5, "in steps: %s" % [steps.keys()])
	for _step: int in 5:
		_blink(keeper)
	assert_false(fade.is_busy() or title.visible)
	assert_true(overlay.visible and overlay._line_panel.modulate.a == 1.0 and not overlay.line_shown().is_empty())


func test_a_slow_frame_or_another_cover_puts_the_lines_away_for_good() -> void:
	var keeper: RestKeeper = await _siesta()
	var fade: ScreenFade = keeper._fade()
	var overlay: RestOverlay = keeper.overlay
	var title := overlay._title as Label
	keeper.ask_wake()
	for _step: int in 4:
		_blink(keeper, 0.2)
	assert_false(fade.is_busy() or title.visible, "a slow machine is through in two frames")
	assert_eq(title.modulate.a, 1.0)
	assert_eq(keeper.rest_for(CoopSession.HOST_ID), RestKeeper.Note.NONE)
	for _step: int in 60:
		_blink(keeper)
	assert_true(overlay.visible and title.visible)
	keeper.ask_wake()
	for _step: int in 4:
		_blink(keeper)
	assert_true(title.visible and overlay.visible)
	# The run ends, or the raft sails, in that quarter of a second.
	fade.cover(Color.BLACK)
	var cleared: bool = false
	for _step: int in 400:
		_blink(keeper)
		assert_false(overlay.visible and title.visible, "nobody sleeps under this one")
		if not fade.is_busy():
			cleared = true
			break
	assert_true(cleared)


# --- what changed ------------------------------------------------------------------------------------

func test_what_changed_is_written_once_in_its_place_and_a_later_one_does_not_push_it() -> void:
	_start()
	var floats: ChangeFloats = hud.floats
	floats.step(FRAME)
	floats.float_over(me, "+17 Sed", Color.WHITE)
	floats.float_over(me, "+5 Hambre", Color.WHITE)
	floats.step(FRAME)
	var from: Vector2 = floats.rect_of(me, "+17 Sed").position
	var last: float = from.y
	for step: int in 30:
		floats.step(FRAME)
		if step == 12:
			floats.float_over(me, "+1 Coco", Color.WHITE)
		var now: Vector2 = floats.rect_of(me, "+17 Sed").position
		assert_eq(now.x, from.x)
		assert_between(last - now.y, 0.0, 2.0, "it only rises, a pixel or two at a time")
		assert_false(floats.rect_of(me, "+17 Sed").intersects(floats.rect_of(me, "+1 Coco")) and step > 13, "the later one finds its own place")
		last = now.y
	assert_lte(from.y - last, HurtCues.tuning().float_rise_px, "by its own few pixels")


func test_a_float_that_a_plate_comes_over_fades_where_it_is() -> void:
	_start()
	var floats: ChangeFloats = hud.floats
	floats.step(FRAME)
	floats.float_over(me, "+17 Sed", Color.WHITE)
	for _step: int in roundi((ChangeFloats.UNREAD_S + 0.1) / FRAME):
		floats.step(FRAME)
	var before: Rect2 = floats.rect_of(me, "+17 Sed")
	assert_true(before.has_area())
	var plate: Rect2 = before.grow(4.0)
	floats.avoid = func() -> Array[Rect2]: return [plate]
	floats.step(FRAME)
	assert_almost_eq(floats.rect_of(me, "+17 Sed").position.y, before.position.y, 1.0, "it runs nowhere")
	for _step: int in ceili(ChangeFloats.GO_STEP_S * ChangeFloats.GO_STEPS / FRAME) + 1:
		floats.step(FRAME)
	assert_eq(floats.texts_over(me), PackedStringArray(), "and is gone in three steps")


func test_with_words_over_and_under_the_body_what_changed_is_written_beside_it() -> void:
	_start()
	var floats: ChangeFloats = hud.floats
	floats.step(FRAME)
	var feet: Vector2 = floats.to_hud.call(me.get_global_transform_with_canvas().origin)
	var over := Rect2(feet + Vector2(-150.0, -400.0), Vector2(300.0, 364.0))
	var under := Rect2(feet + Vector2(-150.0, 6.0), Vector2(300.0, 400.0))
	floats.avoid = func() -> Array[Rect2]: return [over, under]
	floats.float_over(me, "+17 Sed", Color.WHITE)
	floats.float_over(me, "+5 Hambre", Color.WHITE)
	var from: float = 0.0
	for step: int in 50:
		floats.step(FRAME)
		for text: String in ["+17 Sed", "+5 Hambre"] as Array[String]:
			var row: Rect2 = floats.rect_of(me, text)
			assert_true(row.has_area())
			assert_false(row.intersects(over) or row.intersects(under), "%s on the words at step %d: %s" % [text, step, row])
			assert_gt(row.position.x, feet.x + InteractPrompt.BODY_HALF_WIDTH_PX, "beside the body")
		if step == 0:
			from = floats.rect_of(me, "+17 Sed").position.x
		assert_eq(floats.rect_of(me, "+17 Sed").position.x, from, "chosen once")
	_let_go(floats)
	# A friend at that side, or a window: the other one.
	var right := Rect2(feet + Vector2(4.0, -60.0), Vector2(200.0, 80.0))
	floats.avoid = func() -> Array[Rect2]: return [over, under, right]
	floats.float_over(me, "+17 Sed", Color.WHITE)
	floats.step(FRAME)
	assert_lt(floats.rect_of(me, "+17 Sed").end.x, feet.x - InteractPrompt.BODY_HALF_WIDTH_PX, "on its left")


func test_what_changed_for_a_friend_past_the_edge_is_not_written_on_the_arrow_to_them() -> void:
	_start()
	session._add_player(7)
	session._add_player(8)
	var friend: PlayerBody = session.body(7)
	friend.player_input.enabled = false
	var floats: ChangeFloats = hud.floats
	var written: int = 0
	for at: Vector2 in [Vector2(300.0, 362.0), Vector2(300.0, 372.0), Vector2(300.0, -4.0), Vector2(-4.0, 200.0), Vector2(646.0, 200.0), Vector2(300.0, 420.0)] as Array[Vector2]:
		friend.global_position = at
		friend.reset_physics_interpolation()
		await wait_process_frames(2)
		hud.teammate_pointers.tick(FRAME)
		var arrow: TeammatePointers.Mark = hud.teammate_pointers.pointer_of(7)
		assert_not_null(arrow, "an arrow to them at %s" % at)
		floats.float_over(friend, "-1 Cuchillo", Color.WHITE)
		for _step: int in 50:
			floats.step(FRAME)
			var row: Rect2 = floats.rect_of(friend, "-1 Cuchillo")
			if not row.intersects(ChangeFloats.VIEW):
				continue
			written += 1
			assert_false(row.intersects(arrow.rect), "%s on the arrow %s to %s" % [row, arrow.rect, at])
			assert_false(arrow.name_rect.has_area() and row.intersects(arrow.name_rect), "%s on the name %s of %s" % [row, arrow.name_rect, at])
			assert_true(ChangeFloats.VIEW.grow(0.5).encloses(row), "what is seen of it is all of it: %s" % row)
		_let_go(floats)
	assert_gte(written, 100, "at either side it is told, over or beside the arrow")


func _let_go(floats: ChangeFloats) -> void:
	for _step: int in roundi((HurtCues.tuning().float_s + 0.1) / FRAME):
		floats.step(FRAME)


# --- what is said ------------------------------------------------------------------------------------

func test_a_bubble_keeps_its_side_and_its_rows_whatever_comes_and_goes_beside_it() -> void:
	_start()
	await wait_process_frames(2)
	var bubble: SpeechBubble = session.show_bubble(me, LINE)
	bubble.set_process(false)
	await wait_process_frames(1)
	for _step: int in 20:
		bubble._process(FRAME)
	var stood: Rect2 = bubble.plate_rect()
	var rows: int = bubble.label.get_line_count()
	assert_lt(stood.end.y, me.get_global_transform_with_canvas().origin.y, "over its speaker")
	var usual: Callable = hud.prompt.words_avoid
	var across := Rect2(stood.position + Vector2(-40.0, stood.size.y - 6.0), Vector2(stood.size.x + 80.0, 12.0))
	var beside := Rect2(stood.position + Vector2(-40.0, 0.0), Vector2(48.0, stood.size.y))
	for turn: int in 8:
		var plate: Rect2 = across if turn % 4 == 0 else beside
		hud.prompt.words_avoid = (func() -> Array[Rect2]: return [plate]) if turn % 2 == 0 else usual
		for _step: int in 6:
			bubble._process(FRAME)
			assert_lt(bubble.plate_rect().end.y, me.get_global_transform_with_canvas().origin.y, "never on the other side of its speaker")
			assert_eq(bubble.label.get_line_count(), rows, "nor in another shape")
			assert_lt(bubble.plate_rect().position.distance_to(stood.position), 16.0, "it makes the few pixels of room that are asked")


# el-letrero-vacio: with large letters the sea's own line has two rows, and hung over the first row of what the rider
# said: over and under them there was no room for three rows, and there was for two.
func test_a_line_cut_on_both_sides_is_read_in_fewer_rows() -> void:
	_start()
	await wait_process_frames(2)
	var bubble: SpeechBubble = session.show_bubble(me, LINE)
	bubble.set_process(false)
	await wait_process_frames(1)
	for _step: int in 20:
		bubble._process(FRAME)
	var stood: Rect2 = bubble.plate_rect()
	var rows: int = bubble.label.get_line_count()
	var over := Rect2(0.0, 0.0, 640.0, stood.position.y + 6.0)
	var under := Rect2(0.0, me.get_global_transform_with_canvas().origin.y + 2.0, 640.0, 200.0)
	hud.prompt.words_avoid = func() -> Array[Rect2]: return [over, under]
	for _step: int in floori(SpeechBubble.CUT_S / FRAME) - 2:
		bubble._process(FRAME)
	assert_eq(bubble.label.get_line_count(), rows, "what passes over it for a moment does not change its rows")
	for _step: int in 4:
		bubble._process(FRAME)
	assert_lt(bubble.label.get_line_count(), rows, "then in fewer rows")
	assert_true(bubble._is_whole(), "and all of it is read: %s" % bubble._hud_rect(hud.prompt))
	var there: Vector2 = bubble.label.size
	hud.prompt.words_avoid = func() -> Array[Rect2]: return []
	for _step: int in 60:
		bubble._process(FRAME)
	assert_eq(bubble.label.size, there, "once: it does not go back to the rows it had")


func test_a_line_cut_on_both_sides_with_no_room_in_fewer_rows_stays_as_it_was() -> void:
	_start()
	await wait_process_frames(2)
	var bubble: SpeechBubble = session.show_bubble(me, LINE)
	bubble.set_process(false)
	await wait_process_frames(1)
	for _step: int in 20:
		bubble._process(FRAME)
	var stood: Rect2 = bubble.plate_rect()
	var size: Vector2 = bubble.label.size
	hud.prompt.words_avoid = func() -> Array[Rect2]: return [Rect2(0.0, 0.0, 640.0, 360.0)]
	for _step: int in 60:
		bubble._process(FRAME)
		assert_eq(bubble.label.size, size, "in the rows it had")
		assert_eq(bubble.plate_rect(), stood, "where it stood")


func test_a_friends_line_that_was_put_away_comes_back_on_their_other_side() -> void:
	_start()
	session._add_player(7)
	var friend: PlayerBody = session.body(7)
	friend.player_input.enabled = false
	friend.global_position = me.global_position + Vector2(120.0, 0.0)
	await wait_process_frames(2)
	var bubble: SpeechBubble = session.show_bubble(friend, LINE)
	bubble.set_process(false)
	await wait_process_frames(1)
	for _step: int in 20:
		bubble._process(FRAME)
	var stood: Rect2 = bubble.plate_rect()
	var feet_y: float = friend.get_global_transform_with_canvas().origin.y
	assert_true(bubble.visible and stood.end.y < feet_y, "over them")
	var window := Rect2(Vector2(0.0, stood.position.y - 8.0), Vector2(640.0, stood.size.y + 8.0))
	hud.prompt.words_avoid = func() -> Array[Rect2]: return [window]
	bubble._process(FRAME)
	assert_true(bubble.tucked, "half a line is not drawn")
	for _step: int in ceili(SpeechBubble.CUT_S / FRAME) + 2:
		bubble._process(FRAME)
	assert_false(bubble.tucked)
	assert_gt(bubble.plate_rect().position.y, feet_y, "whole, under them")


func test_an_idle_thought_waits_until_the_hunt_is_over() -> void:
	_start()
	var dog: Creature = _dog(Vector2(3.0, 0.0), PackHunt.State.STALK)
	assert_true(Hunt.after(me))
	session.say_in_turn(me, LINE)
	assert_null(_bubble(), "not a word with a dog after them")
	session.show_bubble(me, "¡Corre!")
	assert_not_null(_bubble(), "a danger is still told")
	_bubble().free()
	dog.state_id = PackHunt.State.DEN
	assert_false(Hunt.after(me))
	HeldThoughts.of(me).step(FRAME)
	assert_eq(_bubble().text, LINE, "said when it is over")
	assert_null(HeldThoughts.of(me))
	_bubble().free()
	dog.state_id = PackHunt.State.STALK
	session.say_in_turn(me, LINE)
	HeldThoughts.of(me).step(SpeechBubble.WAIT_MAX_S + 0.1)
	assert_null(HeldThoughts.of(me), "old news is not told")
	assert_null(_bubble())


func test_a_thought_the_hunt_held_back_does_not_come_up_over_a_talk() -> void:
	_start()
	var dog: Creature = _dog(Vector2(3.0, 0.0), PackHunt.State.STALK)
	session.say_in_turn(me, LINE)
	var talk := _OpenTalk.new()
	talk.session = session
	talk.add_to_group(OwnVoice.TALK_GROUP)
	add_child_autofree(talk)
	dog.state_id = PackHunt.State.DEN
	assert_false(Hunt.after(me))
	HeldThoughts.of(me).step(FRAME)
	assert_null(_bubble(), "somebody is talking to them")
	talk.open = false
	HeldThoughts.of(me).step(FRAME)
	assert_eq(_bubble().text, LINE, "said once the talk is over")
	assert_null(HeldThoughts.of(me))


func _said() -> String:
	return _bubble().text if _bubble() != null else ""


# The bubble over them is read for `seconds`.
func _read(seconds: float) -> void:
	for _step: int in roundi(seconds / 0.1):
		if _bubble() != null:
			_bubble()._process(0.1)


# The storm key's keeper and the watch that tells of it, the storm `came` in or only warned.
func _storm(came: bool) -> HurricaneWatch:
	var keeper := HurricaneKeeper.new()
	keeper.name = HurricaneKeeper.NAME
	session.add_child(keeper)
	var watch := HurricaneWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session, CoopSession.HOST_ID, null)
	keeper.setup(session, GameState.content.get_entry(&"weather", &"huracan") as WeatherData, WeatherManager.sky)
	keeper.came = came
	return watch


func test_the_storm_is_told_though_a_dog_hunts() -> void:
	_start()
	var dog: Creature = _dog(Vector2(3.0, 0.0), PackHunt.State.STALK)
	assert_true(Hunt.after(me))
	var watch: HurricaneWatch = _storm(false)
	watch.step()
	assert_eq(watch.told, [HurricaneWatch.WARNED] as Array[StringName])
	assert_eq(_said(), watch.last_line, "it is coming: said with a dog after them")
	_bubble().free()
	# What they are saying is read first where it warns too (primero-lo-que-pasa: anything else ends as the storm comes in);
	# the hunt does not hold what comes after it, and holds the rest.
	session.show_bubble(me, "¡Corre!").warns = true
	HurricaneKeeper.of(session).came = true
	watch.step()
	session.say_in_turn(me, LINE)
	assert_eq(_said(), "¡Corre!")
	_read(SpeechBubble.read_s("¡Corre!") + 0.3)
	assert_eq(watch.told.back(), HurricaneWatch.STARTED)
	assert_eq(_said(), watch.last_line, "it is here: said in its turn")
	# A danger that cuts it short does not lose it.
	session.show_bubble(me, "¡Corre!")
	_read(SpeechBubble.read_s("¡Corre!") + 0.3)
	assert_eq(_said(), watch.last_line, "nobody had read it")
	_read(SpeechBubble.read_s(watch.last_line) + 0.3)
	assert_ne(_said(), LINE, "a thought still waits")
	assert_not_null(HeldThoughts.of(me))
	# That it has passed is no danger.
	if _bubble() != null:
		_bubble().free()
	HurricaneKeeper.of(session).gone = true
	watch.step()
	assert_eq(_said(), "", "with the dog there, not yet")
	dog.state_id = PackHunt.State.DEN
	HeldThoughts.of(me).step(FRAME)
	watch.step()
	assert_eq(_said(), LINE)
	_read(SpeechBubble.read_s(LINE) + 0.3)
	watch.step()
	assert_eq(watch.told.back(), HurricaneWatch.PASSED)
	assert_eq(_said(), watch.last_line)


func test_the_storm_that_waited_its_turn_is_told_though_the_hunt_begins_meanwhile() -> void:
	_start()
	var dog: Creature = _dog(Vector2(3.0, 0.0), PackHunt.State.DEN)
	session.say_in_turn(me, LINE)
	session.say_in_turn(me, "Va a llover.")
	# Its warning: as it comes in it waits for no thought (primero-lo-que-pasa).
	var watch: HurricaneWatch = _storm(false)
	watch.step()
	assert_eq(_said(), LINE)
	dog.state_id = PackHunt.State.STALK
	_read(SpeechBubble.read_s(LINE) + 0.3)
	assert_eq(_said(), watch.last_line, "it goes before what can wait")
	assert_eq(HeldThoughts.of(me).lines.size(), 1)


# The run has the sky that the tests turn.
func _under_the_sky() -> void:
	_start()
	WeatherManager.sky.weather.rolls_enabled = false
	session.sky = WeatherManager.sky
	session.climate = WeatherManager.sky.climate


# Whoever tells news over them, off the run's own clock.
func _teller(watch: Node) -> Node:
	add_child_autofree(watch)
	watch.set_process(false)
	watch.call(&"bind", session, CoopSession.HOST_ID, null)
	return watch


func test_what_the_sky_does_is_told_as_it_is_when_the_hunt_is_over() -> void:
	_under_the_sky()
	var dog: Creature = _dog(Vector2(3.0, 0.0), PackHunt.State.STALK)
	var squall := _teller(SquallForecast.new()) as SquallForecast
	WeatherManager.sky.weather.forecast = true
	assert_true(squall.is_forecast())
	squall.step()
	assert_null(HeldThoughts.of(me), "nothing is handed over that may be old by then")
	WeatherManager.sky.weather.forecast = false
	squall.step()
	dog.state_id = PackHunt.State.DEN
	squall.step()
	assert_eq(_said() + squall.last_line, "", "the squall is here: nobody says that it will come")
	dog.state_id = PackHunt.State.STALK
	var norte := _teller(NorteWatch.new()) as NorteWatch
	WeatherManager.sky.set_norte(1)
	norte.step()
	WeatherManager.sky.set_norte(2)
	norte.step()
	assert_null(HeldThoughts.of(me))
	dog.state_id = PackHunt.State.DEN
	norte.step()
	assert_eq(_said(), norte.last_line, "told once it has let go")
	assert_eq(norte.last_line, norte.tuning.line(2, "es"), "as it blows now")


func test_which_way_a_far_thing_lies_is_worked_out_when_it_is_said() -> void:
	_start()
	var dog: Creature = _dog(Vector2(3.0, 0.0), PackHunt.State.STALK)
	var sign := SmokeSigns.new()
	sign.set_process(false)
	add_child_autofree(sign)
	sign.session = session
	sign.local_peer = CoopSession.HOST_ID
	assert_false(sign._say_once(&"", "Hay humo pa'l {rumbo}.", 0.0, 4.0, "norte"))
	assert_null(HeldThoughts.of(me))
	dog.state_id = PackHunt.State.DEN
	assert_true(sign._say_once(&"", "Hay humo pa'l {rumbo}.", 0.0, 4.0, "sur"))
	assert_eq(_said(), "Hay humo pa'l sur.", "they ran past it")


func test_the_guards_in_the_rain_are_told_while_they_are_here() -> void:
	_under_the_sky()
	var keeper := TideKeeper.new()
	keeper.name = TideKeeper.NAME
	keeper.set_process(false)
	keeper.set_physics_process(false)
	session.add_child(keeper)
	var boat := Creature.make(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData)
	boat.set_physics_process(false)
	session.entities.add_child(boat)
	boat.squad_state = PatrolRoute.Squad.ASHORE
	boat.state_id = PatrolRoute.State.ALERT_SEARCH
	assert_true(Hunt.after(me))
	var watch := _teller(WeatherWatch.new()) as WeatherWatch
	WeatherManager.sky.weather.start_weather(&"squall")
	watch.step()
	assert_eq(watch.field_for(WeatherManager.sky.weather.current), &"guard_ashore_line")
	assert_ne(watch.last_line, "")
	assert_eq(_said(), watch.last_line)


func test_what_the_sea_and_the_wind_take_is_told_though_a_dog_hunts() -> void:
	_under_the_sky()
	_dog(Vector2(3.0, 0.0), PackHunt.State.STALK)
	# The king tide, on the sandbar.
	session.run_record.set_flag(MareaViva.FLAG)
	var built := IslandLayout.build(load("res://resources/islands/sandbar.tres") as IslandLayoutData)
	session.terrain = built.terrain
	me.terrain = built.terrain
	var keeper := TideKeeper.new()
	keeper.name = TideKeeper.NAME
	session.add_child(keeper)
	keeper.setup(session, built, 7)
	WeatherManager.sky.start_at(MareaViva.standard().from_s - 20.0)
	keeper.step()
	assert_true(Hunt.after(me))
	assert_true(keeper.king_coming())
	var marea := _teller(MareaWatch.new()) as MareaWatch
	marea.step()
	assert_ne(marea.last_line, "")
	assert_eq(_said(), marea.last_line, "in a while the sea takes what lies on the sand")
	_bubble().free()
	# The hat, before a squall: it waits as long as there is time.
	me.inventory.add(&"straw_hat", 1)
	for slot: InventorySlot in me.inventory.slots:
		slot.worn = slot.item_id == &"straw_hat"
	var worn := _teller(WornWatch.new()) as WornWatch
	var squall := GameState.content.get_entry(&"weather", &"squall") as WeatherData
	WeatherManager.sky.weather.pending = squall
	WeatherManager.sky.weather.pending_in_s = 50.0
	worn.step()
	assert_eq(_said(), "")
	assert_null(HeldThoughts.of(me))
	WeatherManager.sky.weather.pending_in_s = WornWatch.HURRY_S - 1.0
	worn.step()
	assert_ne(worn.last_line, "")
	assert_eq(_said(), worn.last_line, "with the dog there: in a moment it is gone")
	_bubble().free()
	WeatherManager.sky.weather.pending_in_s = 0.5
	var warned: String = worn.last_line
	me.inventory.remove_id(&"straw_hat", 1)
	worn.step()
	assert_ne(worn.last_line, warned)
	assert_eq(_said(), worn.last_line, "it is gone")


func test_what_was_held_back_ashore_is_not_said_at_sea() -> void:
	_start()
	_dog(Vector2(3.0, 0.0), PackHunt.State.STALK)
	session.say_in_turn(me, LINE)
	var held: HeldThoughts = HeldThoughts.of(me)
	assert_not_null(held)
	CoopSession.fall_silent(me)
	assert_null(HeldThoughts.of(me), "gone in that very frame, which on a guest still runs once more")
	assert_eq(held.lines.size(), 0)


func test_el_viejo_off_his_nest_and_an_iguana_at_bay_count_as_hunting() -> void:
	_start()
	for id: StringName in [&"el_viejo", &"iguana"] as Array[StringName]:
		var beast: Creature = session.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, session.to_local(me.global_position + Vector2(1.5 * TILE, 0.0)))
		beast.set_physics_process(false)
		assert_false(Hunt.after(me), "%s at rest" % id)
		beast.state_id = int(NestGuard.State.RISE) if id == &"el_viejo" else int(PassiveFlee.State.BAY)
		assert_true(Hunt.after(me), "%s is about to bite" % id)
		assert_true(Hunt.is_on(beast))
		beast.free()


func test_what_hunts_is_seen_through_what_is_said() -> void:
	_start()
	await wait_process_frames(2)
	var bubble: SpeechBubble = session.show_bubble(me, LINE)
	bubble.set_process(false)
	await wait_process_frames(1)
	bubble._process(FRAME)
	var dog: Creature = _dog(Vector2(0.0, -2.5), PackHunt.State.DEN)
	await wait_process_frames(2)
	for _step: int in 20:
		bubble._process(FRAME)
	assert_eq(bubble.thinness(), 1.0, "a dog that sleeps is no news")
	dog.state_id = PackHunt.State.STALK
	assert_true(bubble.covers_a_hunt(), "%s over %s" % [bubble.plate_rect(), Hunt.drawn_rect(dog)])
	var seen: Dictionary[float, bool] = {}
	for _step: int in 20:
		bubble._process(FRAME)
		seen[bubble.thinness()] = true
	assert_almost_eq(bubble.thinness(), SpeechBubble.THIN, 0.001)
	assert_eq(seen.size(), SpeechBubble.THIN_STEPS + 1, "in steps")
	var night := NightDarkness.make(session)
	night.set_process(false)
	add_child_autofree(night)
	night.level = 0.8
	assert_almost_eq(bubble.thinness(), 0.8, 0.001, "at night no window of daylight opens round the words")
	night.level = 0.0
	dog.state_id = PackHunt.State.DEN
	for _step: int in 20:
		bubble._process(FRAME)
	assert_eq(bubble.thinness(), 1.0, "and whole again after it")


func test_the_night_opens_where_the_bubble_is_drawn() -> void:
	_start()
	await wait_process_frames(2)
	var bubble: SpeechBubble = session.show_bubble(me, LINE)
	bubble.set_process(false)
	await wait_process_frames(1)
	for _step: int in 20:
		bubble._process(FRAME)
	var stood: Rect2 = bubble.plate_rect()
	var plate := Rect2(stood.position + Vector2(-40.0, 0.0), Vector2(50.0, stood.size.y))
	hud.prompt.words_avoid = func() -> Array[Rect2]: return [plate]
	bubble._process(FRAME)
	var place: float = (bubble.get_global_transform_with_canvas() * bubble._plate()).position.x
	assert_gt(place, stood.position.x + 8.0, "its place is farther right now")
	assert_between(bubble.plate_rect().position.x, stood.position.x, place - 1.0, "and it is on its way there")


# --- the prompt --------------------------------------------------------------------------------------

func _point(at: Vector2, key: StringName) -> Interactable:
	var point := Interactable.new()
	point.prompt_id = key
	point.position = at
	session.add_child(point)
	return point


func test_a_walkers_prompt_waits_for_a_steady_choice_and_a_press_goes_to_what_is_written() -> void:
	_start()
	var prompt: InteractPrompt = hud.prompt
	var a: Interactable = _point(session.to_local(me.global_position) + Vector2(-8.0, 0.0), &"open")
	var b: Interactable = _point(session.to_local(me.global_position) + Vector2(12.0, 0.0), &"read")
	await wait_physics_frames(3)
	prompt.tick(FRAME)
	assert_eq(prompt.target, a, "standing, the nearest")
	me.intent.direction = Vector2.RIGHT
	me.global_position += Vector2(6.0, 0.0)
	prompt.tick(FRAME)
	assert_eq(prompt.target, a, "walking, not from one step to the next")
	for _step: int in ceili(InteractPrompt.STEADY_S / FRAME) + 1:
		prompt.tick(FRAME)
	assert_eq(prompt.target, b, "once it has been the nearest for a moment")
	me.global_position += Vector2(-6.0, 0.0)
	prompt.tick(FRAME)
	assert_eq(prompt.target, b)
	me.intent.interact_held = true
	prompt.tick(FRAME)
	assert_eq(prompt.target, a, "a press names what the host picks for it")
	me.intent.interact_held = false
	prompt.tick(FRAME)
	me.intent.direction = Vector2.ZERO
	prompt.tick(FRAME)
	assert_eq(prompt.target, a, "and who stands reads the nearest at once")


func test_aboard_every_job_has_its_prompt_in_one_place_under_the_vessel() -> void:
	var crossing: Crossing = CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	_watch(CoopSession.of(crossing))
	var rider: PlayerBody = crossing.body_of(1)
	rider.global_position = crossing.deck_center()
	await wait_physics_frames(3)
	hud.prompt.tick(FRAME)
	var hull: Rect2 = hud.prompt._hull_rect()
	assert_true(hull.has_area())
	var middles: Dictionary[Vector2, bool] = {}
	var said: Dictionary[String, bool] = {}
	for x: int in range(-28, 29, 4):
		rider.global_position = crossing.deck_center() + Vector2(float(x), 0.0)
		await wait_physics_frames(1)
		hud.prompt.tick(FRAME)
		if hud.prompt.lines().is_empty():
			continue
		said[hud.prompt.lines()[0]] = true
		var rect: Rect2 = hud.prompt.prompt_rect()
		assert_gte(rect.position.y, hud.prompt._hull_rect().end.y, "%s: under the vessel" % [hud.prompt.lines()])
		middles[Vector2(floorf(rect.get_center().x / 2.0), rect.position.y)] = true
	assert_gte(said.size(), 3, "%s" % [said.keys()])
	assert_eq(middles.size(), 1, "one place for all of them: %s" % [middles.keys()])


func test_who_is_tied_down_reads_the_prompt_in_that_same_place() -> void:
	var crossing: Crossing = CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(10.0, CrossingBeat.Kind.SQUALL_WARN), CrossingRig.beat(20.0, CrossingBeat.Kind.SQUALL)] as Array[RefCounted], [&"raft_vela"] as Array[StringName])
	_watch(CoopSession.of(crossing))
	var rider: PlayerBody = crossing.body_of(1)
	rider.global_position = crossing.deck_center()
	await wait_physics_frames(2)
	hud.prompt.tick(FRAME)
	assert_eq(hud.prompt.target, crossing._lash)
	var loose: Vector2 = Vector2(hud.prompt.prompt_rect().get_center().x, hud.prompt.prompt_rect().position.y).floor()
	crossing.tie(1)
	await wait_physics_frames(2)
	hud.prompt.tick(FRAME)
	assert_eq(hud.prompt.target, crossing._lash)
	assert_eq(Vector2(hud.prompt.prompt_rect().get_center().x, hud.prompt.prompt_rect().position.y).floor(), loose, "%s" % [hud.prompt.lines()])
	# The sail has to come down, and a lone rider does it from where they are tied, off the lashings and the mast.
	CrossingRig.run(crossing, 11.0)
	assert_true(crossing.sail.must_furl(crossing))
	rider.global_position = Vector2(crossing.deck_rect().end.x - 2.0, crossing.deck_rect().position.y + 4.0)
	crossing.sail.mast._physics_process(FRAME)
	crossing.sail.seat._physics_process(FRAME)
	assert_true(crossing.sail.seat.usable_by(rider))
	await wait_physics_frames(2)
	hud.prompt.tick(FRAME)
	assert_eq(hud.prompt.target, crossing.sail.seat, "%s" % [hud.prompt.lines()])
	assert_gte(hud.prompt.prompt_rect().position.y, hud.prompt._hull_rect().end.y, "not over the head, on the sea ahead")


func test_nobody_is_untied_by_a_hold_under_a_swell_that_is_called_meanwhile() -> void:
	var tuning: SwellTuning = SwellTuning.standard()
	var crossing: Crossing = CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingBeat.create(20.0, CrossingBeat.Kind.SWELL, 0, CrossingBeat.Side.WEST)] as Array[RefCounted])
	_watch(CoopSession.of(crossing))
	crossing.tie(1)
	me.auto_advance = false
	me.intent = MoveIntent.new()
	me.advance(FRAME)
	CrossingRig.run(crossing, 20.0 - tuning.lead_s - 0.5)
	assert_null(crossing.swell.coming(crossing), "not called yet")
	assert_true(crossing._lash.usable_by(me))
	me.global_position = crossing._lash.global_position
	me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for step: int in 20:
		me.advance(CrossingRig.STEP_S)
		crossing.advance(CrossingRig.STEP_S)
		if step == 4:
			assert_gt(me.interaction_hold.progress_s, 0.0, "they were untying themselves")
	assert_not_null(crossing.swell.coming(crossing))
	assert_eq(crossing.rider_state(1), Crossing.Rider.TIED, "the ring went, and so did the untying")


# A solo rider at the stern line, with a fish that bites at 10 s.
func _angler() -> Crossing:
	var crossing: Crossing = CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	_watch(CoopSession.of(crossing))
	me.inventory.add(&"fishing_line", 1)
	_empty_hands()
	me.global_position = crossing.troll.point.global_position
	crossing.troll.bites = [10.0] as Array[float]
	await wait_physics_frames(2)
	crossing.set_physics_process(false)
	crossing.troll.point.set_process(false)
	me.auto_advance = false
	return crossing


# One step of the crossing and of what is drawn of it, the key down or not.
func _fish(crossing: Crossing, held: bool) -> void:
	me.intent = MoveIntent.create(Vector2.ZERO, false, false, held)
	crossing.advance(CrossingRig.STEP_S)
	me.advance(CrossingRig.STEP_S)
	crossing.troll.point.step(CrossingRig.STEP_S)
	hud.prompt.tick(CrossingRig.STEP_S)


# Where the float is drawn in the HUD, with what it throws up as the fish darts.
func _float_rect(crossing: Crossing) -> Rect2:
	var point: TrollPoint = crossing.troll.point
	var at: Vector2 = hud.prompt.to_hud.call(point.get_global_transform_with_canvas() * point.float_at())
	return Rect2(at - Vector2(5.0, 5.0), Vector2(10.0, 10.0))


func _hook_rect(crossing: Crossing) -> Rect2:
	var point: TrollPoint = crossing.troll.point
	var at: Vector2 = hud.prompt.to_hud.call(point.get_canvas_transform() * point.hook_at())
	return Rect2(at - Vector2(12.0, 16.0), Vector2(24.0, 24.0))


func test_the_whole_fight_is_seen_beside_the_words_in_both_sizes_of_letter() -> void:
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE] as Array[Letra.Size]:
		Letra.size = size
		var crossing: Crossing = await _angler()
		var troll: CrossingTroll = crossing.troll
		var middle: float = hud.prompt._hull_rect().get_center().x
		_fish(crossing, false)
		assert_almost_eq(hud.prompt.prompt_rect().get_center().x, middle, 1.0, "with the line aboard, in the middle")
		for _step: int in 14:
			_fish(crossing, true)
		assert_eq(troll.state, CrossingTroll.State.OUT)
		while troll.state == CrossingTroll.State.OUT and crossing.elapsed_s < 12.0:
			_fish(crossing, false)
		var plates: Dictionary[Vector2, bool] = {}
		var fought: int = 0
		while troll.state != CrossingTroll.State.OUT and crossing.elapsed_s < 50.0:
			_fish(crossing, not troll.running)
			if troll.state == CrossingTroll.State.OUT:
				break
			var plate: Rect2 = hud.prompt.prompt_rect()
			assert_true(hud.prompt.visible)
			assert_false(plate.intersects(_float_rect(crossing)), "%s on the float %s, %.2f in" % [plate, _float_rect(crossing), troll.progress])
			plates[Vector2(plate.end.x, plate.position.y)] = true
			fought += 1
		assert_eq(troll.outcome, CrossingTroll.Outcome.LANDED)
		assert_gt(fought, 30)
		assert_eq(plates.size(), 1, "and it stands still: %s" % [plates.keys()])
		var jobs: Dictionary[String, bool] = {}
		for step: int in 40:
			_fish(crossing, step < 12)
			if not hud.prompt.visible:
				continue
			jobs[hud.prompt.lines()[0]] = true
			assert_false(hud.prompt.prompt_rect().intersects(_hook_rect(crossing)), "%s where the fish came out of the water" % [hud.prompt.lines()])
			assert_gte(hud.prompt.prompt_rect().position.y, hud.prompt._hull_rect().end.y)
		assert_gte(jobs.size(), 1)
		hud.free()


# A raft with the rider this screen belongs to at its mast and `friends` more in the water astern.
func _with_swimmers(friends: int) -> Crossing:
	var crossing: Crossing = CrossingRig.make(self, &"raft", 1 + friends, 100.0, 90.0)
	_watch(CoopSession.of(crossing))
	me.global_position = crossing.deck_center()
	me.auto_advance = false
	for index: int in friends:
		var friend: PlayerBody = crossing.body_of(2 + index)
		friend.auto_advance = false
		friend.global_position = Vector2(crossing.deck_center().x, crossing.deck_rect().end.y + 24.0 + 30.0 * index)
	crossing.advance(CrossingRig.STEP_S)
	await wait_physics_frames(2)
	crossing.set_physics_process(false)
	for index: int in friends:
		assert_eq(crossing.rider_state(2 + index), Crossing.Rider.IN_WATER)
	return crossing


# The swimmers where they have just been put, as they are drawn, and what the HUD makes of it.
func _float_there(crossing: Crossing) -> void:
	for peer: int in crossing.peers():
		if crossing.rider_state(peer) == Crossing.Rider.IN_WATER:
			crossing.body_of(peer).advance(0.0)
	CrossingRide.of(crossing).step(0.0)
	for peer: int in crossing.peers():
		(crossing.body_of(peer).get_node(^"Look") as PlayerLook).step(0.0)
	hud.prompt.tick(FRAME)


# What is drawn of a swimmer in the HUD: from the top of their head to the feet line, where their figure is.
func _seen_rect(of: PlayerBody) -> Rect2:
	var look := of.get_node(^"Look") as PlayerLook
	# la-ultima-mirada: `body_rect` has counted where a figure beside the hull is drawn, not how it rocks.
	var at: Vector2 = look.get_global_transform_with_canvas().origin - of.get_global_transform_with_canvas().origin - PlayerLook.off_of(of)
	return Rect2(hud.prompt.body_rect(of).position + at, hud.prompt.body_rect(of).size)


func test_the_words_aboard_lie_on_no_friend_who_swims_astern() -> void:
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE] as Array[Letra.Size]:
		Letra.size = size
		var crossing: Crossing = await _with_swimmers(2)
		var friends: Array[PlayerBody] = [crossing.body_of(2), crossing.body_of(3)]
		var hull: Rect2 = hud.prompt._hull_rect()
		var from: float = crossing.deck_rect().end.y + 1.0
		friends[1].global_position = Vector2(crossing.deck_center().x + 300.0, from)
		friends[0].global_position = friends[1].global_position
		_float_there(crossing)
		var usual: Rect2 = hud.prompt.prompt_rect()
		assert_almost_eq(usual.get_center().x, hull.get_center().x, 1.0, "nobody there: in the middle under the hull")
		var moved: int = 0
		for gap: int in range(0, 60, 3):
			friends[0].global_position = Vector2(crossing.deck_center().x + 6.0, from + gap)
			# The other a little farther out, where the plate would go for the first alone.
			friends[1].global_position = friends[0].global_position + Vector2(-8.0, 24.0)
			_float_there(crossing)
			var plate: Rect2 = hud.prompt.prompt_rect()
			for friend: PlayerBody in friends:
				assert_false(plate.intersects(_seen_rect(friend)), "%d px astern: %s on %s" % [gap, plate, _seen_rect(friend)])
			assert_gte(plate.position.y, hull.end.y, "and on nobody aboard")
			assert_almost_eq(plate.get_center().x, usual.get_center().x, 1.0, "in the middle all the same")
			moved += 1 if plate != usual else 0
			# As many rows as a full bag may ask for: not over the deck for want of room.
			assert_gte(hud.prompt._under_hull(hull, Vector2(240.0, 64.0)).position.y, hull.end.y)
		assert_between(moved, 5, 19)
		assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Amarrarse a la balsa"]))
		# And with the stern line out: off the friend and off the line.
		crossing.troll.state = CrossingTroll.State.OUT
		friends[0].global_position = Vector2(crossing.deck_center().x - 20.0, from + 20.0)
		_float_there(crossing)
		var beside: Rect2 = hud.prompt.prompt_rect()
		assert_false(beside.intersects(_seen_rect(friends[0])))
		assert_lt(beside.end.x, _hook_rect(crossing).position.x)
		hud.free()


func test_a_friend_who_bobs_at_the_edge_of_the_words_does_not_make_them_hop() -> void:
	var crossing: Crossing = await _with_swimmers(1)
	var friend: PlayerBody = crossing.body_of(2)
	hud.prompt.tick(FRAME)
	var usual: float = hud.prompt._hull_rect().end.y + InteractPrompt.DECK_GAP_PX
	var at: float = crossing.deck_rect().end.y + 1.0
	var hops: int = 0
	var last: bool = true
	for step: int in 240:
		# Swims slowly off, up and down a pixel at every stroke.
		friend.global_position.y = roundf(at + step * 0.25) + float(step % 2)
		_float_there(crossing)
		var aside: bool = hud.prompt.prompt_rect().position.y != usual
		hops += 1 if aside != last and step > 0 else 0
		last = aside
	assert_false(last, "far off, the words are in their place")
	assert_eq(hops, 1, "and went back to it once")


func test_a_ring_stops_when_its_thing_can_no_longer_be_used() -> void:
	_start()
	var usable: Array[bool] = [true]
	var point := _Fickle.new()
	point.usable = usable
	point.hold_time_s = 1.5
	point.position = session.to_local(me.global_position)
	session.add_child(point)
	var press := PressTimer.new()
	press.lock(point)
	assert_true(press.keeps(me, 32.0))
	press.advance(0.5)
	assert_gt(press.progress(), 0.0)
	usable[0] = false
	assert_false(press.keeps(me, 32.0, FRAME), "thrown off the raft with the key down: nothing is being plugged")
	assert_eq(press.progress(), 0.0)
	# On the step that ends the hold the work is done already, and may have used its thing up.
	usable[0] = true
	press.lock(point)
	press.advance(1.5 - FRAME)
	usable[0] = false
	assert_true(press.keeps(me, 32.0, FRAME))
	assert_false(press.keeps(me, -1.0, FRAME), "from where it is still in reach")


# Holds interact on what the prompt offers, the body before the HUD as in every physics frame, until the hold is seen
# through and the key has been down a while longer. The ring's values on the way.
func _see_through(on: PlayerBody, world: Callable = Callable()) -> PackedFloat32Array:
	var rings := PackedFloat32Array()
	on.auto_advance = false
	on.intent = MoveIntent.new()
	on.advance(FRAME)
	hud.prompt.tick(FRAME)
	assert_true(hud.prompt.ring.visible, "%s is held" % [hud.prompt.lines()])
	var steps: int = ceili(hud.prompt.target.hold_time_for(on) / FRAME) + 30
	on.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for _step: int in steps:
		if world.is_valid():
			world.call()
		on.advance(FRAME)
		hud.prompt.tick(FRAME)
		rings.append(hud.prompt.ring.value)
	return rings


# As a player does it: on the strip, which puts its slot in the hand again on every drawn frame.
func _take_slot(index: int) -> void:
	hud.strip.select(index)
	me.held_slot = index


func _take_in_hand(id: StringName) -> void:
	for index: int in me.inventory.slots.size():
		if me.inventory.slots[index].item_id == id:
			_take_slot(index)
			return
	fail_test("no %s in the bag" % id)


func _empty_hands() -> void:
	_take_slot(me.inventory.slots.size() - 1)


func _finishes() -> int:
	return hud.prompt.get_parent().get_children(true).filter(func(node: Node) -> bool: return node is RingFinish).size()


func test_a_hold_that_uses_its_thing_up_ends_with_its_finish_and_takes_its_words_along() -> void:
	_start()
	_empty_hands()
	me.inventory.add(&"cloth", 1)
	me.inventory.add(&"rope", 1)
	me.inventory.add(&"snare", 1)
	await wait_physics_frames(2)
	watch_signals(hud.prompt)
	for hand: StringName in [&"snare", &"cloth"] as Array[StringName]:
		_take_in_hand(hand)
		var before: int = get_signal_emit_count(hud.prompt, "hold_finished")
		var shown: int = _finishes()
		var rings: PackedFloat32Array = _see_through(me)
		assert_eq(me.inventory.count_id(hand), 0, "%s is used up: the work is done" % hand)
		assert_eq(get_signal_emit_count(hud.prompt, "hold_finished") - before, 1, "%s: seen through, once" % hand)
		assert_eq(_finishes() - shown, 1, "the ring stands full for a moment")
		assert_gt(Array(rings).max(), 0.95)
		assert_eq(rings[rings.size() - 1], 0.0)
		assert_false(hud.prompt.visible, "no key alone, and no full ring, over what is not there any more: %s" % [hud.prompt.lines()])
		me.intent = MoveIntent.new()
		me.advance(FRAME)
		hud.prompt.tick(FRAME)
		# Off what was just laid there.
		me.global_position += Vector2(6.0 * TILE, 0.0)
		await wait_physics_frames(2)


func test_a_hold_that_shuts_its_thing_ends_with_its_finish_too() -> void:
	_start()
	var chest: Interactable = _point(session.to_local(me.global_position), &"open")
	chest.hold_time_s = 0.5
	chest.interacted.connect(func(_by: Node) -> void: chest.enabled = false)
	await wait_physics_frames(2)
	watch_signals(hud.prompt)
	_see_through(me)
	assert_signal_emit_count(hud.prompt, "hold_finished", 1)
	assert_eq(_finishes(), 1)
	assert_false(hud.prompt.visible)


func test_the_cast_of_the_stern_line_ends_with_its_finish() -> void:
	var crossing: Crossing = CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	_watch(CoopSession.of(crossing))
	me.inventory.add(&"fishing_line", 1)
	_empty_hands()
	me.global_position = crossing.troll.point.global_position
	await wait_physics_frames(2)
	watch_signals(hud.prompt)
	_see_through(me, func() -> void: crossing.advance(FRAME))
	assert_eq(crossing.troll.state, CrossingTroll.State.OUT, "the line is out")
	assert_signal_emit_count(hud.prompt, "hold_finished", 1)
	assert_eq(_finishes(), 1)
	assert_false(hud.prompt.visible, "and nothing is reeled in with no fish on: %s" % [hud.prompt.lines()])


func test_who_saw_a_trap_through_knows_how_to_hold() -> void:
	_start()
	me.inventory.add(&"snare", 2)
	_take_in_hand(&"snare")
	await wait_process_frames(3)
	await wait_physics_frames(2)
	watch_signals(hud.prompt)
	_see_through(me)
	me.intent = MoveIntent.new()
	me.global_position += Vector2(6.0 * TILE, 0.0)
	_take_in_hand(&"snare")
	await wait_process_frames(3)
	await wait_physics_frames(2)
	hud.prompt.tick(FRAME)
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Armar trampa con Lazo"]))
	for down: bool in [false, true, true, false] as Array[bool]:
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, down)
		me.advance(FRAME)
		hud.prompt.tick(FRAME)
	assert_signal_not_emitted(hud.prompt, "tapped_a_hold")


class _Fickle extends Interactable:
	var usable: Array[bool] = [true]

	func usable_by(_by: Node) -> bool:
		return usable[0]


# --- the bars ----------------------------------------------------------------------------------------

func test_a_bar_gives_way_to_a_card_in_steps_and_comes_back_once_it_has_gone() -> void:
	var plate := BossPlate.new()
	add_child_autofree(plate)
	var card := PanelContainer.new()
	card.position = NoteLabel.POSITION
	card.size = Vector2(NoteLabel.WIDTH, 60.0)
	card.add_to_group(NoteLabel.GROUP)
	card.hide()
	add_child_autofree(card)
	BossBar.place(plate, "La mar sube")
	plate.answer(FRAME, true)
	var step := func(frames: int) -> PackedFloat32Array:
		var ys := PackedFloat32Array()
		for _frame: int in frames:
			BossBar.place(plate, "La mar sube")
			plate.answer(FRAME, true)
			var pop := HudPop._on(plate)
			if pop != null:
				pop.step(FRAME)
			ys.append(plate.position.y + HudPop.offset_of(plate).y)
		return ys
	assert_eq((step.call(2) as PackedFloat32Array)[1], BossBar.TOP_PX, "nothing in the way")
	card.show()
	var down: PackedFloat32Array = step.call(30)
	var there: float = BossBar.top_px(plate, "La mar sube")
	assert_gte(there, card.get_global_rect().end.y)
	assert_lt(down[0], BossBar.TOP_PX + (there - BossBar.TOP_PX) * 0.3, "not there in one picture")
	assert_eq(down[20], there, "there in about a quarter of a second")
	assert_ne(down[10], there)
	for index: int in range(1, down.size()):
		assert_gte(down[index], down[index - 1], "always on its way")
		assert_eq(down[index], roundf(down[index]), "in whole pixels")
	card.hide()
	var up: PackedFloat32Array = step.call(40)
	assert_eq(up[6], there, "while the card's copy thins out, it waits")
	assert_eq(up[30], BossBar.TOP_PX, "and then it goes back")
	assert_eq(plate.get_global_rect().position.y, BossBar.TOP_PX, "to whoever keeps clear of it, its place at once")


func test_a_bar_that_comes_up_under_a_card_does_not_walk_there() -> void:
	var card := PanelContainer.new()
	card.position = NoteLabel.POSITION
	card.size = Vector2(NoteLabel.WIDTH, 60.0)
	card.add_to_group(NoteLabel.GROUP)
	add_child_autofree(card)
	var plate := BossPlate.new()
	add_child_autofree(plate)
	BossBar.place(plate, "La mar sube")
	assert_eq(HudPop.offset_of(plate), Vector2.ZERO)


# --- the calls ---------------------------------------------------------------------------------------

func test_a_call_keeps_off_whoever_stands_by_its_speaker_and_stays_on_its_side() -> void:
	var windows := CallWindows.new()
	add_child_autofree(windows)
	windows.set_process(false)
	var speaker := Node2D.new()
	speaker.position = Vector2(300.0, 200.0)
	add_child_autofree(speaker)
	var around: Array[Rect2] = [Rect2(293.0, 184.0, 14.0, 24.0), Rect2(270.0, 160.0, 14.0, 24.0), Rect2(320.0, 158.0, 14.0, 24.0)]
	windows.bodies = func() -> Array[Rect2]: return around
	windows.show_call(speaker, "Se observa humo. Se procede a la inspección del cayo. Colaboren con la autoridad.")
	var rect: Rect2 = windows.rect_of(0)
	assert_eq(CallWindows.covered_px(rect, around), 0.0, "%s covers nobody" % rect)
	assert_lt(rect.get_center().distance_to(speaker.position), 140.0, "and is still beside its speaker")
	var off: Vector2 = rect.position - speaker.position
	for _step: int in 40:
		speaker.position.x += 1.0
		for index: int in around.size():
			around[index].position.x += 1.0
		windows.tick(FRAME)
		assert_eq(windows.rect_of(0).position - speaker.position, off, "it follows them, always at the same side")


func test_a_call_from_off_the_screen_has_one_place_at_the_top() -> void:
	var windows := CallWindows.new()
	add_child_autofree(windows)
	windows.set_process(false)
	var speaker := Node2D.new()
	speaker.position = Vector2(200.0, 500.0)
	add_child_autofree(speaker)
	windows.show_call(speaker, "Alto. Quédense donde están.")
	var rect: Rect2 = windows.rect_of(0)
	assert_eq(rect.position.y, CallWindows.FAR_Y)
	assert_almost_eq(rect.get_center().x, CallWindows.VIEW.x / 2.0, 1.0)
	for at: Vector2 in [Vector2(-90.0, 380.0), Vector2(800.0, 100.0), Vector2(300.0, -60.0)]:
		speaker.position = at
		windows.tick(FRAME)
		assert_eq(windows.rect_of(0), rect, "wherever they are")
		assert_eq(windows.side_of(0), CallWindows.tail_side(windows._calls[0].anchor, rect), "with its tail toward them")
	speaker.position = Vector2(300.0, 4.0)
	windows.tick(FRAME)
	assert_eq(windows.rect_of(0), rect, "one that is only just coming in is still far")
	speaker.position = Vector2(300.0, 200.0)
	windows.tick(FRAME)
	assert_gt(windows.rect_of(0).position.y, rect.end.y, "over them, once they are here")


# As much of the talk panel as OwnVoice asks for.
class _OpenTalk extends Node:
	var session: CoopSession
	var open: bool = true

	func is_open() -> bool:
		return open
