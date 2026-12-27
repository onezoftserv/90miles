extends GutTest
## se-te-ve-en-el-cuerpo (survival-meters "Hits and drains are told apart", "Hurt cue on the body"; art-pass
## "A swing, then its blow", "Whoever lies over water lies in it", "The wind is not a walk", "Giving is seen",
## "Player facing", "Lying pose", "The fall", "Cover over a crouched body"; weather-daynight "Night darkness")
## with exactly 1 player, offline (no hosting, no port, no second peer): what happens to a body is seen on it.
## The looks are stepped by hand, so the times are exact.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const W := MeterWatch.Change
const STEP_S: float = 1.0 / 60.0
## The host's updates reach a guest this far apart.
const SYNC_S: float = 0.05
## How many times faster a night goes by (RestKeeper).
const NIGHT_RATE: float = 20.0

var session: CoopSession = null
var me: PlayerBody = null
var look: PlayerLook = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	HurtCues.reduce_flashes = false


func after_each() -> void:
	HurtCues.reduce_flashes = false
	WeatherManager.stop()
	NetManager.leave()


func _start() -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	look = me.get_node(^"Look") as PlayerLook
	look.set_process(false)


func _watch(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		look.step(STEP_S)


func _param(uniform: StringName) -> Variant:
	return (look.sprite.material as ShaderMaterial).get_shader_parameter(uniform)


# --- every blow, and no drain ----------------------------------------------------------------------

# What each creature takes at once from who it gets, by its data: its bite and each second of its hold. A jelly
# (DRIFT_FIELD) takes its share little by little: that is a drain.
func _blows() -> Dictionary[String, float]:
	var found: Dictionary[String, float] = {}
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		if data.damage > 0.0 and data.behavior != CreatureData.Behavior.DRIFT_FIELD:
			found[String(id)] = data.damage
		if data.grab != null and data.grab.damage_per_s > 0.0:
			found["%s, its hold" % id] = data.grab.damage_per_s
		if data.grab != null and data.grab.drag_end_damage > 0.0:
			found["%s, its roll" % id] = data.grab.drag_end_damage
	return found


func test_every_bite_there_is_shows_on_the_body_each_time() -> void:
	_start()
	var blows := _blows()
	assert_gt(blows.size(), 20, "the whole table is read")
	assert_eq(blows.get("hormigas"), 2.0, "the least of them")
	var context := MeterContext.new()
	for who: String in blows:
		me.meters.restore_all()
		me.meters.health = 90.0
		_watch(1.5)
		var before: int = look.hurt_blink().starts
		var guest := MeterWatch.of_health()
		guest.observe(90.0, false, STEP_S)
		var seen: float = 90.0
		var hits: int = 0
		for nth: int in 3:
			# Enough health is left for the biggest of them.
			me.meters.health = 90.0 if blows[who] > 20.0 else me.meters.health
			if blows[who] > 20.0:
				look.step(STEP_S)
				guest.observe(90.0, false, STEP_S)
			me.meters.harm(blows[who], &"test")
			for frame: int in 60:
				me.meters.tick(STEP_S, context)
				look.step(STEP_S)
				if frame % 3 == 0:
					seen = me.meters.health
				if guest.observe(seen, false, STEP_S) == W.HIT:
					hits += 1
		assert_eq(look.hurt_blink().starts - before, 3, "%s: three blows a second apart, mending in between" % who)
		assert_eq(hits, 3, "%s: the same through the host's updates" % who)


# What each steady loss does to the player in one of their seconds, `delta` at a time.
func _drains() -> Dictionary[String, Callable]:
	var plain := MeterContext.new()
	var storm := MeterContext.new()
	storm.storm_harm_per_s = 0.5
	var meters: SurvivalMeters = me.meters
	var tick := func(delta: float) -> void: meters.tick(delta, plain)
	var dry := func(delta: float) -> void:
		meters.thirst = 0.0
		meters.tick(delta, plain)
	var starved := func(delta: float) -> void:
		meters.hunger = 0.0
		meters.tick(delta, plain)
	var bled := func(delta: float) -> void:
		meters.set_status(DataEnums.Status.BLEEDING, true)
		meters.tick(delta, plain)
	var burnt := func(delta: float) -> void:
		if not meters.has_status(DataEnums.Status.BURNING):
			meters.start_draining_status(DataEnums.Status.BURNING, 20.0, 20.0)
		meters.tick(delta, plain)
	var stormed := func(delta: float) -> void: meters.tick(delta, storm)
	var drowned := func(delta: float) -> void:
		meters.harm(10.0 * delta, DeathCause.DROWNING)
		meters.tick(delta, plain)
	var all := func(delta: float) -> void:
		meters.thirst = 0.0
		meters.hunger = 0.0
		meters.set_status(DataEnums.Status.BLEEDING, true)
		if not meters.has_status(DataEnums.Status.BURNING):
			meters.start_draining_status(DataEnums.Status.BURNING, 20.0, 20.0)
		meters.tick(delta, storm)
	return {"nothing": tick, "thirst": dry, "hunger": starved, "a wound": bled, "fire": burnt, "the hurricane": stormed,
			"drowning": drowned, "all that go together": all}


func test_no_steady_drain_shows_as_a_blow() -> void:
	_start()
	for what: String in _drains():
		me.meters.restore_all()
		_watch(1.5)
		var goes: Callable = _drains()[what]
		if what == "nothing":
			# The worst poison there is, over its whole time.
			me.meters.add_over_time(DataEnums.Meter.HEALTH, -20.0, 20.0, &"hormigas")
		var before: int = look.hurt_blink().starts
		var guest := MeterWatch.of_health()
		var seen: float = me.meters.health
		guest.observe(seen, false, STEP_S)
		var hits: int = 0
		for frame: int in 12 * 60:
			if me.meters.health < 40.0:
				me.meters.health = 100.0
				look.step(STEP_S)
				seen = 100.0
				guest.observe(seen, false, STEP_S)
			goes.call(STEP_S)
			look.step(STEP_S)
			# Now and then the host's updates are held up for a third of a second.
			if frame % 3 == 0 and frame % 240 not in range(120, 140):
				seen = me.meters.health
			if guest.observe(seen, false, STEP_S) == W.HIT:
				hits += 1
		assert_eq(look.hurt_blink().starts, before, "%s: no blow on the player's own screen" % what)
		assert_eq(hits, 0, "%s: nor through the host's updates" % what)


# A night goes by twenty times as fast on the host, whose own frames grow with it; a guest's do not, and each of
# the host's updates brings a second of it. (Thirst at 0 wakes whoever sleeps.)
func test_a_night_that_races_by_shows_no_blow() -> void:
	_start()
	for what: String in ["hunger", "a wound", "fire", "nothing"]:
		me.meters.restore_all()
		me.rest_state = 0
		_watch(1.5)
		var goes: Callable = _drains()[what]
		if what == "nothing":
			me.meters.add_over_time(DataEnums.Meter.HEALTH, -20.0, 20.0, &"hormigas")
		var before: int = look.hurt_blink().starts
		var guest := MeterWatch.of_health()
		MeterWatch.sort_health(guest, me.meters, STEP_S)
		var seen: float = me.meters.health
		var hits: int = 0
		for frame: int in 60 * 3:
			# Two seconds asleep, one awake again.
			var asleep: bool = frame < 120
			me.rest_state = 1 if asleep else 0
			var span: float = STEP_S * (NIGHT_RATE if asleep else 1.0)
			for i: int in 4:
				goes.call(span / 4.0)
			look.step(span)
			if frame % 3 == 2:
				seen = me.meters.health
			if guest.observe(seen, false, STEP_S, asleep) == W.HIT:
				hits += 1
			if me.meters.health < 40.0:
				break
		assert_eq(look.hurt_blink().starts, before, "%s, asleep, on the host" % what)
		assert_eq(hits, 0, "%s, asleep, on a guest" % what)


func test_a_bite_that_wakes_you_is_seen() -> void:
	_start()
	me.meters.set_status(DataEnums.Status.BLEEDING, true)
	me.rest_state = 1
	var context := MeterContext.new()
	for frame: int in 60:
		me.meters.tick(STEP_S * NIGHT_RATE, context)
		look.step(STEP_S * NIGHT_RATE)
	var before: int = look.hurt_blink().starts
	me.meters.harm(3.0, &"rata")
	me.rest_state = 0
	look.step(STEP_S)
	assert_eq(look.hurt_blink().starts, before + 1)


func test_the_bar_and_the_edge_answer_a_pinch_of_three() -> void:
	_start()
	var hud := (load("res://scenes/ui/meters_hud.tscn") as PackedScene).instantiate() as MetersHud
	add_child_autofree(hud)
	hud.set_process(false)
	hud.bind(me.meters)
	var cues: Array[StringName] = []
	hud.hurt_cued.connect(func(id: StringName) -> void: cues.append(id))
	for i: int in 30:
		hud.step(STEP_S)
	for nth: int in 4:
		me.meters.harm(3.0, &"raid_crab")
		for i: int in 60:
			me.meters.tick(STEP_S, MeterContext.new())
			hud.step(STEP_S)
	assert_eq(cues.count(&"hurt_hit"), 4, "four pinches, a second apart, each heard and each at the edge")
	assert_does_not_have(cues, &"hurt_drain")


# --- a blade is in a hand --------------------------------------------------------------------------

func test_who_swings_is_never_out_of_sight() -> void:
	_start()
	look.step(STEP_S)
	me.meters.harm(6.0, &"perro_jibaro")
	_watch(0.22)
	assert_true(_param(&"hurt_hidden"), "the blink has begun")
	var arc := SwingArc.new()
	arc.direction = Vector2.RIGHT
	me.add_child(arc)
	arc.set_process(false)
	var whites: int = 0
	for i: int in 14:
		look.step(STEP_S)
		arc._process(STEP_S)
		assert_true(arc.visible, "the blade is drawn, frame %d" % i)
		assert_false(_param(&"hurt_hidden"), "and so is the body, frame %d" % i)
		assert_eq(look.sprite.animation, &"swing_side", "in its swing, frame %d" % i)
		whites += 1 if _param(&"hurt_white") else 0
	assert_gt(whites, 3, "it blinks white instead")
	arc.free()
	_watch(0.1)
	var hidden: bool = false
	for i: int in 6:
		hidden = hidden or _param(&"hurt_hidden")
		look.step(STEP_S)
	assert_true(hidden or not look.hurt_blink().active(), "after the swing the blink goes on as before")


func test_a_blow_ends_the_blade_with_the_swing() -> void:
	_start()
	look.step(STEP_S)
	var arc := SwingArc.new()
	arc.direction = Vector2.RIGHT
	arc.struck_at = me.global_position + Vector2(12.0, 0.0)
	me.add_child(arc)
	arc.set_process(false)
	for i: int in 2:
		look.step(STEP_S)
		arc._process(STEP_S)
	me.meters.harm(6.0, &"perro_jibaro")
	for i: int in 6:
		look.step(STEP_S)
		arc._process(STEP_S)
		assert_eq(arc.visible, look.sprite.animation == &"swing_side", "blade and arm go in the same frame (%d)" % i)
		if i == 1:
			assert_false(arc.visible)
			assert_gt(SwingArc.until_blow(me, arc.struck_at), 0.0, "the blow it stands for still lands in its time")
	assert_eq(look.sprite.animation, &"hurt_side")


func test_a_swing_begun_after_the_blow_has_its_arm() -> void:
	_start()
	look.step(STEP_S)
	me.meters.harm(6.0, &"perro_jibaro")
	_watch(0.1)
	assert_eq(look.sprite.animation, &"hurt_down")
	look.bounce_swing(Vector2.RIGHT)
	look.step(STEP_S)
	assert_eq(look.sprite.animation, &"swing_side", "who strikes back is seen to")


func test_full_hands_let_go_for_a_swing_and_no_longer() -> void:
	_start()
	for burden: String in ["a heavy find", "a rope"]:
		look.step(STEP_S)
		me.heavy_hands = burden == "a heavy find"
		var hold := func() -> void:
			if burden == "a rope":
				look.acts.drag._pulls_s = DragLook.LET_GO_S
		hold.call()
		look.step(STEP_S)
		assert_eq(look.sprite.animation, &"carry_down", "%s in both hands" % burden)
		var arc := SwingArc.new()
		arc.direction = Vector2.RIGHT
		me.add_child(arc)
		arc.set_process(false)
		var frames: Dictionary[int, bool] = {}
		for i: int in 13:
			hold.call()
			look.step(STEP_S)
			arc._process(STEP_S)
			assert_true(arc.visible, "the blade is drawn")
			assert_eq(look.sprite.animation, &"swing_side", "%s: with its arm, frame %d" % [burden, i])
			frames[look.sprite.frame] = true
		assert_eq(frames.size(), 3, "all three steps of it")
		arc.free()
		for i: int in 6:
			hold.call()
			look.step(STEP_S)
		assert_eq(look.sprite.animation, &"carry_side", "%s: and then both hands on it again" % burden)
		look.facing.turn(Vector2.DOWN)
		me.heavy_hands = false
		_watch(0.2)


func test_a_rope_is_in_both_hands_on_the_run_too() -> void:
	_start()
	look.step(STEP_S)
	me.movement_state = MovementStep.Move.RUN
	for i: int in 30:
		me.position.x += 6.0 * 16.0 * STEP_S
		look.acts.drag._pulls_s = DragLook.LET_GO_S
		look.step(STEP_S)
	assert_eq([look.pose, look.sprite.animation], [PlayerPose.Pose.RUN, &"carry_side"])
	assert_almost_eq(look.sprite.speed_scale * look.sprite.sprite_frames.get_animation_speed(&"carry_side"), PlayerPose.RUN_FPS, 0.5, "at the pace of a run")
	for i: int in 30:
		me.position.x += 6.0 * 16.0 * STEP_S
		look.step(STEP_S)
	assert_eq(look.sprite.animation, &"run_side", "and with empty hands they pump again")


func test_a_throw_turns_the_thrower_whatever_the_angle() -> void:
	_start()
	for degrees: int in range(0, 360, 5):
		look.gesture = BodyGesture.new(1)
		look.facing.turn(Vector2.UP if degrees < 180 else Vector2.DOWN)
		var toward: Vector2 = Vector2.ZERO.direction_to(Vector2.from_angle(deg_to_rad(degrees)) * 48.0)
		look.bounce_swing(toward)
		look.step(STEP_S)
		assert_eq(Facing.way_of(look.facing_way()), Facing.way_of(toward), "thrown to %d degrees" % degrees)


# --- the light of who dies -------------------------------------------------------------------------

func _night() -> NightDarkness:
	var at_s: float = 0.0
	while NightFall.share(WeatherManager.sky.clock, LightTuning.standard()) < 1.0 or at_s < 60.0:
		at_s += 10.0
		WeatherManager.sky.start_at(at_s)
	var dark := NightDarkness.make(session)
	add_child_autofree(dark)
	dark.set_process(false)
	dark._process(STEP_S)
	return dark


# How far round `at` it is clear, in px.
func _clear_px(dark: NightDarkness, at: Vector2) -> float:
	var widest: float = 0.0
	for light: Vector3 in dark.world_lights(me if dark._sight_share > 0.0 and is_instance_valid(dark._mine) else null):
		if Vector2(light.x, light.y).distance_to(at) < 1.0:
			widest = maxf(widest, light.z)
	return widest


func test_a_death_at_night_is_seen_until_the_dark_has_closed() -> void:
	_start()
	var dark := _night()
	var level: float = dark.level
	assert_gt(level, 0.5, "it is night")
	me.meters.dead = true
	session.run_over = true
	for i: int in 150:
		dark._process(STEP_S)
		assert_eq(dark.level, level, "as dark as it was, frame %d" % i)
		assert_eq((dark._material.get_shader_parameter(&"lights") as PackedVector3Array)[0].z > 0.0 and int(dark._material.get_shader_parameter(&"count")) >= 1, true, "and the circle is there")
	assert_eq(_clear_px(dark, me.global_position), dark.tuning.night_sight_tiles * 16.0, "whole")


func test_a_death_among_others_goes_down_in_steps() -> void:
	_start()
	var dark := _night()
	me.meters.dead = true
	var sizes: Array[float] = []
	for i: int in 75:
		dark._process(STEP_S)
		var now: float = _clear_px(dark, me.global_position) if dark._sight_share > 0.0 else 0.0
		if sizes.is_empty() or sizes[-1] != now:
			sizes.append(now)
	assert_eq(sizes, [40.0, 33.0, 27.0, 20.0, 13.0, 7.0, 0.0] as Array[float], "in steps, over a second")
	me.meters.dead = false
	dark._process(STEP_S)
	assert_eq(_clear_px(dark, me.global_position), 40.0, "and whole again for who comes back")


# --- lying down ------------------------------------------------------------------------------------

const PARTS: String = "res://assets/art/characters/parts"
const CELL: int = 32
## The lying cells: down, down with a breath, dead.
const LYING_CELLS: Array[Vector2i] = [Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3)]


