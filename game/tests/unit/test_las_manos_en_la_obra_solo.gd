extends GutTest
## las-manos-en-la-obra (art-pass "A swing, then its blow", "Work leaves its chips", "The tool in the hand
## works", "What is made shows on the bench", "Fishing is seen", "Food and drink are seen in the hand", "What is
## won flies to the hands", "Feet mark the sand", "Things open and give"; survival-meters "Hurt cue on the
## body") with exactly 1 player, offline (no hosting, no port, no second peer): each is drawn from what the lone
## player's body does today, tells nothing before the host's roll, and moves nothing. The looks are stepped by
## hand, so the times are exact.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const T := DataEnums.Terrain
const STEP_S: float = 1.0 / 60.0
const WORK_STEP_S: float = 0.05
const RECIPE: StringName = &"snare"

var settings_path: String = UserTmp.path("test_las_manos_en_la_obra_settings.cfg")
var session: CoopSession = null
var me: PlayerBody = null
var look: PlayerLook = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	HurtCues.reduce_flashes = false


func after_each() -> void:
	HandWork.roll = Callable()
	HurtCues.reduce_flashes = false
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _start() -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	_take(session.body(CoopSession.HOST_ID))


# The look of `body` is stepped by the test from here on.
func _take(body: PlayerBody) -> void:
	me = body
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


func _fx() -> WorkFx:
	var recorder: Node = (load("res://scripts/autoload/audio_manager.gd") as Script).new()
	add_child_autofree(recorder)
	var fx := WorkFx.new()
	fx.audio = recorder
	add_child_autofree(fx)
	fx.set_process(false)
	fx.bind(session, CoopSession.HOST_ID)
	return fx


# The player holds interact for `seconds`: the body, then the look, then the work's view.
func _hold(seconds: float, fx: WorkFx = null) -> void:
	for i: int in roundi(seconds / WORK_STEP_S):
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		me.advance(WORK_STEP_S)
		look.step(WORK_STEP_S)
		if fx != null:
			fx.step(WORK_STEP_S)


func _let_go(fx: WorkFx = null) -> void:
	me.intent = MoveIntent.create()
	me.advance(WORK_STEP_S)
	look.step(WORK_STEP_S)
	if fx != null:
		fx.step(WORK_STEP_S)


func _flies(parent: Node) -> Array[TakeFly]:
	var found: Array[TakeFly] = []
	for child: Node in parent.get_children():
		if child is TakeFly and not child.is_queued_for_deletion():
			found.append(child as TakeFly)
	return found


func _pops(parent: Node) -> int:
	return parent.get_children().filter(func(child: Node) -> bool: return child is PropPop).size()


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


# --- a swing, then its blow ------------------------------------------------------------------------

func test_the_hit_is_at_once_and_the_blow_is_seen_with_the_stroke() -> void:
	_start()
	var data := GameState.content.get_entry(&"creatures", &"reef_shark") as CreatureData
	var beast := session.spawn_creature(data, session.to_local(me.global_position) + Vector2(12.0, 0.0))
	beast.set_physics_process(false)
	var flash := beast.get_node(^"HitFlash") as HitFlash
	flash.set_process(false)
	flash._process(STEP_S)
	var health: float = beast.health_left
	assert_eq(session.attack_for(CoopSession.HOST_ID), Pelea.Outcome.HIT)
	assert_lt(beast.health_left, health, "the blow is dealt on the tick of the press")
	assert_eq(beast.hit_serial, 1)
	var arc: SwingArc = null
	for child: Node in me.get_children():
		if child is SwingArc:
			arc = child as SwingArc
	assert_not_null(arc)
	if arc == null:
		return
	arc.set_process(false)
	assert_eq(arc.frame(), 0, "the arm goes back first")
	flash._process(STEP_S)
	assert_eq(_sparks(beast), 0, "no spark while it is back")
	arc._process(arc.life_s * 0.36)
	assert_eq(arc.frame(), SwingArc.STROKE_FRAME, "then the stroke")
	flash._process(STEP_S)
	assert_eq(_sparks(beast), 0, "a breath before the blow")
	arc._process(arc.life_s * 0.1)
	assert_eq(arc.blow_in_s(), 0.0)
	flash._process(STEP_S)
	assert_eq(_sparks(beast), 1, "and the spark with it")


