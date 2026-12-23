extends GutTest
## la-leccion with exactly 1 player, offline (no hosting, no port, no second peer): the skill a lesson
## lifts (`Practica.teach`, the ADD_SKILL_LEVEL effect and its words, a peer's copy), her charts as
## data, her lesson lines and the player's, and on a journey whose second island is the lighthouse key
## (restored after each test; never a pinned seed): her lines by moment (not at a first meeting, once
## by day, under the norte's clouds, the ask, a wrong star and its hour, a later ask, the find and her
## charts, too soon, nothing after three, the letter's choice first), the picks the host refuses, and
## her charts at her feet when the pack is full. The whole lesson through the shell is in
## test_la_leccion_solo.gd, the host and client in test_la_leccion_net.gd.

const S := DataEnums.Skill
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const CARIDAD: StringName = &"caridad"
const ALFREDO: StringName = &"alfredo"
const CHAIN: StringName = &"lighthouse_caridad"
const CHARTS: StringName = &"cartas_de_caridad"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const NIGHT_10PM: float = 480.0
const MORNING_10AM: float = 120.0
const ASK: Array[StringName] = [&"caridad_leccion_ask_1", &"caridad_leccion_ask_2"]
const AGAIN: Array[StringName] = [&"caridad_leccion_again_1"]
const TONIGHT: Array[StringName] = [&"caridad_leccion_tonight_1"]
const WAIT: Array[StringName] = [&"caridad_leccion_wait_1"]
const CLOUDY: Array[StringName] = [&"caridad_leccion_cloudy_1"]
const FOUND_1: Array[StringName] = [&"caridad_leccion_found_1", &"caridad_leccion_found_1_charts"]
const WRONG_GUARD: Array[StringName] = [&"caridad_leccion_wrong_guard"]
const WRONG_BRIGHT: Array[StringName] = [&"caridad_leccion_wrong_bright"]
const WRONG: Array[StringName] = [&"caridad_leccion_wrong"]
const ASKED: StringName = &"caridad_la_carta_done_alfredo_3"
## Lesson ids: anything she says of the lesson starts so.
const LESSON_PREFIX: String = "caridad_leccion_"

var rig: PeopleRig = PeopleRig.new(self, "test_la_leccion")
var tuning: LeccionTuning = LeccionTuning.standard()
var practica_tuning: PracticaTuning = PracticaTuning.standard()


