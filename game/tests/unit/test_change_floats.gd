extends GutTest
## survival-meters "Change floats over the body" (damage-feedback design D9), with exactly 1 player,
## offline: a solo session and its RunHud, the floats stepped by hand. A meter that jumps at once
## floats its signed change in the meter's colour from just above the head, rising 12 px over 1 s;
## a cure floats "Sin" and the status; those born together stand 9 px apart; a hit (owner, Q3)
## and a drain float nothing.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const M := DataEnums.Meter
const FRAME: float = 1.0 / 60.0

var session: CoopSession
var hud: RunHud
var me: PlayerBody
var floats: ChangeFloats
var tuning: HurtCueTuning


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	session = SESSION_SCENE.instantiate() as CoopSession
	session.spawn_points = [Vector2(120.0, 120.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	floats = hud.floats
	floats.set_process(false)
	tuning = HurtCues.tuning()
	floats.step(FRAME)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _slot_of(item_id: StringName) -> int:
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == item_id:
			return i
	return -1


func _drink_coconut() -> void:
	me.inventory.add(&"knife", 1)
	me.inventory.add(&"coco", 1)
	assert_true(session.use_for(CoopSession.HOST_ID, _slot_of(&"coco"), 0, 0), "the coconut is drunk")


func _steps(seconds: float) -> void:
	for i: int in roundi(seconds / FRAME):
		floats.step(FRAME)


func test_a_solo_coconut_floats_two_lines_in_their_colours() -> void:
	me.meters.thirst = 50.0
	me.meters.hunger = 50.0
	floats.step(FRAME)
	_steps(tuning.float_s + 0.1)
	_drink_coconut()
	floats.step(FRAME)
	assert_eq(floats.texts_over(me), PackedStringArray(["+15 Sed", "+5 Hambre"]), "energy was full, so the meal's energy floats nothing")
	assert_eq(floats.color_of(me, "+15 Sed"), tuning.meter_colors[M.THIRST], "Sed's blue")
	assert_eq(floats.color_of(me, "+5 Hambre"), tuning.meter_colors[M.HUNGER])


func test_floats_sit_above_the_head_stack_rise_and_go() -> void:
	me.meters.thirst = 50.0
	me.meters.hunger = 50.0
	floats.step(FRAME)
	_steps(tuning.float_s + 0.1)
	_drink_coconut()
	floats.step(FRAME)
	var thirst: Rect2 = floats.rect_of(me, "+15 Sed")
	var hunger: Rect2 = floats.rect_of(me, "+5 Hambre")
	var canvas: Transform2D = me.get_global_transform_with_canvas()
	var head_y: float = (hud.world_to_hud(canvas * Vector2(0.0, (me.get_node(^"BodyLook") as BodyLook).head_y()))).y
	assert_lt(hunger.end.y, head_y, "just above the head")
	assert_almost_eq(hunger.position.y - thirst.position.y, tuning.float_stack_px, 0.01, "a row each, the first on top")
	_steps(tuning.float_s / 2.0)
	# letra-clara: the rise eases out, three quarters of it in the first half of the float's time.
	assert_almost_eq(thirst.position.y - floats.rect_of(me, "+15 Sed").position.y, tuning.float_rise_px * 0.75, 1.0, "risen 9 px halfway")
	assert_eq(ChangeFloats.alpha_at(0.5), 1.0, "still whole halfway")
	assert_lt(ChangeFloats.alpha_at(0.9), 0.5, "fading near its end")
	_steps(tuning.float_s / 2.0)
	assert_eq(floats.texts_over(me), PackedStringArray(), "gone at the end of its time")


# por-encima-de-lo-dicho: a drink with a line still over the head, first with the line up when the change
# comes and then said with the change already floating.
func test_a_float_keeps_clear_of_what_the_body_says() -> void:
	me.meters.thirst = 40.0
	floats.step(FRAME)
	_steps(tuning.float_s + 0.1)
	session.show_bubble(me, "Esa gaviota tiene más hambre que yo. O la espanto, o come ella.")
	await wait_process_frames(2)
	_drink_coconut()
	for look: int in 4:
		_steps(tuning.float_s / 5.0)
		var said: Rect2 = _said()
		assert_gt(said.size.y, 0.0, "the line is up")
		assert_false(floats.rect_of(me, "+15 Sed").intersects(said), "nothing written over the line: %s on %s" % [floats.rect_of(me, "+15 Sed"), said])
		assert_gt(floats.rect_of(me, "+15 Sed").size.y, 0.0)
	_steps(tuning.float_s)
	(me.find_children("*", "SpeechBubble", false, false)[0] as SpeechBubble).free()
	floats.float_over(me, "+1 Coco", Color.WHITE)
	floats.step(FRAME)
	var canvas: Transform2D = me.get_global_transform_with_canvas()
	assert_almost_eq(floats.rect_of(me, "+1 Coco").get_center().x, hud.world_to_hud(canvas.origin).x, 1.0)
	assert_lt(hud.world_to_hud(canvas.origin).y - floats.rect_of(me, "+1 Coco").end.y, 40.0, "with nothing said, right over the head again")
	session.show_bubble(me, "¡Una jutía!")
	await wait_process_frames(2)
	_steps(0.15)
	assert_false(floats.rect_of(me, "+1 Coco").intersects(_said()), "the float makes room for a line said under it")


# With the words at the very top of the picture there is no room over them.
func test_a_float_never_leaves_the_picture_to_make_room() -> void:
	me.meters.thirst = 40.0
	floats.step(FRAME)
	_steps(tuning.float_s + 0.1)
	session.show_bubble(me, "Esa gaviota tiene más hambre que yo. O la espanto, o come ella.")
	await wait_process_frames(2)
	var up: float = _said().position.y - 4.0
	floats.to_hud = func(at: Vector2) -> Vector2: return hud.world_to_hud(at) - Vector2(0.0, up)
	_drink_coconut()
	_steps(tuning.float_s / 2.0)
	assert_gte(floats.rect_of(me, "+15 Sed").position.y, 0.0, "in the picture, over the head")


# Where the HUD draws the line over the body, or an empty rect.
func _said() -> Rect2:
	for node: Node in me.find_children("*", "SpeechBubble", false, false):
		var drawn: Rect2 = (node as SpeechBubble).screen_rect()
		var from: Vector2 = hud.world_to_hud(drawn.position)
		return Rect2(from, hud.world_to_hud(drawn.end) - from)
	return Rect2()


func test_a_full_meter_floats_what_fit() -> void:
	me.meters.thirst = 94.0
	floats.step(FRAME)
	_steps(tuning.float_s + 0.1)
	_drink_coconut()
	floats.step(FRAME)
	assert_true(floats.texts_over(me).has("+6 Sed"), "only 6 fit: %s" % floats.texts_over(me))


func test_a_hit_floats_no_number() -> void:
	me.meters.harm(25.0, &"reef_shark")
	floats.step(FRAME)
	assert_eq(floats.texts_over(me), PackedStringArray(), "owner Q3: the blink, the edges and the chunk show it")


func test_a_cure_floats_its_status() -> void:
	me.meters.set_status(DataEnums.Status.BLEEDING, true)
	floats.step(FRAME)
	_steps(0.2)
	me.meters.set_status(DataEnums.Status.BLEEDING, false)
	floats.step(FRAME)
	assert_eq(floats.texts_over(me), PackedStringArray(["Sin sangrado"]))
	assert_eq(floats.color_of(me, "Sin sangrado"), tuning.cure_color)


func test_a_drain_floats_nothing() -> void:
	me.meters.thirst = 0.0
	floats.step(FRAME)
	_steps(tuning.float_s + 0.1)
	assert_eq(floats.texts_over(me), PackedStringArray(), "the -100 Sed of emptying thirst at once has gone")
	var rest := MeterContext.new()
	for i: int in 180:
		me.meters.tick(FRAME, rest)
		floats.step(FRAME)
		assert_eq(floats.texts_over(me), PackedStringArray(), "frame %d" % i)


func test_nothing_floats_while_a_screen_is_over_the_run() -> void:
	hud.set_screen_shown(true)
	me.meters.thirst = 50.0
	floats.step(FRAME)
	_steps(tuning.float_s + 0.1)
	_drink_coconut()
	floats.step(FRAME)
	assert_eq(floats.shown_count(), 0)
	hud.set_screen_shown(false)


## el-ingles-al-dia: a player at the edge of the picture reads the whole float; one off it does not
## leave words stuck to the edge.
func test_a_float_at_the_edge_of_the_picture_is_read_whole() -> void:
	var view: float = ChangeFloats.VIEW_WIDTH_PX
	me.meters.thirst = 50.0
	floats.step(FRAME)
	_steps(tuning.float_s + 0.1)
	_drink_coconut()
	for x: float in [2.0, view / 2.0, view - 2.0]:
		floats.to_hud = func(_point: Vector2) -> Vector2: return Vector2(x, 200.0)
		floats.step(FRAME)
		var rect: Rect2 = floats.rect_of(me, "+15 Sed")
		assert_gt(rect.size.x, 20.0, "it is drawn")
		assert_between(rect.position.x, 0.0, view - rect.size.x, "whole on the view with the player at %.0f" % x)
	assert_eq(ChangeFloats.left_of(320.0, 100.0), 270.0, "centred while there is room")
	assert_eq(ChangeFloats.left_of(630.0, 176.0), 464.0, "moved in from the right edge")
	assert_eq(ChangeFloats.left_of(-20.0, 100.0), -70.0, "a body off the picture keeps its floats there")


# cada-uno-en-su-renglon: "-9 Energía" over two riders side by side, one written on the other.
func _beside(way: Vector2) -> PlayerBody:
	session._add_player(7)
	var friend: PlayerBody = session.body(7)
	friend.player_input.enabled = false
	friend.global_position = me.global_position + way
	floats.step(FRAME)
	_steps(tuning.float_s + 0.1)
	return friend


func test_two_bodies_side_by_side_float_on_rows_of_their_own() -> void:
	var friend: PlayerBody = _beside(Vector2(12.0, 0.0))
	for body: PlayerBody in [me, friend] as Array[PlayerBody]:
		floats.float_over(body, "-9 Energía", Color.WHITE)
		floats.float_over(body, "+1 Coco", Color.WHITE)
	for look: int in 6:
		_steps(tuning.float_s / 8.0)
		var rows: Array[float] = []
		for body: PlayerBody in [me, friend] as Array[PlayerBody]:
			for text: String in ["-9 Energía", "+1 Coco"] as Array[String]:
				rows.append(floats.rect_of(body, text).position.y)
		rows.sort()
		for i: int in range(1, rows.size()):
			assert_gte(rows[i] - rows[i - 1], tuning.float_stack_px - 0.01, "a row each: %s" % [rows])


func test_a_friend_farther_off_moves_no_float() -> void:
	var friend: PlayerBody = _beside(Vector2(80.0, 0.0))
	for body: PlayerBody in [me, friend] as Array[PlayerBody]:
		floats.float_over(body, "-9 Energía", Color.WHITE)
	_steps(tuning.float_s / 4.0)
	assert_almost_eq(floats.rect_of(friend, "-9 Energía").position.y, floats.rect_of(me, "-9 Energía").position.y, tuning.float_stack_px / 2.0, "a name tag's height apart at most")


# las-letras-en-su-sitio: "-10 Energía" was written on the name of the friend whom the rock had hurt.
func test_the_name_that_comes_with_a_hurt_has_its_room_under_what_floats() -> void:
	var friend: PlayerBody = _beside(Vector2(80.0, 0.0))
	var tag := friend.get_node(^"NameTag") as NameTag
	assert_false(tag.visible, "whole, they have no name over them")
	friend.meters.health = 70.0
	floats.float_over(friend, "-10 Energía", Color.WHITE)
	floats.step(FRAME)
	tag.refresh()
	assert_true(tag.visible, "hurt, they do")
	var name_top: Vector2 = floats.to_hud.call(friend.get_global_transform_with_canvas() * Vector2(0.0, tag.position.y + tag.label.position.y))
	assert_lte(floats.rect_of(friend, "-10 Energía").end.y, name_top.y, "over the name from its first frame")


# las-letras-en-su-sitio: nor is what the rider beside them lost.
func test_a_hurt_friends_name_is_not_written_on_by_the_floats_of_who_stands_beside_them() -> void:
	var friend: PlayerBody = _beside(Vector2(-14.0, 0.0))
	var tag := friend.get_node(^"NameTag") as NameTag
	friend.meters.health = 70.0
	for body: PlayerBody in [me, friend] as Array[PlayerBody]:
		floats.float_over(body, "-10 Energía", Color.WHITE)
	floats.step(FRAME)
	tag.refresh()
	var canvas: Transform2D = tag.get_global_transform_with_canvas()
	var words: Rect2 = canvas * Rect2(tag.name_rect().position - tag.global_position, tag.name_rect().size)
	assert_gt(words.size.x, 10.0, "a name of some letters: %s" % tag.label.text)
	assert_false(floats.rect_of(me, "-10 Energía").intersects(words), "%s over the name %s" % [floats.rect_of(me, "-10 Energía"), words])
	assert_false(floats.rect_of(friend, "-10 Energía").intersects(words))


func test_solo_nobody_beside_leaves_the_floats_over_the_head() -> void:
	floats.float_over(me, "-9 Energía", Color.WHITE)
	floats.step(FRAME)
	var head: Vector2 = hud.world_to_hud(me.get_global_transform_with_canvas() * Vector2(0.0, floats._top_of(me)))
	assert_between(head.y - floats.rect_of(me, "-9 Energía").end.y, 0.0, tuning.float_stack_px / 2.0, "right over the head")
