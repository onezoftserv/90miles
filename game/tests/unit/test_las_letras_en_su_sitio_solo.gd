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
	assert_false(press.keeps(me, 32.0), "thrown off the raft with the key down: nothing is being plugged")
	assert_eq(press.progress(), 0.0)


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