func _sparks(beast: Node) -> int:
	return beast.get_parent().get_children().filter(func(child: Node) -> bool: return child is HitSpark).size()


func test_a_miss_or_no_swing_holds_nothing_back() -> void:
	_start()
	assert_eq(SwingArc.until_blow(me, me.global_position), 0.0, "no swing: at once (a trap, a fire)")
	assert_eq(session.attack_for(CoopSession.HOST_ID), Pelea.Outcome.MISSED)
	assert_eq(SwingArc.until_blow(me, me.global_position), 0.0, "a miss lands on nobody")


# --- work --------------------------------------------------------------------------------------------

func _buried(at: Vector2, hold_s: float) -> BuriedCache:
	var cache := BuriedCache.new()
	cache.hold_time_s = hold_s
	session.add_child(cache)
	cache.position = at
	cache.interacted.connect(func(_by: Node) -> void: cache.dug = true)
	return cache


func test_a_dig_throws_its_sand_which_lies_until_the_work_stops() -> void:
	_start()
	var fx := _fx()
	_buried(session.to_local(me.global_position) + Vector2(8.0, 4.0), 6.0)
	_let_go(fx)
	_hold(1.6, fx)
	assert_gt(fx.tick_count, 2)
	var lying: int = fx.chips.chips.filter(func(chip: WorkChips.Chip) -> bool: return chip.lying).size()
	assert_gt(lying, fx.tuning.chips_max, "the sand of the strokes before lies round it")
	_hold(1.0, fx)
	assert_gt(fx.chips.chips.filter(func(chip: WorkChips.Chip) -> bool: return chip.lying).size(), lying, "and grows with the work")
	assert_lte(fx.chip_count(), fx.tuning.chips_cap)
	for i: int in roundi((fx.tuning.chip_life_s + 0.6) / WORK_STEP_S):
		_let_go(fx)
	assert_eq(fx.chip_count(), 0, "gone a moment after the work stops")


func test_the_thing_dug_gives_and_never_moves() -> void:
	_start()
	var fx := _fx()
	var cache := _buried(session.to_local(me.global_position) + Vector2(8.0, 4.0), 6.0)
	var at: Vector2 = cache.position
	_let_go(fx)
	_hold(0.2, fx)
	assert_eq(fx.wobble_count(), 1, "a mound with no sprite gives too")
	assert_eq(cache.position, at, "its node, which the simulation reads, stays")
	fx.settle()
	assert_eq(cache.position, at)


func test_the_tool_carried_for_the_work_is_in_the_hands() -> void:
	_start()
	_buried(session.to_local(me.global_position) + Vector2(10.0, 0.0), 6.0)
	me.inventory.add(&"shovel_oar", 1)
	me.held_slot = 0
	_let_go()
	assert_null(look.hands.tool.item, "free hands hold nothing")
	_hold(0.3)
	assert_eq(look.hands.doing, BodyGesture.WORK)
	assert_eq(look.hands.tool.item, _item(&"shovel_oar"), "the shovel digs")
	assert_true(look.hands.tool.visible)
	_let_go()
	assert_null(look.hands.tool.item, "and is put away with the work")
	me.inventory.slots[0].clear()
	_hold(0.3)
	assert_null(look.hands.tool.item, "a dig by hand shows no tool")


# --- what is made at the bench -------------------------------------------------------------------------

