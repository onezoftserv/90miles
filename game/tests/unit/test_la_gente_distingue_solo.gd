extends GutTest
## la-gente-distingue with exactly 1 player, offline (no hosting, no port, no second peer), through the shell:
## alone, everything reads and sounds as it did. A companion never introduces itself to whoever took it along, an
## errand paid says nothing more than the thanks, the padlock says what it did, and the camp says what you did, to you.
## And the words of the change, by hand: they fit where they are read, in both languages and both sizes of letter,
## and name whose errand it was as it is said. With a friend: test_la_gente_distingue_net.gd.

const MATES: Array[StringName] = [&"papo", &"dayana", &"el_chino", &"alfredo", &"marisol", &"tania", &"tomas", &"yusnavy", &"yunior", &"ramon"]
const GREETS: Dictionary[StringName, StringName] = {&"yoyo": &"greet", &"eusebio": InformerKeeper.GREET_PAID, &"garrido": InspectorKeeper.GREET_BRIBED}
const NOTICES: Array[StringName] = [&"errand_paid_by", &"domino_opened_by", &"domino_forced_by", &"camp_robbed_by", &"motor_robbed_by"]
const CHINO: StringName = &"el_chino"
const RAMON: StringName = &"ramon"
const TRAP_FAVOUR: StringName = &"ramon_la_nasa"
const CAMP: StringName = &"otros_balseros"
const MOTOR: StringName = &"los_del_motor"
## As long as a player's name can be (GameSettings.MAX_NAME_LENGTH), and as wide as names get.
const LONG_NAME: String = "Maximiliano Cruz"

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_la_gente_distingue_solo")
	rig.before()


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	rig.after()


func _states(id: StringName, named: StringName) -> Array[DialogueStateData]:
	var found: Array[DialogueStateData] = []
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", StringName("%s_talk" % id)) as DialogueData).states:
		if state.state == named:
			found.append(state)
	return found


func _names_a_flag(state: DialogueStateData, flag: StringName) -> bool:
	return state.conditions.any(func(condition: ConditionData) -> bool: return condition.kind == ConditionData.Kind.FLAG_SET and condition.ref_id == flag)


func test_every_companion_can_say_who_it_is_in_one_short_line() -> void:
	for id: StringName in MATES:
		var found := _states(id, NpcTalk.PRESENTO)
		assert_eq(found.size(), 1, "%s introduces itself one way" % id)
		if found.is_empty():
			continue
		var state := found[0]
		assert_eq(state.lines.size(), 1, "%s: in one line" % id)
		assert_eq(state.conditions.size(), 1)
		assert_eq(state.conditions[0].kind, ConditionData.Kind.PLAYERS_AT_LEAST, "%s: only with a friend who brought it" % id)
		assert_eq(state.conditions[0].amount, 2.0)
		var data := GameState.content.get_entry(&"npcs", id) as NpcData
		var called: String = data.get_display_name("es").split(" ")[-1]
		assert_true(state.lines[0].text_es.contains(called), "%s says its name" % id)
		assert_true(state.lines[0].text_en.contains(called), "%s says its name in English" % id)
		for text: String in [state.lines[0].text_es, state.lines[0].text_en]:
			for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
				Letra.size = size
				assert_lte(CallWindows.rows(text).size(), CallWindows.MAX_ROWS, "over its head, %s: %s" % [Letra.LABELS[size], text])
				assert_lte(ScenePanel.wrap_count(text), NpcTalkPanel.MAX_LINES, "in the talk panel, %s: %s" % [Letra.LABELS[size], text])


func test_the_words_fit_where_they_are_read() -> void:
	for id: StringName in GREETS:
		for state: DialogueStateData in _states(id, GREETS[id]):
			for line: DialogueLineData in state.lines:
				for text: String in [line.text_es, line.text_en]:
					assert_lte(ScenePanel.wrap_count(text), NpcTalkPanel.MAX_LINES, text)
	var words := HudText.load_default()
	for locale: String in ["es", "en"]:
		for id: StringName in NOTICES:
			var line: String = words.line(id, locale)
			var text: String = line % ([LONG_NAME, "los del motor" if locale == "es" else "the motor people"] if line.count("%s") == 2 else [LONG_NAME])
			for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
				Letra.size = size
				assert_lte(Letra.wrap(text, HudNotice.TEXT_PX).size(), HudNotice.ROWS_MAX, "%s, %s: %s" % [locale, Letra.LABELS[size], text])
	assert_true(_states(&"yoyo", &"greet").any(func(state: DialogueStateData) -> bool: return _names_a_flag(state, &"lanchero_tow") and state.priority > 2), "Yoyo's tow comes before any other greeting")


