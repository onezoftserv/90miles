extends GutTest
## el-canal-68 with exactly 1 player, offline, through the game shell (crafting-inventory "The VHF
## handset"; island-generation "The radio in the village", "The buoy's lamp"; content-data "The distance
## band condition", "Flag lines"; crossing "The Miami fisherman on the Strait"). The lone player finds
## the radio in the village's middle house and, that close to Cuba, hears only static (the handset
## kept); on the storm key, far out, the call sets the flag, spends the handset and they read his
## answer. On the buoy (the final band) the mast's sign takes the button until they hold a fuel jug in
## hand; then holding E 6 s lights the lamp, which burns on and leaves the button to the sign; at night
## it lights the mast, sets its flag and they read the boat's line. A run that met him leaves the buoy
## on the Strait with his beat where the last stretch starts and no last cutter, and they read his
## lines there. Nothing needs a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const BOYA_SOLO: GDScript = preload("res://tests/unit/test_la_boya_solo.gd")
const BAND := DataEnums.DistanceBand
const NIGHT := DataEnums.DayPhase.NIGHT
const RADIO: StringName = &"vhf"
const FUEL: StringName = &"bidon"
const RADIO_FLAG: StringName = &"pescador_radio"
const LAMP_FLAG: StringName = &"pescador_farol"
const COAST: StringName = &"coast_cay"
const VILLAGE: StringName = &"caserio"
const FINAL: StringName = &"final_sandbar"
const BUOY: StringName = &"boya"
const LAMP_NODE: String = "Generator_mastil_de_la_boya"
const MIDDLE_HOUSE: Rect2i = Rect2i(59, 30, 3, 3)
const STATIC_ES: String = "Pura estática. Desde aquí no se oye a nadie."
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const STEP_S: float = 0.1

var settings_path: String = UserTmp.path("test_el_canal_68_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	_key(KEY_E, false)
	get_tree().paused = false
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the sandbar, the lone player's input off, no creatures.
func _solo_shell(run_seed: int = RUN_SEED) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return run_seed
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


# The lone player's body with its frames, input and meters held by the test.
static func _held(shell: GameShell) -> PlayerBody:
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return body


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


# One 0.1 s frame of the lone player's own input, prompt and sign note.
func _frame(shell: GameShell) -> void:
	var body := shell.session.body(1)
	body.intent = body.player_input.build_intent()
	body.advance(STEP_S)
	shell.hud.prompt.tick(STEP_S)
	shell.hud.sign_note._process(STEP_S)


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


static func _lamp(shell: GameShell) -> Generator:
	return shell.session.get_node_or_null(LAMP_NODE) as Generator


static func _fixed(shell: GameShell) -> Array[LightSpot]:
	var found: Array[LightSpot] = []
	for spot: LightSpot in LightSpot.all(shell.session):
		if spot.source == LightSpot.Source.FIXED:
			found.append(spot)
	return found


# A solo shell on the buoy (the final bar pinned to it, the second and last stop). Null when the travel
# did not land there.
func _on_the_buoy() -> GameShell:
	Journey.use(BOYA_SOLO.final_journey())
	ChainVariants.pin(FINAL, BUOY)
	var shell := _solo_shell()
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return BOYA_SOLO.on_the_buoy(shell) and _lamp(shell) != null, LAND_S)
	if not BOYA_SOLO.on_the_buoy(shell):
		return null
	_held(shell)
	return shell


func test_the_lone_player_finds_the_radio_in_the_village_and_hears_only_static() -> void:
	ChainVariants.pin(COAST, VILLAGE)
	var shell := _solo_shell(0)
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	var radio: WorldItem = null
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == RADIO:
			assert_null(radio, "one handset")
			radio = item
	assert_not_null(radio, "the radio lies in the village")
	if radio == null:
		return
	assert_true(MIDDLE_HOUSE.has_point(CreatureNav.cell_of(radio.global_position)), "in the middle house")
	var body := _held(shell)
	body.global_position = radio.global_position
	radio.interactable.use(body)
	assert_eq(body.inventory.count_id(RADIO), 1, "picked up")
	assert_eq(ConditionCheck.distance_band_of(body), BAND.COAST, "the coast cay is in the coast band")
	var slot: int = _slot_of(body, RADIO)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "too close to Cuba")
	assert_eq(shell.hud.strip.refusal_line(ItemUser.Reason.CONDITION, slot, 0), STATIC_ES, "the HUD says it is only static")
	assert_false(shell.session.use_for(CoopSession.HOST_ID, slot, 0, 0), "refused")
	assert_false(shell.session.run_record.has_flag(RADIO_FLAG), "nobody heard")
	assert_eq(body.inventory.count_id(RADIO), 1, "the handset kept")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_the_lone_player_calls_from_the_storm_key_and_reads_his_answer() -> void:
	Journey.use(CICLON_SOLO.storm_journey())
	var shell := _solo_shell()
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON_SOLO.on_the_key(shell), LAND_S)
	assert_true(CICLON_SOLO.on_the_key(shell), "on the storm key")
	if not CICLON_SOLO.on_the_key(shell):
		return
	WeatherManager.stop()
	var body := _held(shell)
	assert_eq(ConditionCheck.distance_band_of(body), BAND.FAR, "the storm key is far out")
	body.inventory.add(RADIO, 1)
	var slot: int = _slot_of(body, RADIO)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.OK)
	assert_true(shell.session.use_for(CoopSession.HOST_ID, slot, 0, 0), "the call")
	assert_true(shell.session.run_record.has_flag(RADIO_FLAG), "he answered")
	assert_eq(body.inventory.count_id(RADIO), 0, "the handset spent")
	assert_eq(shell.hud.note_label.shown_text(), HudText.load_default().flag_line(RADIO_FLAG, "es"), "the lone player reads his answer")
	assert_true(EstrechoTuning.standard().met_by(shell.session.run_record), "the Strait will have him")


