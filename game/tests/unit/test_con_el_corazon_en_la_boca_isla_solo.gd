extends GutTest
## con-el-corazon-en-la-boca (audio "The three newest places answer", "A boat tied, mended or lost is told apart from a
## net cut", "Under a roof the rain is further away", "A no to lying down is heard") with exactly 1 player, offline, in a
## run started from the shell and heard with every listener of its HUD and with the menus' one, which hears the cards
## come up: each thing once and from its place, nothing for what was so already, and nothing changed by listening. What a
## friend adds is in one session with others and no network. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PROMPT_SCENE: PackedScene = preload("res://scenes/ui/interact_prompt.tscn")
const CICLON := preload("res://tests/unit/test_el_ciclon_solo.gd")
const BANK: SoundBank = preload("res://resources/sound_bank.tres")
const HANDS: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const BEASTS: CreatureSoundTuning = preload("res://resources/creature_sounds.tres")
const MENUS: MenuSoundTuning = preload("res://resources/menu_sounds.tres")
const T := DataEnums.Terrain
const N := RestKeeper.Note
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const TILE: float = 16.0
const STEP_S: float = 0.05
const NONE: Array[StringName] = []
const WARNING_S: float = 150.0
const LAND_S: float = 20.0
const CHAIN: StringName = &"storm_family"
const BOAT: StringName = &"bote_familia"
## What a choice of the three newest places sounds like, and the one that is quiet.
const PLACES: Dictionary[StringName, StringName] = {&"la_que_no_salio": &"take_apart", &"la_maleta": &"chest_open", &"la_capsula": &"find_box"}
const LETTERS: StringName = &"cartas"