func test_alone_a_companion_never_introduces_itself() -> void:
	var shell := rig.shell()
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	var talk := keeper.talk_of(CHINO)
	keeper.companions._join(CHINO, body.global_position + Vector2(16.0, 0.0))
	var chino := keeper.companions.body_of(CHINO)
	body.held_slot = -1
	for time: int in 3:
		body.global_position = chino.global_position + Vector2(8.0, 0.0)
		keeper.last_heard = []
		chino.interactable.use(body)
		assert_true(String(keeper.last_heard[0]).begins_with("el_chino_chat"), "the small talk, as ever: %s" % [keeper.last_heard])
		keeper.panel.close()
	var key: int = body.get_instance_id()
	assert_true(talk.introduction(key, body).is_empty(), "nobody else can have brought him")
	# And what is still to be said is kept with the run, as whoever has met him is.
	assert_true(talk._owed.has(key))
	var other := NpcTalk.create(talk.npc, GameState.content)
	RunSnapshot.fields_in(other, RunSnapshot.fields_out(talk, RunSnapshot.TALK), RunSnapshot.TALK)
	assert_true(other._owed.has(key), "a run gone on with keeps it")


func test_alone_an_errand_paid_says_only_thanks() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	PeopleRig.empty_hands(body)
	PeopleRig.talk(shell, RAMON)
	keeper.offers_heard[TRAP_FAVOUR] = true
	body.inventory.add(&"driftwood", 2)
	var heard := PeopleRig.talk(shell, RAMON)
	assert_true(keeper.talk_of(RAMON).is_done(TRAP_FAVOUR))
	assert_true(String(heard[0]).contains("la_nasa_done"), "%s" % [heard])
	assert_eq(keeper.last_notice, "", "you know what you did")


func test_whose_errand_it_was_is_said_as_people_say_it() -> void:
	var shell := rig.shell()
	var keeper := NpcKeeper.of(shell.session)
	shell.session.roster[2] = "Papo"
	var said: Dictionary[StringName, PackedStringArray] = {
		RAMON: ["Papo ya cumplió ese encargo: lo de Ramón.", "Papo already took care of that errand: the one for Ramón."],
		CAMP: ["Papo ya cumplió ese encargo: lo de los balseros.", "Papo already took care of that errand: the one for the balseros."],
		MOTOR: ["Papo ya cumplió ese encargo: lo de los del motor.", "Papo already took care of that errand: the one for the motor people."],
		&"turista": ["Papo ya cumplió ese encargo: lo del turista.", "Papo already took care of that errand: the one for the tourist."],
	}
	for id: StringName in said:
		var favour: QuestData = keeper.talk_of(id).quest
		keeper.offers_heard[favour.id] = true
		for at: int in 2:
			shell.session.locale = ["es", "en"][at]
			keeper.last_notice = ""
			keeper.set_quest(String(id), true, 2)
			assert_eq(keeper.last_notice, said[id][at])
			keeper.last_notice = ""
			keeper.set_quest(String(id), true)
			assert_eq(keeper.last_notice, "", "with nobody named, nothing is said")


func test_alone_the_padlock_and_the_camp_say_what_they_did() -> void:
	SetPieceSites.pin(&"balseros_camp", true)
	var shell := rig.shell()
	await rig.go_to(shell, 2)
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	assert_true(keeper.balseros.rob(CAMP, body))
	assert_eq(keeper.balseros.last_notice, "Les robaste a los otros balseros. A nadie le cae bien.")
	assert_eq(shell.hud.notice.shown_text(), keeper.balseros.last_notice)
	assert_eq(keeper.talk_of(CAMP).form_text(BalserosKeeper.ROBBED_NOTICE, "en"), "You robbed the other balseros. Nobody feels good about it.")
	assert_eq(keeper.talk_of(MOTOR).form_text(BalserosKeeper.ROBBED_NOTICE, "es"), "Les robaste las cámaras. Por fin se callaron los tres.")
	SetPieceSites.hold_off()
	await rig.go_to(shell, 4)
	var locks := keeper.locks
	body.global_position = locks.box().global_position
	locks.send_try(locks.code_of(4))
	assert_true(locks.box().opened)
	assert_eq(locks.last_notice, "El candado cedió sin un ruido.")
	locks.set_open(4, true, 1)
	assert_eq(locks.last_notice, "El candado saltó. Lo oyó medio cayo.")