# el-faro-apagado: these cases need Caridad's lighthouse, so the lighthouse key is pinned to its
# standard variant for the whole file (a run seed's own draw may give the dark lighthouse, which has no Caridad).
func before_all() -> void:
	ChainVariants.pin(&"lighthouse_caridad", &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	rig.before()
	Journey.use(_faro_journey())


func after_each() -> void:
	# The next island may still be on its thread, which reads the journey (the shell, freed after
	# this, waits for it only then). Taken away now, the thread loads journey.tres itself and one
	# object leaks at exit.
	IslandSource.settle()
	Journey.use(null)
	rig.after()


# The sandbar, the lighthouse key, then a reef: a line, so one crossing reaches the lighthouse.
static func _faro_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


# A solo shell on the lighthouse key. Null when it did not land.
func _on_the_lighthouse() -> GameShell:
	var shell := rig.shell(RUN_SEED)
	shell.travel.travel(CHAIN)
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	await wait_process_frames(2)
	shell.session.body(1).player_input.enabled = false
	LibretaKeeper.of(shell.session).card.clear()
	return shell


# The clock at `seconds` since dawn on `day` (this day when 0), the climate written at once.
static func _at(seconds: float, day: int = 0) -> void:
	var sky := WeatherManager.sky
	sky.clock.set_time(seconds, day if day > 0 else sky.clock.day)
	sky.advance(0.0)


static func _lesson_lines(heard: Array[StringName]) -> Array[StringName]:
	var found: Array[StringName] = []
	for line_id: StringName in heard:
		if String(line_id).begins_with(LESSON_PREFIX):
			found.append(line_id)
	return found


# --- the skill ---------------------------------------------------------------------------------

func _body() -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	body.auto_advance = false
	add_child_autofree(body)
	return body


func test_teach_lifts_levels_at_once_up_to_the_cap() -> void:
	var body := _body()
	var practica := Practica.of(body)
	var reached: Array[int] = []
	practica.leveled.connect(func(skill: DataEnums.Skill, level: int) -> void: reached.append(level if skill == S.NAVIGATION else -1))
	assert_eq(practica.teach(S.NAVIGATION, 2, true), 2, "two levels at once")
	assert_eq(practica.level(S.NAVIGATION), 2)
	assert_true(practica.is_own(S.NAVIGATION), "made one of their own")
	assert_eq(practica.cap(S.NAVIGATION), practica_tuning.own_cap, "so it grows to the own cap")
	assert_eq(reached, [2] as Array[int], "one notice, for the level reached")
	assert_eq(practica.xp(S.NAVIGATION), practica_tuning.xp_for(2), "the XP of that level's start")
	# Not made their own, a lift stops at the other cap.
	assert_eq(practica.teach(S.FISHING, 2), 2)
	assert_eq(practica.teach(S.FISHING, 2), 1, "stops at the cap of three")
	assert_eq(practica.level(S.FISHING), practica_tuning.other_cap)
	assert_eq(practica.teach(S.FISHING, 1), 0, "nothing past it")
	assert_false(practica.is_own(S.FISHING))
	# Made their own past the cap: two more.
	assert_eq(practica.teach(S.FISHING, 2, true), 2)
	assert_eq(practica.level(S.FISHING), 5)
	assert_eq(practica.teach(S.FISHING, 2, true), 0, "nothing past the own cap")
	assert_eq(practica.teach(S.MEDICINE, 0, true), 0, "no levels, nothing")
	assert_false(practica.is_own(S.MEDICINE))
	assert_eq(practica.teach(S.NONE, 2, true), 0, "a skill that does not grow")


func test_teach_never_lowers_what_practice_gave() -> void:
	var body := _body()
	var practica := Practica.of(body)
	for crossing: int in 4:
		practica.practise(S.NAVIGATION, PracticaTuning.CROSSING, 300.0)
	var before: int = practica.xp(S.NAVIGATION)
	assert_eq(practica.level(S.NAVIGATION), practica_tuning.other_cap, "practice took it to the cap")
	assert_eq(practica.teach(S.NAVIGATION, 2, true), 2, "the lesson lifts it past")
	assert_gte(practica.xp(S.NAVIGATION), before)
	assert_eq(practica.level(S.NAVIGATION), 5)


func test_a_dead_player_is_not_taught() -> void:
	var body := _body()
	body.meters.dead = true
	assert_eq(Practica.of(body).teach(S.NAVIGATION, 2, true), 0)
	assert_eq(Practica.of(body).level(S.NAVIGATION), 0)


func test_a_peers_copy_hears_the_lift_as_news() -> void:
	var body := _body()
	var practica := Practica.of(body)
	practica.teach(S.NAVIGATION, 2, true)
	var other := _body()
	var copy := Practica.of(other)
	var heard: Array[int] = []
	copy.leveled.connect(func(_skill: DataEnums.Skill, level: int) -> void: heard.append(level))
	copy.take_state(practica.to_net(), false)
	assert_eq(copy.level(S.NAVIGATION), 2)
	assert_true(copy.is_own(S.NAVIGATION), "the own flag travels")
	assert_eq(heard, [2] as Array[int], "and the notice with it")
	assert_eq(copy.gained_line(S.NAVIGATION, 2, "es"), "Le vas cogiendo la vuelta: Navegación 2")


func test_her_reward_is_navegacion_two_made_their_own_and_says_so() -> void:
	assert_eq(tuning.rewards.size(), 1)
	var reward: EffectData = tuning.rewards[0]
	assert_eq(reward.kind, EffectData.Kind.ADD_SKILL_LEVEL)
	assert_eq(reward.skill, S.NAVIGATION)
	assert_eq(roundi(reward.amount), 2)
	assert_eq(reward.param, Practica.OWN_PARAM)
	assert_true(EffectApplier.INTERPRETED.has(EffectData.Kind.ADD_SKILL_LEVEL), "the host applies it")
	assert_true(EffectLine.HANDLED.has(EffectData.Kind.ADD_SKILL_LEVEL), "and the line knows it")
	var body := _body()
	var practica := Practica.of(body)
	practica.practise(S.NAVIGATION, PracticaTuning.CROSSING, 600.0)
	var level: int = practica.level(S.NAVIGATION)
	EffectApplier.apply(reward, body, body)
	assert_eq(practica.level(S.NAVIGATION), level + 2, "two levels over what practice gave")
	assert_true(practica.is_own(S.NAVIGATION))
	var action := ItemUseData.new()
	action.effects.append(reward)
	var words := HudText.load_default()
	assert_eq(EffectLine.text(action, body, null, words, "es"), "Navegación +2")
	assert_eq(EffectLine.text(action, body, null, words, "en"), "Navigation +2")


# --- data and words ----------------------------------------------------------------------------

func test_her_charts_chart_and_read_the_night_sky() -> void:
	var item := GameState.content.get_entry(&"items", CHARTS) as ItemData
	assert_not_null(item, "resources/items/cartas_de_caridad.tres")
	if item == null:
		return
	var plain := GameState.content.get_entry(&"items", &"charts") as ItemData
	assert_eq(item.capabilities, plain.capabilities, "they chart like the charts")
	assert_eq(item.category, ItemData.Category.TOOL)
	assert_eq(item.spawn_weight, 0.0, "never island loot")
	assert_eq(item.trade_value, -1, "no trade value")
	assert_false(item.kept_overboard, "lost overboard like paper")
	assert_not_null(item.sprite, "its own icon")
	assert_ne(item.sprite, plain.sprite)
	assert_eq(item.uses.size(), 1)
	var use: ItemUseData = item.uses[0]
	assert_eq(use.action, ItemUseData.UseAction.LOOK_UP)
	assert_true(ItemUser.looks_up(use))
	assert_false(use.spends_use, "spends nothing")
	assert_true(use.effects.is_empty(), "no effects of its own")
	var kinds: Array[ConditionData.Kind] = []
	for condition: ConditionData in use.conditions:
		kinds.append(condition.kind)
	assert_true(kinds.has(ConditionData.Kind.DAY_PHASE_IS) and kinds.has(ConditionData.Kind.WEATHER_IS_CLEAR), "at night, under a clear sky")
	assert_true(plain.uses.is_empty(), "the plain charts are unchanged")
	var words := HudText.load_default()
	assert_eq(words.use_verb(ItemUseData.UseAction.LOOK_UP, "es"), "Mirar el cielo")
	assert_eq(words.refusal(&"sky_day", "es"), "Las estrellas salen de noche.")
	assert_false(words.refusal(&"sky_cloudy", "en").is_empty())


func test_her_lesson_lines_are_in_her_talk_and_the_players_speak_cuban() -> void:
	var dialogue := GameState.content.get_entry(&"dialogue", &"caridad_talk") as DialogueData
	var talk := NpcTalk.new()
	talk.dialogue = dialogue
	for moment: StringName in [&"tonight", &"ask", &"again", &"wait", &"cloudy", &"found_1", &"found_1_shared", &"found_2", &"found_3", &"wrong_guard", &"wrong_bright", &"wrong"]:
		var lines: Array[StringName] = tuning.lines_for(moment)
		assert_false(lines.is_empty(), "her lines for %s" % moment)
		for line_id: StringName in lines:
			var line := talk.line(line_id)
			assert_not_null(line, "%s is in her talk" % line_id)
			if line != null:
				assert_eq(line.speaker_id, CARIDAD, "%s is hers" % line_id)
	assert_eq(tuning.lines_for(&"ask").size(), 2, "her first ask tells how in two lines")
	assert_eq(tuning.lines_for(&"again").size(), 1, "a later ask is one")
	assert_true(talk.line(&"caridad_leccion_wrong_bright").text_es.contains("¡Mira que tú eres {bruto|bruta}!"))
	var digits := RegEx.create_from_string("[0-9]")
	for moment: StringName in [&"found_1", &"found_2", &"found_3", &"found_known", &"wrong", &"wait", &"cloudy"]:
		for locale: String in ["es", "en"]:
			var said: String = tuning.player_line(moment, locale)
			assert_false(said.is_empty(), "the player's %s line in %s" % [moment, locale])
			assert_null(digits.search(said), "no digits: %s" % said)
			assert_lte(said.length(), 80, "short enough for a bubble: %s" % said)
		var spoken: String = " %s " % tuning.player_line(moment, "es").to_lower()
		for word: String in PeopleRig.TEXTBOOK:
			assert_false(spoken.contains(word), "the player speaks Cuban (%s): '%s'" % [moment, word.strip_edges()])
	assert_ne(tuning.player_line(&"wrong", "en"), tuning.player_line(&"wrong", "es"), "an English line of its own")


# --- her lesson in a run -------------------------------------------------------------------------

func test_her_lines_follow_the_hour_the_sky_and_the_count() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell, "the lone player lands on the lighthouse key")
	if shell == null:
		return
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	var leccion := keeper.leccion
	assert_not_null(leccion, "the lesson's role is a keeper role")
	assert_lt(keeper.roles.find(leccion), keeper.roles.find(keeper.choices), "worded before the choices read the last line")
	if keeper.body_of(CARIDAD) == null:
		fail_test("Caridad stands at her house")
		return
	# A first meeting at night: her greeting and the kerosene, no lesson.
	_at(NIGHT_10PM)
	var first: Array[StringName] = PeopleRig.talk(shell, CARIDAD)
	assert_false(first.is_empty())
	assert_eq(_lesson_lines(first), [] as Array[StringName], "not at the first meeting")
	assert_true(leccion.offered.is_empty(), "no sky")
	# By day: she says she will test them tonight, once.
	_at(MORNING_10AM)
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), TONIGHT, "come back tonight")
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), [] as Array[StringName], "said once")
	assert_true(leccion.offered.is_empty())
	# At night under the norte's grey sky: no lesson under this sky.
	_at(NIGHT_10PM)
	WeatherManager.sky.norte = NorteTuning.standard().cloud_from_level
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), CLOUDY)
	assert_true(leccion.offered.is_empty(), "no sky under clouds")
	WeatherManager.sky.norte = 0
	# Clear: her first ask, with the guide.
	var asked: Array[StringName] = PeopleRig.talk(shell, CARIDAD)
	assert_eq(_lesson_lines(asked), ASK, "her ask ends the talk")
	assert_eq(asked.slice(-2), ASK)
	assert_false(leccion.offered.is_empty(), "the sky is offered to the talker's peer")
	assert_eq(int(leccion.offered.get("mode", -1)), LeccionTuning.SkyMode.GUIDED, "with the shapes and the guide")
	# A guardian: her answer, nothing counted, an hour's hold.
	keeper.last_heard = []
	assert_true(leccion.decide(1, &"kochab"))
	assert_eq(keeper.last_heard, WRONG_GUARD)
	keeper.panel.close()
	assert_eq(leccion.finds_of(body), 0)
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), WAIT, "let the sky turn")
	# An hour later: a later ask, shapes only.
	_at(NIGHT_10PM + DayClock.HOUR_S)
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), AGAIN)
	assert_eq(int(leccion.offered.get("mode", -1)), LeccionTuning.SkyMode.TEACHER)
	keeper.last_heard = []
	assert_true(leccion.decide(1, &"vega"))
	assert_eq(keeper.last_heard, WRONG_BRIGHT, "one of the brightest")
	keeper.panel.close()
	_at(NIGHT_10PM + 2.0 * DayClock.HOUR_S)
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), AGAIN)
	keeper.last_heard = []
	assert_true(leccion.decide(1, &"megrez"))
	assert_eq(keeper.last_heard, WRONG, "any other star")
	keeper.panel.close()
	# Polaris: the first find, and her charts.
	_at(NIGHT_10PM + 3.0 * DayClock.HOUR_S)
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), AGAIN)
	keeper.last_heard = []
	assert_true(leccion.decide(1, tuning.pole_star))
	assert_eq(keeper.last_heard, FOUND_1, "that is the one, and her charts")
	keeper.panel.close()
	assert_eq(leccion.finds_of(body), 1)
	assert_eq(body.inventory.count_id(CHARTS), 1, "her charts in the pack")
	assert_true(leccion.charts_given())
	# Too soon for the next.
	_at(NIGHT_10PM + 4.0 * DayClock.HOUR_S)
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), WAIT, "two hours between finds")
	_at(NIGHT_10PM + 5.0 * DayClock.HOUR_S)
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), AGAIN, "and after them she asks")
	# After three, none of it.
	leccion.progress_of(body)["finds"] = tuning.finds
	leccion.progress_of(body)["sky"] = {}
	_at(NIGHT_10PM + 7.0 * DayClock.HOUR_S)
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), [] as Array[StringName], "nothing after three at night")
	_at(MORNING_10AM, WeatherManager.sky.clock.day + 1)
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), [] as Array[StringName], "nor by day")