func _sheet(file: String) -> Image:
	var image: Image = (load(PARTS.path_join(file)) as Texture2D).get_image()
	if image.is_compressed():
		image.decompress()
	return image


# Which columns of `cell` have a pixel, a bit each.
func _columns(image: Image, cell: Vector2i) -> int:
	var found: int = 0
	for x: int in CELL:
		for y: int in CELL:
			if image.get_pixel(cell.x * CELL + x, cell.y * CELL + y).a > 0.5:
				found |= 1 << x
				break
	return found


func test_no_lying_figure_has_its_head_off() -> void:
	var kinds: Dictionary[String, Array] = {"body": [], "outfit": [], "hair": []}
	for file: String in ResourceLoader.list_directory(PARTS):
		var kind: String = file.get_slice("_", 0)
		if file.ends_with(".png") and kinds.has(kind):
			var sheet: Image = _sheet(file)
			kinds[kind].append([file, LYING_CELLS.map(func(cell: Vector2i) -> int: return _columns(sheet, cell))])
	assert_eq(kinds["body"].size(), 4)
	assert_gt(kinds["outfit"].size(), 20)
	assert_gt(kinds["hair"].size(), 30)
	var looks: int = 0
	var broken: PackedStringArray = []
	for body: Array in kinds["body"]:
		for outfit: Array in kinds["outfit"]:
			for hair: Array in kinds["hair"]:
				for nth: int in LYING_CELLS.size():
					var all: int = body[1][nth] | outfit[1][nth] | hair[1][nth]
					# From the first column with something in it on, no hole: a run of ones, and one more carries through.
					while all & 1 == 0:
						all >>= 1
					looks += 1
					if all & (all + 1) != 0:
						broken.append("%s %s %s, cell %d" % [body[0], outfit[0], hair[0], nth])
	assert_gt(looks, 10000)
	assert_eq(broken.size(), 0, "an empty column between head and shoulders: %s" % ", ".join(broken.slice(0, 5)))