## Stands in for the AudioManager in the tests with no shell: what was asked for.
class Ear extends Node:
	var bank: SoundBank = BANK
	var shots: Array[StringName] = []
	# How loud each of them was, over the bank's level.
	var dbs: Array[float] = []
	var loops: Dictionary[StringName, float] = {}

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append(id)
		dbs.append(db)

	func play_sfx_at(id: StringName, db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		play_sfx(id, db)

	func set_loop_level(id: StringName, level: float) -> void:
		loops[id] = level

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0


var settings_path: String = UserTmp.path("test_con_el_corazon_en_la_boca_isla_solo.cfg")
var now_s: float = 0.0
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var ear: Ear
# Every listener of the HUD, its meters and the menus' listener, stepped by hand.
var ears: Array[Node] = []
# Each sound there was: [when, id, db, pan].
var heard: Array[Array] = []
var weather: StringName = &"calm"
var warned: StringName = &""
var _clock: Callable


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	now_s = 0.0
	weather = &"calm"
	warned = &""
	_clock = AudioManager.clock
	AudioManager.clock = func() -> float: return now_s
	AudioManager.reset_guard()
	AudioManager.sfx_placed.connect(_on_placed)
	ear = Ear.new()
	add_child_autofree(ear)
	heard.clear()
	ears.clear()


func after_each() -> void:
	get_tree().paused = false
	AudioManager.sfx_placed.disconnect(_on_placed)
	AudioManager.clock = _clock
	AudioManager.reset_guard()
	AudioManager.stop_loops()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _on_placed(id: StringName, db: float, pan: float, _pitch: float) -> void:
	heard.append([now_s, id, db, pan])


# A run alone from the shell, whose listeners the test steps.
func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	_hold_still()


func _hold_still() -> void:
	session = shell.session
	body = session.body(HOST)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	for node: Node in session.entities.get_children():
		if node is Creature:
			node.free()
	var fade := ScreenFade.over(shell.hud)
	fade.set_process(false)
	fade.advance(fade.tuning.safety_s)
	ears.clear()
	for listener: String in ["HandSounds", "CreatureSounds", "CornerSounds", "AlarmSounds", "WorldSounds", "CompanySounds", "RunSounds"]:
		var node: Node = shell.hud.get_node(listener)
		node.set_process(false)
		ears.append(node)
	shell.menu_sounds.clock = func() -> float: return now_s
	for node: Node in [shell.hud.meters, shell.menu_sounds]:
		node.set_process(false)
		ears.append(node)
	var run_sounds := shell.hud.get_node(^"RunSounds") as RunSounds
	run_sounds.weather_source = func() -> StringName: return weather
	run_sounds.pending_source = func() -> StringName: return warned
	_run(3.0)
	_heard()


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		now_s += STEP_S
		for listener: Node in ears:
			if listener is MenuSounds:
				(listener as MenuSounds).step()
			else:
				listener.call(&"step", STEP_S)


# What was heard since the last look.
func _heard() -> Array[StringName]:
	var list: Array[StringName] = []
	for sound: Array in heard:
		list.append(sound[1])
	heard.clear()
	return list


# --- the three places -----------------------------------------------------------------------------

func _site(piece: SetPieceData) -> SetPieceSite:
	var site := SetPieceSite.new()
	site.setup(piece, body.cell(), null)
	session.add_child(site)
	site.set_physics_process(false)
	site.global_position = body.global_position + Vector2(2.0 * TILE, 0.0)
	return site


func test_solo_each_of_the_three_new_places_answers_each_choice_once() -> void:
	await _start()
	var asked: int = 0
	# So long that the storyteller's card, which tells what came of it, has had its time to be heard as well.
	var told_s: float = MENUS.card_wait_s + 0.3
	for id: StringName in PLACES:
		var piece := GameState.content.get_entry(&"set_pieces", id) as SetPieceData
		for choice: ChoiceData in piece.choices:
			var site: SetPieceSite = _site(piece)
			body.meters.morale = 50.0
			_run(MENUS.card_news_s + 0.2)
			_heard()
			assert_true(site.decide(HOST, choice.id), "%s/%s" % [id, choice.id])
			var note := shell.hud.find_children("*", "NoteLabel", true, false).front() as NoteLabel
			assert_eq(note.shown_text(), choice.outcome_es, "the card is up")
			_run(told_s)
			if choice.outcome_sound_id.is_empty():
				# Taken in, nothing else: the letters lift Ánimo, and the HUD says that.
				assert_true(choice.id == LETTERS or not PLACES.has(id))
				assert_eq(_heard(), NONE, "%s/%s" % [id, choice.id])
			else:
				asked += 1
				assert_eq(heard.size(), 1, "%s/%s: %s" % [id, choice.id, heard])
				if not heard.is_empty():
					assert_eq(heard[0][1], PLACES[id])
					assert_gt(float(heard[0][3]), 0.0, "from its side")
				_heard()
			site.free()
	assert_eq(asked, 8, "all but the letters")


func test_no_choice_of_any_place_is_heard_twice_over() -> void:
	var named: int = 0
	for id: StringName in GameState.content.list_ids(&"set_pieces"):
		for choice: ChoiceData in (GameState.content.get_entry(&"set_pieces", id) as SetPieceData).choices:
			var sound: SoundData = BANK.entry(choice.outcome_sound_id)
			if sound != null:
				named += 1
				# Either silences the card that comes up with it (MenuSounds).
				assert_true(MENUS.card_spoken_for.has(sound.id) or not sound.caption_es.is_empty(), "%s/%s: %s, and the card's own" % [id, choice.id, sound.id])
	assert_gt(named, 8)


func test_solo_the_letters_are_heard_as_the_lift_they_are() -> void:
	await _start()
	var cued: Array[StringName] = []
	shell.hud.meters.hurt_cued.connect(func(id: StringName) -> void: cued.append(id))
	body.meters.morale = 52.0
	shell.hud.meters.step(STEP_S)
	cued.clear()
	var site: SetPieceSite = _site(GameState.content.get_entry(&"set_pieces", &"la_capsula") as SetPieceData)
	assert_true(site.decide(HOST, LETTERS))
	assert_gt(body.meters.morale, 60.0)
	shell.hud.meters.step(STEP_S)
	_run(MENUS.card_wait_s + 0.3)
	assert_eq(cued, [&"morale_up"] as Array[StringName], "one sound for them")
	assert_eq(_heard(), NONE, "and the card that comes up with it is not another")


# --- what carries one off the island --------------------------------------------------------------

# The carrier of `route_id`, two tiles to the right, known for as long as it takes to be no news.
func _carrier(route_id: StringName, known: bool = true) -> RouteSighting:
	var sighting := RouteSighting.new()
	sighting.route = GameState.content.get_entry(&"routes", route_id) as RouteData
	sighting.climate = session.climate
	session.add_child(sighting)
	sighting.global_position = body.global_position + Vector2(2.0 * TILE, 0.0)
	_run(STEP_S * 2.0)
	if known:
		_run(BEASTS.care_settle_s + 0.2)
	_heard()
	return sighting


func test_solo_a_rope_that_holds_a_boat_mended_and_a_net_cut_are_three_sounds() -> void:
	await _start()
	var says: Dictionary[StringName, StringName] = {
		&"turtle": &"net_cut",
		&"bote_familia": &"rope_tight",
		&"esquife": &"care_done",
		&"bote_remos": &"care_done",
		&"wreck_repair": &"care_done",
		&"almendron": &"care_done",
	}
	for id: StringName in GameState.content.list_ids(&"routes"):
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		if route.free_hold_s > 0.0:
			assert_true(says.has(id), "%s has its sound" % id)
	for id: StringName in says:
		var carrier: RouteSighting = _carrier(id)
		carrier.set_care(true, 0, false)
		_run(1.0)
		assert_eq(heard.size(), 1, "%s: %s" % [id, heard])
		if not heard.is_empty():
			assert_eq(heard[0][1], says[id], String(id))
			assert_gt(float(heard[0][3]), 0.0, "from its side")
		_heard()
		# She sails with whoever rode in it, or the storm goes by: nothing more.
		carrier.set_care(true, 0, true)
		_run(1.0)
		assert_does_not_have(_heard(), &"washed_off", "%s leaves with its riders" % id)
		carrier.free()


func test_solo_a_boat_the_hurricane_takes_is_heard_and_an_animal_that_leaves_is_not() -> void:
	await _start()
	var boat: RouteSighting = _carrier(BOAT)
	var gone_s: float = now_s
	boat.set_care(false, 0, true)
	_run(1.0)
	assert_eq(heard.size(), 1, "%s" % [heard])
	if not heard.is_empty():
		assert_eq(heard[0][1], &"washed_off")
		assert_between(float(heard[0][0]) - gone_s, BEASTS.carrier_lost_after_s, BEASTS.carrier_lost_after_s + STEP_S * 3.0, "a moment later")
		assert_gt(float(heard[0][3]), 0.0, "from the shore it was on")
	_heard()
	_run(3.0)
	assert_does_not_have(_heard(), &"washed_off", "once")
	boat.free()
	for id: StringName in [&"turtle", &"esquife", &"chalupa"]:
		var other: RouteSighting = _carrier(id)
		other.set_care(false, 0, true)
		_run(1.0)
		assert_does_not_have(_heard(), &"washed_off", "%s went by itself" % id)
		other.free()


func test_solo_the_boat_and_the_rain_catcher_that_go_at_once_are_both_heard() -> void:
	assert_gt(BEASTS.carrier_lost_after_s, BANK.entry(BEASTS.washed_off_id).min_interval_s, "the bank plays one id once in this")
	assert_lt(BEASTS.carrier_lost_after_s, MENUS.card_wait_s, "and the card that tells of the boat waits for it so long")
	await _start()
	var boat: RouteSighting = _carrier(BOAT)
	session.sky.weather.current = GameState.content.get_entry(&"weather", &"huracan") as WeatherData
	session.show_kill(body.global_position + Vector2(-2.0 * TILE, 0.0))
	boat.set_care(false, 0, true)
	# The puff is drawn, and heard, as this frame ends.
	await wait_process_frames(1)
	_run(1.0)
	var crashes: Array[Array] = heard.filter(func(sound: Array) -> bool: return sound[1] == &"washed_off")
	assert_eq(crashes.size(), 2, "%s" % [heard])
	if crashes.size() == 2:
		assert_lt(float(crashes[0][3]), 0.0, "the catcher on one side")
		assert_gt(float(crashes[1][3]), 0.0, "and the boat on the other")


func test_solo_what_was_so_already_is_silent() -> void:
	await _start()
	# A run gone on with, or a joiner: the boat is there at once, and what became of it is told a moment later.
	for care: Array in [[false, true], [true, false], [true, true]]:
		var late: RouteSighting = _carrier(BOAT, false)
		late.set_care(care[0], 0, care[1])
		_run(3.0)
		assert_eq(_heard(), NONE, "%s" % [care])
		late.free()
	var gone := RouteSighting.new()
	gone.route = GameState.content.get_entry(&"routes", BOAT) as RouteData
	gone.climate = session.climate
	gone.gone = true
	session.add_child(gone)
	gone.global_position = body.global_position
	_run(3.0)
	assert_eq(_heard(), NONE, "found gone")


func test_solo_on_the_storm_key_the_knot_holds_or_the_boat_is_lost_out_loud() -> void:
	for tied: bool in [true, false]:
		Journey.use(CICLON.storm_journey())
		ChainVariants.pin(CHAIN, &"")
		await _start()
		assert_eq(shell.travel.next_id(), CHAIN)
		shell.travel.travel(shell.travel.next_id())
		await wait_until(func() -> bool: return CICLON.on_the_key(shell), LAND_S)
		assert_true(CICLON.on_the_key(shell))
		WeatherManager.stop()
		_hold_still()
		var routes := session.get_node(^"Routes") as IslandRoutes
		var boat := routes.sightings.get(BOAT) as RouteSighting
		assert_not_null(boat)
		if boat == null:
			return
		body.global_position = boat.global_position
		# They have seen it, so it is no way off that is found as the weather turns.
		routes.discover_check()
		CICLON._turn(shell, 30.0)
		_run(0.5)
		_heard()
		if tied:
			assert_true(routes.tie_against_storm(BOAT))
			_run(0.5)
			assert_eq(_heard().filter(func(id: StringName) -> bool: return id == &"rope_tight" or id == &"net_cut"), [&"rope_tight"] as Array[StringName], "the knot holds")
		# A second before it comes in, with all that the warning says over.
		CICLON._turn(shell, WARNING_S - 31.0)
		assert_false(boat.gone)
		_run(3.0)
		_heard()
		CICLON._turn(shell, 2.0)
		assert_eq(boat.gone, not tied)
		_run(1.0)
		var last: Array[StringName] = _heard()
		assert_eq(last.count(&"washed_off"), 0 if tied else 1, "tied: %s, %s" % [tied, last])
		if not tied:
			assert_does_not_have(last, &"card_in", "the card says it too, and has no sound of its own then")
		shell.free()
		await wait_process_frames(1)
		Journey.use(null)
		ChainVariants.unpin_all()


# --- under a roof ---------------------------------------------------------------------------------

func test_solo_a_door_puts_the_rain_and_the_wind_further_away() -> void:
	await _start()
	var grid := body.terrain as GridTerrain
	var here: Vector2i = body.cell()
	grid.indoors.erase(here)
	assert_false(body.terrain.is_indoors(here))
	weather = &"squall"
	_run(STEP_S)
	assert_eq(AudioManager.loop_target(&"rain"), BANK.rain_level)
	assert_eq(AudioManager.loop_target(&"wind"), BANK.wind_squall)
	grid.indoors[here] = true
	_run(STEP_S)
	assert_almost_eq(AudioManager.loop_target(&"rain"), BANK.rain_level * BANK.rain_indoors, 0.0001)
	assert_almost_eq(AudioManager.loop_target(&"wind"), BANK.wind_squall * BANK.wind_indoors, 0.0001)
	assert_gt(AudioManager.loop_target(&"rain"), 0.0, "further away and not gone")
	# In and out of the door in a second: what is heard has not had the time to jump.
	AudioManager.step_loops(20.0)
	var inside: float = AudioManager.loop_level(&"rain")
	grid.indoors.erase(here)
	_run(STEP_S)
	AudioManager.step_loops(0.25)
	assert_between(AudioManager.loop_level(&"rain") - inside, 0.0, 0.2, "it comes back slowly")
	AudioManager.step_loops(20.0)
	assert_almost_eq(AudioManager.loop_level(&"rain"), BANK.rain_level, 0.001, "and whole")


func test_solo_a_roof_takes_nothing_from_the_thunder() -> void:
	await _start()
	var grid := body.terrain as GridTerrain
	var here: Vector2i = body.cell()
	(shell.hud.get_node(^"RunSounds") as RunSounds).audio = ear
	var told: Array[Array] = []
	for indoors: bool in [false, true]:
		weather = &"calm"
		warned = &""
		grid.indoors.erase(here)
		if indoors:
			grid.indoors[here] = true
		_run(STEP_S)
		ear.shots.clear()
		ear.dbs.clear()
		# It is warned of, it breaks, and it blows for as long as the longest pause between two.
		warned = &"squall"
		_run(STEP_S)
		warned = &""
		weather = &"squall"
		_run(STEP_S)
		assert_almost_eq(ear.loops[&"rain"], BANK.rain_level * (BANK.rain_indoors if indoors else 1.0), 0.0001)
		_run(BANK.thunder_gap_max_s + 1.0)
		var claps: Array[float] = []
		for i: int in ear.shots.size():
			if ear.shots[i] == &"thunder":
				claps.append(ear.dbs[i])
		assert_gte(claps.size(), 3, "indoors: %s" % indoors)
		told.append(claps.slice(0, 3))
	assert_eq(told[0], [BANK.thunder_far_db, 0.0, 0.0])
	assert_eq(told[1], told[0], "as loud under the roof")


func test_solo_a_pit_is_no_roof_and_a_canopy_is() -> void:
	await _start()
	var grid := body.terrain as GridTerrain
	var here: Vector2i = body.cell()
	grid.indoors.erase(here)
	weather = &"squall"
	grid.structure_shade[here] = 1
	_run(STEP_S)
	assert_true(grid.is_sheltered(here), "it keeps the hurricane off")
	assert_eq(AudioManager.loop_target(&"rain"), BANK.rain_level, "and it is open to the sky")
	grid.structure_shade.erase(here)
	grid.shaded[here] = true
	_run(STEP_S)
	assert_almost_eq(AudioManager.loop_target(&"rain"), BANK.rain_level * BANK.rain_indoors, 0.0001)


# --- at sea ---------------------------------------------------------------------------------------

func _sail(riders: int = 1) -> Crossing:
	var crossing: Crossing = CrossingRig.make(self, &"raft", riders, 100.0, 90.0)
	session = CoopSession.of(crossing)
	body = session.body(HOST)
	CrossingRig.run(crossing, 0.2)
	return crossing


func test_solo_on_a_crossing_the_weather_has_no_roof() -> void:
	_sail()
	var grid := GridTerrain.new()
	grid.default_terrain = T.BEACH
	body.terrain = grid
	var sounds := RunSounds.new()
	sounds.audio = ear
	sounds.weather_source = func() -> StringName: return &"squall"
	add_child_autofree(sounds)
	sounds.set_process(false)
	sounds.bind(session, HOST)
	assert_not_null(sounds.riding())
	sounds.step(STEP_S)
	var open: Dictionary[StringName, float] = ear.loops.duplicate()
	assert_gt(open[&"rain"], 0.0)
	grid.indoors[body.cell()] = true
	sounds.step(STEP_S)
	assert_eq(ear.loops, open, "a cell of the island below is nobody's roof at sea")


func test_solo_the_rest_key_at_sea_says_no_out_loud() -> void:
	_sail()
	var rest := RestKeeper.new()
	rest.name = RestKeeper.NODE_NAME
	session.add_child(rest)
	rest.setup(session)
	var routes := IslandRoutes.new()
	routes.name = &"Routes"
	routes.departed[HOST] = &"raft"
	session.add_child(routes)
	var prompt := PROMPT_SCENE.instantiate() as InteractPrompt
	add_child_autofree(prompt)
	prompt.set_process(false)
	prompt.bind(body, session)
	var hands := HandSounds.new()
	hands.out.audio = ear
	add_child_autofree(hands)
	hands.set_process(false)
	hands.bind(session, HOST, prompt)
	for i: int in roundi((HANDS.settle_s + 0.5) / STEP_S):
		hands.step(STEP_S)
	ear.shots.clear()
	assert_eq(rest.rest_for(HOST), N.AT_SEA)
	rest._tell(HOST, N.AT_SEA)
	assert_eq(ear.shots, [&"refuse"] as Array[StringName], "the no, once")


# --- with friends ---------------------------------------------------------------------------------

func test_the_dead_hear_the_rain_of_the_friend_they_watch_and_a_friends_boat() -> void:
	var ground := GridTerrain.new()
	ground.default_terrain = T.BEACH
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	add_child_autofree(session)
	session.start()
	session._add_player(TITA)
	session.roster[TITA] = "Tita"
	for peer: int in session.peer_ids():
		var each: PlayerBody = session.body(peer)
		each.player_input.enabled = false
		each.set_physics_process(false)
		each.position = Vector2(TILE * (60.5 if peer == TITA else 2.5), TILE * 2.5)
	body = session.body(HOST)
	var view := SpectateView.new()
	view.bind(session, HOST, false)
	view.set_own(body)
	view.update()
	var sounds := RunSounds.new()
	sounds.audio = ear
	sounds.weather_source = func() -> StringName: return &"squall"
	var beasts := CreatureSounds.new()
	beasts.audio = ear
	for node: Node in [sounds, beasts]:
		add_child_autofree(node)
		node.set_process(false)
		node.call(&"bind", session, HOST)
	ground.indoors[session.body(TITA).cell()] = true
	sounds.step(STEP_S)
	assert_eq(ear.loops[&"rain"], BANK.rain_level, "alive, out in it: her roof is hers")
	var boat := RouteSighting.new()
	boat.route = GameState.content.get_entry(&"routes", BOAT) as RouteData
	boat.climate = ClimateState.new()
	session.add_child(boat)
	boat.global_position = session.body(TITA).global_position
	for i: int in roundi((BEASTS.care_settle_s + 1.0) / STEP_S):
		beasts.step(STEP_S)
	ear.shots.clear()
	boat.set_care(true, 0, false)
	beasts.step(STEP_S)
	assert_eq(ear.shots, NONE, "she ties it too far away")
	body.meters.dead = true
	view.update()
	sounds.step(STEP_S)
	assert_almost_eq(ear.loops[&"rain"], BANK.rain_level * BANK.rain_indoors, 0.0001, "dead, under her roof with her")
	boat.set_care(false, 0, false)
	beasts.step(STEP_S)
	boat.set_care(true, 0, false)
	beasts.step(STEP_S)
	assert_eq(ear.shots, [&"rope_tight"] as Array[StringName], "and beside her as she ties it")


# --- nothing changed ------------------------------------------------------------------------------

func test_solo_listening_changes_nothing() -> void:
	await _start()
	var ends: Array[Array] = []
	for listened: bool in [false, true]:
		seed(5)
		var boat: RouteSighting = _carrier(BOAT)
		boat.set_care(true, 0, false)
		var site: SetPieceSite = _site(GameState.content.get_entry(&"set_pieces", &"la_maleta") as SetPieceData)
		site.decide(HOST, &"suero")
		if listened:
			_run(2.0)
		ends.append([boat.freed, boat.gone, boat.fed, site.is_open(), body.meters.health, body.global_position, randi()])
		boat.free()
		site.free()
	assert_eq(ends[0], ends[1])
