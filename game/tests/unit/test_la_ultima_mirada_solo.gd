extends GutTest
## la-ultima-mirada, the last look at whole runs with every group of motion in: with exactly 1 player, offline, the fish
## that leaves the hull goes down into the sea and is not there one frame and gone the next; and a swell that runs along
## a row of boards lifts the first as it lands and each of the others as it gets there.

const STEP_S: float = 0.1
const WEST: int = CrossingBeat.Side.WEST


func before_each() -> void:
	NetManager.start_solo()
	FixtureRoutes.put_in()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 10.0)
	WeatherManager.sky.weather.apply(&"calm", 600.0, &"", -1.0)


func after_each() -> void:
	FixtureRoutes.take_out()
	WeatherManager.stop()
	NetManager.leave()


# A 1-player raft crossing with `id` riding along for sure.
func _with(id: StringName, fitted: Array[StringName] = []) -> CrossingCreatures:
	var session := CrossingRig.make_session(self, 1)
	session.creature_catalog = GameState.content
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 180.0, [] as Array[RefCounted], fitted)
	crossing.body_of(1).climate = WeatherManager.sky.climate
	var data := (GameState.content.get_entry(&"creatures", id) as CreatureData).duplicate() as CreatureData
	var rules: Array[CreatureSpawnRuleData] = []
	for rule: CreatureSpawnRuleData in data.spawn_rules:
		var sure := rule.duplicate() as CreatureSpawnRuleData
		sure.chance = 1.0
		rules.append(sure)
	data.spawn_rules = rules
	return CrossingCreatures.attach(crossing, DataEnums.ChainFamily.COAST, DataEnums.DistanceBand.FAR, [data] as Array[CreatureData])


# How much of `fish` is seen as it leaves, a number a step: 1 as it swims, 0 when nothing shows. It ends as the host
# takes it away.
func _seen_leaving(fish: Creature, riders: CrossingCreatures) -> PackedFloat32Array:
	var look := fish.get_node(^"Look") as CreatureLook
	look.set_process(false)
	var seen := PackedFloat32Array()
	for _step: int in 60:
		look.step(STEP_S)
		var water := look.sprite.material as ShaderMaterial
		seen.append(float(water.get_shader_parameter(&"under_water")) / look.art.entry(fish.data.id).under_water if look.sprite.visible else 0.0)
		riders.crossing.advance(STEP_S)
		fish.advance(STEP_S)
		if fish.is_queued_for_deletion():
			break
	return seen


func _goes_down(seen: PackedFloat32Array, who: String) -> void:
	assert_eq(seen[0], 1.0, "%s, whole as it turns away" % who)
	for index: int in range(1, seen.size()):
		assert_between(seen[index - 1] - seen[index], 0.0, 0.2, "%s goes a step at a time" % who)
	assert_eq(seen[-1], 0.0, "%s is not seen when the host takes it away" % who)


func test_the_shooed_remora_goes_down_into_the_sea() -> void:
	var riders := _with(&"remora")
	var remora: Creature = riders.creatures()[0]
	for _step: int in 200:
		riders.crossing.advance(STEP_S)
		remora.advance(STEP_S)
		if remora.state_name() == &"CLING":
			break
	assert_eq(remora.state_name(), &"CLING")
	var look := remora.get_node(^"Look") as CreatureLook
	look.step(STEP_S)
	assert_true(remora.shoo(riders.crossing.body_of(1)))
	_goes_down(_seen_leaving(remora, riders), "the remora")


func test_the_needlefish_goes_down_as_the_day_comes() -> void:
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	var riders := _with(&"agujon")
	var fish: Creature = riders.creatures()[0]
	fish.advance(STEP_S)
	var look := fish.get_node(^"Look") as CreatureLook
	look.step(STEP_S)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 10.0)
	fish.advance(STEP_S)
	assert_eq(fish.state_name(), &"GONE")
	assert_false(ApuntesTable.standard().row_for(&"agujon").away_states.is_empty(), "and nobody takes notes of it")
	var keeper := ApuntesKeeper.new()
	add_child_autofree(keeper)
	keeper.set_process(false)
	keeper.session = riders.crossing.session()
	keeper.table = ApuntesTable.standard()
	keeper.apuntes = Apuntes.new(keeper.table)
	var body := riders.crossing.body_of(1)
	body.global_position = fish.global_position + Vector2(24.0, 0.0)
	assert_false(keeper.is_watched(fish, keeper.table.row_for(&"agujon"), body), "a fish on its way down")
	_goes_down(_seen_leaving(fish, riders), "the needlefish")