# Where the middle of the drawn head is now, from the body's place: on its feet the rows over the shoulders, lying the
# columns past them.
func _head_of(cell: Vector2i) -> Vector2:
	var figure: Image = _sheet("%s.png" % look.look_data.body_id)
	var stands: bool = cell.y == 0
	var box := Rect2()
	for x: int in CELL:
		for y: int in CELL:
			if (y < 18 if stands else x > 13) and figure.get_pixel(cell.x * CELL + x, cell.y * CELL + y).a > 0.5:
				var at := Vector2((CELL - 1 - x) if look.sprite.flip_h else x, y)
				box = box.merge(Rect2(at, Vector2.ONE)) if box.has_area() else Rect2(at, Vector2.ONE)
	return look.sprite.transform * (look.sprite.offset + box.get_center())


func test_a_fall_ends_with_the_head_where_it_then_lies() -> void:
	for side: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
		_start()
		look.facing.turn(side)
		look.facing.turn(Vector2.DOWN)
		_watch(0.2)
		me.downed = true
		var turns: Array[float] = []
		var last := Vector2.ZERO
		for i: int in 40:
			look.step(STEP_S)
			if not look.falling():
				break
			last = _head_of(Vector2i(0, 0))
			assert_eq(look.sprite.position, look.sprite.position.round(), "whole pixels")
			if turns.is_empty() or turns[-1] != look.fall_angle():
				turns.append(look.fall_angle())
		assert_eq(turns.size(), PlayerPose.FALL_PICTURES, "in a few pictures")
		assert_almost_eq(turns[-1], side.x * PI / 2.0, 0.001, "flat in the last")
		assert_eq(look.sprite.animation, &"downed")
		var lies: Vector2 = _head_of(LYING_CELLS[0])
		assert_almost_eq(lies.x, last.x, 2.0, "the head stays where it fell, to the side")
		assert_almost_eq(lies.y, last.y, 2.0, "and in height")
		assert_eq(signf(lies.x), side.x, "it fell the way they looked")


