extends GutTest
## work-wobble (specs/art-pass "Work lands visibly", "Work tells respect Reducir destellos"), with
## exactly 1 player, offline (no hosting, no port, no second peer): a lone player's timed hold and a build's rising progress land ticks on this peer: the
## worked thing's sprites shift a pixel and come back, four to six chips in the material's colour
## fly and lie where they land while the work goes on (las-manos-en-la-obra), the material's tick is
## heard; work no material lists shows nothing; "Reducir destellos"
## leaves only the sound; the camera never moves; and nothing of the run is written. The body and
## the view are stepped by hand, so the times are exact. The checks read what an AudioManager of
## the test's own was asked for, never an audio device.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const PALETTE: String = "res://assets/art/palette/master_palette.png"
const STEP_S: float = 0.05
## la-candela-viva: materials whose chips fly with no tick in the bank yet.
const NO_SOUND_YET: Array[StringName] = [&"ember"]

var session: CoopSession
var me: PlayerBody
var fx: WorkFx
var recorder: Node
var tuning: WorkFxTuning
var placed: Array[Array] = []
var ticks: Array[StringName] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	HurtCues.reduce_flashes = false
	placed.clear()
	ticks.clear()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	recorder = MANAGER_SCRIPT.new()
	add_child_autofree(recorder)
	recorder.sfx_placed.connect(func(id: StringName, db: float, pan: float, _pitch: float) -> void: placed.append([id, db, pan]))
	fx = WorkFx.new()
	fx.audio = recorder
	add_child_autofree(fx)
	fx.set_process(false)
	fx.bind(session, CoopSession.HOST_ID)
	fx.ticked.connect(func(_at: Vector2, material: StringName) -> void: ticks.append(material))
	tuning = fx.tuning


func after_each() -> void:
	HurtCues.reduce_flashes = false
	WeatherManager.stop()
	NetManager.leave()


func _catcher_at(at: Vector2) -> RainCatcher:
	var made := session.spawn_structure(GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData, at) as RainCatcher
	made.set_physics_process(false)
	return made