func test_the_host_refuses_picks_out_of_reach_spent_unknown_or_stale() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	var leccion := keeper.leccion
	var standing := keeper.body_of(CARIDAD)
	if standing == null:
		fail_test("Caridad stands at her house")
		return
	_at(NIGHT_10PM)
	assert_false(leccion.decide(1, tuning.pole_star), "no sky, no pick")
	PeopleRig.talk(shell, CARIDAD)
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), ASK)
	assert_false(leccion.decide(1, &"sirius"), "a star no sky holds")
	assert_false(leccion.decide(1, LeccionTuning.faint_id(tuning.faint_count + 3)), "nor a faint one past the field")
	assert_false(leccion.decide(7, tuning.pole_star), "nor a peer with no player")
	body.global_position = standing.global_position + Vector2(5.0 * IslandLayout.TILE, 0.0)
	assert_false(leccion.decide(1, tuning.pole_star), "out of her reach")
	assert_eq(leccion.finds_of(body), 0)
	# The night after: that sky is gone.
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	var day: int = WeatherManager.sky.clock.day
	_at(DayClock.NIGHT_START_S + 10.0, day + 1)
	assert_false(leccion.decide(1, tuning.pole_star), "a sky of the night before")
	_at(MORNING_10AM, day + 1)
	assert_false(leccion.decide(1, tuning.pole_star), "nor by day")
	# A fresh ask; one pick only.
	_at(NIGHT_10PM, day + 1)
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), ASK, "her first ask again: no pick was taken from the last")
	assert_true(leccion.decide(1, tuning.pole_star))
	keeper.panel.close()
	assert_false(leccion.decide(1, tuning.pole_star), "the sky is spent")
	assert_eq(leccion.finds_of(body), 1)
	# The letter's question comes first: with Alfredo along, a talk ending on it gets no lesson line.
	if keeper.body_of(ALFREDO) == null:
		return
	PeopleRig.talk(shell, ALFREDO)
	assert_true(PeopleRig.say_yes(body, keeper.body_of(ALFREDO)), "he asks, and the lone player says yes")
	await wait_process_frames(3)
	assert_true(CompanionKeeper.of(shell.session).has_joined(ALFREDO), "the doctor joins")
	_at(NIGHT_10PM + 3.0 * DayClock.HOUR_S, day + 1)
	var talk := keeper.talk_of(CARIDAD)
	var question: Array[StringName] = [ASKED]
	leccion.talk(CARIDAD, body, talk)
	assert_eq(leccion.reword(CARIDAD, question, body, talk), question, "the choice keeps the last line")
	var chat: Array[StringName] = [&"caridad_chat_1"]
	leccion.talk(CARIDAD, body, talk)
	assert_eq(leccion.reword(CARIDAD, chat, body, talk), chat + AGAIN, "any other talk ends with her ask")


