extends GutTest
## body-tells: "Meter idles" (the worst need on a standing body), "Death moment" (the fall, the
## still hold, the mix duck, the "go get them" cue), "Heat haze steps" and "Leak drip". The solo
## tests run with exactly 1 player, offline; the cue's tests add a second body to the same session.
## Everything is drawing or mix: each test that could change the simulation checks it did not.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const N := NeedTell.Need
const P := PlayerPose.Pose
const K := CrossingBeat.Kind
const FRAME: float = 1.0 / 60.0

var tuning: BodyTellTuning = BodyTellTuning.standard()
var session: CoopSession
var hud: RunHud
var me: PlayerBody
var look: PlayerLook


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	HurtCues.reduce_flashes = false


func after_each() -> void:
	HurtCues.reduce_flashes = false
	MixDuck.apply(0.0)
	FixtureRoutes.take_out()
	WeatherManager.stop()
	NetManager.leave()


# A session of `players` bodies (peer ids 1, 2, ...) and peer 1's HUD, everything stepped by hand.
func _start(players: int = 1) -> void:
	session = CrossingRig.make_session(self, players)
	me = session.body(1)
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, players == 1)
	hud.set_process(false)
	hud.body_tells.set_process(false)
	look = me.get_node(^"Look") as PlayerLook
	look.set_process(false)
	look.step(FRAME)


func _frames(seconds: float) -> void:
	for i: int in roundi(seconds / FRAME):
		look.step(FRAME)
		hud.refresh()
		hud.body_tells.step(FRAME)


# The gesture on show, by its name without the way it faces ("stand" or "idle" when the pose itself shows).
func _gesture() -> String:
	return String(look.sprite.animation).get_slice("_", 0)


func _well() -> void:
	me.meters.thirst = 100.0
	me.meters.hunger = 100.0
	me.meters.energy = 100.0
	me.meters.morale = 100.0
	me.meters.heat = 0.0


func _look_of(body: PlayerBody) -> PlayerLook:
	var other := body.get_node(^"Look") as PlayerLook
	other.set_process(false)
	return other


# --- the numbers ------------------------------------------------------------------------------

func test_the_numbers_are_data() -> void:
	assert_not_null(tuning)
	assert_eq(tuning.haze_steps.size(), 3, "three steps before sunstroke")
	assert_eq(tuning.haze_alphas.size(), tuning.haze_steps.size())
	assert_eq(tuning.haze_edges_px.size(), tuning.haze_steps.size())
	for i: int in range(1, tuning.haze_steps.size()):
		assert_gt(tuning.haze_steps[i], tuning.haze_steps[i - 1], "the steps rise")
		assert_gt(tuning.haze_alphas[i], tuning.haze_alphas[i - 1], "each step is stronger")
	assert_lt(tuning.haze_steps[tuning.haze_steps.size() - 1], 1.0, "the last step is before sunstroke")
	assert_lte(tuning.haze_alphas[tuning.haze_alphas.size() - 1], 0.4, "a faint wash, never a curtain")
	assert_lt(tuning.duck_db, 0.0)
	assert_gt(tuning.hold_s, 0.0)
	assert_lte(1.0 / BodyGesture.NEED_FRAME_S, 4.0, "a body that asks for something moves slowly")


# --- meter idles ------------------------------------------------------------------------------

func test_the_worst_need_wins() -> void:
	var meters := SurvivalMeters.new()
	autofree(meters)
	assert_eq(NeedTell.worst(meters, tuning), N.NONE, "a fresh body shows nothing")
	meters.thirst = tuning.thirst_below - 5.0
	assert_eq(NeedTell.worst(meters, tuning), N.PARCHED)
	meters.hunger = 1.0
	assert_eq(NeedTell.worst(meters, tuning), N.HUNGRY, "the deeper need wins")
	meters.thirst = 0.0
	assert_eq(NeedTell.worst(meters, tuning), N.PARCHED)
	meters.thirst = 100.0
	meters.hunger = 100.0
	meters.energy = tuning.energy_below - 1.0
	assert_eq(NeedTell.worst(meters, tuning), N.EXHAUSTED)
	meters.energy = 100.0
	meters.morale = tuning.morale_below - 1.0
	assert_eq(NeedTell.worst(meters, tuning), N.SLUMPED)
	meters.morale = 100.0
	meters.heat = meters.tuning.sunstroke_at * (tuning.heat_share_above + 0.1)
	assert_eq(NeedTell.worst(meters, tuning), N.OVERHEATED)
	meters.heat = meters.tuning.sunstroke_at * tuning.heat_share_above
	assert_eq(NeedTell.worst(meters, tuning), N.NONE, "at the line is not past it")


