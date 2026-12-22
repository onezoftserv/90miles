extends GutTest
## no-me-repito: what comes up in nearly every run (rain, fog, heat, a capture, each kind of island, a meter
## at half) has more than one way to be said, the way not heard yet comes first, and nobody speaks of a
## freighter among the yachts. With exactly 1 player, offline.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const WRECK: StringName = &"wreck_freighter"
const YATES: StringName = &"yates"
const CHINO: StringName = &"el_chino"
const RUN_SEED: int = 7
const LAND_S: float = 30.0
const MATES: Array[StringName] = [&"papo", &"dayana", &"el_chino", &"alfredo", &"marisol", &"tania", &"tomas", &"yusnavy", &"yunior", &"ramon"]
## What nearly every run has, and what only a companion lives to see.
const COMMON: Array[StringName] = [&"turbonada", &"neblina", &"caloron", &"acta"]
const PLACES: Array[StringName] = [&"final", &"manglar", &"faro", &"piedra", &"naufragio"]
const METER_WAYS: int = 8
const TRADERS: Array[StringName] = [&"fefa", &"mirta", &"tito", &"ramon", &"otros_balseros"]
const ANSWERS: Dictionary[StringName, int] = {&"trade_ok": 3, &"trade_gift": 2, &"trade_short": 2, &"trade_no_value": 2, &"trade_sold_out": 2}

var settings_path: String = UserTmp.path("test_no_me_repito_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _states(person: StringName, named: StringName) -> Array[DialogueStateData]:
	var found: Array[DialogueStateData] = []
	var said := NpcTalk.create(GameState.content.get_entry(&"npcs", person) as NpcData, GameState.content).dialogue
	if said == null:
		return found
	for state: DialogueStateData in said.states:
		if state.state == named:
			found.append(state)
	return found


func _ways(person: StringName, topic: StringName) -> Array[DialogueLineData]:
	var found: Array[DialogueLineData] = []
	for state: DialogueStateData in _states(person, NpcTalk.NEWS):
		for line: DialogueLineData in state.lines:
			if line.slot == topic:
				found.append(line)
	return found


# The variant a line asks for: 1 the yachts, -1 anything but the yachts, 0 it does not say.
func _yachts(line: DialogueLineData) -> int:
	for condition: ConditionData in line.conditions:
		if condition.kind == ConditionData.Kind.CHAIN_VARIANT_IS and condition.ref_id == YATES:
			return -1 if condition.negate else 1
	return 0


func test_the_common_news_can_be_told_in_two_ways() -> void:
	for id: StringName in GameState.content.list_ids(&"npcs"):
		for topic: StringName in COMMON:
			var ways := _ways(id, topic)
			assert_ne(ways.size(), 1, "%s has one way to speak of %s" % [id, topic])
	for id: StringName in MATES:
		for topic: StringName in COMMON + PLACES:
			assert_gte(_ways(id, topic).size(), 2, "%s: %s" % [id, topic])
		var freighter: int = 0
		var yachts: int = 0
		for line: DialogueLineData in _ways(id, &"naufragio"):
			assert_ne(_yachts(line), 0, "%s says which wreck it speaks of" % line.id)
			freighter += 1 if _yachts(line) < 0 else 0
			yachts += 1 if _yachts(line) > 0 else 0
		assert_eq([freighter, yachts], [2, 1], String(id))


func test_a_lone_player_hears_the_other_way_in_the_next_run() -> void:
	var perfil := Perfil.new(settings_path)
	var told: Array[StringName] = []
	for run: int in 3:
		var body := PLAYER_SCENE.instantiate() as PlayerBody
		add_child_autofree(body)
		body.heard_before = YaDicho.places(YaDicho.row(perfil))
		body.climate.weather_id = &"neblina"
		var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", CHINO) as NpcData, GameState.content, RUN_SEED)
		var line := talk.fresh_news(body.get_instance_id(), body)
		assert_not_null(line, "the fog, run %d" % (run + 1))
		if line == null:
			return
		told.append(line.id)
		perfil.keep_heard(PackedStringArray([String(line.id)]))
	assert_eq(told, [&"el_chino_noticias_neblina", &"el_chino_noticias_neblina_b", &"el_chino_noticias_neblina"] as Array[StringName])


func test_among_the_yachts_nobody_speaks_of_the_freighter() -> void:
	Journey.use(_wreck_journey())
	ChainVariants.pin(WRECK, YATES)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	var ashore: Callable = func() -> bool:
		return shell.travel.history.current_id() == WRECK and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % WRECK)
	await wait_until(ashore, LAND_S)
	assert_true(ashore.call(), "the lone player lands among the yachts")
	if not ashore.call():
		return
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.climate.weather_id = &"calm"
	for id: StringName in MATES:
		var line := NpcKeeper.of(shell.session).talk_of(id).fresh_news(body.get_instance_id(), body)
		assert_not_null(line, String(id))
		if line != null:
			assert_eq(line.id, StringName("%s_noticias_yates" % id))


func test_every_meter_step_has_eight_lines() -> void:
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	for meter: DataEnums.Meter in MeterVoice.METERS:
		for threshold: int in [50, 25]:
			var key := MeterVoice.key(meter, threshold)
			assert_gte(lines.count(key), METER_WAYS, String(key))
			var texts: Dictionary[String, bool] = {}
			for nth: int in lines.count(key):
				texts[lines.line_for(key, 0, nth).text_es] = true
			assert_eq(texts.size(), lines.count(key), "%s: no line twice" % key)


func test_a_trader_does_not_answer_twice_with_the_same_words() -> void:
	for id: StringName in TRADERS:
		for answer: StringName in ANSWERS:
			var states := _states(id, answer)
			assert_eq(states.size(), 1, "%s: %s" % [id, answer])
			assert_gte(states[0].lines.size(), ANSWERS[answer], "%s: %s" % [id, answer])
			assert_eq(states[0].pick, DialogueStateData.Pick.CYCLE, "%s: %s take turns" % [id, answer])


# A journey of the sandbar and the shipwreck reef.
func _wreck_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", WRECK] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 70])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey
