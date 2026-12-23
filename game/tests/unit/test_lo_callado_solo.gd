extends GutTest
## lo-callado (audio "A thing put away is heard", "A no to lying down is heard", "Food that turns is heard", "What does
## not fit is heard at one's feet", "A light that dies is heard", "The rack that is done is heard", "A set piece
## answers", "A vision has no sound") with exactly 1 player, offline, on a flat test ground; then the same with friends in
## one session and no network. Each thing once and from its place, nothing for what was so already. Sound only.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PROMPT_SCENE: PackedScene = preload("res://scenes/ui/interact_prompt.tscn")
const HANDS: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const CORNERS: CornerSoundTuning = preload("res://resources/corner_sounds.tres")
const T := DataEnums.Terrain
const N := RestKeeper.Note
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const FISH: StringName = &"fish_raw"
const FRUIT: StringName = &"mango"
const LAMP: StringName = &"chismosa"
const TORCH: StringName = &"torch"
const MACHETE: StringName = &"machete"
const POT: StringName = &"caldero"
const RACK: String = "res://scenes/structures/tendedero.tscn"
const PIT: String = "res://scenes/structures/hueco.tscn"
const BUNDLE: String = "res://scenes/structures/jaba_abierta.tscn"
const COOLER: String = "res://scenes/structures/nevera_abierta.tscn"
const FIRE: String = "res://scenes/structures/fire.tscn"
const TILE: float = 16.0
const STEP_S: float = 0.1
const NONE: Array[StringName] = []


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	## Each one-shot: [id, db, pan, pitch].
	var shots: Array[Array] = []

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0, 1.0])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, pan, pitch])

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func stop_loops() -> void:
		pass


var ground: GridTerrain
var session: CoopSession
var body: PlayerBody
var ear: Ear
var hands: HandSounds
var alarms: AlarmSounds
var corners: CornerSounds
var prompt: InteractPrompt
var bag_sounds: RunSounds


func before_each() -> void:
	ear = Ear.new()
	add_child_autofree(ear)
	bag_sounds = null


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()