func test_who_lies_keeps_the_side_they_fell_to() -> void:
	_start()
	look.facing.turn(Vector2.RIGHT)
	look.step(STEP_S)
	me.downed = true
	_watch(0.6)
	assert_false(look.sprite.flip_h)
	for way: Vector2 in [Vector2.LEFT, Vector2.UP, Vector2.LEFT]:
		for i: int in 30:
			me.position += way
			look.step(STEP_S)
			assert_true(look.facing.moving())
			if look.sprite.flip_h:
				fail_test("whatever pulls or carries them")
				return
	me.meters.dead = true
	me.position += Vector2(-3.0, 0.0)
	_watch(0.1)
	assert_false(look.sprite.flip_h, "dead too")
	me.meters.dead = false
	me.downed = false
	me.position += Vector2(-3.0, 0.0)
	_watch(0.05)
	assert_eq(look.facing.dir, Facing.Dir.LEFT, "on their feet they turn again")


# --- lying in the water ----------------------------------------------------------------------------

func _ground_of(terrain_at: Callable) -> GridTerrain:
	var ground := GridTerrain.new()
	for x: int in 40:
		for y: int in 20:
			ground.cells[Vector2i(x, y)] = terrain_at.call(x) as DataEnums.Terrain
	return ground


func _over(ground: DataEnums.Terrain) -> void:
	me.terrain = _ground_of(func(_x: int) -> int: return ground)
	me.position = Vector2(20.0 * 16.0, 10.0 * 16.0)
	look.step(STEP_S)