func test_the_dead_and_the_downed_show_no_need() -> void:
	var meters := SurvivalMeters.new()
	autofree(meters)
	meters.thirst = 0.0
	meters.downed = true
	assert_eq(NeedTell.worst(meters, tuning), N.NONE)
	meters.downed = false
	meters.last_stand = true
	assert_eq(NeedTell.worst(meters, tuning), N.NONE)
	meters.last_stand = false
	meters.dead = true
	assert_eq(NeedTell.worst(meters, tuning), N.NONE)


func test_two_close_needs_do_not_swap_every_frame() -> void:
	var meters := SurvivalMeters.new()
	autofree(meters)
	var tell := NeedTell.new(tuning)
	meters.thirst = 10.0
	assert_eq(tell.observe(meters, FRAME), N.PARCHED, "a first need shows at once")
	meters.hunger = 5.0
	assert_eq(tell.observe(meters, FRAME), N.PARCHED, "the swap waits out the hold")
	assert_eq(tell.observe(meters, tuning.need_hold_s), N.HUNGRY)
	meters.hunger = 100.0
	meters.thirst = 100.0
	assert_eq(tell.observe(meters, FRAME), N.NONE, "a need met goes at once")


func test_a_solo_player_standing_parched_holds_their_throat() -> void:
	_start()
	assert_eq(session.peer_ids().size(), 1, "exactly one offline player")
	assert_eq(look.need, N.NONE)
	assert_false(BodyGesture.NEED_ORDER.has(StringName(_gesture())))
	var before: Vector2 = me.global_position
	me.meters.thirst = 5.0
	_frames(0.1)
	assert_eq(look.pose, P.STANDING)
	assert_eq(look.need, N.PARCHED)
	assert_eq(_gesture(), "thirst")
	assert_eq(me.global_position, before, "the body is where it was")
	assert_eq(me.meters.thirst, 5.0, "and the meter is not touched")
	# Drinking takes the hand away.
	me.meters.thirst = 90.0
	_frames(0.1)
	assert_eq(look.need, N.NONE)
	assert_ne(_gesture(), "thirst")


func test_each_need_is_a_gesture_of_its_own_and_goes_through_all_its_frames() -> void:
	_start()
	var seen: Dictionary[String, int] = {}
	var cases: Dictionary[int, Callable] = {
		N.PARCHED: func() -> void: me.meters.thirst = 1.0,
		N.HUNGRY: func() -> void: me.meters.hunger = 1.0,
		N.EXHAUSTED: func() -> void: me.meters.energy = 1.0,
		N.SLUMPED: func() -> void: me.meters.morale = 1.0,
		N.OVERHEATED: func() -> void: me.meters.heat = me.meters.tuning.sunstroke_at * 0.95,
	}
	for need: int in cases:
		_well()
		_frames(1.0)
		assert_eq(look.need, N.NONE)
		cases[need].call()
		_frames(0.05)
		assert_eq(look.need, need, N.keys()[need])
		var gesture: StringName = NeedTell.GESTURES[need]
		assert_eq(_gesture(), String(gesture))
		assert_eq(look.sprite.offset, PlayerPose.sprite_offset(P.STANDING), "the frames bend it, not the node")
		var frames: Dictionary[int, bool] = {}
		for i: int in ceili(BodyGesture.NEED_ORDER[gesture].size() * BodyGesture.NEED_FRAME_S / FRAME):
			look.step(FRAME)
			frames[look.sprite.frame] = true
		assert_eq(frames.size(), look.sprite.sprite_frames.get_frame_count(look.sprite.animation), "every frame of %s: %s" % [gesture, frames.keys()])
		seen[_gesture()] = need
	assert_eq(seen.size(), cases.size(), "five different gestures")


func test_every_need_is_drawn_from_the_front_the_side_and_behind_on_every_look() -> void:
	for slot: int in NetPeers.MAX_PLAYERS:
		var frames: SpriteFrames = LookComposer.compose(BodyArt.standard().look_for_slot(slot)).frames
		for need: NeedTell.Need in NeedTell.GESTURES:
			for row: StringName in [&"down", &"side", &"up"]:
				assert_true(frames.has_animation(BodyGesture.animation(NeedTell.GESTURES[need], row)), "%s %s" % [N.keys()[need], row])


