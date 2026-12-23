extends GutTest
## mar-de-luna, with exactly 1 player, offline: at night a rider at sea has a moonlit screen (the sea's
## darkness and night sight, not the island's), each rock, debris and floating piece on the sea glints
## clear through it, a taken piece does not, the cutter lights its hull and the band of its beam, and
## the last crossing's shore lights glint for the rider who sees them. On the island the night is as
## dark as before.

const K := CrossingBeat.Kind
# el-tiempo-se-ve-venir: the night closes in over its first seconds; these tests read it once it is all down.
const NIGHT_S: float = 445.0
const TILE: float = 16.0

var light: LightTuning = LightTuning.standard()


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(NIGHT_S)


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()


func _darkness(session: CoopSession) -> NightDarkness:
	var darkness := NightDarkness.make(session)
	darkness.sky = WeatherManager.sky
	add_child_autofree(darkness)
	darkness.set_process(false)
	return darkness


func _has_glint(lights: Array[Vector3], at: Vector2, radius: float) -> bool:
	for each: Vector3 in lights:
		if Vector2(each.x, each.y).distance_to(at) < 0.5 and absf(each.z - radius) < 0.5:
			return true
	return false


func test_the_data_reads() -> void:
	assert_eq(WeatherManager.phase(), DataEnums.DayPhase.NIGHT, "the test runs at night")
	assert_lt(light.sea_darkness, light.darkness, "the sea's night is lighter than the island's")
	assert_gt(light.sea_night_sight_tiles, light.night_sight_tiles, "and a rider sees farther")
	assert_gt(light.glint_tiles, 0.0)
	assert_gt(light.beam_glint_step_tiles, 0.0)


func test_on_the_island_the_night_stays_dark() -> void:
	var session := CrossingRig.make_session(self, 1)
	var darkness := _darkness(session)
	darkness._process(light.fade_s + 1.0)
	assert_almost_eq(darkness.level, light.darkness, 0.001, "the island's darkness")
	var lights: Array[Vector3] = darkness.world_lights(session.body(1), darkness.ridden(session.body(1)))
	assert_almost_eq(lights[0].z, light.night_sight_tiles * TILE, 0.001, "the island's night sight")


func test_solo_at_sea_the_night_is_moonlit_and_the_lanes_glint() -> void:
	var rock := CrossingBeat.create(8.0, K.ROCK, 4)
	var piece := CrossingBeat.create(8.5, K.FLOTSAM, -3)
	var debris := CrossingBeat.create(9.0, K.DEBRIS, -6)
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [rock, piece, debris] as Array[RefCounted])
	var session := crossing.session()
	var body := session.body(1)
	var darkness := _darkness(session)
	assert_same(darkness.ridden(body), crossing, "the rider rides this crossing")
	darkness._process(light.fade_s + 1.0)
	assert_almost_eq(darkness.level, light.sea_darkness, 0.001, "a moonlit sea")
	CrossingRig.run(crossing, 5.0)
	assert_true(crossing.beat_on_sea(rock) and crossing.beat_on_sea(piece) and crossing.beat_on_sea(debris), "all three are on the sea")
	var lights: Array[Vector3] = darkness.world_lights(body, crossing)
	assert_almost_eq(lights[0].z, light.sea_night_sight_tiles * TILE, 0.001, "the rider's moonlit sight")
	var rock_at: Vector2 = crossing.beat_center(rock)
	assert_true(rock_at.distance_to(body.global_position) > light.sea_night_sight_tiles * TILE, "the rock is beyond the rider's own sight")
	assert_true(_has_glint(lights, rock_at, (crossing.beat_width_tiles(rock) * 0.5 + light.glint_tiles) * TILE), "the rock glints")
	assert_true(_has_glint(lights, crossing.beat_center(piece), (1.0 * 0.5 + light.glint_tiles) * TILE), "the floating piece glints")
	assert_true(_has_glint(lights, crossing.beat_center(debris), (crossing.beat_width_tiles(debris) * 0.5 + light.glint_tiles) * TILE), "the debris glints")
	assert_eq(NightDarkness.shade_at(rock_at, lights, light.edge_tiles * TILE, light.edge_steps), 0.0, "the rock's middle is clear")
	# A piece somebody took is gone from the sea, and so is its glint.
	crossing.taken[crossing.plan.index_of(piece)] = 1
	lights = darkness.world_lights(body, crossing)
	assert_false(_has_glint(lights, crossing.beat_center(piece), (1.0 * 0.5 + light.glint_tiles) * TILE), "a taken piece glints no more")