func test_what_is_made_fills_on_the_bench_and_flies_to_the_hands() -> void:
	_start()
	var fx := _fx()
	var bench := Workbench.new()
	bench.name = "Bench"
	session.add_child(bench)
	bench.global_position = me.global_position + Vector2(0.0, -10.0)
	me.inventory.add(&"driftwood", 1)
	me.inventory.add(&"rope", 1)
	var recipe := GameState.content.get_entry(&"recipes", RECIPE) as RecipeData
	assert_null(BodyTask.of(me), "free hands")
	assert_true(me.crafter.start(recipe, bench))
	var takes_s: float = me.crafter.bench_time_s()
	var ticked: Array[StringName] = []
	fx.ticked_silent.connect(func(_at: Vector2, material: StringName) -> void: ticked.append(material))
	fx.ticked.connect(func(_at: Vector2, _material: StringName) -> void: fail_test("the work radio is not told of it"))
	var rows: Array[int] = []
	for i: int in 4:
		for beat: int in roundi(takes_s * 0.2 / WORK_STEP_S):
			_craft_step(fx)
		rows.append(look.hands.making.rows)
	assert_true(look.hands.making.visible, "what is made is on the bench")
	assert_eq(look.hands.making.texture, PlantLooks.shown_icon(_item(RECIPE), look), "its own picture")
	assert_eq(rows, _rising(rows), "it fills as the work goes: %s" % [rows])
	assert_gt(rows[3], rows[0])
	assert_eq(look.gesture.now, BodyGesture.WORK, "the hands work it")
	assert_gt(ticked.size(), 3)
	assert_eq(ticked[0], &"bench", "and it ticks")
	var row: Array = WorkShown.craft_to_net(me.crafter, BodyTask.BENCH)
	assert_eq(row.size(), WorkShown.CRAFT_ROW_SIZE)
	assert_eq(row[4], String(RECIPE), "the row every peer is sent names what is made")
	assert_true(WorkShown.valid(row))
	assert_eq(me.work_fraction(), -1.0, "a craft is no hold: no ring over anybody")
	assert_eq(_flies(session).size(), 0)
	for beat: int in roundi(takes_s * 0.25 / WORK_STEP_S):
		_craft_step(fx)
	assert_eq(me.inventory.count_id(RECIPE), 1, "made in its own time, as ever")
	assert_false(look.hands.making.visible, "the bench is clear")
	var flies := _flies(session)
	assert_eq(flies.size(), 1, "and it goes to the hands")
	if flies.size() == 1:
		assert_eq(flies[0].from, bench.global_position + MakingLook.OVER_PX, "from where it was drawn")
	assert_eq(WorkShown.craft_to_net(me.crafter, BodyTask.BENCH), [], "nothing made, nothing sent")


func _craft_step(fx: WorkFx) -> void:
	me.advance(WORK_STEP_S)
	me.crafter.advance(WORK_STEP_S)
	look.step(WORK_STEP_S)
	fx.step(WORK_STEP_S)


func _rising(rows: Array[int]) -> Array[int]:
	var sorted: Array[int] = rows.duplicate()
	sorted.sort()
	return sorted


func test_a_row_with_a_recipe_is_five_values_and_a_bad_one_is_refused() -> void:
	var good: Array = [BodyTask.BENCH, Vector2.ONE, 1.0, 10.0, String(RECIPE)]
	assert_true(WorkShown.valid(good))
	var shown := WorkShown.new()
	shown.take(good)
	assert_eq(shown.recipe_id, RECIPE)
	shown.take([&"pick_up", Vector2.ONE, 0.0, 1.0])
	assert_eq(shown.recipe_id, &"", "a hold makes nothing")
	for bad: Variant in [3, null, Vector2.ONE, "x".repeat(WorkShown.MAX_PROMPT_LENGTH + 1)]:
		assert_false(WorkShown.valid([BodyTask.BENCH, Vector2.ONE, 1.0, 10.0, bad]), "refused: %s" % [bad])
	assert_false(WorkShown.valid(good + [1]), "six values")
	# A recipe this peer does not know shows no picture and no error.
	var making := MakingLook.new()
	add_child_autofree(making)
	var task := BodyTask.new()
	task.prompt_id = BodyTask.BENCH
	task.recipe_id = &"no_such_recipe"
	making.follow(task)
	assert_false(making.visible)


# --- fishing -------------------------------------------------------------------------------------------

# A session on a beach with deep water from three tiles east of the player, a line in their hand.
func _shore() -> FishingLook:
	_start()
	me.global_position = Vector2(8.0, 8.0)
	var terrain := GridTerrain.new()
	terrain.default_terrain = T.BEACH
	for x: int in range(2, 9):
		for y: int in range(-8, 9):
			terrain.set_cell(Vector2i(x, y), T.DEEP)
	me.terrain = terrain
	me.inventory.add(&"fishing_line", 1)
	me.held_slot = 0
	_fish(0.0)
	return look.hands.fishing


func _fish(seconds: float, held: bool = true) -> void:
	for i: int in roundi(seconds / WORK_STEP_S):
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, held)
		me.advance(WORK_STEP_S)
		me.crafter.hand_work._physics_process(WORK_STEP_S)
		look.step(WORK_STEP_S)