# The host's player and `others` side by side on a beach, heard by the host's, whose run is a few seconds old.
func _start(others: Array[int] = []) -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ground = GridTerrain.new()
	ground.default_terrain = T.BEACH
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	session.spawn_points = [Vector2(TILE / 2.0, TILE / 2.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	for peer: int in others:
		session._add_player(peer)
	for peer: int in session.peer_ids():
		var each: PlayerBody = session.body(peer)
		each.player_input.enabled = false
		each.auto_advance = false
		each.set_physics_process(false)
		each.position = Vector2(TILE * 20.5, TILE * 20.5)
		for slot: InventorySlot in each.inventory.slots:
			slot.clear()
	body = session.body(HOST)
	var lights := LightKeeper.of(session)
	if lights != null:
		lights.set_physics_process(false)
	prompt = PROMPT_SCENE.instantiate() as InteractPrompt
	add_child_autofree(prompt)
	prompt.set_process(false)
	prompt.set_physics_process(false)
	prompt.bind(body, session)
	hands = HandSounds.new()
	alarms = AlarmSounds.new()
	corners = CornerSounds.new()
	for sounds: Node in [hands, alarms, corners]:
		sounds.get(&"out").audio = ear
		add_child_autofree(sounds)
		sounds.set_process(false)
	hands.bind(session, HOST, prompt)
	alarms.bind(session, HOST)
	corners.bind(session, HOST)
	_run(2.5)
	ear.shots.clear()


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		for node: Node in session.pickups.get_children():
			if node is WorldItem:
				node.set_process(false)
				(node as WorldItem).step(STEP_S)
		hands.step(STEP_S)
		alarms.step(STEP_S)
		corners.step(STEP_S)
		if bag_sounds != null:
			bag_sounds.step(STEP_S)


# What was heard since the last look.
func _heard() -> Array[StringName]:
	var list: Array[StringName] = []
	for shot: Array in ear.shots:
		list.append(shot[0])
	ear.shots.clear()
	return list


func _thing(prompt_id: StringName, hold_s: float = 0.0) -> Interactable:
	var thing := Interactable.new()
	thing.prompt_id = prompt_id
	thing.hold_time_s = hold_s
	session.add_child(thing)
	thing.global_position = body.global_position + Vector2(TILE, 0.0)
	return thing


# A guest's press: the host answers later, so what stands there is the same all through it.
func _tap(prompt_id: StringName) -> void:
	prompt.target = _thing(prompt_id)
	_run(0.1)
	body.intent.interact_held = true
	_run(0.2)
	body.intent.interact_held = false
	_run(0.1)
	prompt.target = null


# One of the game's own structures, a tile to the player's right.
func _structure(path: String) -> Node2D:
	var thing := (load(path) as PackedScene).instantiate() as Node2D
	session.entities.add_child(thing)
	thing.set_physics_process(false)
	thing.global_position = body.global_position + Vector2(TILE, 0.0)
	return thing


# One frame as the game runs it for whoever plays alone or hosts: first the physics, in which the body does what the
# press asks and the prompt looks at what that left, and only then the listeners.
func _frame(held: bool) -> void:
	body.intent.interact_held = held
	body.advance(STEP_S)
	prompt.tick(STEP_S)
	_run(STEP_S)


func _press() -> void:
	for held: bool in [false, true, true, false]:
		_frame(held)


# `count` of `id` in the player's hand, and nothing else in the bag.
func _in_hand(id: StringName, count: int = 1, uses: int = -1) -> void:
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	_run(1.5)
	body.inventory.add(id, count, uses)
	body.held_slot = body.inventory.slots.find(_slot(body, id))
	_run(0.2)
	_heard()


# The listener of the bag's pick-ups beside the others, stepped by `_run`.
func _with_pickups() -> void:
	bag_sounds = RunSounds.new()
	bag_sounds.audio = ear
	add_child_autofree(bag_sounds)
	bag_sounds.set_process(false)
	bag_sounds.bind(session, HOST)
	_run(0.2)
	_heard()


func _hold(thing: Interactable, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		body.interaction_hold.update(true, STEP_S, body, thing)
		_run(STEP_S)
	body.interaction_hold.update(false, STEP_S, body, null)
	_run(STEP_S)


func _slot(of: PlayerBody, id: StringName) -> InventorySlot:
	for slot: InventorySlot in of.inventory.slots:
		if slot.item_id == id:
			return slot
	return null


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


# A tool that can wear out, as HandSounds knows one.
func _tool() -> StringName:
	for id: StringName in GameState.content.list_ids(&"items"):
		var item: ItemData = _item(id)
		if item.durability > 1 and not item.capabilities.is_empty() and item.remainder_item_id.is_empty() and item.weapon_class != ItemData.WeaponClass.THROWN:
			return id
	return &""


# --- the data -------------------------------------------------------------------------------------

func test_every_sound_they_name_exists() -> void:
	assert_eq(HANDS.problems(), PackedStringArray())
	assert_eq(ALARMS.problems(), PackedStringArray())
	assert_eq(CORNERS.problems(), PackedStringArray())
	var world := CreatureSoundTuning.standard()
	for id: StringName in [HANDS.light_out_id, HANDS.no_rest_id, HANDS.set_down_id, ALARMS.turned_id, ALARMS.plant_id, CORNERS.rack_id, CORNERS.arrow_id, CORNERS.salvage_id, CORNERS.vault_id, world.motor_away_id, world.row_away_id]:
		assert_not_null(ear.bank.entry(id), "%s is in the sound bank" % id)
	assert_gt(ALARMS.turned_gap_s, 59.0, "a fly is no alarm clock")


func test_the_notes_that_say_no_are_the_ones_a_press_gets() -> void:
	var denied: Array[int] = [N.NOT_TIME, N.NO_SHADE, N.NO_FIRE, N.THREAT, N.WET, N.THIRST, N.BED_STORM, N.TABLE_BUSY, N.TABLE_WET, N.TABLE_THREAT, N.TABLE_THIRST, N.TABLE_NOBODY, N.WAIT_SUN, N.WAIT_STORM, N.AT_SEA]
	# 2026-12-23, change con-el-corazon-en-la-boca: at sea the key got a line of its own in the place of NOT_TIME's, and
	# went mute with it; it is refused as before.
	assert_eq(HANDS.no_rest_notes, denied, "and none of the ones that say how a rest ended")


func test_the_choices_of_set_pieces_name_sounds_that_exist_and_the_quiet_ones_stay_quiet() -> void:
	var named: Dictionary[String, StringName] = {}
	for id: StringName in GameState.content.list_ids(&"set_pieces"):
		for choice: ChoiceData in (GameState.content.get_entry(&"set_pieces", id) as SetPieceData).choices:
			if choice.outcome_sound_id.is_empty():
				continue
			named["%s/%s" % [id, choice.id]] = choice.outcome_sound_id
			assert_false(ear.bank.entry(choice.outcome_sound_id) == null or ear.bank.entry(choice.outcome_sound_id).loop, "%s is a one-shot" % choice.outcome_sound_id)
	assert_eq(named, {
		"balsa_en_la_sala/desarmarla": &"take_apart",
		"cofre_del_capitan/prismaticos": &"chest_open",
		"cofre_del_capitan/atarraya": &"chest_open",
		"cofre_del_capitan/cargador": &"chest_open",
		"el_ahogado/enterrar": &"rite_bell",
		# 2026-12-23, change con-el-corazon-en-la-boca: the three places that came after this list answer too.
		"la_capsula/bengalas": &"find_box",
		"la_capsula/acampada": &"find_box",
		"la_cola/pedir_el_ultimo": &"water_pour",
		"la_cola/organizarla": &"water_pour",
		"la_maleta/comida": &"chest_open",
		"la_maleta/suero": &"chest_open",
		"la_maleta/botiquin": &"chest_open",
		"la_que_no_salio/vela": &"take_apart",
		"la_que_no_salio/clavos": &"take_apart",
		"la_que_no_salio/camaras": &"take_apart",
		"the_wedding/quedarse": &"maracas",
		"the_wedding/brindar": &"water_pour",
	} as Dictionary[String, StringName], "the wall that comes down is a noise already, and the dead man's pockets are nobody's joke")
	var piece := (GameState.content.get_entry(&"set_pieces", &"la_cola") as SetPieceData).duplicate(true) as SetPieceData
	piece.choices[0].outcome_sound_id = &"no_such_sound"
	var found: PackedStringArray = ContentValidator._check_set_pieces(GameState.content, "la_cola", piece)
	assert_eq(found.size(), 1)
	assert_string_contains(found[0], "no_such_sound is not in the sound bank")


# --- putting away -----------------------------------------------------------------------------------

func test_solo_what_goes_in_or_on_something_is_heard_once() -> void:
	_start()
	for pair: Array in [[RACK, FISH], [PIT, &"driftwood"], [BUNDLE, FRUIT], [COOLER, FISH], [FIRE, POT]]:
		var into: Node2D = _structure(pair[0])
		if into is Fire:
			(into as Fire).light()
		_in_hand(pair[1])
		_press()
		assert_eq(body.inventory.count_id(pair[1]), 0, "%s went in" % pair[1])
		assert_eq(ear.shots.size(), 1, "%s" % pair[0])
		assert_eq(ear.shots[0][0], &"put_down", "%s" % pair[0])
		assert_gt(float(ear.shots[0][2]), 0.0, "from its side")
		_heard()
		into.free()


func test_solo_a_hold_that_puts_in_is_heard_as_it_is_done() -> void:
	_start()
	_hold(_thing(Nasa.PROMPT_BAIT, 1.0), 1.0)
	assert_eq(_heard(), [&"put_down"] as Array[StringName], "the bait, once it is in")
	_hold(_thing(Nasa.PROMPT_BAIT, 1.0), 0.5)
	assert_eq(_heard(), NONE, "let go half way")
	_hold(_thing(ManualPage.PROMPT_ID, 1.0), 1.0)
	assert_eq(_heard(), [&"page_turn"] as Array[StringName], "a loose page of the manual")


func test_solo_what_is_taken_back_is_only_picked_up() -> void:
	_start()
	_with_pickups()
	for pair: Array in [[RACK, FISH], [PIT, &"driftwood"], [FIRE, POT]]:
		var from: Node2D = _structure(pair[0])
		if from is Fire:
			(from as Fire).light()
		_in_hand(pair[1])
		_press()
		assert_eq(_heard(), [&"put_down"] as Array[StringName], "%s" % pair[0])
		_press()
		assert_eq(body.inventory.count_id(pair[1]), 1, "back in the hand it came out of")
		assert_eq(body.held_slot, body.inventory.slots.find(_slot(body, pair[1])))
		assert_eq(_heard(), [&"pickup"] as Array[StringName], "%s" % pair[0])
		from.free()


func test_solo_a_tool_put_away_on_its_last_use_did_not_break() -> void:
	_start()
	for path: String in [BUNDLE, COOLER, PIT]:
		for id: StringName in [MACHETE, TORCH]:
			var into: Node2D = _structure(path)
			_in_hand(id, 1, 1)
			assert_eq(_slot(body, id).uses_left, 1)
			_press()
			_run(1.5)
			assert_null(_slot(body, id), "%s is in %s" % [id, path])
			assert_eq(_heard(), [&"put_down"] as Array[StringName], "%s is in %s, not in pieces nor burnt" % [id, path])
			into.free()
	_in_hand(MACHETE, 1, 1)
	_slot(body, MACHETE).clear()
	_run(0.2)
	assert_eq(_heard(), [&"tool_break"] as Array[StringName], "and one that wore out did")


# So many drawn frames with their physics. The engine reads the buttons between two of them, never between two steps of
# the physics: on a slow machine one drawn frame has several.
func _drawn_frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame
		await get_tree().process_frame


# The order itself, by the engine: the physics of a frame come before the listener's look.
func test_solo_a_real_press_in_the_games_own_frames() -> void:
	_start()
	var cooler := _structure(COOLER) as JabaAbierta
	_in_hand(MACHETE, 1, 1)
	body.player_input.enabled = true
	body.set_physics_process(true)
	prompt.set_physics_process(true)
	hands.set_process(true)
	await _drawn_frames(4)
	assert_eq(prompt.target, cooler.interactable as Interactable, "the prompt is over the cooler")
	Input.action_press(PlayerInput.INTENT_ACTIONS[2])
	await _drawn_frames(6)
	Input.action_release(PlayerInput.INTENT_ACTIONS[2])
	await _drawn_frames(6)
	assert_eq(cooler.count, 1, "it is in")
	assert_eq(_heard(), [&"put_down"] as Array[StringName])


# Whoever keeps the button down after the tap ties nothing up: the host's hold was over with the tap.
func test_solo_a_button_held_on_after_the_tap_does_no_more() -> void:
	_start()
	var cloth := _structure(BUNDLE) as JabaAbierta
	_in_hand(FRUIT)
	_frame(false)
	for i: int in 40:
		_frame(true)
	assert_eq(cloth.count, 1, "in, and not tied up")
	assert_eq(_heard(), [&"put_down"] as Array[StringName])


func test_a_guest_hears_the_same_though_the_host_answers_later() -> void:
	_start()
	for id: StringName in [Tendedero.PROMPT_HANG, Hueco.PROMPT_PUT, JabaAbierta.PROMPT_PUT, NeveraTuningIds.put(), Caldero.PROMPT_SET]:
		_tap(id)
		assert_eq(_heard(), [&"put_down"] as Array[StringName], "%s" % id)
	for id: StringName in [JabaAbierta.PROMPT_PUT, NeveraTuningIds.put(), Hueco.PROMPT_PUT]:
		_in_hand(MACHETE, 1, 1)
		_tap(id)
		_slot(body, MACHETE).clear()
		_run(0.2)
		assert_eq(_heard(), [&"put_down"] as Array[StringName], "%s" % id)


func test_solo_a_press_on_nothing_is_not_judged_by_what_it_finds() -> void:
	_start()
	_frame(false)
	prompt.target = _thing(Hueco.PROMPT_PUT)
	body.intent.interact_held = true
	_run(0.2)
	assert_eq(_heard(), NONE, "there was nothing on offer before it")


# --- the rack --------------------------------------------------------------------------------------

func test_solo_the_rack_is_heard_as_its_catch_dries() -> void:
	_start()
	var rack := Tendedero.new()
	session.entities.add_child(rack)
	rack.set_physics_process(false)
	rack.global_position = body.global_position + Vector2(4.0 * TILE, 0.0)
	rack.climate = session.climate
	session.climate.phase = DataEnums.DayPhase.DAY
	rack.item_id = FISH
	rack.count = 2
	rack.dry_left_s = 1.0
	rack.spoil_left_s = 100.0
	_run(0.5)
	assert_eq(_heard(), NONE, "hung is not dry")
	rack.advance(1.5)
	assert_true(rack.dried)
	_run(0.5)
	assert_eq(ear.shots.size(), 1)
	assert_eq(ear.shots[0][0], &"rack_ready")
	assert_gt(float(ear.shots[0][2]), 0.0, "from its side")
	_heard()
	rack.count = 0
	rack.dried = false
	_run(0.3)
	assert_eq(_heard(), NONE, "taken off")
	var old := Tendedero.new()
	old.dried = true
	old.count = 1
	session.entities.add_child(old)
	old.set_physics_process(false)
	old.global_position = body.global_position
	_run(0.5)
	assert_eq(_heard(), NONE, "one that was dry when it was first seen is no news")


# --- a rest refused --------------------------------------------------------------------------------

func _rest() -> RestKeeper:
	var rest := RestKeeper.new()
	rest.name = RestKeeper.NODE_NAME
	rest.rate_sink = func(_rate: float) -> void: pass
	rest.threat_source = func() -> bool: return false
	session.add_child(rest)
	rest.set_physics_process(false)
	rest.setup(session, [] as Array[Vector2i])
	session.climate.phase = DataEnums.DayPhase.DAY
	session.climate.time_of_day_s = RestTuning.standard().siesta_start_s + 20.0
	session.climate.midday = true
	_run(0.2)
	return rest


func test_solo_a_no_to_lying_down_is_heard_each_time() -> void:
	_start()
	var rest: RestKeeper = _rest()
	rest.request_rest()
	assert_eq(rest.last_note, N.NO_SHADE)
	assert_eq(_heard(), [&"refuse"] as Array[StringName])
	rest.request_rest()
	assert_eq(_heard(), [&"refuse"] as Array[StringName], "the same no again")
	ground.set_shaded(Rect2i(body.cell(), Vector2i.ONE))
	rest.request_rest()
	_run(0.2)
	assert_eq(body.rest_state, RestKeeper.State.SIESTA)
	assert_eq(_heard(), [&"lie_down"] as Array[StringName])


func test_solo_what_gets_a_sleeper_up_is_no_refusal() -> void:
	_start()
	var rest: RestKeeper = _rest()
	ground.set_shaded(Rect2i(body.cell(), Vector2i.ONE))
	rest.request_rest()
	_run(0.2)
	_heard()
	rest.wake_for(HOST, N.THIRST)
	assert_eq(rest.last_note, N.THIRST, "the same words as the no")
	_run(0.2)
	assert_eq(_heard(), NONE)
	body.meters.thirst = 0.0
	rest.request_rest()
	assert_eq(_heard(), [&"refuse"] as Array[StringName], "and now it is one")
	body.meters.thirst = 100.0
	# The two lines about the hurricane do both jobs too.
	for note: int in [N.WAIT_STORM, N.BED_STORM]:
		_run(0.2)
		rest.request_rest()
		_run(0.2)
		assert_ne(body.rest_state, RestKeeper.State.AWAKE)
		_heard()
		rest.wake_for(HOST, note)
		assert_eq(rest.last_note, note)
		_run(0.2)
		assert_eq(_heard(), NONE, "got up by %d" % note)
		rest.show_note(note)
		assert_eq(_heard(), [&"refuse"] as Array[StringName], "told so on their feet")
	for note: int in [N.WOKE_DAWN, N.TABLE_SAT, N.TABLE_BROKEN, N.WOKE_RESTED]:
		rest.show_note(note)
	assert_eq(_heard(), NONE)


# --- food -------------------------------------------------------------------------------------------

func _spoil_to(of: PlayerBody, state: Spoilage.State, id: StringName = FISH) -> void:
	var item: ItemData = _item(id)
	for slot: InventorySlot in of.inventory.slots:
		if slot.item_id == id:
			var left_s: float = 0.0 if state == Spoilage.State.PODRIDO else item.spoil_s * Spoilage.tuning().pasado_below * 0.9
			of.inventory._spoil_stack(slot, slot.spoil_left_s - left_s)
			assert_eq(Spoilage.state(item, slot), state)


func test_solo_a_fly_comes_when_food_turns_and_not_again_for_a_while() -> void:
	_start()
	body.inventory.add(FISH, 2)
	_run(1.0)
	assert_eq(_heard(), NONE, "fresh")
	_spoil_to(body, Spoilage.State.PASADO)
	_run(1.0)
	assert_eq(ear.shots, [[&"fly_visit", 0.0, 0.0, 1.0]] as Array[Array], "their own bag, so from no side")
	_heard()
	_spoil_to(body, Spoilage.State.PODRIDO)
	_run(1.0)
	assert_eq(_heard(), NONE, "it was here a moment ago")
	_run(ALARMS.turned_gap_s)
	assert_eq(_heard(), NONE, "and says nothing late")
	_slot(body, FISH).clear()
	body.inventory.add(FISH, 1)
	_run(0.2)
	_spoil_to(body, Spoilage.State.PODRIDO)
	_run(0.2)
	assert_eq(ear.shots.size(), 1)
	assert_lt(float(ear.shots[0][3]), 1.0, "a fatter one for what is rotten")


func test_solo_a_mixed_bag_that_turns_is_one_visit() -> void:
	_start()
	body.inventory.add(FISH, 1)
	body.inventory.add(FRUIT, 1)
	_run(0.5)
	_spoil_to(body, Spoilage.State.PASADO)
	_run(0.5)
	assert_eq(_heard(), [&"fly_visit"] as Array[StringName])
	_spoil_to(body, Spoilage.State.PASADO, FRUIT)
	_run(2.0)
	assert_eq(_heard(), NONE, "the same fly does for the fruit")
	_run(ALARMS.turned_gap_s)
	_spoil_to(body, Spoilage.State.PODRIDO, FRUIT)
	_run(0.5)
	assert_eq(_heard(), [&"fly_visit"] as Array[StringName], "fruit calls one as fish does")


func test_solo_no_fly_gets_into_a_bundle() -> void:
	_start()
	var tied := InventorySlot.new()
	tied.item_id = FISH
	tied.count = 1
	tied.spoil_left_s = _item(FISH).spoil_s
	assert_true(body.inventory.add_bundle(Jaba.tuning().bundle_item_id, [tied] as Array[InventorySlot]))
	_run(0.5)
	for left_s: float in [_item(FISH).spoil_s * Spoilage.tuning().pasado_below * 0.9, 0.0]:
		tied.spoil_left_s = left_s
		assert_ne(Spoilage.state(_item(FISH), _slot(body, Jaba.tuning().bundle_item_id).bundle[0]), Spoilage.State.FRESH)
		_run(1.0)
		assert_eq(_heard(), NONE)


func test_solo_old_food_that_comes_in_is_no_news() -> void:
	_start()
	var item: ItemData = _item(FISH)
	body.inventory.add(FISH, 1)
	_run(0.2)
	body.inventory.add(FISH, 3, -1, 1.0)
	_run(0.2)
	var worst: int = 0
	for slot: InventorySlot in body.inventory.slots:
		if slot.item_id == FISH:
			worst = maxi(worst, Spoilage.state(item, slot))
	assert_eq(worst, Spoilage.State.PASADO, "what they were handed was off")
	assert_eq(_heard(), NONE)
	_run(0.5)
	assert_eq(_heard(), NONE)


func test_solo_nobody_jokes_about_the_fish_of_somebody_who_is_down() -> void:
	_start()
	body.inventory.add(FISH, 1)
	_run(0.2)
	body.meters.last_stand = true
	_spoil_to(body, Spoilage.State.PASADO)
	_run(0.5)
	body.meters.last_stand = false
	_run(0.5)
	assert_does_not_have(_heard(), &"fly_visit")


func test_a_bag_gone_on_with_brings_no_flies() -> void:
	_start()
	var late := AlarmSounds.new()
	late.out.audio = ear
	add_child_autofree(late)
	late.set_process(false)
	late.bind(session, HOST)
	body.inventory.add(FISH, 1)
	late.step(STEP_S)
	_spoil_to(body, Spoilage.State.PASADO)
	for i: int in 40:
		late.step(STEP_S)
	assert_eq(_heard(), NONE, "the kept bag was so already")


# --- at one's feet ---------------------------------------------------------------------------------

func test_solo_what_does_not_fit_lands_at_the_feet() -> void:
	_start()
	body.inventory.overflowed.emit(&"driftwood", 1, -1, -1.0)
	_run(0.2)
	assert_eq(_heard(), NONE, "on its way down")
	_run(0.4)
	assert_eq(ear.shots.size(), 1)
	assert_eq(ear.shots[0][0], &"put_down")
	assert_almost_eq(float(ear.shots[0][1]), HANDS.fell_db, 0.01)
	_heard()
	for id: StringName in [&"driftwood", &"rope", &"cloth"]:
		body.inventory.overflowed.emit(id, 1, -1, -1.0)
	_run(1.0)
	assert_eq(_heard(), [&"put_down"] as Array[StringName], "an armful is one thump")


func test_solo_what_else_flies_to_the_ground_is_somebody_elses_to_tell() -> void:
	_start()
	var here: Vector2 = body.position
	session.spawn_pickup(&"driftwood", 1, here)
	session.spawn_pickup(&"driftwood", 1, here + SetPieceSite.LAY_SPOTS[0] * TILE, 0.0, here)
	session.spawn_pickup(&"driftwood", 1, here + Vector2(30.0, 0.0), 0.0, here + PlayerBody.HANDS_PX)
	body.inventory.add(&"driftwood", 1)
	_run(0.1)
	assert_not_null(session.set_down_for(HOST, body.inventory.slots.find(_slot(body, &"driftwood"))))
	_run(1.0)
	assert_eq(_heard(), NONE, "a find, a set piece's goods, a throw and a thing set down")


# With no free spot round the player what is set down lies at their very feet, just as what did not fit does.
func test_solo_a_thing_set_down_in_a_crowd_of_things_is_not_heard_to_land() -> void:
	_start()
	for spot: Vector2 in SetDown.SPOTS:
		session.spawn_pickup(&"driftwood", 1, body.position + spot)
	_in_hand(&"rope")
	var laid: WorldItem = session.set_down_for(HOST, body.held_slot)
	assert_eq(laid.position, body.position)
	assert_true(laid.set_down)
	assert_gt(laid.fly_left_s, 0.0, "it drops from the hands, as anybody sees")
	_run(1.0)
	assert_eq(_heard(), NONE, "it was heard as it left the hand")


func test_solo_a_fish_with_no_room_flops_and_does_not_thump_too() -> void:
	_start()
	body.fished.emit(HandWork.NO_ROOM)
	body.inventory.overflowed.emit(Spoilage.tuning().cast_item_id, 1, -1, -1.0)
	_run(1.0)
	assert_eq(_heard(), [&"fish_landed"] as Array[StringName])


# --- lights -----------------------------------------------------------------------------------------

func test_solo_a_flare_is_heard_as_it_burns_out() -> void:
	_start()
	var lights: LightKeeper = LightKeeper.of(session)
	lights.set_facing(body, Vector2.RIGHT)
	assert_ne(lights.throw_flare(body, 3.0, 2.0), FlareThrow.NO_SPOT)
	_run(0.2)
	assert_eq(_heard(), [&"flare_throw"] as Array[StringName])
	lights.step(1.0)
	_run(0.2)
	assert_eq(_heard(), NONE, "it burns")
	lights.step(1.5)
	_run(0.5)
	assert_eq(ear.shots.size(), 1, "once")
	assert_eq(ear.shots[0][0], &"stove_hiss")
	assert_gt(float(ear.shots[0][2]), 0.0, "from where it lay")
	assert_ne(lights.throw_flare(body, 3.0, 2.0), FlareThrow.NO_SPOT)
	_run(0.2)
	_heard()
	body.position += Vector2((CreatureSoundTuning.standard().hear_tiles + 5.0) * TILE, 0.0)
	lights.step(2.5)
	_run(0.5)
	assert_eq(_heard(), NONE, "too far to hear it die")
	assert_ne(lights.throw_flare(body, 3.0, 5.0), FlareThrow.NO_SPOT)
	_run(0.2)
	_heard()
	session.island_travel_requested.emit(&"coast_cay", {}, 0.0, 2, "")
	_run(0.5)
	assert_eq(lights.flare_marks(), [] as Array[Array])
	assert_eq(_heard(), NONE, "an island left behind takes its lights in silence")


func test_solo_the_lamp_in_the_hand_runs_dry() -> void:
	_start()
	var run := RunSounds.new()
	run.audio = ear
	add_child_autofree(run)
	run.set_process(false)
	run.bind(session, HOST)
	var lights: LightKeeper = LightKeeper.of(session)
	lights.phase_override = DataEnums.DayPhase.NIGHT
	body.inventory.add(LAMP, 1, 2)
	body.held_slot = body.inventory.slots.find(_slot(body, LAMP))
	run.step(STEP_S)
	_run(0.2)
	_heard()
	var unit_s: float = LightTuning.standard().kind_of(LAMP).fuel_unit_s
	lights.step(unit_s)
	run.step(STEP_S)
	_run(0.2)
	assert_eq(_slot(body, LAMP).uses_left, 1)
	assert_eq(_heard(), NONE, "a use less is not the last")
	lights.step(unit_s)
	run.step(STEP_S)
	_run(0.2)
	assert_not_null(_slot(body, _item(LAMP).remainder_item_id), "only the dry lamp is left")
	assert_eq(_heard(), [&"stove_hiss"] as Array[StringName], "one hiss, and no pickup for the empty lamp")
	body.inventory.add(_item(LAMP).remainder_item_id, 1)
	run.step(STEP_S)
	assert_eq(_heard(), [&"pickup"] as Array[StringName], "an empty lamp that is found is a find")


func test_solo_a_lamp_set_down_on_its_last_use_still_burns() -> void:
	_start()
	var strip := InventoryStrip.new()
	autofree(strip)
	strip.use_sent.connect(hands._on_use_sent)
	body.inventory.add(LAMP, 1, 1)
	_run(0.2)
	_heard()
	var slot: InventorySlot = _slot(body, LAMP)
	strip.use_sent.emit(body.inventory.slots.find(slot), 0, 0)
	_run(_item(LAMP).uses[0].time_s)
	assert_true(LightKeeper.of(session).set_down(body, LAMP))
	_run(1.0)
	assert_eq(_heard(), NONE)


func test_solo_a_lamp_on_the_ground_is_heard_as_it_runs_dry() -> void:
	_start()
	var lights: LightKeeper = LightKeeper.of(session)
	lights.phase_override = DataEnums.DayPhase.NIGHT
	var unit_s: float = LightTuning.standard().kind_of(LAMP).fuel_unit_s
	var lamp: WorldItem = session.spawn_pickup(LAMP, 1, body.position + Vector2(3.0 * TILE, 0.0))
	lamp.uses_left = 2
	lights.step(unit_s)
	_run(0.5)
	assert_eq(lamp.uses_left, 1)
	assert_eq(_heard(), NONE, "it burns")
	lights.step(unit_s)
	_run(0.5)
	assert_true(lamp.is_queued_for_deletion())
	assert_eq(ear.shots.size(), 1, "once")
	assert_eq(ear.shots[0][0], &"stove_hiss")
	assert_gt(float(ear.shots[0][2]), 0.0, "from where it lay")
	_heard()
	session.spawn_pickup(_item(LAMP).remainder_item_id, 1, body.position + Vector2(3.0 * TILE, 0.0))
	_run(0.5)
	assert_eq(_heard(), NONE, "an empty lamp that lies where none burnt")
	for id: StringName in [LAMP, TORCH]:
		var taken: WorldItem = session.spawn_pickup(id, 1, body.position + Vector2(-2.0 * TILE, 0.0))
		lights.step(STEP_S)
		_run(0.2)
		taken.queue_free()
		lights.step(STEP_S)
		_run(1.0)
		assert_eq(_heard(), NONE, "a lit %s that is picked up" % id)


func test_solo_a_lamp_that_goes_into_the_rafts_light_did_not_burn_out() -> void:
	_start()
	body.inventory.add(LAMP, 1, 1)
	_run(0.2)
	_heard()
	assert_eq((GameState.content.get_entry(&"recipes", &"raft_farol") as RecipeData).inputs.get(LAMP, 0), 1)
	assert_true(body.inventory.remove_id(LAMP, 1), "handed in at the raft")
	_run(0.5)
	assert_eq(_heard(), NONE, "it will burn all the same")


func test_what_a_light_leaves_is_not_gained() -> void:
	var left_by: Dictionary[StringName, StringName] = {&"empty": &"full"}
	assert_false(InventoryGain.gained({&"full": 1}, {&"empty": 1}, left_by))
	assert_true(InventoryGain.gained({&"full": 1}, {&"full": 1, &"empty": 1}, left_by), "found beside a full one")
	assert_true(InventoryGain.gained({&"full": 1}, {&"empty": 1, &"rope": 1}, left_by))
	assert_true(InventoryGain.gained({&"full": 1}, {&"empty": 1}))


# --- set pieces ------------------------------------------------------------------------------------

func _site(piece_id: StringName, tiles: float = 2.0) -> SetPieceSite:
	var site := SetPieceSite.new()
	site.setup(GameState.content.get_entry(&"set_pieces", piece_id) as SetPieceData, body.cell(), null)
	session.add_child(site)
	site.set_physics_process(false)
	site.global_position = body.global_position + Vector2(tiles * TILE, 0.0)
	return site


func test_solo_a_set_piece_answers_the_choice_that_is_taken() -> void:
	_start()
	var chest: SetPieceSite = _site(&"cofre_del_capitan")
	assert_true(chest.decide(HOST, &"prismaticos"))
	_run(0.2)
	assert_eq(ear.shots.size(), 1)
	assert_eq(ear.shots[0][0], &"chest_open")
	assert_gt(float(ear.shots[0][2]), 0.0, "from the chest")
	_heard()
	chest.free()
	var queue: SetPieceSite = _site(&"la_cola")
	assert_true(queue.decide(HOST, &"pedir_el_ultimo"))
	_run(0.2)
	assert_eq(_heard(), NONE, "to ask who is last pours no water")
	queue.due_s = 0.0
	queue.step()
	_run(0.2)
	assert_eq(_heard(), [&"water_pour"] as Array[StringName], "their turn")
	queue.free()
	var wedding: SetPieceSite = _site(&"the_wedding")
	assert_true(wedding.decide(HOST, &"felicitarlos"))
	_run(0.2)
	assert_eq(_heard(), NONE, "a hug makes no noise")


func test_solo_a_piece_taken_before_is_silent() -> void:
	_start()
	session.run_record.set_flag(SetPieceSites.flag_of(&"cofre_del_capitan", &"atarraya"))
	var chest: SetPieceSite = _site(&"cofre_del_capitan")
	chest.piece = chest.piece.duplicate() as SetPieceData
	chest.piece.once_per_run = true
	chest.close_if_taken(session.run_record)
	assert_false(chest.is_open())
	var queue: SetPieceSite = _site(&"la_cola", 3.0)
	queue._apply_state(queue.choice(&"organizarla"), false, false, 0)
	assert_false(queue.is_open(), "a joiner is told of it")
	_run(0.2)
	assert_eq(_heard(), NONE)


# --- among friends ---------------------------------------------------------------------------------

func test_a_friends_things_fall_softer_and_a_friends_bag_is_their_own() -> void:
	_start([TITA])
	var tita: PlayerBody = session.body(TITA)
	tita.position = body.position + Vector2(2.0 * TILE, 0.0)
	_run(0.2)
	tita.inventory.overflowed.emit(&"driftwood", 1, -1, -1.0)
	_run(0.6)
	assert_eq(ear.shots.size(), 1)
	assert_eq(ear.shots[0][0], &"put_down")
	assert_almost_eq(float(ear.shots[0][1]), HANDS.fell_db + HANDS.mate_db, 0.01)
	assert_gt(float(ear.shots[0][2]), 0.0, "at her feet")
	_heard()
	tita.inventory.add(FISH, 1)
	tita.inventory.add(LAMP, 1, 1)
	_run(0.2)
	_spoil_to(tita, Spoilage.State.PASADO)
	_slot(tita, LAMP).clear()
	_run(0.5)
	assert_eq(_heard(), NONE, "what turns or dies in her bag is hers to hear")
	var rest: RestKeeper = _rest()
	tita.global_position = body.global_position
	assert_eq(rest.rest_for(TITA), N.NO_SHADE)
	rest._tell(TITA, N.NO_SHADE)
	assert_eq(_heard(), NONE, "and so is her no")
	var lights: LightKeeper = LightKeeper.of(session)
	assert_ne(lights.throw_flare(tita, 3.0, 1.0), FlareThrow.NO_SPOT)
	_run(0.2)
	_heard()
	lights.step(1.5)
	_run(0.2)
	assert_eq(_heard(), [&"stove_hiss"] as Array[StringName], "but her flare burns out for whoever is near")


func test_a_friends_choice_is_heard_by_whoever_is_near() -> void:
	_start([TITA])
	var tita: PlayerBody = session.body(TITA)
	var chest: SetPieceSite = _site(&"cofre_del_capitan", 5.0)
	tita.global_position = chest.global_position
	assert_true(chest.decide(TITA, &"cargador"))
	_run(0.2)
	assert_eq(ear.shots.size(), 1)
	assert_eq(ear.shots[0][0], &"chest_open")
	assert_gt(float(ear.shots[0][2]), 0.0, "from its side")
	_heard()
	chest.free()
	chest = _site(&"cofre_del_capitan", CreatureSoundTuning.standard().hear_tiles + 4.0)
	tita.global_position = chest.global_position
	assert_true(chest.decide(TITA, &"cargador"))
	_run(0.2)
	assert_eq(_heard(), NONE, "too far: they read of it")


func test_no_fly_comes_while_a_friend_lies_there() -> void:
	_start([TITA])
	var tita: PlayerBody = session.body(TITA)
	body.inventory.add(FISH, 1)
	_run(0.2)
	tita.meters.downed = true
	_spoil_to(body, Spoilage.State.PASADO)
	_run(0.5)
	assert_does_not_have(_heard(), &"fly_visit")
	tita.meters.downed = false
	tita.meters.dead = true
	_run(0.5)
	_heard()
	_spoil_to(body, Spoilage.State.PODRIDO)
	_run(0.5)
	assert_does_not_have(_heard(), &"fly_visit", "nor beside a dead one")


## The cooler's own prompt is data.
class NeveraTuningIds:
	static func put() -> StringName:
		return (load("res://resources/nevera_tuning.tres") as JabaTuning).put_prompt_id
