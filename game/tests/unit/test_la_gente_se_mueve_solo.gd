extends GutTest
## la-gente-se-mueve (art-pass "Body gestures", "Player poses", "The oar is seen") with exactly 1 player,
## offline (no hosting, no port, no second peer): every composed look has every gesture, drawn from its own
## skin and shirt in palette colours; a lone player blinks and looks round while idle, faces and works what
## they hold interact on, swings, drinks and is hurt with their arms, rows from the paddle, swims with
## strokes and treads water, sits tied and naps seated; the heard frames are told by a signal; and none of it
## moves the body. The look is stepped by hand, so the times are exact.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const M := MovementStep.Move
const G := preload("res://scripts/art/body_gesture.gd")
const STEP_S: float = 1.0 / 60.0
const CELL: int = 32
const CATCHER_AT: Vector2 = Vector2(200.0, 200.0)
const GESTURES: Array[StringName] = [G.WORK, G.SWING, G.USE, G.HURT, G.TALK, G.CHEER, &"run", &"stroke", &"float", &"carry", &"sit", &"nap"]
## A boy and a woman with a belly besides the grown figures.
const LOOKS: Array[Array] = [
	[&"body_man", 2, &"outfit_tee_shorts", &"hair_0"], [&"body_woman", 1, &"outfit_tee_shorts", &"hair_2"],
	[&"body_man", 0, &"outfit_uniform", &"hair_cap"], [&"body_boy", 1, &"outfit_tee_shorts_boy", &"hair_yunior"],
	[&"body_woman_panza", 1, &"outfit_tee_shorts_panza", &"hair_marisol"],
]


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _session() -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)
	_look(me).set_process(false)
	return session


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