func test_a_cast_is_seen_and_what_bites_only_at_the_end() -> void:
	var fishing: FishingLook = _shore()
	_fish(0.1, false)
	var at: Vector2 = me.global_position
	watch_signals(fishing)
	var takes_s: float = me.crafter.hand_work.hold_time_for(me)
	var fish: StringName = Spoilage.tuning().cast_item_id
	HandWork.roll = func() -> float: return 0.0
	_fish(0.2)
	assert_eq(fishing.kind, FishingLook.Kind.LINE)
	assert_eq(fishing.body_frame(), FishingLook.BACK, "the arm goes back")
	assert_false(fishing.out())
	assert_eq(look.sprite.animation, &"fish_side", "in the body's own frames")
	assert_false(look.sprite.flip_h, "turned to the water")
	assert_signal_not_emitted(fishing, "splashed")
	_fish(0.6)
	assert_true(fishing.out(), "the float is on the water")
	assert_signal_emit_count(fishing, "splashed", 1, "it landed")
	assert_eq(me.terrain.terrain_at(Vector2i((fishing.water / 16.0).floor())), T.DEEP, "deep water, where the fish are")
	_fish(takes_s - 1.6)
	assert_signal_emitted(fishing, "float_dipped", "it was nibbled at")
	assert_eq(me.inventory.count_id(fish), 0)
	assert_false(fishing.landed, "nothing tells the catch before the roll")
	assert_eq(_flies(session).size(), 0)
	_fish(0.6)
	assert_true(fishing.under(), "the bite pulls it under")
	_fish(0.4)
	assert_eq(me.inventory.count_id(fish), 1, "a fish, on the same tick as ever")
	var flies := _flies(session)
	assert_eq(flies.size(), 1, "one fish comes out")
	if flies.size() == 1:
		assert_eq(flies[0].from, fishing.water, "out of the water where the line was")
	assert_true(fishing.landed)
	assert_eq(me.global_position, at, "and nobody moved")
	_fish(FishingLook.IN_S + 0.3, false)
	assert_eq(fishing.kind, FishingLook.Kind.NONE, "the line is in")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")
	# And one that brings nothing: the same wait, the same bite, an empty line.
	HandWork.roll = func() -> float: return 0.99
	for fly: TakeFly in flies:
		fly.free()
	_fish(takes_s - 0.1)
	assert_true(fishing.under(), "the same bite")
	_fish(0.3)
	assert_eq(me.inventory.count_id(fish), 1)
	assert_false(fishing.landed)
	assert_eq(_flies(session).size(), 0, "no fish flies")


func test_letting_go_brings_the_line_in() -> void:
	var fishing: FishingLook = _shore()
	_fish(0.1, false)
	_fish(2.0)
	assert_true(fishing.visible)
	_fish(FishingLook.IN_S + 0.1, false)
	assert_eq(fishing.kind, FishingLook.Kind.NONE)
	assert_false(fishing.visible)
	_fish(0.5, false)
	assert_false(String(look.sprite.animation).begins_with("fish_"), "and the arms come down")


func test_the_net_the_spear_and_the_jug_work_the_shallows() -> void:
	_start()
	var terrain := GridTerrain.new()
	terrain.default_terrain = T.SHALLOWS
	me.terrain = terrain
	var kinds: Dictionary[StringName, FishingLook.Kind] = {
		&"net": FishingLook.Kind.NET, &"spear": FishingLook.Kind.SPEAR, &"plastic_jug": FishingLook.Kind.SCOOP,
	}
	for id: StringName in kinds:
		me.inventory.from_net([])
		assert_gt(me.inventory.add(id, 1), 0, "%s fits" % id)
		me.held_slot = 0
		_fish(1.0, false)
		_fish(1.0)
		var fishing: FishingLook = look.hands.fishing
		assert_eq(fishing.kind, kinds[id], String(id))
		assert_true(TerrainQuery.is_water(me.terrain.terrain_at(Vector2i((fishing.water / 16.0).floor()))))
		assert_lte(fishing.water.distance_to(me.global_position), FishingLook.NET_PX + 2.0, "within reach of the arms")
		assert_null(look.hands.tool.item, "it is drawn once")


# --- what is won ---------------------------------------------------------------------------------------

