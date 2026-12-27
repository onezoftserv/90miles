extends GutTest
## un-no-tambien-se-oye (audio "A press that gets a no is heard", "The last strength in the water is heard", "Low-thirst
## cue", "A friend's drink is a swallow", "A house that does not answer is told", "A no to lying down is heard") with
## exactly 1 player, offline: a press that did nothing is heard once a second, a body that runs out of breath at sea is
## heard once each time in the water, a dry mouth is written and waits its turn, and what only friends bring (what the dead
## ask for, a drink from another's hand, a call to another house) is never heard. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PROMPT_SCENE: PackedScene = preload("res://scenes/ui/interact_prompt.tscn")
const STRIP_SCENE: PackedScene = preload("res://scenes/ui/inventory_strip.tscn")
const RACK_SCENE: PackedScene = preload("res://scenes/structures/tendedero.tscn")
const INVITE_SCENE: PackedScene = preload("res://scenes/shell/invite_screen.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const HANDS: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const MENUS: MenuSoundTuning = preload("res://resources/menu_sounds.tres")
const T := DataEnums.Terrain
const N := RestKeeper.Note
const HOST: int = CoopSession.HOST_ID
const TILE: float = 16.0
const STEP_S: float = 0.1
const NONE: Array[StringName] = []
const NO: Array[StringName] = [&"refuse"]


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	## Each one-shot: [id, db].
	var shots: Array[Array] = []

	func has_loop(_id: StringName) -> bool:
		return false

	func play_ui(id: StringName, _pitch: float = 1.0) -> void:
		shots.append([id, 0.0])

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db])

	func play_sfx_at(id: StringName, db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db])

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass


var settings_path: String = UserTmp.path("test_un_no_tambien_se_oye_solo.cfg")
var ear: Ear
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var ground: GridTerrain
var hands: HandSounds
var alarms: AlarmSounds
var prompt: InteractPrompt
# A run from the shell, all of its listeners stepped by hand on this clock: each sound the game really played.
var ears: Array[Node] = []
var heard: Array[StringName] = []
var now_s: float = 0.0
var _clock: Callable


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	now_s = 0.0
	_clock = AudioManager.clock
	AudioManager.clock = func() -> float: return now_s
	AudioManager.reset_guard()
	AudioManager.sfx_played.connect(_on_played)
	ear = Ear.new()
	add_child_autofree(ear)
	ears.clear()
	heard.clear()
	shell = null


func after_each() -> void:
	get_tree().paused = false
	AudioManager.sfx_played.disconnect(_on_played)
	AudioManager.clock = _clock
	AudioManager.reset_guard()
	AudioManager.stop_loops()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _on_played(id: StringName) -> void:
	heard.append(id)


# What was asked of the stand-in since the last look.
func _asked_for() -> Array[StringName]:
	var list: Array[StringName] = []
	for shot: Array in ear.shots:
		list.append(shot[0])
	ear.shots.clear()
	return list


# What the game played since the last look.
func _heard() -> Array[StringName]:
	var list: Array[StringName] = heard.duplicate()
	heard.clear()
	return list


# --- the data -------------------------------------------------------------------------------------

func test_every_sound_and_prompt_they_name_is_there() -> void:
	for tuning: Resource in [HANDS, ALARMS, MENUS]:
		assert_eq(tuning.call(&"problems"), PackedStringArray(), tuning.resource_path)
	var words := HudText.load_default()
	for id: StringName in HANDS.idle_prompts:
		assert_false(words.prompt_verb(id, "es").is_empty(), "%s is a prompt" % id)
		assert_null(HANDS.hold_for(id), "%s does nothing, so it has no sound of being done" % id)
	for id: StringName in [HANDS.no_id, HANDS.sip_id, HANDS.thrown_id, ALARMS.thirst_id, ALARMS.winded_id, MENUS.no_answer_id]:
		assert_not_null(ear.bank.entry(id), "%s is in the sound bank" % id)


func test_a_wrong_number_is_told() -> void:
	var gap := HANDS.duplicate() as HandSoundTuning
	gap.no_gap_s = -1.0
	var nobody := HANDS.duplicate() as HandSoundTuning
	nobody.idle_prompts = [] as Array[StringName]
	var gulp := HANDS.duplicate() as HandSoundTuning
	gulp.sip_id = &"no_such_sound"
	var arms := ALARMS.duplicate() as AlarmSoundTuning
	arms.thirst_rearm_above = arms.thirst_low_at
	var splash := ALARMS.duplicate() as AlarmSoundTuning
	splash.splash_s = CrossingText.standard().drown_lead_s
	for tuning: Resource in [gap, nobody, gulp, arms, splash]:
		assert_eq((tuning.call(&"problems") as PackedStringArray).size(), 1)