func test_work_talk_and_a_heavy_load_come_before_a_need() -> void:
	_start()
	me.meters.hunger = 1.0
	_frames(0.1)
	assert_eq(_gesture(), "hunger")
	look.gesture.play(BodyGesture.USE)
	_frames(0.1)
	assert_eq(_gesture(), "use", "what they eat goes to the mouth")
	_frames(1.0)
	assert_eq(_gesture(), "hunger", "and a bite was not enough")
	me.heavy_hands = true
	_frames(0.1)
	assert_ne(_gesture(), "hunger", "both arms are round what they carry")


func test_a_walking_body_shows_no_need() -> void:
	_start()
	me.meters.hunger = 1.0
	_frames(0.1)
	assert_eq(look.need, N.HUNGRY)
	for i: int in 12:
		me.global_position += Vector2(1.0, 0.0)
		look.step(FRAME)
	assert_eq(look.pose, P.WALK)
	assert_eq(look.need, N.NONE, "the tell is an idle pose")
	assert_eq(look.sprite.offset, PlayerPose.sprite_offset(P.WALK))


# --- death moment -----------------------------------------------------------------------------

func test_a_solo_death_falls_lies_still_and_ducks_the_mix() -> void:
	_start()
	var moments: Array = []
	hud.body_tells.moment_started.connect(func(peer_id: int, dead: bool) -> void: moments.append([peer_id, dead]))
	_frames(0.1)
	assert_eq(MixDuck.bus_db(), 0.0, "the mix as it is")
	assert_false(look.falling())
	me.meters.dead = true
	_frames(FRAME)
	assert_eq(moments, [[1, true]], "one moment, for the death")
	assert_eq(look.pose, P.DEAD)
	assert_true(look.falling(), "the figure falls")
	assert_string_starts_with(String(look.sprite.animation), "idle_", "still its standing frame while it turns")
	_frames(tuning.fall_s / 2.0)
	var mid: float = absf(look.sprite.rotation)
	assert_gt(mid, 0.0)
	assert_lt(mid, PI / 2.0)
	assert_lt(MixDuck.bus_db(), 0.0, "the mix ducks")
	_frames(tuning.fall_s)
	assert_false(look.falling())
	assert_eq(look.sprite.rotation, 0.0)
	assert_eq(look.sprite.animation, &"dead", "then it lies")
	assert_true(look.held_still())
	assert_almost_eq(MixDuck.bus_db(), tuning.duck_db, 0.01, "held down for the hold")
	_frames(tuning.hold_s + tuning.duck_out_s + 0.2)
	assert_false(look.held_still())
	assert_almost_eq(MixDuck.bus_db(), 0.0, 0.01, "and the mix comes back")
	assert_eq(hud.body_tells.cue_points().size(), 0, "alone there is nobody to send")
	assert_eq(moments.size(), 1, "no second moment")


func test_a_body_first_seen_down_does_not_fall_or_duck() -> void:
	session = CrossingRig.make_session(self, 2)
	var other := session.body(2)
	other.meters.downed_time_left_s = 60.0
	other.meters.downed = true
	var other_look := _look_of(other)
	other_look._was_upright = false
	other_look.step(FRAME)
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, false)
	hud.set_process(false)
	hud.body_tells.set_process(false)
	hud.body_tells.step(FRAME)
	assert_false(hud.body_tells.cue_on(2), "a late view starts no moment")
	assert_eq(MixDuck.bus_db(), 0.0)


func test_a_downed_teammate_gets_the_cue_and_their_pointer_is_emphasised() -> void:
	_start(2)
	var other := session.body(2)
	var other_look := _look_of(other)
	other_look.step(FRAME)
	other.global_position = me.global_position + Vector2(40.0, 0.0)
	_frames(0.1)
	assert_false(hud.body_tells.cue_on(2))
	other.meters.downed_time_left_s = 60.0
	other.meters.downed = true
	other_look.step(FRAME)
	_frames(FRAME)
	assert_true(other_look.falling(), "they fall on this peer's screen")
	assert_true(hud.body_tells.cue_on(2), "go get them")
	assert_true(hud.teammate_pointers.emphasised(2), "through the pointers' own emphasis")
	assert_lt(MixDuck.bus_db(), 0.0)
	assert_false(hud.body_tells.holds_view(), "a teammate's fall never holds the local view")
	# Out of view: the pointer carries it, larger; the chevron is only for a teammate in view.
	other.global_position = me.global_position + Vector2(3000.0, 0.0)
	_frames(FRAME)
	var mark := hud.teammate_pointers.pointer_of(2)
	assert_not_null(mark)
	if mark != null:
		assert_true(mark.downed)
		assert_true(mark.emphasised)
	assert_eq(hud.body_tells.cue_points().size(), 0)
	# Stood up again: the cue ends.
	other.meters.downed = false
	_frames(FRAME)
	assert_false(hud.body_tells.cue_on(2))
	assert_false(hud.teammate_pointers.pointer_of(2).emphasised)


