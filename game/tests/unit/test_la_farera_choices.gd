extends GutTest
## la-farera's generic pieces (npcs-dialogue "Choices in a talk", "Another voice in a talk", condition
## NPC_IN_PARTY), with exactly 1 player, offline (no hosting, no port, no second peer), through the
## real shell on a journey whose second island is the lighthouse key (restored after each test; never
## a pinned seed). The host takes a choice only from the line its player last heard from that NPC,
## standing within reach, for a choice of that line whose conditions hold for them, once; a new talk
## spends the old offer. A trading NPC keeps its trade panel. A line another NPC speaks shows under that
## NPC's name and face. NPC_IN_PARTY holds while that companion travels with the party alive.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CARIDAD: StringName = &"caridad"
const ALFREDO: StringName = &"alfredo"
const CHAIN: StringName = &"lighthouse_caridad"
const DRUM: StringName = &"bidon"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const ASKED: StringName = &"caridad_la_carta_done_alfredo_3"
const ASKED_AGAIN: StringName = &"caridad_la_carta_after_alfredo_1"
const CARTA_ALFREDO: Array[StringName] = [&"caridad_la_carta_done_alfredo_1", &"caridad_la_carta_done_alfredo_2", ASKED]
const KEPT: Array[StringName] = [&"caridad_la_carta_kept_1", &"caridad_la_carta_kept_2"]
const TOLD_FLAG: StringName = &"caridad_verdad"
const KEPT_FLAG: StringName = &"caridad_callado"

var rig: PeopleRig = PeopleRig.new(self, "test_la_farera_choices")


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
	TraderData._cache.erase(CARIDAD)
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


# A solo shell on the lighthouse key with Alfredo joined and the lamp lit, so Caridad's next talk is
# the letter's. Null when it did not land or he was not there.
func _letter_next() -> GameShell:
	var shell := rig.shell(RUN_SEED)
	shell.travel.travel(CHAIN)
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	await wait_process_frames(2)
	var body := shell.session.body(1)
	body.background_id = &"pescador"
	body.player_input.enabled = false
	LibretaKeeper.of(shell.session).card.clear()
	var keeper := NpcKeeper.of(shell.session)
	if keeper.body_of(ALFREDO) == null or keeper.body_of(CARIDAD) == null:
		return null
	assert_false(_in_party(body), "NPC_IN_PARTY: not before he joins")
	PeopleRig.talk(shell, ALFREDO)
	assert_true(PeopleRig.say_yes(body, keeper.body_of(ALFREDO)), "he asks, and the lone player says yes")
	await wait_process_frames(3)
	PeopleRig.talk(shell, CARIDAD)
	body.inventory.add(DRUM, 2)
	PeopleRig.talk(shell, CARIDAD)
	return shell


static func _party_condition(id: StringName, negate: bool = false) -> ConditionData:
	var condition := ConditionData.new()
	condition.kind = ConditionData.Kind.NPC_IN_PARTY
	condition.ref_id = id
	condition.negate = negate
	return condition


static func _in_party(body: PlayerBody, id: StringName = ALFREDO) -> bool:
	return ConditionCheck.all_hold([_party_condition(id)] as Array[ConditionData], body)


# Presses the talk panel on until it shows line `line_id` (or closes). Returns whether it shows it.
func _press_to(panel: NpcTalkPanel, line_id: StringName) -> bool:
	for press: int in 40:
		if not panel.is_open() or panel.shown_id() == line_id:
			break
		panel.press()
		await wait_process_frames(1)
	return panel.is_open() and panel.shown_id() == line_id


# Talks to Caridad and lets the panel run to its end.
func _talk_through(shell: GameShell) -> Array[StringName]:
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	var npc := keeper.body_of(CARIDAD)
	body.global_position = npc.global_position + Vector2(8.0, 0.0)
	keeper.last_heard = []
	npc.interactable.use(body)
	var heard: Array[StringName] = keeper.last_heard.duplicate()
	for press: int in 40:
		if not keeper.panel.is_open():
			break
		keeper.panel.press()
		await wait_process_frames(1)
	return heard