# The player holds interact for `seconds`, the view stepped after the body each frame.
func _hold(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		me.advance(STEP_S)
		recorder.reset_guard()
		fx.step(STEP_S)


func _let_go(seconds: float = STEP_S) -> void:
	for i: int in roundi(seconds / STEP_S):
		me.intent = MoveIntent.create()
		me.advance(STEP_S)
		fx.step(STEP_S)


func _sprites(structure: Node) -> Array[Node2D]:
	var found: Array[Node2D] = []
	for child: Node in structure.get_node(^"Look").get_children():
		if child is Sprite2D or child is AnimatedSprite2D:
			found.append(child as Node2D)
	return found


func _homes(sprites: Array[Node2D]) -> Array[Vector2]:
	var homes: Array[Vector2] = []
	for sprite: Node2D in sprites:
		homes.append(sprite.position)
	return homes


func _palette() -> Array[Color]:
	var image: Image = (load(PALETTE) as Texture2D).get_image()
	var colours: Array[Color] = []
	for y: int in image.get_height():
		for x: int in image.get_width():
			colours.append(image.get_pixel(x, y))
	return colours


# --- the data --------------------------------------------------------------------------------------

func test_the_table_is_sound_and_its_sounds_are_in_the_bank() -> void:
	assert_eq(tuning.problems(), PackedStringArray())
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	var hud_text := HudText.load_default()
	for row: WorkFxRow in tuning.rows:
		if row.id == &"bench":
			# las-manos-en-la-obra: a craft at the bench is no prompt's hold.
			assert_eq(row.prompt_ids, [BodyTask.BENCH] as Array[StringName])
			assert_not_null(bank.entry(row.sound_id), "a-su-tiempo: the bench is heard")
			assert_gt(row.phrase.size(), 1, "a mallet and a file by turns")
			continue
		if NO_SOUND_YET.has(row.id):
			assert_eq(row.sound_id, &"", "%s is seen and not heard" % row.id)
		else:
			var sound: SoundData = bank.entry(row.sound_id)
			assert_not_null(sound, "%s's tick is in the bank" % row.id)
			assert_false(sound.loop, "%s's tick plays once" % row.id)
		for prompt_id: StringName in row.prompt_ids:
			assert_true(hud_text.prompt_verbs.has(prompt_id), "%s is a prompt the game shows" % prompt_id)
	assert_true(tuning.chips_min >= 4 and tuning.chips_max <= 6, "four to six chips")
	assert_true(tuning.wobble_px <= 2.0 and tuning.squash_px <= 2.0, "a pixel or two")


func test_every_chip_colour_is_a_master_palette_colour() -> void:
	var palette: Array[Color] = _palette()
	for row: WorkFxRow in tuning.rows:
		for colour: Color in row.colours:
			var found: bool = false
			for known: Color in palette:
				if known.to_rgba32() == colour.to_rgba32():
					found = true
					break
			assert_true(found, "%s's %s is in the master palette" % [row.id, colour.to_html()])


func test_work_that_is_not_labour_has_no_material() -> void:
	for prompt_id: StringName in [&"talk_npc", &"drag", &"free_captive", &"take_water", &"launch", &"rite_cross", &"rite_flower", &"open_chest", &""]:
		assert_null(tuning.row_for(prompt_id), String(prompt_id))
	assert_eq(tuning.row_for(&"build").id, &"wood")
	assert_eq(tuning.row_for(&"dismantle").id, &"wood")
	assert_eq(tuning.row_for(&"dig_cache_tool").id, &"sand")
	assert_eq(tuning.row_for(&"tool_harvest").id, &"leaf")


func test_ticks_come_soon_and_then_on_the_beat() -> void:
	assert_eq(tuning.ticks_between(0.0, tuning.first_tick_s - 0.01), 0)
	assert_eq(tuning.ticks_between(0.0, tuning.first_tick_s), 1)
	assert_eq(tuning.ticks_between(tuning.first_tick_s, tuning.first_tick_s + tuning.tick_every_s - 0.01), 0)
	assert_eq(tuning.ticks_between(0.0, tuning.first_tick_s + 2.0 * tuning.tick_every_s), 3)


func test_a_tick_is_quieter_far_off_and_comes_from_its_side() -> void:
	assert_eq(tuning.level_db(Vector2.ZERO, 16.0), 0.0)
	assert_lt(tuning.level_db(Vector2(80.0, 0.0), 16.0), 0.0)
	assert_false(is_finite(tuning.level_db(Vector2((tuning.hear_tiles + 1.0) * 16.0, 0.0), 16.0)), "too far to hear")
	assert_gt(tuning.pan(Vector2(64.0, 0.0), 16.0), 0.0, "east is right")
	assert_lt(tuning.pan(Vector2(-64.0, 0.0), 16.0), 0.0, "west is left")
	assert_eq(tuning.pan(Vector2(0.0, 64.0), 16.0), 0.0)


# --- a solo hold -------------------------------------------------------------------------------------

func test_solo_a_take_down_lands_ticks_chips_and_a_wobble() -> void:
	var catcher := _catcher_at(Vector2(200, 200))
	me.position = Vector2(192, 200)
	_let_go()
	var sprites: Array[Node2D] = _sprites(catcher)
	var homes: Array[Vector2] = _homes(sprites)
	assert_gt(sprites.size(), 0)
	var camera_at: Vector2 = me.camera.position
	var camera_offset: Vector2 = me.camera.offset
	_hold(0.1)
	assert_eq(ticks.size(), 0, "nothing lands at once")
	_hold(0.05)
	assert_eq(ticks, [&"wood"] as Array[StringName], "the first tick, in wood")
	assert_between(fx.chip_count(), 4, 6, "four to six chips")
	var wood: WorkFxRow = tuning.row_for(&"dismantle")
	for colour: Color in fx.chip_colours():
		assert_true(wood.colours.has(colour), "a chip is in the material's colour")
	assert_eq(placed.size(), 1)
	assert_eq(placed[0][0], &"work_wood", "the wood tick was heard")
	assert_eq(fx.wobble_count(), 1)
	var furthest: float = 0.0
	for i: int in 3:
		for k: int in sprites.size():
			furthest = maxf(furthest, (sprites[k].position - homes[k]).length())
		_hold(STEP_S)
	assert_gt(furthest, 0.0, "the catcher's sprites moved")
	assert_true(furthest <= 2.0, "by a pixel or two: %s" % furthest)
	_hold(0.2)
	assert_eq(_homes(sprites), homes, "and are back where they stood")
	assert_eq(me.camera.position, camera_at, "the camera never moves")
	assert_eq(me.camera.offset, camera_offset)
	_hold(1.0)
	assert_eq(ticks.size(), 1 + floori((1.5 - tuning.first_tick_s) / tuning.tick_every_s), "a tick each beat of the hold")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")
	assert_true(session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "offline")


func test_letting_go_stops_the_ticks_and_a_new_hold_lands_soon() -> void:
	_catcher_at(Vector2(200, 200))
	me.position = Vector2(192, 200)
	_let_go()
	_hold(0.3)
	assert_eq(ticks.size(), 1)
	_let_go(1.0)
	assert_eq(ticks.size(), 1, "no work, no tick")
	assert_eq(fx.chip_count(), 0, "the chips are gone")
	assert_eq(fx.worked_now().size(), 0)
	_hold(0.15)
	assert_eq(ticks.size(), 2, "the new hold lands its first tick soon")


func test_reducir_destellos_leaves_only_the_sound() -> void:
	var catcher := _catcher_at(Vector2(200, 200))
	me.position = Vector2(192, 200)
	_let_go()
	var sprites: Array[Node2D] = _sprites(catcher)
	var homes: Array[Vector2] = _homes(sprites)
	HurtCues.reduce_flashes = true
	for i: int in 20:
		_hold(STEP_S)
		assert_eq(_homes(sprites), homes, "nothing wobbles")
		assert_eq(fx.chip_count(), 0, "no chip flies")
	assert_gt(ticks.size(), 1, "the work still ticks")
	assert_eq(placed.size(), ticks.size(), "and each tick is heard")


func test_a_hold_that_is_not_labour_shows_nothing() -> void:
	var point := Interactable.new()
	point.prompt_id = &"take_water"
	point.hold_time_s = 2.0
	point.position = Vector2(200, 200)
	session.add_child(point)
	me.position = Vector2(196, 200)
	_let_go()
	_hold(1.5)
	assert_true(me.interaction_hold.target == point, "the hold is on the point")
	assert_eq(ticks.size(), 0)
	assert_eq(fx.chip_count(), 0)
	assert_eq(placed.size(), 0)


func test_a_thing_freed_mid_wobble_is_left_alone() -> void:
	var catcher := _catcher_at(Vector2(200, 200))
	me.position = Vector2(192, 200)
	_let_go()
	_hold(0.15)
	assert_eq(fx.wobble_count(), 1)
	catcher.free()
	_hold(0.5)
	assert_eq(fx.wobble_count(), 0)
	fx.settle()
	pass_test("no error on a freed thing")


func test_leaving_puts_a_wobbling_thing_back() -> void:
	var catcher := _catcher_at(Vector2(200, 200))
	me.position = Vector2(192, 200)
	_let_go()
	var sprites: Array[Node2D] = _sprites(catcher)
	var homes: Array[Vector2] = _homes(sprites)
	_hold(0.2)
	fx.settle()
	assert_eq(_homes(sprites), homes)
	assert_eq(fx.chip_count(), 0)


# --- a build, as any peer sees it ---------------------------------------------------------------------

# A build whose shared progress rises ticks whoever works it: here nobody holds anything, which is
# what a client is shown of a teammate's build (the host's pushed progress).
func test_a_build_whose_progress_rises_ticks_for_every_viewer() -> void:
	var recipe := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	me.inventory.add(&"driftwood", 3)
	me.inventory.add(&"dry_grass", 1)
	var site := me.crafter.place_site(recipe, me.position + Vector2(8, 0), session)
	site.deposit(me)
	assert_true(site.inputs_complete())
	me.position += Vector2(400, 0)
	fx.step(STEP_S)
	assert_eq(ticks.size(), 0, "a site first seen only seeds")
	for i: int in 12:
		site.work(0.01)
		fx.step(STEP_S)
	assert_gt(ticks.size(), 1, "the build ticks while its progress rises")
	assert_eq(ticks[0], &"wood")
	assert_gt(fx.chip_count(), 0)
	assert_eq(placed.size(), 0, "too far for this viewer to hear")
	var so_far: int = ticks.size()
	for i: int in 20:
		fx.step(STEP_S)
	assert_eq(ticks.size(), so_far, "and stops when the work stops")
	assert_almost_eq(site.progress(), 0.12, 0.0001, "the view wrote nothing to the site")


func test_solo_each_tick_beats_the_workers_body() -> void:
	# el-rebote: the worker's drawn body keeps the work's beat.
	var catcher := _catcher_at(Vector2(200, 200))
	me.position = Vector2(192, 200)
	_let_go()
	var look := me.get_node(^"Look") as PlayerLook
	_hold(0.1)
	assert_eq(look.bounce.share, 0.0, "nothing before the first tick")
	_hold(0.05)
	assert_eq(ticks.size(), 1)
	assert_gt(look.bounce.share, 0.0, "a beat on the first tick")
	assert_eq(fx.workers_of(catcher), [me] as Array[PlayerBody], "the holder is the worker")