func test_the_flukes_of_the_whale_go_under_before_it_is_gone() -> void:
	var riders := _with(&"cachalote")
	var whale: Creature = riders.creatures()[0]
	var look := whale.get_node(^"Look") as CreatureLook
	look.set_process(false)
	for _step: int in 900:
		look.step(STEP_S)
		riders.crossing.advance(STEP_S)
		whale.advance(STEP_S)
		if whale.state_name() == &"DIVE":
			break
	assert_eq(whale.state_name(), &"DIVE")
	var entry: CreatureArtEntry = look.art.entry(&"cachalote")
	var frames: SpriteFrames = whale.data.sprite_frames
	var last: int = frames.get_frame_count(&"dive") - 1
	var up_until: float = last / frames.get_animation_speed(&"dive")
	assert_gte(entry.deep_after_s, up_until, "the flukes come up whole")
	var tuning: CreatureMotionTuning = CreatureMotionTuning.standard()
	assert_lt(entry.deep_after_s + tuning.deep_steps * tuning.deep_step_s, SurfaceDive.DIVE_S - 0.2, "and are under before the host takes it")
	var picture: Image = frames.get_frame_texture(&"dive", last).get_image()
	var top: int = picture.get_used_rect().position.y
	assert_gte(tuning.deep_steps * entry.deep_px, entry.water_line_px - top, "the last step has all of them under the line")
	_goes_down(_seen_leaving(whale, riders), "the whale")


# When each board of a row of `riders` is first lifted by a swell that lands at 20 s, from the west to the east.
func _lifted(riders: int) -> PackedFloat32Array:
	var crossing := CrossingRig.make(self, &"test_board", riders, 100.0, 60.0, [CrossingBeat.create(20.0, CrossingBeat.Kind.SWELL, 0, WEST)])
	var ride := CrossingRide.of(crossing)
	ride.set_process(false)
	var when := PackedFloat32Array()
	when.resize(riders)
	when.fill(-1.0)
	while crossing.elapsed_s < 27.0:
		ride.step(STEP_S)
		for index: int in riders:
			if when[index] < 0.0 and ride.water_px(index) != 0:
				when[index] = crossing.elapsed_s
		crossing.advance(STEP_S)
	return when


func test_whoever_swims_by_the_last_board_rises_with_it() -> void:
	var crossing := CrossingRig.make(self, &"test_board", 4, 100.0, 60.0, [CrossingBeat.create(20.0, CrossingBeat.Kind.SWELL, 0, WEST)])
	var ride := CrossingRide.of(crossing)
	ride.set_process(false)
	var last: Rect2 = CrossingRide.hull_rect(crossing, 3)
	var body := crossing.body_of(4)
	body.auto_advance = false
	body.set_physics_process(false)
	crossing.throw_in(4)
	body.global_position = Vector2(last.end.x + 24.0, last.get_center().y)
	var look := body.get_node(^"Look") as PlayerLook
	look.set_process(false)
	var board_at: float = -1.0
	var risen_at: float = -1.0
	while crossing.elapsed_s < 27.0:
		ride.step(STEP_S)
		if board_at < 0.0 and ride.water_px(3) != 0:
			board_at = crossing.elapsed_s
		if risen_at < 0.0 and roundi(look.ride_px.y - look.beside_px.y) != 0:
			risen_at = crossing.elapsed_s
		crossing.advance(STEP_S)
		body.global_position = Vector2(last.end.x + 24.0, last.get_center().y)
	var apart: float = last.end.x + 24.0 - last.get_center().x
	assert_gt(board_at, 20.0)
	assert_almost_eq(risen_at - board_at, apart / CrossingSwellLook.speed_px(crossing, crossing.plan.events[0] as CrossingBeat), STEP_S * 2.5, "as the crest gets to them")