# la-mano-al-que-cayo: the chevron over a fallen friend stood on what somebody was saying right there.
func test_the_chevron_stands_over_what_is_being_said() -> void:
	_start(2)
	var other := session.body(2)
	other.global_position = me.global_position + Vector2(8.0, 0.0)
	_frames(0.1)
	other.meters.downed_time_left_s = 60.0
	other.meters.downed = true
	_frames(FRAME)
	var bare: Array[Vector2] = hud.body_tells.cue_points()
	assert_eq(bare.size(), 1)
	session.show_bubble(me, "Si no descansas no llegas, decía la vieja. Y hay que llegar.", null, 30.0)
	await wait_process_frames(3)
	var plates: Array[Rect2] = hud.floats.written()
	assert_gt(plates.size(), 0, "something is written")
	var tips: Array[Vector2] = hud.body_tells.cue_points()
	assert_eq(tips.size(), 1)
	assert_lt(tips[0].y, bare[0].y, "it moved up")
	for plate: Rect2 in plates:
		assert_false(plate.intersects(Rect2(tips[0] - Vector2(4.0, 9.0), Vector2(9.0, 10.0))), "clear of %s" % plate)


# cada-mano-con-lo-suyo: it was drawn on the name of whoever stood right behind them.
func test_the_chevron_stands_over_a_friends_name() -> void:
	_start(3)
	var other := session.body(2)
	var near := session.body(3)
	near.global_position = me.global_position + Vector2(800.0, 0.0)
	other.global_position = me.global_position + Vector2(40.0, 40.0)
	_frames(0.1)
	other.meters.downed_time_left_s = 60.0
	other.meters.downed = true
	_frames(FRAME)
	var bare: Array[Vector2] = hud.body_tells.cue_points()
	assert_eq(bare.size(), 1)
	near.global_position = other.global_position + Vector2(0.0, 14.0)
	(near.get_node(^"NameTag") as NameTag).player_name = "Papo"
	near.meters.health = 50.0
	await wait_process_frames(3)
	var names: Array[Rect2] = hud.name_rects()
	assert_eq(names.size(), 1, "a name is read")
	var tips: Array[Vector2] = hud.body_tells.cue_points()
	assert_eq(tips.size(), 1)
	assert_lt(tips[0].y, bare[0].y, "it moved up")
	for plate: Rect2 in names:
		assert_false(plate.intersects(Rect2(tips[0] - Vector2(4.0, 9.0), Vector2(9.0, 10.0))), "clear of %s" % plate)


# cada-nombre-se-lee: a crab at their feet has its name a row over theirs, where the chevron went.
func test_the_chevron_stands_over_a_crabs_name() -> void:
	_start(3)
	var other := session.body(2)
	other.global_position = me.global_position + Vector2(40.0, 40.0)
	_frames(0.1)
	other.meters.health = 0.0
	other.meters.downed_time_left_s = 60.0
	other.meters.downed = true
	session.body(3).meters._die(DeathCause.OTHER)
	_frames(FRAME)
	var crabs := Cangrejos.of(session)
	assert_true(crabs.answer(3, Cangrejos.Ask.COME, 2))
	crabs.step(0.2)
	for _frame: int in 80:
		crabs.looks[3]._process(FRAME)
	await wait_process_frames(3)
	assert_true(crabs.looks[3].is_named())
	var names: Array[Rect2] = hud.name_rects()
	assert_eq(names.size(), 2, "both names are read")
	assert_false(names[0].intersects(names[1]))
	var tips: Array[Vector2] = hud.body_tells.cue_points()
	assert_eq(tips.size(), 1)
	for plate: Rect2 in names:
		assert_false(plate.intersects(Rect2(tips[0] - Vector2(4.0, 9.0), Vector2(9.0, 10.0))), "clear of %s" % plate)