func test_who_goes_down_swimming_lies_in_the_water() -> void:
	_start()
	_over(DataEnums.Terrain.DEEP)
	me.movement_state = MovementStep.Move.SWIM
	_watch(1.0)
	var plunges: Array[int] = [0]
	look.water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: plunges[0] += 1)
	me.downed = true
	look.step(STEP_S)
	assert_eq(plunges[0], 1, "one splash as they go down")
	assert_true(look.water.lying.floats() and look.water.lying.visible, "the foam round them")
	assert_true(_param(&"water_line_on"))
	var cuts: Vector3 = _param(&"lying_water")
	assert_eq(cuts.x, 1.0, "the head to the side they fell to")
	assert_eq(cuts.z, float(LyingWater.FULL), "the legs under")
	assert_eq(cuts.y, float(LyingWater.CHEST_PX), "and half the chest")
	assert_false(look.shadow.visible, "no shadow on the sea")
	assert_false(look.swim_ring.visible)
	var heights: Dictionary[float, int] = {}
	for i: int in 180:
		look.step(STEP_S)
		heights[look.sprite.offset.y] = heights.get(look.sprite.offset.y, 0) + 1
		assert_eq(look.sprite.position.y, 0.0)
	assert_eq(heights.size(), 2, "they rise and sink with the water")
	assert_eq(absf(heights.keys()[0] - heights.keys()[1]), 1.0, "a pixel")
	assert_eq(plunges[0], 1)
	me.meters.dead = true
	_watch(0.5)
	assert_true(look.water.lying.floats(), "the dead lie in it too")
	assert_eq(plunges[0], 1, "with no other splash")
	me.meters.dead = false
	me.downed = false
	_watch(0.1)
	assert_false(look.water.lying.visible)
	assert_eq(_param(&"lying_water"), Vector3.ZERO)
	assert_eq(look.pose, PlayerPose.Pose.SWIM, "and raised, they swim")
	assert_true(look.sprite.visible)


# Down in the water for real, for `seconds`: the body steps as the host has it.
func _lie_down(seconds: float) -> void:
	me.meters.last_stand = true
	for i: int in roundi(seconds / STEP_S):
		me.advance(STEP_S)
		look.step(STEP_S)