func test_a_row_of_boards_rises_as_the_crest_gets_to_each() -> void:
	var alone: PackedFloat32Array = _lifted(1)
	assert_almost_eq(alone[0], 20.0, 1.0, "a lone board as the crest lands")
	var row: PackedFloat32Array = _lifted(4)
	assert_almost_eq(row[0], alone[0], STEP_S * 1.5, "so does the first of four")
	var crossing := CrossingRig.make(self, &"test_board", 4, 100.0, 60.0, [CrossingBeat.create(20.0, CrossingBeat.Kind.SWELL, 0, WEST)])
	var beat := crossing.plan.events[0] as CrossingBeat
	for index: int in range(1, 4):
		var apart: float = CrossingRide.hull_rect(crossing, index).get_center().x - CrossingRide.hull_rect(crossing, 0).get_center().x
		assert_almost_eq(row[index] - row[0], apart / CrossingSwellLook.speed_px(crossing, beat), STEP_S * 1.5, "board %d as the crest gets there" % index)


# --- the fall into the sea ----------------------------------------------------------------------------

# A lone rider of a raft that has left the island, for the lines of the meters.
func _rider(beats: Array[RefCounted] = []) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, beats)
	crossing.set_physics_process(false)
	var routes := IslandRoutes.new()
	routes.name = "Routes"
	routes.departed[1] = &"raft"
	crossing.session().add_child(routes)
	var body := crossing.body_of(1)
	body.auto_advance = false
	body.set_physics_process(false)
	(body.get_node(^"Look") as PlayerLook).set_process(false)
	CrossingRide.of(crossing).set_process(false)
	return crossing


# One frame of the crossing, of what is drawn of it and of the rider.
func _frame(crossing: Crossing, delta: float) -> void:
	crossing.advance(delta)
	CrossingRide.of(crossing).step(delta)
	(crossing.body_of(1).get_node(^"Look") as PlayerLook).step(delta)


func test_the_fall_and_the_splash_are_seen_before_a_word_is_said() -> void:
	var crossing := _rider()
	var body := crossing.body_of(1)
	var voices := MeterVoices.new()
	add_child_autofree(voices)
	voices.set_process(false)
	voices.bind(crossing.session())
	for _step: int in 60:
		_frame(crossing, 1.0 / 60.0)
		voices.tick(1.0 / 60.0)
	var water: BodyWater = BodyWater.of(body)
	assert_null(body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)))
	crossing.throw_in(1)
	# What the fall cost takes them over a step of the meter too: not that either.
	body.meters.energy = 40.0
	var up_at: float = -1.0
	var said_at: float = -1.0
	for step: int in 240:
		_frame(crossing, 1.0 / 60.0)
		voices.tick(1.0 / 60.0)
		if up_at < 0.0 and step > 5 and water.passage.act == WaterPassage.Act.NONE:
			up_at = step / 60.0
		if said_at < 0.0 and body.has_node(NodePath(CoopSession.BUBBLE_NAME)):
			said_at = step / 60.0
	assert_gt(up_at, 0.5, "it falls, goes under and comes up")
	assert_gt(said_at, up_at, "and only then speaks")
	assert_almost_eq(said_at, voices.tuning.overboard_s, 0.1)
	assert_gte(voices.tuning.overboard_s, 1.4, "what it cost has been read by then")


func test_what_is_written_over_a_swimmer_goes_with_the_figure() -> void:
	var crossing := _rider()
	var body := crossing.body_of(1)
	var look := body.get_node(^"Look") as PlayerLook
	_frame(crossing, STEP_S)
	crossing.throw_in(1)
	var off := func() -> Vector2: return look.position - look.ride_px + look.beside_px
	var most: float = 0.0
	for _step: int in 120:
		_frame(crossing, 1.0 / 60.0)
		assert_eq(PlayerLook.off_of(body), off.call())
		most = maxf(most, (off.call() as Vector2).length())
	assert_gt(most, 6.0, "it is drawn off its place on the way down")
	CrossingRig.put_beside_deck(crossing, body, 1.0)
	for _step: int in 90:
		_frame(crossing, 1.0 / 60.0)
	assert_gt(absf(look.beside_px.x), 6.0, "beside the hull's picture and not under it")
	assert_eq(PlayerLook.off_of(body), off.call())
	var bubble := crossing.session().show_bubble(body, "¡Oye!", null, 30.0)
	bubble._place()
	assert_eq(bubble.position.x, look.beside_px.x + look.water.lag().x, "the tail points at their head")
	var prompt := (load("res://scenes/ui/interact_prompt.tscn") as PackedScene).instantiate() as InteractPrompt
	add_child_autofree(prompt)
	prompt.set_physics_process(false)
	var head: float = (body.get_node(NodePath(NameTag.LOOK_NAME)) as BodyLook).head_y()
	var shift: Vector2 = prompt._drawn_rect(body).position - body.get_global_transform_with_canvas() * Vector2(-InteractPrompt.BODY_HALF_WIDTH_PX, head)
	assert_almost_eq(shift, look.position, Vector2(0.51, 0.51), "and a prompt looks for them where they are drawn, once")