func test_the_host_takes_a_choice_only_from_the_line_last_heard() -> void:
	var shell: GameShell = await _letter_next()
	assert_not_null(shell, "on the lighthouse key with Caridad and Alfredo")
	if shell == null:
		return
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	var choices := keeper.choices
	var record := shell.session.run_record
	assert_true(CompanionKeeper.of(shell.session).has_joined(ALFREDO), "the doctor joined")
	# NPC_IN_PARTY: the companion along, alive; never another id; negated it reads the other way.
	assert_true(_in_party(body), "NPC_IN_PARTY: he travels with the party")
	assert_false(_in_party(body, &"papo"), "nobody else")
	assert_false(ConditionCheck.all_hold([_party_condition(ALFREDO, true)] as Array[ConditionData], body), "negated")
	# The letter's talk: the offer is its last line.
	assert_eq(PeopleRig.talk(shell, CARIDAD), CARTA_ALFREDO)
	assert_eq(choices.offer_of(1), {"npc": CARIDAD, "line": ASKED}, "the line the player last heard")
	var talk := keeper.talk_of(CARIDAD)
	var shown: Array[ChoiceData] = NpcChoices.offered(talk, ASKED, body)
	assert_eq(shown.size(), 2)
	# Asks that change nothing.
	assert_false(choices.decide(1, CARIDAD, ASKED, &"inventada"), "a choice the line does not have")
	assert_false(choices.decide(1, ALFREDO, ASKED, &"verdad"), "another NPC's talk")
	assert_false(choices.decide(1, CARIDAD, ASKED_AGAIN, &"verdad"), "a line not last heard")
	assert_false(choices.decide(2, CARIDAD, ASKED, &"verdad"), "a peer that heard nothing")
	var npc := keeper.body_of(CARIDAD)
	body.global_position = npc.global_position + Vector2((NpcChoices.REACH_TILES + 1.0) * IslandLayout.TILE, 0.0)
	assert_false(choices.decide(1, CARIDAD, ASKED, &"verdad"), "out of reach")
	body.global_position = npc.global_position + Vector2(8.0, 0.0)
	assert_eq(choices.offer_of(1), {"npc": CARIDAD, "line": ASKED}, "a refused ask leaves the offer")
	# His conditions are read at the ask: dead, he is not along, and the truth is not his to tell.
	var alfredo := CompanionKeeper.of(shell.session).body_of(ALFREDO)
	assert_not_null(alfredo)
	if alfredo != null:
		alfredo.alive = false
		assert_false(_in_party(body), "NPC_IN_PARTY: not once he is dead")
		assert_true(NpcChoices.offered(talk, ASKED, body).is_empty(), "no choice shows")
		assert_false(choices.decide(1, CARIDAD, ASKED, &"verdad"), "nor is taken")
		alfredo.alive = true
	assert_false(record.has_flag(TOLD_FLAG) or record.has_flag(KEPT_FLAG), "nothing picked so far")
	# A new talk spends the old offer: only its own last line is answered now.
	var again: Array[StringName] = PeopleRig.talk(shell, CARIDAD)
	assert_eq(again[-1], ASKED_AGAIN, "a chat, then she asks again")
	assert_false(choices.decide(1, CARIDAD, ASKED, &"verdad"), "the stale line")
	assert_eq(choices.offer_of(1), {"npc": CARIDAD, "line": ASKED_AGAIN})
	# The pick the panel sends: offline it is a local call; her answer is said to the one who chose.
	keeper.last_heard = []
	choices.send_ask(CARIDAD, ASKED_AGAIN, &"callar")
	await wait_process_frames(2)
	assert_true(record.has_flag(KEPT_FLAG), "kept quiet")
	assert_false(record.has_flag(TOLD_FLAG))
	assert_eq(keeper.last_heard, KEPT, "her answer")
	assert_eq(choices.offer_of(1), {"npc": CARIDAD, "line": KEPT[-1]}, "her answer is the line heard last")
	assert_false(choices.decide(1, CARIDAD, KEPT[-1], &"verdad"), "which asks nothing")
	assert_false(choices.decide(1, CARIDAD, ASKED_AGAIN, &"verdad"), "and the pick is spent")
	assert_false(record.has_flag(TOLD_FLAG))
	# A client's oversized message is dropped before anything is read.
	choices.ask(String(CARIDAD), String(ASKED_AGAIN), "x".repeat(NpcChoices.MAX_ID_LENGTH + 1))
	assert_false(record.has_flag(TOLD_FLAG))
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_another_voice_shows_under_its_name_and_a_trader_keeps_its_trade() -> void:
	var shell: GameShell = await _letter_next()
	assert_not_null(shell, "on the lighthouse key with Caridad and Alfredo")
	if shell == null:
		return
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	var caridad := GameState.content.get_entry(&"npcs", CARIDAD) as NpcData
	var alfredo := GameState.content.get_entry(&"npcs", ALFREDO) as NpcData
	var panel := keeper.panel
	# Her first line under her own name and face; his whisper under his.
	var npc := keeper.body_of(CARIDAD)
	body.global_position = npc.global_position + Vector2(8.0, 0.0)
	npc.interactable.use(body)
	assert_true(await _press_to(panel, CARTA_ALFREDO[0]), "her line")
	assert_eq(panel.shown_name(), caridad.get_display_name("es"))
	assert_eq(panel.shown_portrait(), NpcBody.portrait_of(caridad))
	assert_true(await _press_to(panel, CARTA_ALFREDO[1]), "his line")
	assert_eq(panel.shown_name(), alfredo.get_display_name("es"), "under the doctor's name")
	assert_eq(panel.shown_portrait(), NpcBody.portrait_of(alfredo), "and face")
	assert_ne(panel.shown_portrait(), NpcBody.portrait_of(caridad))
	assert_true(await _press_to(panel, CARTA_ALFREDO[2]), "her question")
	assert_eq(panel.shown_name(), caridad.get_display_name("es"), "back to her")
	for press: int in 40:
		if not panel.is_open():
			break
		panel.press()
		await wait_process_frames(1)
	assert_true(keeper.choices.panel.is_open(), "the choices open at the end")
	keeper.choices.panel.close()
	# The same talk with a trader: the trade panel opens, never the choices.
	TraderData._cache[CARIDAD] = TraderData.of(&"ramon")
	assert_eq((await _talk_through(shell))[-1], ASKED_AGAIN)
	assert_false(keeper.choices.panel.is_open(), "a trader keeps its trade panel")
	assert_true(keeper.trade.panel.is_open(), "which opens as ever")
	keeper.trade.panel.close()
	TraderData._cache.erase(CARIDAD)
	assert_eq((await _talk_through(shell))[-1], ASKED_AGAIN)
	assert_true(keeper.choices.panel.is_open(), "not a trader: the choices again")
	assert_false(keeper.trade.panel.is_open())