# Raised there, their own step still says dry ground for `late_s`: as one frame, or a whole round trip on a guest's line.
func test_raised_in_deep_water_they_come_up_where_they_lay() -> void:
	for case: Array in [[1, STEP_S], [8, STEP_S], [90, STEP_S], [2, 0.2]]:
		var late: int = case[0]
		var frame_s: float = case[1]
		_start()
		_over(DataEnums.Terrain.DEEP)
		# The last dry ground they stood on was a cliff's.
		look.water._on_cliff = true
		me.movement_state = MovementStep.Move.SWIM
		_watch(1.0)
		_lie_down(1.0)
		assert_eq(me.movement_state, MovementStep.Move.WALK, "a body that lies takes no step")
		var plunges: Array[int] = [0]
		var heads: Array[int] = [0]
		look.water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: plunges[0] += 1)
		look.water.surfaced.connect(func(_at: Vector2) -> void: heads[0] += 1)
		assert_true(me.meters.revive())
		var wrong: PackedStringArray = []
		for i: int in late + 60:
			if i >= late:
				me.advance(frame_s)
			look.step(frame_s)
			if look.pose != PlayerPose.Pose.SWIM or not look.sprite.visible or look.water.flails() or look.shadow.visible or not _param(&"water_line_on"):
				wrong.append("frame %d: %s, %s" % [i, PlayerPose.Pose.keys()[look.pose], WaterPassage.Act.keys()[look.water.passage.act]])
		assert_eq(wrong.size(), 0, "%d frames of %s s: a swimmer all along: %s" % [late, frame_s, ", ".join(wrong.slice(0, 3))])
		assert_eq([plunges[0], heads[0]], [0, 1], "their head comes up once, and nobody dives in")
		me.terrain = _ground_of(func(_x: int) -> int: return DataEnums.Terrain.BEACH)
		me.advance(STEP_S)
		_watch(1.0)
		assert_eq(look.pose, PlayerPose.Pose.STANDING, "and out of the water they stand")


func test_raised_in_the_shallows_they_get_up_on_their_feet() -> void:
	_start()
	me.terrain = _ground_of(func(x: int) -> int: return DataEnums.Terrain.BEACH if x < 20 else DataEnums.Terrain.SHALLOWS)
	me.position = Vector2(20.0 * 16.0 + 4.0, 10.0 * 16.0)
	me.advance(STEP_S)
	_watch(1.0)
	assert_true(look.water.passage.wading(), "they stand in it")
	_lie_down(1.0)
	assert_true(look.water.lying.wet())
	assert_true(me.meters.revive())
	for i: int in 40:
		if i >= 6:
			me.advance(STEP_S)
		look.step(STEP_S)
		assert_eq(look.pose, PlayerPose.Pose.STANDING, "on the bottom, frame %d" % i)
	assert_true(look.water.passage.wading())


func test_the_tide_comes_over_who_lies_on_the_sand() -> void:
	_start()
	_over(DataEnums.Terrain.BEACH)
	me.downed = true
	_watch(2.0)
	assert_false(look.water.lying.wet(), "dry on the sand")
	assert_true(look.shadow.visible)
	var plunges: Array[int] = [0]
	look.water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: plunges[0] += 1)
	me.terrain = _ground_of(func(_x: int) -> int: return DataEnums.Terrain.DEEP)
	var seen: Array[float] = []
	for i: int in 120:
		look.step(STEP_S)
		var over: float = (_param(&"lying_water") as Vector3).z
		if seen.is_empty() or seen[-1] != over:
			seen.append(over)
	assert_gt(seen.size(), 8, "it rises over them pixel by pixel")
	assert_eq(seen[-1], float(LyingWater.FULL))
	assert_eq(plunges[0], 0, "with no splash")
	me.terrain = _ground_of(func(_x: int) -> int: return DataEnums.Terrain.BEACH)
	_watch(2.0)
	assert_false(look.water.lying.wet(), "and leaves them")
	assert_true(look.shadow.visible)


func test_one_first_seen_lying_in_the_water_makes_no_splash() -> void:
	_start()
	me.downed = true
	me.terrain = _ground_of(func(_x: int) -> int: return DataEnums.Terrain.DEEP)
	me.position = Vector2(20.0 * 16.0, 10.0 * 16.0)
	var fresh := (load("res://scenes/art/player_look.tscn") as PackedScene).instantiate() as PlayerLook
	look.free()
	me.add_child(fresh)
	look = fresh
	look.set_process(false)
	look.step(STEP_S)
	assert_true(look.water.lying.floats())
	assert_false(look.water.lying.splashed)


# The host's word that somebody lies comes in two parts: the meters with the body itself, the body's own flag later.
func test_one_first_seen_down_neither_falls_nor_splashes() -> void:
	for ground: DataEnums.Terrain in [DataEnums.Terrain.DEEP, DataEnums.Terrain.BEACH]:
		_start()
		me.terrain = _ground_of(func(_x: int) -> int: return ground)
		me.position = Vector2(20.0 * 16.0, 10.0 * 16.0)
		me.meters.last_stand = true
		me.downed = false
		look.free()
		look = (load("res://scenes/art/player_look.tscn") as PackedScene).instantiate() as PlayerLook
		me.add_child(look)
		look.set_process(false)
		var plunges: Array[int] = [0]
		look.water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: plunges[0] += 1)
		for i: int in 60:
			me.downed = i >= 3
			look.step(STEP_S)
			assert_eq([look.pose, look.falling()], [PlayerPose.Pose.DOWNED, false], "lying from the first, frame %d" % i)
			assert_eq(look.water.lying.floats(), ground == DataEnums.Terrain.DEEP)
		assert_eq(plunges[0], 0)
		assert_true(me.meters.revive())
		_watch(0.6)
		assert_false(PlayerPose.lies(look.pose), "and up when both say so")