# --- marks where they belong ---------------------------------------------------------------------------

func test_a_shark_out_at_sea_is_no_moment_for_the_libreta() -> void:
	var crossing := _rider()
	var session := crossing.session()
	var keeper := ApuntesKeeper.new()
	add_child_autofree(keeper)
	keeper.set_process(false)
	keeper.session = session
	keeper.table = ApuntesTable.standard()
	keeper.apuntes = Apuntes.new(keeper.table)
	var shark := session.spawn_creature(GameState.content.get_entry(&"creatures", CreatureThreats.SHARK_ID) as CreatureData, crossing.deck_center() + Vector2(40.0, 0.0))
	shark.set_physics_process(false)
	var row: Apunte = keeper.table.row_for(CreatureThreats.SHARK_ID)
	assert_false(keeper.is_watched(shark, row, crossing.body_of(1)), "it comes for the raft, whatever its state says")
	(session.get_node("Routes") as IslandRoutes).departed.clear()
	assert_true(keeper.is_watched(shark, row, crossing.body_of(1)), "ashore one that goes by is watched as before")


func test_a_rock_that_has_struck_takes_its_light_along() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(6.0, CrossingBeat.Kind.ROCK, 0, 0)]
	var crossing := _rider(beats)
	var hits := CrossingHits.of(crossing)
	hits.set_process(false)
	var rock := crossing.plan.events[0] as CrossingBeat
	var most: float = 0.0
	var seen: int = 0
	while crossing.elapsed_s < 9.0:
		_frame(crossing, STEP_S)
		hits.step(STEP_S)
		var glints: Array[Vector3] = NightDarkness.sea_glints(crossing, LightTuning.standard())
		if not crossing.beat_shown(rock) or not crossing.beat_on_sea(rock):
			continue
		seen += 1
		var shift: Vector2 = hits.shift_of(crossing, rock)
		most = maxf(most, shift.length())
		var at: Vector2 = (crossing.get_parent() as Node2D).global_transform * (crossing.beat_center(rock) + shift)
		assert_true(glints.any(func(glint: Vector3) -> bool: return Vector2(glint.x, glint.y).is_equal_approx(at)), "at %.1f s" % crossing.elapsed_s)
	assert_gt(seen, 10)
	assert_gt(most, 16.0, "it was pushed aside")


# The lights over the sea of `crossing` at this moment.
func _lit(crossing: Crossing) -> Array[Vector3]:
	return NightDarkness.sea_glints(crossing, LightTuning.standard())


func test_driftwood_that_came_apart_leaves_no_light_behind() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(6.0, CrossingBeat.Kind.DEBRIS, 0, 0)]
	var crossing := _rider(beats)
	var hits := CrossingHits.of(crossing)
	hits.set_process(false)
	var wood := crossing.plan.events[0] as CrossingBeat
	var before: int = 0
	var after: int = 0
	while crossing.elapsed_s < 9.0:
		_frame(crossing, STEP_S)
		hits.step(STEP_S)
		if not crossing.beat_shown(wood) or not crossing.beat_on_sea(wood):
			continue
		var gone: bool = crossing.elapsed_s >= wood.time_s + BlowPath.APART_S
		before += int(not gone)
		after += int(gone)
		assert_eq(_lit(crossing).size(), 0 if gone else 1, "at %.1f s" % crossing.elapsed_s)
	assert_true(hits.has_struck(crossing, wood))
	assert_gt(before, 10)
	assert_gt(after, 3, "it is still on the sea in the rules")