func test_the_lone_player_lights_the_buoys_lamp_and_it_is_seen_at_night() -> void:
	var shell: GameShell = await _on_the_buoy()
	assert_not_null(shell, "the lone player lands on the buoy")
	if shell == null:
		return
	var body := shell.session.body(1)
	var lamp := _lamp(shell)
	var mast := BOYA_SOLO._mast_sign(shell) as IslandSign
	assert_not_null(mast, "the mast's sign")
	if mast == null:
		return
	assert_eq(ConditionCheck.distance_band_of(body), BAND.FINAL, "the buoy is in the final band")
	assert_eq(lamp.state, Generator.State.OFF, "its lamp dark")
	assert_eq(lamp.global_position, mast.global_position, "on the mast's cell")
	body.global_position = mast.global_position
	body.inventory.add(FUEL, 1)
	var slot: int = _slot_of(body, FUEL)
	# What is in hand is the strip's selected slot (tool-verbs): another slot first, then the jug's.
	shell.hud.strip.select((slot + 1) % shell.hud.strip.slot_count())
	await wait_process_frames(2)
	_frame(shell)
	assert_ne(body.held_slot, slot)
	assert_same(shell.hud.prompt.target, mast, "a jug in the bag: the sign takes the button")
	shell.hud.strip.select(slot)
	await wait_process_frames(2)
	assert_eq(body.held_slot, slot, "the jug in hand")
	_frame(shell)
	assert_same(shell.hud.prompt.target, lamp, "the jug in hand: the lamp")
	assert_eq(InteractPrompt.head_text(lamp, body, "E", HudText.load_default(), "es"), "[E] Prender el farol")
	_key(KEY_E, true)
	for i: int in 63:
		_frame(shell)
	_key(KEY_E, false)
	_frame(shell)
	assert_eq(lamp.state, Generator.State.RUNNING, "6 s of E lights it")
	assert_eq(body.inventory.count_id(FUEL), 0, "the jug poured in")
	assert_gt(lamp.fuel_s, 290.0, "a whole night of fuel")
	assert_string_contains(shell.hud.note_label.shown_text(), "Prendió el farol", "they read it is lit")
	_frame(shell)
	assert_same(shell.hud.prompt.target, mast, "lit, the button goes back to the sign")
	assert_false(shell.session.run_record.has_flag(LAMP_FLAG), "by day nobody sees it")
	LightKeeper.of(shell.session).phase_override = NIGHT
	assert_true(await wait_until(func() -> bool: return shell.session.run_record.has_flag(LAMP_FLAG), 3.0), "at night the fisherman sees it")
	assert_eq(shell.hud.note_label.shown_text(), HudText.load_default().flag_line(LAMP_FLAG, "es"), "they read the boat's line")
	assert_true(await wait_until(func() -> bool: return _fixed(shell).size() == 1, 3.0), "a light on the mast")
	if _fixed(shell).size() == 1:
		assert_eq(_fixed(shell)[0].global_position, mast.global_position)


func test_a_run_that_met_him_leaves_the_buoy_on_his_strait() -> void:
	var shell: GameShell = await _on_the_buoy()
	assert_not_null(shell)
	if shell == null:
		return
	shell.session.run_record.set_flag(RADIO_FLAG)
	shell.island.beach_raft(100.0)
	var keeper := TideKeeper.of(shell.session)
	var body := shell.session.body(1)
	body.global_position = IslandLayout.cell_center(BOYA_SOLO.ring_cell(keeper, 1))
	keeper.advance_bar(360.0 - keeper.bar_clock_s)
	assert_true(await wait_until(func() -> bool: return Crossing.ridden_by(shell.session, 1) != null, 5.0), "the last crossing starts")
	var crossing := Crossing.ridden_by(shell.session, 1)
	if crossing == null:
		return
	crossing.set_physics_process(false)
	assert_true(crossing.in_strait, "the Strait")
	var his := EstrechoPass.fisherman_of(crossing.plan)
	assert_not_null(his, "his beat in the plan")
	assert_null(CutterPass.beat_of(crossing.plan), "and no last cutter")
	if his == null:
		return
	var tuning := EstrechoTuning.standard()
	var hud := crossing.get_node(^"Hud") as CrossingHud
	hud.local_peer = 1
	# Nobody paddles here, and a rock on the course is called over his words (piedra-al-frente, with a
	# test of its own): each one lies wide of the raft.
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		if CrossingCourse.is_obstacle(beat):
			beat.lane = 100
	# Lying flat for the squall and shooing every fin, as a careful balsero does, up to his beat.
	var hit: float = crossing.plan.squall_hit_s()
	var blow_s: float = CrossingTuning.standard().squall_blow_s
	while crossing.elapsed_s < his.time_s + 1.0 and not crossing.finished:
		var now: float = crossing.elapsed_s
		var lying_flat: bool = now >= hit - 2.0 and now < hit + blow_s
		if lying_flat and crossing.rider_state(1) == Crossing.Rider.ABOARD:
			crossing.tie(1)
		elif not lying_flat and crossing.rider_state(1) == Crossing.Rider.TIED:
			crossing.untie(1)
		for index: int in crossing.fins:
			crossing.shoo_shark(index)
		CrossingRig.run(crossing, CrossingRig.STEP_S)
	assert_false(crossing.finished, "still at sea at his beat")
	assert_eq(hud.current_line("es"), tuning.fisherman_pages[0], "his boat alongside, his line thrown")
	CrossingRig.run(crossing, 4.0)
	assert_eq(hud.current_line("es"), tuning.fisherman_pages[2], "he lets go short of the reef")