func test_who_speaks_a_line_and_how_many_choices_show() -> void:
	var caridad := GameState.content.get_entry(&"npcs", CARIDAD) as NpcData
	var alfredo := GameState.content.get_entry(&"npcs", ALFREDO) as NpcData
	var talk := NpcTalk.create(caridad, GameState.content, 1)
	var hers := talk.line(CARTA_ALFREDO[0])
	var his := talk.line(CARTA_ALFREDO[1])
	assert_eq(NpcTalkPanel.voice_of(hers, caridad), caridad, "her own line")
	assert_eq(NpcTalkPanel.voice_of(his, caridad), alfredo, "his line in her talk")
	assert_eq(NpcTalkPanel.voice_of(null, caridad), caridad)
	var nobody := DialogueLineData.new()
	nobody.speaker_id = &"nadie_conocido"
	assert_eq(NpcTalkPanel.voice_of(nobody, caridad), caridad, "a speaker the catalog lacks")
	assert_null(NpcTalkPanel.voice_of(his, null))
	# choice_of finds a choice by its line and id.
	var truth := NpcChoices.choice_of(talk, ASKED, &"verdad")
	assert_not_null(truth)
	if truth != null:
		assert_eq(truth.next_state, &"caridad_la_carta_told")
	assert_null(NpcChoices.choice_of(talk, ASKED, &"inventada"))
	assert_null(NpcChoices.choice_of(talk, ASKED, &""))
	assert_null(NpcChoices.choice_of(talk, &"no_such_line", &"verdad"))
	assert_null(NpcChoices.choice_of(null, ASKED, &"verdad"))
	# offered: at most MAX_CHOICES, in order, skipping one without an id or whose conditions fail.
	var dialogue := DialogueData.new()
	var state := DialogueStateData.new()
	state.state = &"pregunta"
	var line := DialogueLineData.new()
	line.id = &"pregunta_1"
	state.lines = [line] as Array[DialogueLineData]
	var made: Array[ChoiceData] = []
	for id: StringName in [&"a", &"", &"b", &"c", &"d", &"e"]:
		var choice := ChoiceData.new()
		choice.id = id
		made.append(choice)
	var flag := ConditionData.new()
	flag.kind = ConditionData.Kind.FLAG_SET
	flag.ref_id = &"nunca_puesta"
	made[2].conditions = [flag] as Array[ConditionData]
	state.choices = made
	dialogue.states = [state] as Array[DialogueStateData]
	var fixture := NpcTalk.new()
	fixture.dialogue = dialogue
	var player := PlayerBody.new()
	var ids: Array[StringName] = []
	for choice: ChoiceData in NpcChoices.offered(fixture, &"pregunta_1", player):
		ids.append(choice.id)
	assert_eq(ids, [&"a", &"c", &"d"] as Array[StringName], "three at most, in order")
	assert_true(NpcChoices.offered(fixture, &"pregunta_1", null).is_empty(), "no player, no choices")
	assert_true(NpcChoices.offered(fixture, &"otra", player).is_empty(), "a line with no entry")
	assert_true(NpcChoices.offered(null, &"pregunta_1", player).is_empty())
	player.free()