func test_the_light_of_flotsam_is_round_the_piece_and_slides_with_the_sea() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(6.0, CrossingBeat.Kind.FLOTSAM, 0, 0)]
	var crossing := _rider(beats)
	var hits := CrossingHits.of(crossing)
	hits.set_process(false)
	var ride := CrossingRide.of(crossing)
	var hazards := crossing.find_children("*", "CrossingHazards", true, false)[0] as CrossingHazards
	var piece := crossing.plan.events[0] as CrossingBeat
	var most: float = 0.0
	while crossing.elapsed_s < 8.0:
		_frame(crossing, STEP_S)
		hits.step(STEP_S)
		if not crossing.beat_shown(piece) or not crossing.beat_on_sea(piece):
			continue
		for slid: float in [0.0, 1.5]:
			ride.slip_tiles = slid
			var look := hazards.piece_look(piece)
			var middle: float = float((look["at"] as Vector2).x) + (look["texture"] as Texture2D).get_width() / 2.0 + hazards.global_position.x + CrossingRide.slip_px(crossing)
			var lights: Array[Vector3] = _lit(crossing)
			assert_eq(lights.size(), 1)
			assert_almost_eq(lights[0].x, middle, 1.0, "at %.1f s, the sea %.1f tiles off" % [crossing.elapsed_s, slid])
			most = maxf(most, absf(middle - crossing.beat_center(piece).x - CrossingRide.slip_px(crossing)))
		ride.slip_tiles = 0.0
	assert_gt(most, 8.0, "beside the hull it is drawn off its place")


func test_the_dots_over_a_swimmer_are_over_the_figure() -> void:
	var crossing := _rider()
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(crossing.session(), CoopSession.HOST_ID, true)
	var body := crossing.body_of(1)
	_frame(crossing, STEP_S)
	crossing.throw_in(1)
	CrossingRig.put_beside_deck(crossing, body, 1.0)
	for _step: int in 90:
		_frame(crossing, 1.0 / 60.0)
	var look := body.get_node(^"Look") as PlayerLook
	var off: Vector2 = PlayerLook.off_of(body)
	assert_gt(absf(off.x), 6.0)
	var there: Vector2 = hud.aparecidos.tell_point(body)
	look.beside_px -= off
	assert_almost_eq(there.x - hud.aparecidos.tell_point(body).x, hud.world_to_hud(off).x - hud.world_to_hud(Vector2.ZERO).x, 1.0)


# Where a rider stands about the deck.
func _spots() -> Array[Vector2]:
	var found: Array[Vector2] = []
	for y: int in range(-8, 41, 6):
		for x: int in range(-28, 29, 8):
			found.append(Vector2(float(x), float(y)))
	return found


func test_the_mark_of_a_job_aboard_is_not_drawn_on_words() -> void:
	var crossing := _rider()
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child(hud)
	hud.bind(crossing.session(), CoopSession.HOST_ID, true)
	hud.prompt.set_physics_process(false)
	var body := crossing.body_of(1)
	body.global_position = crossing.deck_center()
	await wait_physics_frames(3)
	var bubble: SpeechBubble = null
	var marks: int = 0
	var hidden: int = 0
	for spot: Vector2 in _spots():
		body.global_position = crossing.deck_center() + spot
		if is_instance_valid(bubble):
			bubble.free()
		hud.prompt.tick(1.0 / 60.0)
		var alone: Vector2 = hud.prompt.mark_position()
		if alone == InteractPrompt.NO_MARK:
			continue
		marks += 1
		bubble = crossing.session().show_bubble(body, "Por lo menos el cuarto y to' lo demás no se queja, que esto es lo que hay.", null, 30.0)
		MeterVoices.wrap_bubble(bubble, 112.0)
		await wait_physics_frames(2)
		hud.prompt.tick(1.0 / 60.0)
		var plate: Rect2 = bubble.plate_rect()
		var words := Rect2(hud.prompt.to_hud.call(plate.position), Vector2.ZERO).expand(hud.prompt.to_hud.call(plate.end))
		var over: bool = words.grow(1.0).has_point(alone)
		hidden += int(over)
		assert_eq(hud.prompt.mark_position(), InteractPrompt.NO_MARK if over else alone, "at %s, the words %s, the mark %s" % [spot, words, alone])
	gut.p("%d marks, %d under words" % [marks, hidden])
	assert_gt(hidden, 0, "some job lies under the words")
	hud.free()