# cada-mano-con-lo-suyo: it stood over whoever was already dragging them away.
func test_the_chevron_goes_with_the_figure_of_who_is_dragged() -> void:
	_start(2)
	var other := session.body(2)
	other.global_position = me.global_position + Vector2(40.0, 40.0)
	_frames(0.1)
	other.meters.downed_time_left_s = 60.0
	other.meters.downed = true
	_frames(FRAME)
	var bare: Array[Vector2] = hud.body_tells.cue_points()
	assert_eq(bare.size(), 1)
	_look_of(other).acts.drag.behind = Vector2(-18.0, 6.0)
	assert_eq(DragLook.off_of(other), Vector2(-18.0, 6.0))
	var tips: Array[Vector2] = hud.body_tells.cue_points()
	assert_eq(tips.size(), 1)
	assert_almost_eq(tips[0] - bare[0], (hud.world_to_hud(Vector2(-18.0, 6.0)) - hud.world_to_hud(Vector2.ZERO)) * other.get_global_transform_with_canvas().get_scale(), Vector2(1.0, 1.0), "over the figure on the sand")
	# la-ultima-mirada: and with one who hangs on a hull's side, drawn off their place.
	_look_of(other).acts.drag.behind = Vector2.ZERO
	_look_of(other).beside_px = Vector2(14.0, 0.0)
	assert_almost_eq(hud.body_tells.cue_points()[0].x - bare[0].x, hud.world_to_hud(Vector2(14.0, 0.0)).x - hud.world_to_hud(Vector2.ZERO).x, 1.0)


func test_the_cue_runs_out() -> void:
	_start(2)
	var other := session.body(2)
	_frames(0.1)
	other.meters.downed_time_left_s = 600.0
	other.meters.downed = true
	_frames(FRAME)
	assert_true(hud.body_tells.cue_on(2))
	hud.body_tells.step(tuning.cue_s + 0.1)
	hud.teammate_pointers.tick(tuning.cue_s + 0.1)
	assert_false(hud.body_tells.cue_on(2), "the cue is a moment, the pointer's blink stays")
	assert_false(hud.teammate_pointers.emphasised(2))


func test_in_coop_the_view_rests_on_the_own_body_before_watching() -> void:
	_start(2)
	_frames(0.1)
	me.meters.dead = true
	hud.refresh()
	assert_true(hud.body_tells.holds_view(), "the frame of the death already holds")
	assert_null(hud.spectate.watched(), "not watching yet")
	_frames(tuning.view_hold_s + 0.1)
	assert_false(hud.body_tells.holds_view())
	assert_eq(hud.spectate.watched(), session.body(2), "then the view turns to the teammate")


# --- heat haze --------------------------------------------------------------------------------

func test_the_haze_steps_before_sunstroke() -> void:
	assert_eq(tuning.haze_step(0.0, 100.0), 0)
	assert_eq(tuning.haze_step(49.0, 100.0), 0)
	assert_eq(tuning.haze_step(50.0, 100.0), 1)
	assert_eq(tuning.haze_step(74.0, 100.0), 1)
	assert_eq(tuning.haze_step(75.0, 100.0), 2)
	assert_eq(tuning.haze_step(90.0, 100.0), 3)
	assert_eq(tuning.haze_step(99.0, 100.0), 3)
	assert_eq(tuning.haze_step(40.0, 80.0), 1, "shares of the sunstroke level, not of 100")
	assert_eq(tuning.haze_alpha(0), 0.0)


func test_a_solo_player_heating_up_sees_the_haze_rise_in_steps() -> void:
	_start()
	var haze: HeatHaze = hud.body_tells.haze
	var top: float = me.meters.tuning.sunstroke_at
	_frames(0.1)
	assert_false(haze.visible, "cool: nothing")
	var last: float = 0.0
	for step: int in range(1, tuning.haze_steps.size() + 1):
		me.meters.heat = top * tuning.haze_steps[step - 1] + 0.5
		_frames(FRAME)
		assert_eq(haze.haze_step(), step)
		assert_lt(haze.alpha(), tuning.haze_alpha(step), "a step fades in, it never flashes")
		_frames(2.0)
		assert_almost_eq(haze.alpha(), tuning.haze_alpha(step), 0.001)
		assert_gt(haze.alpha(), last)
		assert_true(haze.visible)
		assert_true(haze.shimmering())
		last = haze.alpha()
	assert_lt(haze.get_index(), hud.body_tells.get_child_count(), "its own layer")
	assert_false(hud.meters.animo_veil().visible, "the Ánimo veil is left alone")
	assert_eq(hud.body_tells.get_index(), 0, "under every HUD window")
	# Sunstroke: the blur says it; the haze goes.
	me.meters.sunstroke = true
	_frames(3.0)
	assert_eq(haze.haze_step(), 0)
	assert_false(haze.visible)
	me.meters.sunstroke = false
	me.meters.heat = 0.0
	_frames(3.0)
	assert_false(haze.visible)