func test_what_a_use_puts_in_the_bag_comes_from_the_thing_used_once() -> void:
	_start()
	var tree := Interactable.new()
	session.add_child(tree)
	tree.global_position = me.global_position + Vector2(12.0, 0.0)
	tree.interacted.connect(func(by: Node) -> void: (by as PlayerBody).inventory.add(&"driftwood", 2))
	tree.use(me)
	var flies := _flies(session)
	assert_eq(flies.size(), 1, "one flight for a kind, however many")
	if flies.size() == 1:
		assert_eq(flies[0].from, tree.global_position)
		assert_eq(flies[0].target, me)
	# A thing that already shows its own take is not shown twice.
	var pickup := session.spawn_pickup(&"coco", 1, session.to_local(me.global_position) + Vector2(8.0, 0.0))
	pickup.interactable.use(me)
	assert_eq(_flies(session).size(), 2)
	var talk := Interactable.new()
	session.add_child(talk)
	talk.use(me)
	assert_eq(_flies(session).size(), 2, "a use that brings nothing shows nothing")


func test_a_flight_from_afar_is_longer_and_higher() -> void:
	_start()
	var times: Array[float] = []
	var heights: Array[float] = []
	for gap: float in [10.0, 60.0, 400.0]:
		var fly := TakeFly.new()
		fly.target = me
		fly.from = me.global_position + TakeFly.HANDS + Vector2(gap, 0.0)
		session.add_child(fly)
		times.append(fly.flight_s())
		heights.append(fly.hop_px())
	assert_eq(times[0], TakeFly.LIFE_S)
	assert_gt(times[1], times[0])
	assert_eq(times[2], TakeFly.LONG_S, "never longer than a short breath")
	assert_gt(heights[1], heights[0])
	assert_eq(heights[2], TakeFly.HOP_MAX_PX)


# --- food in the hand ----------------------------------------------------------------------------------

func test_a_meal_goes_to_the_mouth_and_loses_its_bites() -> void:
	_start()
	var food: Mouthful = look.hands.mouthful
	_watch(0.1)
	assert_false(food.visible)
	var seen_bites: Dictionary[int, bool] = {}
	var seen_frames: Dictionary[int, bool] = {}
	for i: int in 90:
		food.told(_item(&"mango"), Mouthful.EAT, i / 90.0)
		look.step(STEP_S)
		seen_bites[food.bites()] = true
		seen_frames[look.gesture.frame] = true
	assert_eq(food.item, _item(&"mango"))
	assert_eq(look.gesture.now, BodyGesture.USE, "the arms lift it")
	assert_eq(seen_bites.keys(), [0, 1, 2], "bite by bite")
	assert_eq(seen_frames.size(), 2, "up to the mouth and down")
	_watch(0.1)
	assert_true(food.visible, "the last bite")
	_watch(Mouthful.LAST_S)
	assert_false(food.visible, "and it is gone")
	food.told(_item(&"mango"), Mouthful.EAT, 0.4)
	look.step(STEP_S)
	look.step(STEP_S)
	assert_false(food.visible, "let go half way: it is put down")
	assert_eq(me.inventory.count_id(&"mango"), 0, "the drawing eats nothing")


# --- feet ----------------------------------------------------------------------------------------------

func _walk_on(ground: DataEnums.Terrain, by: Vector2, frames: int) -> SandPrints:
	var terrain := GridTerrain.new()
	terrain.default_terrain = ground
	me.terrain = terrain
	me.movement_state = MovementStep.Move.WALK
	look.step(STEP_S)
	for i: int in frames:
		me.global_position += by
		look.step(STEP_S)
	return look.sand_prints


func test_feet_mark_the_sand_and_nothing_else() -> void:
	_start()
	var prints: int = _walk_on(T.BEACH, Vector2(1.0, 0.0), 70).prints.size()
	assert_between(prints, 8, 10, "one print a stride")
	var sides: Dictionary[float, bool] = {}
	for made: SandPrints.Print in look.sand_prints.prints:
		sides[made.at.y] = true
	assert_eq(sides.size(), 2, "left and right")
	assert_eq(_walk_on(T.ROCK, Vector2(1.0, 0.0), 70).prints.size(), 0, "none on rock, and new ground starts clean")
	assert_eq(_walk_on(T.SHALLOWS, Vector2(1.0, 0.0), 70).prints.size(), 0, "none in the water")
	_walk_on(T.BEACH, Vector2.ZERO, 5)
	me.global_position += Vector2(400.0, 0.0)
	look.step(STEP_S)
	assert_eq(look.sand_prints.prints.size(), 0, "a leap is no step")
	assert_gt(_walk_on(T.DUNE, Vector2(0.0, 1.0), 30).prints.size(), 2)
	_watch(SandPrints.LIFE_S + 0.1)
	assert_eq(look.sand_prints.prints.size(), 0, "and the wind takes them")