func test_a_favours_talk_is_the_favours_and_she_asks_at_the_next() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	if keeper.body_of(CARIDAD) == null:
		fail_test("Caridad stands at her house")
		return
	_at(NIGHT_10PM)
	PeopleRig.talk(shell, CARIDAD)
	body.inventory.add(&"bidon", 2)
	var paid: Array[StringName] = PeopleRig.talk(shell, CARIDAD)
	assert_true(shell.session.run_record.has_flag(&"caridad_lamp"), "the drums light the lamp")
	assert_eq(_lesson_lines(paid), [] as Array[StringName], "the thanks and the letter's ask take that talk")
	assert_eq(String(paid[-1]), "caridad_la_carta_offer_3", "it ends on the letter's ask")
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), [] as Array[StringName], "handing the letter over is a favour's talk too")
	assert_eq(body.inventory.count_id(&"carta_de_caridad"), 1)
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), ASK, "the next talk is the lesson's")


func test_her_charts_lie_at_her_feet_when_the_pack_is_full() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	var standing := keeper.body_of(CARIDAD)
	if standing == null:
		fail_test("Caridad stands at her house")
		return
	_at(NIGHT_10PM)
	PeopleRig.talk(shell, CARIDAD)
	for fill: int in 64:
		if body.inventory.add(&"charts", 1) == 0:
			break
	assert_eq(body.inventory.add(CHARTS, 1), 0, "the pack is full")
	assert_eq(_lesson_lines(PeopleRig.talk(shell, CARIDAD)), ASK)
	assert_true(keeper.leccion.decide(1, tuning.pole_star))
	keeper.panel.close()
	await wait_process_frames(2)
	assert_eq(body.inventory.count_id(CHARTS), 0)
	var lying: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == CHARTS:
			lying.append(item)
	assert_eq(lying.size(), 1, "her charts lie on the ground")
	if not lying.is_empty():
		assert_lt(lying[0].global_position.distance_to(standing.global_position), 2.0 * IslandLayout.TILE, "at her feet")