# --- the wind ----------------------------------------------------------------------------------------

# `seconds` in the wind and with `own` steps of its own, in tiles a second, as the body's step has it.
func _blow(seconds: float, own: Vector2 = Vector2.ZERO) -> void:
	for i: int in roundi(seconds / STEP_S):
		me.position += (own + StormExposure.push(me.climate, me.terrain, me.cell(), true)) * 16.0 * STEP_S
		look.step(STEP_S)


func _storm(ground: DataEnums.Terrain = DataEnums.Terrain.BEACH) -> void:
	_start()
	# The same blinks at each run: one came just as the wind was over.
	look.gesture = BodyGesture.new(1)
	_over(ground)
	me.climate = ClimateState.new()
	me.climate.wind_push = Vector2(-1.0, 0.0)


func test_who_presses_nothing_is_carried_and_does_not_walk() -> void:
	for way: Vector2 in [Vector2.RIGHT, Vector2.DOWN, Vector2.UP]:
		_storm()
		look.facing.turn(way)
		var from: float = me.position.x
		var grains: int = 0
		for i: int in 120:
			_blow(STEP_S)
			assert_eq(Vector2(Facing.way_of(look.facing_way())), way, "it looks where it looked")
			assert_eq(look.pose, PlayerPose.Pose.STANDING, "and stands")
			grains = maxi(grains, look.stance.grain_count())
		assert_almost_eq(from - me.position.x, 32.0, 0.1, "though it went two tiles")
		assert_gt(grains, 2, "the sand runs off under it")
		if way == Vector2.RIGHT:
			assert_eq([look.sprite.animation, look.sprite.frame, look.sprite.is_playing()], [&"walk_side", PlayerLook.BRACED_FRAME, false], "its feet apart")
			me.climate.wind_push = Vector2.ZERO
			_watch(1.0)
			assert_eq(look.sprite.animation, &"idle_side", "until it is over")
			assert_eq(look.stance.grain_count(), 0)


func test_who_walks_in_the_wind_walks() -> void:
	_storm()
	me.intent = MoveIntent.create(Vector2.RIGHT, false, false, false)
	_blow(1.0, Vector2(4.0, 0.0))
	assert_eq([look.pose, look.facing.dir], [PlayerPose.Pose.WALK, Facing.Dir.RIGHT], "against it")
	me.intent = MoveIntent.create(Vector2.UP, false, false, false)
	_blow(0.5, Vector2(0.0, -4.0))
	assert_eq([look.pose, look.facing.dir], [PlayerPose.Pose.WALK, Facing.Dir.UP], "across it")
	me.intent = MoveIntent.new()
	_blow(0.3)
	assert_eq([look.pose, look.facing.dir], [PlayerPose.Pose.STANDING, Facing.Dir.UP], "and lets go: it stands as it was")
	me.position = me.position
	_watch(1.0)
	assert_eq(look.pose, PlayerPose.Pose.STANDING, "held by a wall it does not walk against the wind either")


func test_the_crouched_and_the_working_stay_so_in_the_wind() -> void:
	_storm()
	look.facing.turn(Vector2.UP)
	me.movement_state = MovementStep.Move.CROUCH
	for i: int in 90:
		_blow(STEP_S)
		assert_eq([look.pose, look.sprite.animation, look.sprite.is_playing()], [PlayerPose.Pose.CROUCH, &"crouch_up", false])


func test_the_current_turns_nobody() -> void:
	_start()
	_over(DataEnums.Terrain.DEEP)
	me.movement_state = MovementStep.Move.FLOAT
	(me.terrain as GridTerrain).current = Vector2(1.0, 0.0)
	look.facing.turn(Vector2.UP)
	for i: int in 120:
		me.position.x += 16.0 * STEP_S
		look.step(STEP_S)
	assert_eq(look.facing.dir, Facing.Dir.UP)


func test_the_last_of_the_wind_is_no_step_either() -> void:
	# A figure drawn a moment behind the host's still comes on when the wind is over.
	_storm()
	look.facing.turn(Vector2.UP)
	_watch(9.0 * STEP_S)
	_blow(1.0)
	me.climate.wind_push = Vector2.ZERO
	for i: int in 40:
		me.position.x -= 16.0 * STEP_S if i < 9 else 0.0
		look.step(STEP_S)
		assert_eq([look.pose, look.facing.dir], [PlayerPose.Pose.STANDING, Facing.Dir.UP], "frame %d" % i)