func test_solo_the_cutter_lights_its_hull_and_its_beam() -> void:
	var cutter_beat := CrossingBeat.create(20.0, K.CUTTER, 0, CrossingBeat.Side.WEST)
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [cutter_beat] as Array[RefCounted])
	var look: CrossingCutterLook = null
	for child: Node in crossing.get_children():
		if child is CrossingCutterLook:
			look = child as CrossingCutterLook
	assert_not_null(look, "the crossing draws its cutter")
	if look == null:
		return
	assert_eq(look.glints(light.beam_glint_step_tiles).size(), 0, "nothing while the cutter is away")
	CrossingRig.run(crossing, 21.0)
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.SWEEP, "in its sweep")
	var glints: Array[Vector3] = look.glints(light.beam_glint_step_tiles)
	assert_gt(glints.size(), 3, "the hull and points down the beam")
	var hull: Rect2 = look.hull_rect()
	assert_almost_eq(Vector2(glints[0].x, glints[0].y).distance_to(hull.get_center()), 0.0, 0.5, "the hull's middle first")
	var lane: float = crossing.cutter.beam_lane(crossing)
	var beam_x: float = crossing.deck_center().x + (lane - crossing.steer.position) * Crossing.TILE_PX
	for index: int in range(1, glints.size()):
		assert_almost_eq(glints[index].x, beam_x, 0.5, "down the beam's lane")
		assert_lte(glints[index].y, crossing.sea_rect().end.y + 0.5, "on the sea")
	var darkness := _darkness(crossing.session())
	var lights: Array[Vector3] = darkness.world_lights(crossing.session().body(1), crossing)
	for glint: Vector3 in glints:
		assert_true(lights.has(glint), "the darkness clears what the cutter lights")
	# la-noche-no-parpadea: the beam lies on the sea as a band, not as a string of round pools.
	var side: float = beam_x + crossing.cutter.tuning.beam_half_tiles * TILE - 6.0
	var top: float = glints[1].y
	var shades: Dictionary[float, bool] = {}
	while top <= glints[-1].y:
		shades[NightDarkness.shade_at(Vector2(side, top), glints, light.edge_tiles * TILE, light.edge_steps)] = true
		top += 1.0
	assert_eq(shades.size(), 1, "as light all the way down its side: %s" % [shades.keys()])


func test_solo_the_last_crossing_lights_glint_for_who_sees_them() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 100.0)
	crossing.fe.set_final(true)
	var fe: FeTuning = FeTuning.standard()
	var view := crossing.get_node(NodePath(FalseShoreView.NODE_NAME)) as FalseShoreView
	view.local_peer = 1
	var darkness := _darkness(crossing.session())
	var body: PlayerBody = crossing.session().body(1)
	var extra: float = light.glint_tiles * TILE
	var radius: float = float(fe.lights - 1) * fe.light_gap_px * 0.5 + extra
	assert_eq(view.glints(extra).size(), 0, "no lights before their window")
	body.meters.morale = 100.0
	CrossingRig.run(crossing, 100.0 * fe.from_share + 2.0)
	assert_true(view.shows_false(), "a hopeful rider sees the false lights")
	var lights: Array[Vector3] = darkness.world_lights(body, crossing)
	assert_true(_has_glint(lights, view.true_center(crossing), radius), "the true shore glints")
	assert_true(_has_glint(lights, view.false_center(crossing), radius), "and so do the false lights they see")
	body.meters.morale = fe.hope_at - 20.0
	lights = darkness.world_lights(body, crossing)
	assert_true(_has_glint(lights, view.true_center(crossing), radius), "a sober rider: the true shore")
	assert_false(_has_glint(lights, view.false_center(crossing), radius), "and no false lights")


func test_the_shader_keeps_the_lamps_and_drops_what_is_off_screen() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 100.0)
	var darkness := _darkness(crossing.session())
	var body: PlayerBody = crossing.session().body(1)
	var lamp := LightSpot.new()
	lamp.use_kind(light.kind_of(&"chismosa"))
	lamp.position = body.global_position + Vector2(TILE, 0.0)
	crossing.session().add_child(lamp)
	var lights: Array[Vector3] = darkness.world_lights(body, crossing)
	assert_true(lights.size() >= 2)
	assert_almost_eq(lights[1].x, lamp.global_position.x, 0.5, "a lamp comes before any glint")
	# Many glints and one point far off the view: the cap keeps the first ones and the far one is culled.
	var many: Array[Vector3] = [Vector3(10.0, 10.0, 8.0), Vector3(5000.0, 5000.0, 8.0)]
	for index: int in 40:
		many.append(Vector3(20.0 + float(index), 30.0, 8.0))
	var packed: PackedVector3Array = NightDarkness.screen_lights(many, Transform2D.IDENTITY, Rect2(0.0, 0.0, 640.0, 360.0))
	assert_eq(packed.size(), NightDarkness.MAX_LIGHTS, "at most the shader's count")
	assert_eq(packed[0], Vector3(10.0, 10.0, 8.0), "in order")
	assert_eq(packed[1], Vector3(20.0, 30.0, 8.0), "the far one is not sent")
	var scaled: PackedVector3Array = NightDarkness.screen_lights([Vector3(10.0, 10.0, 8.0)] as Array[Vector3], Transform2D.IDENTITY.scaled(Vector2(2.0, 2.0)), Rect2(0.0, 0.0, 640.0, 360.0))
	assert_eq(scaled[0], Vector3(20.0, 20.0, 16.0), "screen px, the pool scaled with the view")
	lamp.queue_free()
