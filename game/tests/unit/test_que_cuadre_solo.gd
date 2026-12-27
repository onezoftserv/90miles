extends GutTest
## que-cuadre with exactly 1 player, offline, through the real shell: whoever was robbed reads what the crew left
## them, a companion who joins goes on with what they were saying and does not shout what they told in a talk, one who
## is dying of thirst asks for water before food, and Eusebio does not offer to look away from what he has already
## reported. And where a player who joins late starts a line set that everybody shares.

const EUSEBIO: StringName = &"eusebio"
const RAMON: StringName = &"ramon"
const CHINO: StringName = &"el_chino"
const YUNIOR: StringName = &"yunior"
const ACTA: StringName = &"ya_hay_acta"
const LANCHEROS: StringName = &"lancheros"
const EUSEBIO_ISLAND: int = 5
const RAMON_ISLAND: int = 3

var rig: PeopleRig = PeopleRig.new(self, "test_que_cuadre_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	GameState.content._cache.erase("npcs/%s" % YUNIOR)
	rig.after()


func _mate(shell: GameShell) -> CompanionKeeper.Member:
	var companions := NpcKeeper.of(shell.session).companions
	companions._join(CHINO, shell.session.body(1).global_position + Vector2(16.0, 0.0))
	return companions.members[CHINO]


# The ids the lone player hears from their companion; the panel is closed again.
func _talk(shell: GameShell) -> Array[StringName]:
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	var mate := keeper.companions.body_of(CHINO)
	body.held_slot = -1
	body.global_position = mate.global_position + Vector2(8.0, 0.0)
	keeper.last_heard = []
	mate.interactable.use(body)
	keeper.panel.close()
	return keeper.last_heard.duplicate()


func test_solo_what_was_told_in_a_talk_is_not_shouted_after_it() -> void:
	var shell := rig.shell()
	var news := NpcKeeper.of(shell.session).news
	news.set_physics_process(false)
	_mate(shell)
	shell.session.run_record.set_flag(ACTA)
	var heard: Array[StringName] = _talk(shell)
	assert_true(heard.any(func(id: StringName) -> bool: return String(id).contains("_noticias_")), "%s" % [heard])
	assert_eq(news.in_talks.size(), 1)
	var topic := StringName(news.in_talks.keys()[0].get_slice("|", 1))
	assert_has(news._not_for(CHINO), topic, "said already, to whoever asked")
	assert_does_not_have(news._not_for(&"tania"), topic, "another companion may still call it")
	news.island_ready()
	assert_does_not_have(news._not_for(CHINO), topic, "the next island is another matter")


func test_solo_thirst_comes_before_hunger_when_it_is_what_kills() -> void:
	var shell := rig.shell()
	var member := _mate(shell)
	var keeper := NpcKeeper.of(shell.session).companions
	member.flask = 0.0
	member.state.flask = 0.0
	member.state.hunger = 20.0
	member.state.thirst = 80.0
	assert_eq(keeper._needs_of(member), [CompanionKeeper.HUNGRY, CompanionKeeper.FLASK_EMPTY] as Array[StringName], "a dry flask can wait")
	member.state.thirst = 20.0
	assert_eq(keeper._needs_of(member), [CompanionKeeper.FLASK_EMPTY, CompanionKeeper.HUNGRY] as Array[StringName], "as the badge says")
	assert_true(String(_talk(shell)[0]).contains("flask_empty"))
	assert_true(String(_talk(shell)[0]).contains("hungry"), "then the rest")


# A friend invites whoever another friend is hearing out: the talk goes on to its last line.
func test_solo_a_talk_goes_on_when_its_speaker_joins_and_ends_when_they_leave() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, RAMON_ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	for joins: bool in [true, false]:
		if keeper.body_of(RAMON) == null:
			break
		PeopleRig.talk(shell, RAMON)
		if not keeper.panel.is_open():
			shell.session.body(1).global_position = keeper.body_of(RAMON).global_position + Vector2(8.0, 0.0)
			keeper.body_of(RAMON).interactable.use(shell.session.body(1))
		assert_true(keeper.panel.is_open())
		keeper.panel._speaker = keeper.body_of(RAMON)
		if joins:
			var here: Array[bool] = [true]
			keeper.panel.go_on_without(keeper.body_of(RAMON), func() -> bool: return here[0])
			assert_null(keeper.panel._speaker)
			assert_true(keeper.panel._may_stay_open(), "the words stay")
			var reader := shell.session.body(1)
			var stood: Vector2 = reader.global_position
			reader.global_position += Vector2(NpcTalkPanel.LEAVE_PX + 8.0, 0.0)
			assert_false(keeper.panel._may_stay_open(), "but not for whoever walks off")
			reader.global_position = stood
			here[0] = false
			assert_false(keeper.panel._may_stay_open(), "nor once the one who joined has left the cay")
		else:
			keeper.withdraw(RAMON)
			await wait_process_frames(2)
			assert_false(keeper.panel.is_open(), "whoever leaves the cay takes theirs along")


# Nobody invites Yunior: a meal does, and his answer comes as he joins. A lone player reads it whole.
func test_solo_yunior_is_heard_out_when_a_meal_wins_him_over() -> void:
	var npc := (GameState.content.get_entry(&"npcs", YUNIOR) as NpcData).duplicate(true) as NpcData
	npc.spawn_rules[0].stand_terrains = [] as Array[DataEnums.Terrain]
	npc.spawn_rules[0].chance = 1.0
	npc.spawn_rules[0].min_island = RAMON_ISLAND
	npc.spawn_rules[0].max_island = RAMON_ISLAND
	GameState.content._cache["npcs/%s" % YUNIOR] = npc
	var shell := rig.shell()
	await rig.go_to(shell, RAMON_ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	var standing := keeper.body_of(YUNIOR)
	assert_not_null(standing, "he stands on the cay")
	if standing == null:
		return
	var body := shell.session.body(1)
	PeopleRig.hold(body, &"fish_cooked")
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	var answer: StringName = keeper.last_heard[keeper.last_heard.size() - 1]
	assert_true(String(answer).begins_with("yunior_join"), "%s" % [keeper.last_heard])
	await wait_process_frames(3)
	assert_true(keeper.companions.has_joined(YUNIOR), "he goes along")
	assert_true(keeper.panel.is_open(), "and is still being heard")
	for i: int in 2 * keeper.last_heard.size():
		if keeper.panel.shown_id() != answer:
			keeper.panel.press()
	assert_eq(keeper.panel.shown_id(), answer, "to his last line")
	keeper.panel.press()
	keeper.panel.press()
	assert_false(keeper.panel.is_open(), "and then the talk is over")


func test_solo_eusebio_says_what_he_has_already_done() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, EUSEBIO_ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	assert_not_null(keeper.body_of(EUSEBIO))
	var data := InformerData.of(EUSEBIO)
	var watch := keeper.informers.watch_of(EUSEBIO)
	watch.day = WeatherManager.sky.clock.day
	watch.notice(data)
	keeper.informers.step(data.grace_s + 1.0)
	assert_eq(watch.state, InformerWatch.State.INFORMED)
	assert_eq(PeopleRig.talk(shell, EUSEBIO), [&"eusebio_greet_informed_1", &"eusebio_greet_informed_2"] as Array[StringName], "no offer to look away in time")
	assert_true(String(PeopleRig.talk(shell, EUSEBIO)[0]).begins_with("eusebio_informed_"), "and after that what he says today")
	var body := shell.session.body(1)
	body.known_by = {EUSEBIO: 1}
	assert_eq(keeper.talk_of(EUSEBIO).state_lines(InformerKeeper.GREET_INFORMED, 99, body), [&"eusebio_greet_informed_otra_vez_1", &"eusebio_greet_informed_2"] as Array[StringName], "to a face he knows, no introduction")


func test_solo_whoever_was_robbed_reads_the_crew_s_own_words() -> void:
	var shell := rig.shell()
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	body.inventory.add(&"rope", 2)
	var smugglers := keeper.smugglers
	smugglers.book_of(LANCHEROS).stripped.append(CoopSession.HOST_ID)
	smugglers._leave(LANCHEROS, false)
	assert_eq(smugglers.last_notice, keeper.talk_of(LANCHEROS).form_text(SmugglersKeeper.LEFT_NOTICE, "es"), "nobody else to name")


# What the lone player has said is the count a friend who joins later goes on from, set by set.
func test_solo_whoever_joins_goes_on_from_what_the_lone_player_said() -> void:
	var common: StringName = MeterVoices.CONTENT_ID
	var catalog := GameState.content
	var state: Dictionary = {}
	VoiceTurns.join(state, 1, common, [MeterVoices.STILL_HINT_KEY], catalog)
	assert_true(state.is_empty(), "nobody has spoken yet")
	var first: StringName = (catalog.get_entry(&"dialogue", common) as DialogueData).states[0].state
	for i: int in 3:
		VoiceTurns.turn(state, 0, common, common, first, catalog)
	VoiceTurns.turn(state, 0, common, common, MeterVoices.STILL_HINT_KEY, catalog)
	VoiceTurns.join(state, 1, common, [MeterVoices.STILL_HINT_KEY], catalog)
	assert_between(VoiceTurns.times(state, 1, common, common, first, catalog), 3, 5, "from there on, or a place or two after")
	assert_eq(VoiceTurns.times(state, 1, common, common, MeterVoices.STILL_HINT_KEY, catalog), 0, "a hint said so many times a run is theirs whole")
	assert_eq(VoiceTurns.times(state, 0, common, common, first, catalog), 3, "the lone player's own count stands")


# Set by set, whatever its length and however much has been said: never the friend's last line, and in a set with room
# for it, not the one that friend says next either.
func test_whoever_joins_says_no_friend_s_last_line() -> void:
	var common: StringName = MeterVoices.CONTENT_ID
	var catalog := GameState.content
	var lines := DeathLines.from_catalog(catalog, common)
	var sets: Array[StringName] = []
	for each: DialogueStateData in (catalog.get_entry(&"dialogue", common) as DialogueData).states:
		if each.lines.size() > 1:
			sets.append(each.state)
	var seen: Array[int] = []
	for already: int in [1, 2, 5]:
		var state: Dictionary = {}
		for key: StringName in sets:
			for i: int in already:
				VoiceTurns.turn(state, 0, common, common, key, catalog)
		var spoken: Dictionary[StringName, Array] = {}
		for slot: int in [1, 2, 3]:
			VoiceTurns.join(state, slot, common, [], catalog)
			for key: StringName in sets:
				var count: int = lines.count(key)
				var line: int = (VoiceTurns.times(state, slot, common, common, key, catalog) + VoiceTurns.apart(slot, count)) % count
				var last: int = (already - 1) % count
				assert_ne(line, last, "%s, %d said, place %d" % [key, already, slot])
				if slot == 1 and count > 2:
					assert_ne(line, already % count, "%s, %d said: nor what comes next" % [key, already])
				if not seen.has(count):
					seen.append(count)
				(spoken.get_or_add(key, []) as Array).append(line)
	assert_has(seen, 2)
	assert_has(seen, 3)
	assert_has(seen, 4)