func _step(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		_look(body).step(STEP_S)


func _shown(body: PlayerBody) -> String:
	return String(_look(body).sprite.animation)


func _composed(row: Array) -> ComposedLook:
	var look := PlayerLookData.new()
	look.body_id = row[0]
	look.skin_row = row[1]
	look.outfit_id = row[2]
	look.hair_id = row[3]
	return LookComposer.compose(look)


# A frame's picture and its lowest opaque row's end.
func _picture(composed: ComposedLook, name: StringName, index: int) -> Image:
	var atlas := composed.frames.get_frame_texture(name, index) as AtlasTexture
	return composed.gesture_image.get_region(Rect2i(atlas.region))


func test_every_look_has_every_gesture_in_every_facing() -> void:
	for row: Array in LOOKS:
		var composed: ComposedLook = _composed(row)
		for gesture: StringName in GESTURES:
			for facing: String in ["down", "side", "up"]:
				var name := StringName("%s_%s" % [gesture, facing])
				assert_true(composed.frames.has_animation(name), "%s has %s" % [row[0], name])
		assert_true(composed.frames.has_animation(&"row_side"), "%s rows from the side" % row[0])
		assert_eq(composed.frames.get_frame_count(&"row_side"), G.ROW_FRAMES)
		assert_eq(composed.frames.get_frame_count(&"stroke_side"), 4)
		assert_eq(composed.frames.get_frame_count(&"run_side"), 6)


func test_a_gesture_is_painted_from_the_look_itself() -> void:
	var palette: Dictionary[int, bool] = {}
	var master: Image = ArtTuning.standard().master_palette.get_image()
	for y: int in master.get_height():
		for x: int in master.get_width():
			palette[PaletteSwap.rgb_key(master.get_pixel(x, y))] = true
	var ramps: Image = ArtTuning.standard().player_ramps.get_image()
	for shade: int in PaletteSwap.SHADES:
		palette[PaletteSwap.rgb_key(ramps.get_pixel(shade, PaletteSwap.KEY_ROW))] = true
	for row: Array in LOOKS:
		var image: Image = _composed(row).gesture_image
		var strange: int = 0
		var half: int = 0
		for y: int in image.get_height():
			for x: int in image.get_width():
				var color: Color = image.get_pixel(x, y)
				if color.a8 == 0:
					continue
				half += 1 if color.a8 < 255 else 0
				strange += 0 if palette.has(PaletteSwap.rgb_key(color)) else 1
		assert_eq(strange, 0, "%s: only palette colours" % row[0])
		assert_eq(half, 0, "%s: no half-seen pixel" % row[0])
	# The hand at the end of a struck arm is the look's own skin, the sleeve its own shirt.
	var skins: Image = ArtTuning.standard().skin_ramps.get_image()
	for row: Array in [LOOKS[0], LOOKS[2]]:
		var struck: Image = _picture(_composed(row), &"swing_side", 1)
		var used: Dictionary[int, bool] = {}
		for y: int in range(18, 22):
			for x: int in range(18, 28):
				if struck.get_pixel(x, y).a8 > 0:
					used[PaletteSwap.rgb_key(struck.get_pixel(x, y))] = true
		assert_true(used.has(PaletteSwap.rgb_key(skins.get_pixel(1, row[1]))), "%s strikes with a hand of skin row %d" % [row[0], row[1]])


func test_the_feet_stay_on_their_line() -> void:
	for row: Array in LOOKS:
		var composed: ComposedLook = _composed(row)
		for name: StringName in [&"blink_down", &"look_down", &"work_down", &"work_side", &"work_up", &"use_side", &"hurt_down", &"talk_up"]:
			for index: int in composed.frames.get_frame_count(name):
				assert_eq(_picture(composed, name, index).get_used_rect().end.y, 31, "%s %s[%d]" % [row[0], name, index])


func test_the_frames_stay_inside_the_budget() -> void:
	var tuning: ArtTuning = ArtTuning.standard()
	for name: StringName in GestureArt.standard().gestures:
		assert_lte(GestureArt.standard().frames(name).size(), tuning.max_unique_frames, String(name))
		assert_lte(float(GestureArt.standard().gestures[name][GestureArt.FPS]), tuning.max_fps, String(name))
		for frame: PackedInt32Array in GestureArt.standard().frames(name):
			assert_eq(frame.size(), GestureArt.FIELDS, String(name))


func test_a_body_left_standing_blinks_and_looks_round() -> void:
	var gesture := G.new(7)
	var seen: Dictionary[StringName, int] = {}
	var longest: float = 0.0
	var shut: float = 0.0
	for i: int in roundi(60.0 / STEP_S):
		gesture.step(STEP_S, true, false)
		seen[gesture.now] = seen.get(gesture.now, 0) + 1
		shut = shut + STEP_S if gesture.now == G.BLINK else 0.0
		longest = maxf(longest, shut)
	assert_gt(seen.get(G.BLINK, 0), 0, "a minute has blinks in it")
	assert_gt(seen.get(G.LOOK, 0), 0, "and a look to each side")
	assert_gt(seen.get(&"", 0), roundi(50.0 / STEP_S), "but mostly it just stands")
	assert_between(longest, 0.05, 0.2, "a blink is a blink")
	for i: int in roundi(30.0 / STEP_S):
		gesture.step(STEP_S, true, true)
		assert_eq(gesture.now, &"", "nobody looks round on the walk")
		if gesture.now != &"":
			break


func test_a_blow_beats_a_swing_and_a_swing_beats_a_drink() -> void:
	var gesture := G.new(1)
	gesture.play(G.USE)
	gesture.step(STEP_S, true, false)
	assert_eq(gesture.now, G.USE)
	gesture.play(G.SWING, Vector2(8.0, 0.0))
	gesture.step(STEP_S, true, false)
	assert_eq(gesture.now, G.SWING)
	gesture.play(G.HURT)
	gesture.step(STEP_S, true, true)
	assert_eq(gesture.now, G.HURT, "on the move too")
	gesture.play(G.SWING)
	gesture.step(STEP_S, true, false)
	assert_eq(gesture.now, G.HURT, "a blow is not cut short by a swing")
	for i: int in roundi(0.4 / STEP_S):
		gesture.step(STEP_S, true, false)
	assert_eq(gesture.now, &"", "and it ends")
	gesture.play(G.CHEER)
	gesture.step(STEP_S, false, false)
	assert_eq(gesture.now, &"", "nothing on a body that is down, crouched or in the water")


func test_a_lone_player_faces_and_works_what_they_take_down() -> void:
	var session := _session()
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	session.spawn_structure(GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData, CATCHER_AT).set_physics_process(false)
	me.position = CATCHER_AT + Vector2(8.0, 0.0)
	_step(me, 0.2)
	assert_eq(_shown(me).get_slice("_", 0) in ["idle", "blink"], true, "standing: %s" % _shown(me))
	var beats: Array[StringName] = []
	_look(me).gesture_beat.connect(func(gesture: StringName, _frame: int) -> void: beats.append(gesture))
	for i: int in roundi(1.4 / STEP_S):
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		me.advance(STEP_S)
		_look(me).step(STEP_S)
	assert_gt(me.work_fraction(), 0.0, "the take-down is under way")
	assert_eq(_shown(me), "work_side", "hands on it")
	assert_true(_look(me).sprite.flip_h, "turned to it, on their left")
	assert_gt(beats.count(G.WORK), 1, "each stroke is told, for the sounds")
	var stood: Vector2 = me.position
	me.intent = MoveIntent.new()
	me.advance(STEP_S)
	_step(me, 0.1)
	assert_ne(_shown(me), "work_side", "let go: the hands are free")
	assert_eq(me.position, stood, "and nothing moved the body")


func test_a_lone_player_drinks_is_hurt_and_swings_with_their_arms() -> void:
	var session := _session()
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	me.meters.thirst = 40.0
	_step(me, 0.2)
	me.meters.thirst = 70.0
	_step(me, 0.1)
	assert_eq(_shown(me), "use_down", "a drink")
	me.meters.health -= 12.0
	_step(me, 0.05)
	assert_eq(_shown(me), "hurt_down", "a blow")
	_step(me, 0.5)
	_look(me).bounce_swing(Vector2.LEFT)
	_step(me, 0.05)
	assert_eq(_shown(me), "swing_side", "a swing, turned to what it is aimed at")
	assert_true(_look(me).sprite.flip_h)
	_step(me, 0.5)
	_look(me).cheer()
	_step(me, 0.05)
	assert_eq(_shown(me), "cheer_side")


func test_a_sip_on_the_way_is_over_by_the_next_stop() -> void:
	var session := _session()
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	me.meters.thirst = 40.0
	_step(me, 0.2)
	me.meters.thirst = 70.0
	for i: int in 90:
		me.position += Vector2(1.0, 0.0)
		_look(me).step(STEP_S)
		assert_ne(_shown(me).get_slice("_", 0), "use", "the feet go on")
	var seen: Dictionary[String, bool] = {}
	for i: int in 90:
		_look(me).step(STEP_S)
		seen[_shown(me).get_slice("_", 0)] = true
	assert_false(seen.has("use"), "a second and a half later it is long drunk: %s" % [seen.keys()])


func test_no_need_shows_over_the_bed_they_sleep_in() -> void:
	var session := _session()
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	me.meters.thirst = 1.0
	_step(me, 0.5)
	assert_eq(_look(me).need, NeedTell.Need.PARCHED, "parched on their feet")
	me.rest_state = PlayerBody.REST_BED
	_step(me, 0.5)
	assert_eq(_look(me).need, NeedTell.Need.NONE, "asleep under the net, nobody is there to show it")
	me.rest_state = 0
	_step(me, 0.5)
	assert_eq(_look(me).need, NeedTell.Need.PARCHED, "up again, still parched")


func test_a_swing_at_nothing_goes_the_way_they_face() -> void:
	var session := _session()
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	for way: Vector2 in [Vector2.LEFT, Vector2.UP, Vector2.RIGHT, Vector2.DOWN]:
		_look(me).facing.turn(way * 16.0)
		session.show_swing(CoopSession.HOST_ID, Vector2.ZERO, false, "")
		var arc := me.get_child(me.get_child_count() - 1) as SwingArc
		assert_eq(arc.direction, way)
		assert_eq(_look(me).facing_way(), way, "and the body goes on facing it")
		arc.free()


func test_a_lone_rider_rows_with_an_oar_on_the_side_they_paddle() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := crossing.body_of(1)
	_look(body).set_process(false)
	var deck := crossing.deck_rect()
	for side: int in [CrossingSteer.EAST, CrossingSteer.WEST]:
		body.global_position = Vector2(deck.end.x - 6.0 if side == CrossingSteer.EAST else deck.position.x + 6.0, deck.get_center().y)
		CrossingRig.release(crossing, body)
		_step(body, 0.3)
		assert_eq(crossing.paddling_side(1), 0, "at the paddle, hands off it")
		CrossingRig.hold(crossing, body, 0.3)
		assert_eq(crossing.paddling_side(1), side)
		_step(body, 0.1)
		assert_eq(_shown(body), "row_side", "the oar is out")
		assert_eq(_look(body).sprite.flip_h, side == CrossingSteer.WEST, "over the side they paddle on")
		var frames: Dictionary[int, bool] = {}
		for i: int in 60:
			_look(body).step(STEP_S)
			frames[_look(body).sprite.frame] = true
		assert_eq(frames.size(), G.ROW_FRAMES, "a whole stroke in a second")
	CrossingRig.release(crossing, body)
	_step(body, 0.1)
	assert_ne(_shown(body), "row_side")


func test_the_second_crossing_under_way_rows_its_own_riders() -> void:
	# A squad can split over two vessels: each body is asked of the one it rides.
	var session := CrossingRig.make_session(self, 2)
	var crossings: Array[Crossing] = []
	for id: int in [1, 2]:
		var crossing := CrossingRig.launch_on(session, &"raft", [id] as Array[int], 100.0, 60.0)
		crossing.set_physics_process(false)
		crossings.append(crossing)
	for id: int in [1, 2]:
		var crossing := crossings[id - 1]
		var body := crossing.body_of(id)
		_look(body).set_process(false)
		var deck := crossing.deck_rect()
		body.global_position = Vector2(deck.position.x + 6.0, deck.get_center().y)
		CrossingRig.release(crossing, body)
		CrossingRig.hold(crossing, body, 0.3)
		assert_eq(crossing.paddling_side(id), CrossingSteer.WEST, "rider %d paddles" % id)
		_step(body, 0.1)
		assert_eq(_shown(body), "row_side", "and is seen to, on crossing %d" % id)


func test_a_tied_rider_sits_and_a_napper_sleeps_sitting() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := crossing.body_of(1)
	_look(body).set_process(false)
	crossing.tie(1)
	_step(body, 0.2)
	assert_eq(_shown(body), "sit_down", "tied to the raft")
	assert_eq((body.get_node(^"BodyLook") as BodyLook).head_anchor_y(), float(_look(body).composed.head_anchor(&"crouch")), "the name tag comes down with the head")
	crossing.untie(1)
	for state: int in [PlayerBody.REST_SIESTA, PlayerBody.REST_SLEEP, PlayerBody.REST_WAIT]:
		body.rest_state = state
		_step(body, 0.2)
		assert_eq(_shown(body), "nap_down", "rest state %d" % state)
	body.rest_state = PlayerBody.REST_TABLE
	_step(body, 0.2)
	assert_eq(_shown(body), "sit_down", "at the dominoes, awake")
	body.rest_state = 0
	_step(body, 0.2)
	assert_true(_shown(body).get_slice("_", 0) in ["idle", "blink"], "up again")


func test_the_body_names_the_keepers_states_by_value() -> void:
	var S := RestKeeper.State
	assert_eq(PlayerBody.REST_SIESTA, S.SIESTA as int)
	assert_eq(PlayerBody.REST_SLEEP, S.SLEEP as int)
	assert_eq(PlayerBody.REST_WAIT, S.WAIT as int)


func test_a_lone_swimmer_strokes_and_treads_water() -> void:
	var session := _session()
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	me.movement_state = M.SWIM
	var beats: Array[int] = []
	_look(me).gesture_beat.connect(func(gesture: StringName, frame: int) -> void:
		if gesture == &"stroke":
			beats.append(frame))
	for i: int in 40:
		me.position += Vector2(0.8, 0.0)
		# The strokes run on the sprite's own clock, so this turns it by hand.
		_look(me).sprite.frame = (i / 10) % 4
		_look(me).step(STEP_S)
	assert_eq(_shown(me), "stroke_side")
	assert_true(beats.has(1) and beats.has(3), "each arm's entry is told: %s" % [beats])
	_step(me, 0.3)
	assert_eq(_shown(me), "float_side", "holding still, it treads water")


func test_heavy_hands_are_drawn_full() -> void:
	var session := _session()
	var me: PlayerBody = session.body(CoopSession.HOST_ID)
	me.heavy_hands = true
	_step(me, 0.2)
	assert_eq(_shown(me), "carry_down")
	for i: int in 20:
		me.position += Vector2(0.6, 0.0)
		_look(me).step(STEP_S)
	assert_eq(_shown(me), "carry_side")