func test_reduce_flashes_holds_the_haze_still() -> void:
	_start()
	HurtCues.reduce_flashes = true
	me.meters.heat = me.meters.tuning.sunstroke_at * 0.95
	_frames(2.0)
	var haze: HeatHaze = hud.body_tells.haze
	assert_true(haze.visible, "the wash still shows")
	assert_false(haze.shimmering(), "but nothing moves")


func test_the_haze_goes_under_a_screen() -> void:
	_start()
	me.meters.heat = me.meters.tuning.sunstroke_at * 0.95
	_frames(2.0)
	assert_true(hud.body_tells.haze.visible)
	hud.screen_shown = true
	_frames(FRAME)
	assert_false(hud.body_tells.haze.visible)


# --- leak drip --------------------------------------------------------------------------------

func test_a_solo_crossing_marks_each_open_leak_on_the_deck_and_by_the_chip() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 120.0)
	session = crossing.session()
	assert_eq(session.peer_ids().size(), 1, "exactly one offline player")
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	hud.set_process(false)
	hud.body_tells.set_process(false)
	var hazards := crossing.get_node(^"Hazards") as CrossingHazards
	await wait_process_frames(2)
	hud.refresh()
	hud.body_tells.step(FRAME)
	assert_eq(hazards.leak_marks().size(), 0)
	assert_eq(hud.body_tells.leak_drops(), 0, "a dry raft shows no drop")
	var integrity: float = crossing.integrity.value
	crossing.leaks.open(0, true, crossing.tuning.max_leaks)
	crossing.leaks.open(0, false, crossing.tuning.max_leaks)
	hud.refresh()
	hud.body_tells.step(FRAME)
	assert_eq(crossing.leaks.list.size(), 2)
	var marks: Array[Vector2] = hazards.leak_marks()
	var spots: Array[Vector2] = hazards.shown_leaks()
	assert_eq(marks.size(), 2, "a drop over each leak")
	for i: int in marks.size():
		assert_almost_eq(marks[i].x + LeakMarks.SIZE.x / 2.0, spots[i].x, 1.01, "centred over its leak")
		assert_lt(marks[i].y + LeakMarks.SIZE.y, spots[i].y, "above it")
	assert_true(hud.raft_chip.visible, "the chip shows the vessel at sea")
	assert_eq(hud.body_tells.open_leaks(), 2)
	assert_eq(hud.body_tells.leak_drops(), 2, "and a drop per leak beside the chip")
	var start: Vector2 = hud.body_tells.leak_start()
	var chip: Rect2 = hud.raft_chip.get_rect()
	assert_gt(start.x, chip.end.x, "right of the chip")
	assert_true(start.y >= chip.position.y and start.y + LeakMarks.SIZE.y <= chip.end.y, "on its row")
	for window: Rect2 in hud.panel_rects():
		for i: int in 2:
			assert_false(Rect2(LeakMarks.place(start, i), LeakMarks.SIZE).intersects(window), "off every window")
	assert_eq(crossing.integrity.value, integrity, "drawing drains nothing")
	# Plugged: the marks go.
	crossing.leaks.plug(int(crossing.leaks.list[0]["id"]))
	hud.refresh()
	hud.body_tells.step(FRAME)
	assert_eq(hazards.leak_marks().size(), 1)
	assert_eq(hud.body_tells.leak_drops(), 1)


func test_the_drops_by_the_chip_stop_at_the_most() -> void:
	assert_eq(LeakMarks.shown_count(0, 6), 0)
	assert_eq(LeakMarks.shown_count(3, 6), 3)
	assert_eq(LeakMarks.shown_count(9, 6), 6)
	assert_eq(LeakMarks.place(Vector2(10.0, 4.0), 2), Vector2(10.0 + 2.0 * (LeakMarks.SIZE.x + LeakMarks.GAP_PX), 4.0))