# --- a player on a flat beach, one listener at a time ---------------------------------------------

func _beach() -> void:
	ground = GridTerrain.new()
	ground.default_terrain = T.BEACH
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.spawn_points = [Vector2(TILE / 2.0, TILE / 2.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	_still()
	assert_eq(session.peer_ids().size(), 1, "exactly one player")


func _still() -> void:
	body = session.body(HOST)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)


func _hands_listen(strip: InventoryStrip = null) -> void:
	prompt = PROMPT_SCENE.instantiate() as InteractPrompt
	add_child_autofree(prompt)
	prompt.set_process(false)
	prompt.set_physics_process(false)
	hands = HandSounds.new()
	hands.out.audio = ear
	add_child_autofree(hands)
	hands.set_process(false)
	hands.bind(session, HOST, prompt, strip)
	_hand(HANDS.settle_s + STEP_S)
	_asked_for()


func _hand(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		hands.step(STEP_S)


# One press of a tenth of a second and as long with the button up.
func _tap() -> void:
	body.intent.interact_held = true
	hands.step(STEP_S)
	body.intent.interact_held = false
	hands.step(STEP_S)


func _thing(prompt_id: StringName, hold_s: float = 0.0) -> Interactable:
	var thing := Interactable.new()
	thing.prompt_id = prompt_id
	thing.hold_time_s = hold_s
	session.add_child(thing)
	thing.global_position = body.global_position
	return thing


# --- a press that does nothing --------------------------------------------------------------------

func test_solo_a_press_on_what_only_waits_is_a_no_once_a_second() -> void:
	_beach()
	_hands_listen()
	for id: StringName in HANDS.idle_prompts:
		prompt.target = _thing(id)
		_hand(HANDS.no_gap_s + STEP_S)
		assert_eq(_asked_for(), NONE, "%s: standing there says nothing" % id)
		for press: int in 3:
			_tap()
		assert_eq(_asked_for(), NO, "%s: three presses within a second" % id)
		_hand(HANDS.no_gap_s)
		_tap()
		assert_eq(_asked_for(), NO, "%s: a second later it is a no again" % id)


func test_solo_the_rows_no_and_the_things_no_are_one_within_a_second() -> void:
	_beach()
	_hands_listen()
	prompt.target = _thing(&"well_dry")
	_hand(HANDS.no_gap_s + STEP_S)
	hands.refused()
	_hand(0.3)
	_tap()
	assert_eq(_asked_for(), NO, "the row has just said no: the well keeps its own")
	_hand(HANDS.no_gap_s)
	_tap()
	hands.refused()
	assert_eq(_asked_for(), NO, "and the other way round")


func test_solo_a_press_that_does_something_gets_no_no() -> void:
	_beach()
	_hands_listen()
	for id: StringName in [&"pick_up", &"nevera_open", Well.PROMPT_DRAW, Well.PROMPT_FIX, &"rest"]:
		prompt.target = _thing(id)
		_hand(1.2)
		_tap()
		assert_does_not_have(_asked_for(), HANDS.no_id, String(id))
	prompt.target = null
	_hand(1.2)
	_tap()
	assert_eq(_asked_for(), NONE, "nor one with nothing there at all: the air says nothing")


func test_solo_a_bucket_that_comes_up_while_they_hold_on_is_worth_the_press() -> void:
	_beach()
	_hands_listen()
	var well := Well.new()
	session.add_child(well)
	well.setup(null, GameState.content.get_entry(&"pois", &"lighthouse_well") as PoiData)
	well.set_physics_process(false)
	well.global_position = body.global_position
	well.bucket_up = false
	well.wait_s = Well.HOLD_S + 5.0
	prompt.target = well
	assert_eq(well.prompt_id_for(body), Well.PROMPT_WAIT)
	_hand(1.2)
	_tap()
	assert_eq(_asked_for(), NO, "six seconds to go")
	well.wait_s = Well.HOLD_S / 2.0
	_hand(1.2)
	_tap()
	assert_eq(_asked_for(), NONE, "it is there before their hold is over")


func test_solo_too_tired_to_kick_the_nest_is_a_no() -> void:
	_beach()
	_hands_listen()
	var nest: Creature = session.spawn_creature(GameState.content.get_entry(&"creatures", &"crab_nest") as CreatureData, body.global_position)
	nest.set_physics_process(false)
	prompt.target = nest.interactable
	body.meters.energy = 0.0
	assert_false(nest.wait_key(body).is_empty())
	_hand(1.2)
	_tap()
	assert_eq(_asked_for(), NO)
	body.meters.energy = 100.0
	_hand(1.2)
	_tap()
	assert_does_not_have(_asked_for(), HANDS.no_id, "with the strength for it there is a kick to give")


# --- a run from the shell, with every listener of its HUD -----------------------------------------

func _run_alone() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	session = shell.session
	_still()
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	for node: Node in session.entities.get_children():
		if node is Creature:
			node.free()
	var fade := ScreenFade.over(shell.hud)
	fade.set_process(false)
	fade.advance(fade.tuning.safety_s)
	prompt = shell.hud.prompt
	prompt.set_physics_process(false)
	for listener: String in ["HandSounds", "CreatureSounds", "CornerSounds", "AlarmSounds", "WorldSounds", "CompanySounds", "RunSounds"]:
		var node: Node = shell.hud.get_node(listener)
		node.set_process(false)
		ears.append(node)
	shell.menu_sounds.clock = func() -> float: return now_s
	for node: Node in [shell.hud.meters, shell.menu_sounds]:
		node.set_process(false)
		ears.append(node)
	(shell.hud.get_node(^"RunSounds") as RunSounds).weather_source = func() -> StringName: return &"calm"
	(shell.hud.get_node(^"RunSounds") as RunSounds).pending_source = func() -> StringName: return &""
	_live(3.0)
	_heard()


func _live(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		now_s += STEP_S
		for listener: Node in ears.filter(is_instance_valid):
			if listener is MenuSounds:
				(listener as MenuSounds).step()
			else:
				listener.call(&"step", STEP_S)


# Only `held` in hand and `others` behind it, on an open patch of one ground.
func _carry(held: StringName, others: Array[StringName] = []) -> void:
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(held, 1)
	for id: StringName in others:
		body.inventory.add(id, 1)
	body.held_slot = 0


func _stand_on(kind: T, tidal: bool = false) -> void:
	var patch := GridTerrain.new()
	patch.default_terrain = kind
	if tidal:
		for x: int in range(-60, -40):
			for y: int in range(-60, -40):
				patch.tidal[Vector2i(x, y)] = true
	body.terrain = patch
	body.position = IslandLayout.cell_center(Vector2i(-50, -50))
	body.crafter.ground_point._follow()
	body.crafter.hand_work._follow()


# One press as the prompt takes it, three tenths of a second in all.
func _press() -> void:
	body.intent.interact_held = false
	prompt.tick(STEP_S)
	_live(STEP_S)
	body.intent.interact_held = true
	prompt.tick(STEP_S)
	_live(STEP_S)
	body.intent.interact_held = false
	prompt.tick(InteractPrompt.OFFER_GONE_S)
	_live(STEP_S)


func test_solo_three_presses_on_the_tides_sand_are_one_no() -> void:
	await _run_alone()
	_carry(&"plastic_jug", [&"nailon"])
	_stand_on(T.BEACH, true)
	_live(1.0)
	_heard()
	prompt.tick(InteractPrompt.OFFER_GONE_S)
	for press: int in 3:
		_press()
	assert_eq(shell.hud.notice.shown_text(), "Destilador: aquí no, que la mar sube hasta acá. Busca lo alto.")
	assert_eq(_heard(), NO, "three presses in nine tenths of a second")
	_live(HANDS.no_gap_s)
	_press()
	assert_eq(_heard(), NO, "and a second later it is said again")


func test_solo_the_still_on_dry_sand_and_a_press_on_nothing_get_no_no() -> void:
	await _run_alone()
	_carry(&"plastic_jug", [&"nailon"])
	_stand_on(T.BEACH)
	_live(1.0)
	_heard()
	prompt.tick(InteractPrompt.OFFER_GONE_S)
	_press()
	assert_does_not_have(_heard(), HANDS.no_id, "a tap on work that is held is told how, and not no")
	_carry(&"plastic_jug")
	_stand_on(T.BEACH, true)
	_live(1.0)
	_heard()
	prompt.tick(InteractPrompt.OFFER_GONE_S)
	_press()
	assert_eq(_heard(), NONE, "no sheet, so nothing to set up: the row says nothing and nor does anything else")


func test_solo_too_tired_to_dive_is_a_no() -> void:
	await _run_alone()
	_stand_on(T.DEEP)
	body.meters.energy = MovementModel.DIVE_ENERGY_COST - 1.0
	_live(2.0)
	_heard()
	body.intent = MoveIntent.new()
	shell.hud._say_no_dive()
	body.intent = MoveIntent.create(Vector2.ZERO, false, true)
	assert_true(body.dive_refused(), "deep water and no strength")
	shell.hud._say_no_dive()
	shell.hud._say_no_dive()
	assert_eq(_heard(), NO, "once for the press, however long it is held")


func test_solo_the_water_that_takes_no_still_and_no_dive_says_one_no() -> void:
	await _run_alone()
	_carry(&"nailon", [&"plastic_jug"])
	_stand_on(T.DEEP)
	body.meters.energy = MovementModel.DIVE_ENERGY_COST - 1.0
	_live(2.0)
	_heard()
	body.intent = MoveIntent.new()
	shell.hud._say_no_dive()
	# What was beside them on the beach goes first, and then a second with nothing.
	prompt.tick(STEP_S)
	prompt.tick(InteractPrompt.OFFER_GONE_S)
	_press()
	var said: String = shell.hud.notice.shown_text()
	assert_string_contains(said, "en el agua no", "the still goes on dry land")
	body.intent = MoveIntent.create(Vector2.ZERO, false, true)
	shell.hud._say_no_dive()
	assert_ne(shell.hud.notice.shown_text(), said, "and they are too tired to go under: the row says that too")
	assert_eq(_heard(), NO, "two noes to read and one to hear")


func test_solo_an_empty_rack_says_no_and_one_with_fish_in_the_hand_does_not() -> void:
	await _run_alone()
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	_stand_on(T.BEACH)
	var rack := RACK_SCENE.instantiate() as Tendedero
	session.entities.add_child(rack)
	rack.set_physics_process(false)
	rack.global_position = body.global_position
	_live(1.0)
	_heard()
	prompt.tick(STEP_S)
	assert_true(prompt.only_waits(), "only the words of what it lacks: %s" % [prompt.target])
	_press()
	_press()
	assert_eq(_heard(), NO)
	_live(1.0)
	_carry(&"fish_raw")
	_live(1.0)
	_heard()
	prompt.tick(STEP_S)
	assert_false(prompt.only_waits())
	_press()
	assert_does_not_have(_heard(), HANDS.no_id, "there is something to hang")
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	prompt.tick(STEP_S)
	assert_true(prompt.only_waits())
	# The surge, a bonfire or a hungry crab takes the thing while its words are still up.
	rack.free()
	assert_false(prompt.only_waits(), "nothing there, nothing that waits")
	_live(1.0)
	_heard()
	body.intent.interact_held = true
	_live(STEP_S)
	body.intent.interact_held = false
	assert_does_not_have(_heard(), HANDS.no_id)


func test_solo_nobody_dead_asks_for_anything() -> void:
	await _run_alone()
	assert_null(shell.hud.get_node_or_null(NodePath(AnimaControl.NODE_NAME)), "alone, a death ends the run")
	var listener := shell.hud.get_node(^"HandSounds") as HandSounds
	assert_eq(shell.hud.said_no.get_connections().size(), 1, "the HUD's no has one listener")
	assert_true(shell.hud.said_no.is_connected(listener.refused))
	body.meters._die(DeathCause.OTHER)
	# What a ghost would press.
	for press: int in 3:
		body.intent.interact_held = true
		_live(STEP_S)
		body.intent.interact_held = false
		_live(HANDS.asked_wait_s + STEP_S)
	assert_true(body.meters.dead)
	var after: Array[StringName] = _heard()
	assert_has(after, ALARMS.died_id, "the listeners were still there to hear it")
	assert_does_not_have(after, HANDS.no_id)


# --- a choice there is nothing for ----------------------------------------------------------------

func test_solo_a_dimmed_choice_says_no_and_not_a_press() -> void:
	await _run_alone()
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var dimmed: int = 0
	var panel := shell.hud.get_node(^"SetPiecePanel") as SetPiecePanel
	for id: StringName in GameState.content.list_ids(&"set_pieces"):
		var site := SetPieceSite.new()
		site.setup(GameState.content.get_entry(&"set_pieces", id) as SetPieceData, body.cell(), null)
		session.add_child(site)
		site.set_physics_process(false)
		site.global_position = body.global_position
		if panel.show_for(site):
			for index: int in panel.choice_count():
				if panel.is_dimmed(index):
					dimmed += 1
					_live(0.3)
					_heard()
					panel.highlighted = index
					panel.choose_lit()
					_live(0.3)
					assert_eq(_heard(), NO, "%s, choice %d" % [id, index])
					assert_true(panel.visible, "and the window stays")
					break
			panel.close()
			_live(0.3)
		site.free()
		if dimmed >= 2:
			break
	assert_gt(dimmed, 0, "some choice asks for what they have not got")


# --- the last strength in the water ---------------------------------------------------------------

# A dark screen over the listeners, moved by hand.
func _dark() -> ScreenFade:
	var fade := FADE_SCENE.instantiate() as ScreenFade
	add_child_autofree(fade)
	fade.set_process(false)
	fade.cover(Color.BLACK)
	return fade


func _aboard() -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 300.0)
	assert_eq(crossing.peers().size(), 1, "exactly one player")
	session = crossing.session()
	body = crossing.body_of(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	_alarms_listen()
	return crossing


func _alarms_listen() -> void:
	alarms = AlarmSounds.new()
	alarms.out.audio = ear
	alarms.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	add_child_autofree(alarms)
	alarms.set_process(false)
	alarms.bind(session, HOST)
	_alarm(ALARMS.settle_s + STEP_S)
	_asked_for()


func _alarm(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		alarms.step(STEP_S)


# In the water with `left_s` of strength to go, drained a tenth of a second at a time for `seconds`.
func _swim(crossing: Crossing, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		body.meters.energy = maxf(body.meters.energy - crossing.tuning.pace_drain_per_s * STEP_S, 0.0)
		alarms.step(STEP_S)


func test_solo_eight_seconds_from_drowning_they_are_out_of_breath_and_do_not_yawn() -> void:
	var crossing := _aboard()
	var lead_s: float = CrossingText.standard().drown_lead_s
	crossing.throw_in(1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER)
	body.meters.energy = 100.0
	var whole_s: float = crossing.strength_left_s(1)
	assert_gt(whole_s, lead_s + 2.0)
	_swim(crossing, whole_s - lead_s - 1.0)
	assert_eq(_asked_for(), NONE, "with strength to spare nothing is said")
	_swim(crossing, 2.0)
	assert_eq(_asked_for(), [&"out_of_breath"] as Array[StringName], "as the row on the screen says it")
	_swim(crossing, lead_s + 5.0)
	assert_eq(body.meters.energy, 0.0)
	assert_eq(_asked_for(), NONE, "once, down to the last drop, and no yawn")


func test_solo_back_in_the_water_it_may_sound_again() -> void:
	var crossing := _aboard()
	var low: float = crossing.tuning.pace_drain_per_s * (CrossingText.standard().drown_lead_s - 0.5)
	for time: int in 2:
		crossing.throw_in(1)
		body.meters.energy = low
		_alarm(ALARMS.splash_s - STEP_S * 2.0)
		assert_eq(_asked_for(), NONE, "the splash of the fall first")
		_alarm(2.0)
		assert_eq(_asked_for(), [&"out_of_breath"] as Array[StringName], "time %d in the water" % (time + 1))
		crossing.bring_aboard(1)
		body.meters.energy = 100.0
		_alarm(3.0)
		assert_eq(_asked_for(), NONE)


func test_solo_whoever_climbs_out_still_worn_out_yawns_then() -> void:
	var crossing := _aboard()
	crossing.throw_in(1)
	body.meters.energy = crossing.tuning.pace_drain_per_s * 3.0
	_alarm(2.0)
	assert_eq(_asked_for(), [&"out_of_breath"] as Array[StringName])
	crossing.bring_aboard(1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD)
	_alarm(ALARMS.splash_s - STEP_S * 2.0)
	assert_eq(_asked_for(), NONE, "the water runs off them first")
	_alarm(3.0)
	assert_eq(_asked_for(), [&"tired_low"] as Array[StringName], "on dry wood it is tiredness, by its own rules")


func test_solo_the_last_strength_goes_before_what_waits_its_turn() -> void:
	var crossing := _aboard()
	crossing.throw_in(1)
	body.meters.energy = 100.0
	_alarm(2.0)
	# A shark, and a throat and a belly that were near it already.
	body.meters.health = 20.0
	body.meters.thirst = 20.0
	body.meters.hunger = 20.0
	alarms.step(STEP_S)
	assert_eq(_asked_for(), [&"health_low"] as Array[StringName])
	body.meters.energy = crossing.tuning.pace_drain_per_s * (CrossingText.standard().drown_lead_s - 0.5)
	_alarm(ALARMS.gap_s + STEP_S)
	assert_eq(_asked_for(), [&"out_of_breath"] as Array[StringName], "its seconds are counted, and theirs are not")
	_alarm(ALARMS.gap_s * 3.0)
	assert_eq(_asked_for(), [&"thirst_low", &"hunger_low"] as Array[StringName], "the rest after it, in their order")


func test_solo_a_gasp_that_waits_its_turn_is_not_heard_on_the_deck() -> void:
	var crossing := _aboard()
	for out_of_it: String in ["climbs out", "is down", "floats"]:
		body.meters.health = 100.0
		body.meters.energy = 100.0
		if crossing.rider_state(1) == Crossing.Rider.ABOARD:
			crossing.throw_in(1)
		_alarm(3.0)
		_asked_for()
		body.meters.health = 20.0
		alarms.step(STEP_S)
		body.meters.energy = crossing.tuning.pace_drain_per_s * 5.0
		alarms.step(STEP_S)
		assert_eq(_asked_for(), [&"health_low"] as Array[StringName], "%s: the blow is told, and the gasp waits" % out_of_it)
		match out_of_it:
			"climbs out":
				crossing.bring_aboard(1)
				body.meters.energy = 100.0
			"is down":
				body.meters.downed = true
			"floats":
				_wear_a_vest()
		_alarm(4.0)
		assert_does_not_have(_asked_for(), &"out_of_breath", out_of_it)
		body.meters.downed = false


func test_solo_a_yawn_that_waits_its_turn_is_kept_for_when_they_are_out() -> void:
	var crossing := _aboard()
	body.meters.health = 20.0
	body.meters.energy = 20.0
	alarms.step(STEP_S)
	assert_eq(_asked_for(), [&"health_low"] as Array[StringName], "the worst first, and the yawn waits")
	crossing.throw_in(1)
	_alarm(4.0)
	assert_eq(_asked_for(), [&"out_of_breath"] as Array[StringName], "in the water that is their breath")
	crossing.bring_aboard(1)
	_alarm(4.0)
	assert_eq(_asked_for(), [&"tired_low"] as Array[StringName], "nobody had told them yet")


func test_solo_nobody_yawns_over_a_landings_tune() -> void:
	var crossing := _aboard()
	crossing.throw_in(1)
	body.meters.energy = crossing.tuning.pace_drain_per_s * 3.0
	_alarm(2.0)
	assert_eq(_asked_for(), [&"out_of_breath"] as Array[StringName])
	# They swim ashore: the crossing is over, and the screen goes dark on it.
	var fade := _dark()
	crossing.finished = true
	assert_null(Crossing.ridden_by(session, HOST))
	_alarm(3.0)
	assert_eq(_asked_for(), NONE, "under the dark the landing has its tune")
	fade.advance(fade.tuning.safety_s)
	assert_false(fade.is_busy())
	_alarm(2.0)
	assert_eq(_asked_for(), [&"tired_low"] as Array[StringName], "and then once")


func test_solo_whoever_fell_in_tired_already_does_not_yawn_a_second_time() -> void:
	var crossing := _aboard()
	body.meters.energy = 20.0
	_alarm(2.0)
	assert_eq(_asked_for(), [&"tired_low"] as Array[StringName])
	crossing.throw_in(1)
	_alarm(2.0)
	assert_eq(_asked_for(), [&"out_of_breath"] as Array[StringName])
	crossing.bring_aboard(1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD)
	_alarm(5.0)
	assert_eq(_asked_for(), NONE, "they were told, and it never went over %d since" % roundi(ALARMS.rearm_above))


func _wear_a_vest() -> void:
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item.capabilities.has(DataEnums.Capability.FLOAT_AT_ZERO_ENERGY):
			body.inventory.add(id, 1)
			body.inventory.slots[0].worn = true
			return


func test_solo_in_a_life_vest_nobody_is_out_of_breath() -> void:
	var crossing := _aboard()
	_wear_a_vest()
	crossing.throw_in(1)
	assert_eq(crossing.strength_left_s(1), INF)
	body.meters.energy = 30.0
	_swim(crossing, 15.0)
	assert_eq(body.meters.energy, 0.0)
	assert_eq(_asked_for(), NONE, "neither the gasp nor the yawn")


# --- a dry mouth ----------------------------------------------------------------------------------

func _parched() -> void:
	_beach()
	_alarms_listen()


func test_solo_a_dry_mouth_is_heard_once_and_again_after_a_drink() -> void:
	_parched()
	body.meters.thirst = ALARMS.thirst_low_at + 1.0
	_alarm(1.0)
	assert_eq(_asked_for(), NONE)
	body.meters.thirst = ALARMS.thirst_low_at
	_alarm(5.0)
	assert_eq(_asked_for(), [&"thirst_low"] as Array[StringName])
	body.meters.thirst = ALARMS.thirst_rearm_above
	_alarm(1.0)
	body.meters.thirst = 20.0
	_alarm(5.0)
	assert_eq(_asked_for(), NONE, "a sip that did not lift it over %d does not ring it again" % roundi(ALARMS.thirst_rearm_above))
	body.meters.thirst = ALARMS.thirst_rearm_above + 1.0
	_alarm(1.0)
	body.meters.thirst = 20.0
	_alarm(5.0)
	assert_eq(_asked_for(), [&"thirst_low"] as Array[StringName])


func test_solo_thirst_and_hunger_together_are_said_one_after_the_other() -> void:
	_parched()
	body.meters.hunger = 20.0
	body.meters.thirst = 20.0
	body.meters.sunstroke = true
	alarms.step(STEP_S)
	assert_eq(_asked_for(), [&"sun_dizzy"] as Array[StringName], "the sun first")
	_alarm(ALARMS.gap_s - 2.0 * STEP_S)
	assert_eq(_asked_for(), NONE, "never on top of one another")
	_alarm(3.0 * STEP_S)
	assert_eq(_asked_for(), [&"thirst_low"] as Array[StringName], "water before bread")
	_alarm(ALARMS.gap_s + STEP_S)
	assert_eq(_asked_for(), [&"hunger_low"] as Array[StringName])
	_alarm(10.0)
	assert_eq(_asked_for(), NONE)


func test_solo_a_run_gone_on_with_thirsty_says_nothing() -> void:
	_beach()
	body.meters.thirst = 10.0
	_alarms_listen()
	_alarm(5.0)
	assert_eq(_asked_for(), NONE)


func test_solo_a_dry_mouth_is_heard_once_in_a_run_and_is_written() -> void:
	await _run_alone()
	var sound: SoundData = ear.bank.entry(ALARMS.thirst_id)
	assert_eq([sound.caption_es, sound.caption_en], ["Boca seca", "Dry mouth"])
	assert_eq(ALARMS.thirst_low_at, MeterBar.CRITICAL_LOW, "as the bar starts to pulse")
	body.meters.thirst = 20.0
	_live(4.0)
	assert_eq(_heard(), [&"thirst_low"] as Array[StringName], "nobody else in the HUD says it")


# --- what only friends bring ----------------------------------------------------------------------

func test_solo_ones_own_drink_is_one_swallow() -> void:
	_beach()
	var strip := STRIP_SCENE.instantiate() as InventoryStrip
	add_child_autofree(strip)
	strip.set_process(false)
	_hands_listen(strip)
	watch_signals(session)
	body.meters.thirst = 40.0
	body.inventory.add(&"rain_cup", 1)
	_hand(0.2)
	strip.use_sent.emit(0, 0, HOST)
	session.use_item(0, 0)
	_hand(1.0)
	assert_eq(body.inventory.count_id(&"rain_cup"), 0)
	assert_eq(_asked_for(), [&"drink_gulp"] as Array[StringName], "and no hand that gives it")
	assert_signal_not_emitted(session, "item_sipped")


func test_solo_nobody_is_called_and_nobody_fails_to_answer() -> void:
	await _run_alone()
	assert_eq(NetManager.backend.host_calls().houses.size(), 0)
	assert_eq(shell.find_children("*", "InviteScreen", true, false).size(), 0, "alone there is no window to call from")
	_live(1.0)
	assert_does_not_have(_heard(), MENUS.no_answer_id)


# --- a window that calls --------------------------------------------------------------------------

# The window of a host with nobody else in the game yet, whose calls go nowhere.
func _inviting() -> InviteScreen:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.port = 0
	add_child_autofree(shell)
	shell.menu_sounds.audio = ear
	shell.menu_sounds.clock = func() -> float: return now_s
	shell.menu_sounds.set_process(false)
	var invite := INVITE_SCENE.instantiate() as InviteScreen
	shell.add_child(invite)
	invite._calls = HostCalls.new()
	invite._calls.changed.connect(invite._show_call)
	return invite


func _said() -> Array[StringName]:
	now_s += 0.02
	shell.menu_sounds.step()
	return _asked_for()


func test_a_house_that_does_not_answer_is_told_once() -> void:
	var invite: InviteScreen = _inviting()
	_said()
	invite.clipboard = func() -> String: return HouseNote.of(HouseNote.Kind.KNOCKS, "203.0.113.5", [], 21345).word()
	assert_true(invite.take_knock())
	_said()
	invite._calls.poll(HostCalls.OFTEN_FOR_S - 1.0)
	invite._show_call()
	assert_eq(_said(), NONE, "it rings, and the press that started it was heard")
	# Behind the list of friends, and nobody looks.
	invite.hide()
	invite._calls.poll(1.0)
	assert_eq(invite._calls.houses[0].state, HostCalls.State.UNANSWERED)
	assert_eq(_said(), [&"no_answer"] as Array[StringName])
	invite.show()
	invite._show_call()
	invite._calls.poll(30.0)
	invite._show_call()
	assert_eq(_said(), NONE, "told once, however long it is still called")
	assert_true(invite.take_knock(), "the same message again")
	_said()
	invite._calls.poll(HostCalls.OFTEN_FOR_S)
	assert_eq(_said(), [&"no_answer"] as Array[StringName], "and that one does not answer either")


func test_no_answer_is_heard_with_the_words_that_say_it() -> void:
	var invite: InviteScreen = _inviting()
	var knocks: Array[String] = ["203.0.113.5", "203.0.113.9"]
	for address: String in knocks:
		invite.clipboard = func() -> String: return HouseNote.of(HouseNote.Kind.KNOCKS, address, [], 21345).word()
		assert_true(invite.take_knock())
		_said()
		invite._calls.poll(60.0)
	# Two friends called a minute apart: the window tells of the one called last.
	invite._calls.poll(HostCalls.OFTEN_FOR_S - 120.0)
	assert_eq(invite._calls.houses[0].state, HostCalls.State.UNANSWERED)
	assert_string_contains(invite.status.text, "Llamando")
	assert_eq(_said(), NONE, "of the first one nothing is written any more")
	invite._calls.poll(60.0)
	assert_string_contains(invite.status.text, "Nadie contesta")
	assert_eq(_said(), [&"no_answer"] as Array[StringName])
	# A house with this one's own address: the window says that, for as long as it is so.
	invite.field.text = "203.0.113.9"
	assert_true(invite.take_knock())
	_said()
	invite._calls.poll(HostCalls.OFTEN_FOR_S)
	assert_eq(invite._calls.houses.back().state, HostCalls.State.UNANSWERED)
	assert_string_contains(invite.status.text, "tu misma dirección")
	assert_eq(_said(), NONE, "a sound with nothing to read it by would be a riddle")


# --- a rest that says nothing ---------------------------------------------------------------------

func test_solo_a_no_with_no_words_makes_no_sound() -> void:
	_beach()
	_hands_listen()
	var rest := RestKeeper.new()
	rest.name = RestKeeper.NODE_NAME
	rest.rate_sink = func(_rate: float) -> void: pass
	rest.threat_source = func() -> bool: return false
	session.add_child(rest)
	rest.set_physics_process(false)
	rest.setup(session, [] as Array[Vector2i])
	session.climate.phase = DataEnums.DayPhase.DAY
	session.climate.time_of_day_s = 0.0
	session.climate.midday = false
	_hand(0.3)
	watch_signals(rest)
	rest.request_rest()
	assert_eq(rest.last_note, N.NOT_TIME)
	assert_ne(rest.note_text(N.NOT_TIME), "")
	assert_eq(_asked_for(), NO, "on their feet they read when, and hear the no")
	# In the guard's hands, or on the ground: no hour would help.
	for held: String in ["captive", "downed"]:
		body.captive = held == "captive"
		body.meters.downed = held == "downed"
		assert_eq(rest.note_text(N.NOT_TIME), "", held)
		rest.last_note = N.NO_SHADE
		rest.request_rest()
		_hand(0.3)
		assert_eq(rest.last_note, N.NOT_TIME, "%s: what came of the press is still known" % held)
		assert_eq(_asked_for(), NONE, "%s: nothing is said, so nothing is heard" % held)
	assert_signal_emit_count(rest, "noted", 1)


# --- and nothing changes --------------------------------------------------------------------------

func test_solo_a_no_changes_nothing() -> void:
	_beach()
	_hands_listen()
	prompt.target = _thing(&"well_dry")
	_hand(0.3)
	seed(5)
	var roll: int = randi()
	var before: Array = [body.global_position, body.meters.energy, body.meters.thirst, body.inventory.count_id(&"rope"), session.get_child_count()]
	seed(5)
	for press: int in 5:
		_tap()
	assert_gt(_asked_for().size(), 0)
	assert_eq(randi(), roll, "none of the game's own dice")
	assert_eq([body.global_position, body.meters.energy, body.meters.thirst, body.inventory.count_id(&"rope"), session.get_child_count()], before)