func test_dust_has_the_colours_of_its_ground() -> void:
	var dust := RunDust.new()
	add_child_autofree(dust)
	var seen: Dictionary[Color, bool] = {}
	for ground: DataEnums.Terrain in [T.BEACH, T.SCRUB, T.CASUARINA, T.SHINGLE]:
		dust._puffs.clear()
		dust.step(STEP_S, true, Vector2.RIGHT, ground)
		assert_eq(dust.puff_count(), 2)
		seen[dust._puffs[0].colours[0]] = true
		dust.step(STEP_S, false, Vector2.RIGHT, ground)
		assert_eq(dust.puff_count(), 4, "two more as it pulls up")
		assert_gt(dust._puffs[3].at.x, dust.global_position.x, "before its feet")
	assert_eq(seen.size(), 4, "each its own")
	dust._puffs.clear()
	dust.step(STEP_S, true, Vector2.RIGHT, T.ROCK)
	assert_eq(dust.puff_count(), 0, "rock raises none")


# --- things that open, and a body that falls -----------------------------------------------------------

func test_a_thing_opened_pops_and_stays_where_it_stands() -> void:
	_start()
	var cache := _buried(Vector2(100.0, 100.0), 1.0)
	assert_eq(_pops(cache), 0)
	PropPop.open(cache)
	assert_eq(_pops(cache), 1)
	assert_eq(cache.position, Vector2(100.0, 100.0), "its node does not move")
	for child: Node in cache.get_children():
		if child is PropPop:
			(child as PropPop)._process(PropPop.STEP_S * PropPop.JUMP.size() + 0.01)
	await wait_process_frames(2)
	assert_eq(_pops(cache), 0, "it is over in half a second")


func test_a_falling_body_is_never_hidden_and_raises_dust() -> void:
	_start()
	_watch(0.1)
	assert_eq(_pops(me.get_parent()), 0)
	me.meters.harm(500.0, &"land_crab")
	var hidden: int = 0
	for i: int in 36:
		look.step(STEP_S)
		if (look.sprite.material as ShaderMaterial).get_shader_parameter(&"hurt_hidden"):
			hidden += 1
	assert_true(PlayerPose.lies(look.pose), "down")
	assert_eq(hidden, 0, "the whole fall is seen")
	assert_eq(_pops(me.get_parent()), 1, "and its dust as it lands")


# --- none of it moves anything -------------------------------------------------------------------------

# Two identical runs of the same dig and craft, one drawn and one not.
func test_the_run_is_the_same_drawn_or_not() -> void:
	var drawn: Array = _run(true)
	var bare: Array = _run(false)
	assert_eq(drawn, bare, "the same run, frame by frame")


func _run(draws: bool) -> Array:
	var run := SESSION_SCENE.instantiate() as CoopSession
	add_child(run)
	session = run
	run.start()
	_take(run.body(CoopSession.HOST_ID))
	var fx := WorkFx.new()
	add_child(fx)
	fx.set_process(false)
	fx.bind(run, CoopSession.HOST_ID)
	var cache := _buried(run.to_local(me.global_position) + Vector2(8.0, 4.0), 1.5)
	var bench := Workbench.new()
	bench.name = "Bench"
	run.add_child(bench)
	bench.global_position = me.global_position + Vector2(0.0, -40.0)
	me.inventory.add(&"driftwood", 1)
	me.inventory.add(&"rope", 1)
	var frames: Array = []
	for i: int in 300:
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, i < 40)
		if i == 60:
			me.global_position = bench.global_position + Vector2(0.0, 10.0)
			me.crafter.start(GameState.content.get_entry(&"recipes", RECIPE) as RecipeData, bench)
		me.advance(WORK_STEP_S)
		me.crafter.advance(WORK_STEP_S)
		if draws:
			look.step(WORK_STEP_S)
			fx.step(WORK_STEP_S)
		frames.append([me.position, me.interaction_hold.progress_s, me.inventory.to_net(), me.meters.energy, cache.position, cache.dug])
	fx.free()
	run.free()
	return frames