func test_a_figure_drawn_ahead_of_the_wind_waits_and_takes_no_step() -> void:
	# despues-del-ciclon: drawn a moment behind the host's, in a long frame it is drawn on past the last word of it, and
	# waits there for the next.
	var behind: int = 9
	var ahead: int = roundi(SnapshotInterpolator.CARRY_ON_S / STEP_S)
	for before: int in [1, 60]:
		_storm()
		look.facing.turn(Vector2.UP)
		_watch(behind * STEP_S)
		_blow(before * STEP_S)
		for i: int in 60:
			if i == 0:
				me.position.x -= 16.0 * STEP_S * (behind + ahead)
			if i == 0 or i > ahead:
				me.position.x -= 16.0 * STEP_S
			look.step(STEP_S)
			assert_eq([look.pose, look.facing.dir], [PlayerPose.Pose.STANDING, Facing.Dir.UP], "%d in the wind, frame %d" % [before, i])
	# Nobody told this peer that they press a way: a friend who does walk with the wind is seen to all the same.
	_blow(0.3, Vector2(-4.0, 0.0))
	assert_eq([look.pose, look.facing.dir], [PlayerPose.Pose.WALK, Facing.Dir.LEFT])


func test_one_long_frame_is_no_letting_go_of_the_rope() -> void:
	_start()
	look.step(STEP_S)
	var drag: DragLook = look.acts.drag
	drag._pulls_s = DragLook.LET_GO_S
	drag.step(DragLook.LET_GO_S * 3.0, look, me)
	assert_true(drag.pulls)
	drag.step(STEP_S, look, me)
	assert_false(drag.pulls, "nobody on the rope any more")


# --- giving, alone ---------------------------------------------------------------------------------------

func test_alone_what_goes_to_an_animal_or_a_companion_is_seen_in_the_hand() -> void:
	_start()
	_over(DataEnums.Terrain.BEACH)
	look.facing.turn(Vector2.UP)
	var stray := Creature.make(GameState.content.get_entry(&"creatures", &"stray_dog") as CreatureData)
	session.entities.add_child(stray)
	stray.set_physics_process(false)
	stray.global_position = me.global_position + Vector2(14.0, 2.0)
	me.inventory.add(&"fish_raw", 1)
	me.held_slot = 0
	assert_true(Feeding.feed(stray, me))
	_watch(0.1)
	assert_true(look.hands.offered.visible, "the fish is in the hand")
	assert_eq(look.hands.offered.gift.item_id, &"fish_raw")
	assert_gt(look.hands.offered.z_index, 0, "over whoever takes it, who may lie across the hands")
	assert_eq([look.facing.dir, look.sprite.animation], [Facing.Dir.RIGHT, &"crouch_side"], "on a knee, turned to the dog")
	Giving.of(session)._process(Giving.HANDED_S)
	_watch(0.1)
	assert_false(look.hands.offered.visible, "for a moment")
	assert_eq(look.sprite.animation, &"idle_side")
	# A companion stands: the arm goes out to them, and nobody kneels.
	Giving.handed(me, me.global_position + Vector2(-16.0, 0.0), &"canned_food")
	_watch(0.1)
	assert_true(look.hands.offered.visible)
	assert_eq([look.facing.dir, look.sprite.animation], [Facing.Dir.LEFT, &"work_side"])
	me.position.x += 4.0
	look.step(STEP_S)
	assert_false(look.hands.offered.visible, "who walks off holds nothing out")


# Landing on an island frees what stood on the last one, on every peer: a node of the session's own that is not named
# among those that stay is gone for the guests from the first island on (seen on film: nothing given was ever seen).
func test_every_node_of_the_session_stays_when_the_island_goes() -> void:
	_start()
	for child: Node in session.get_children():
		if child != me:
			assert_has(IslandTravel.SESSION_NODES, child.name)


# --- what comes flying --------------------------------------------------------------------------------

func test_a_thing_thrown_from_behind_is_looked_for_and_then_taken() -> void:
	_start()
	look.facing.turn(Vector2.RIGHT)
	look.step(STEP_S)
	var fly := TakeFly.new()
	fly.from = me.global_position + Vector2(-60.0, -12.0)
	fly.target = me
	fly.life_s = 0.5
	fly.hop_px = 20.0
	add_child_autofree(fly)
	fly.set_process(false)
	look.step(STEP_S)
	assert_eq(look.facing.dir, Facing.Dir.LEFT, "they look at it coming")
	look.facing.turn(Vector2.UP)
	for i: int in 32:
		fly.step(STEP_S)
		look.step(STEP_S)
	assert_eq(look.gesture.now, BodyGesture.TAKE)
	assert_eq(look.facing.dir, Facing.Dir.LEFT, "and take it from there")
	_watch(0.4)
	look.facing.turn(Vector2.RIGHT)
	var found := TakeFly.new()
	found.from = me.global_position + Vector2(-10.0, 0.0)
	found.target = me
	add_child_autofree(found)
	found.set_process(false)
	for i: int in 20:
		found.step(STEP_S)
		look.step(STEP_S)
	assert_eq(look.facing.dir, Facing.Dir.RIGHT, "what lay about is only picked up")
