extends GutTest
## vente-conmigo (npcs-dialogue "Taking a companion along") with exactly 1 player, offline (no hosting,
## no port, no second peer), through the real shell: El Chino's first talk ends with a question, and he
## joins only on "Vente conmigo". Told "Todavía no", or left without an answer, he stays where he
## stands, is asked for in short by the next talk, and going on without him is no loss. And the shipped
## content: every companion who joins on a talk asks, both times.

const CHINO: StringName = &"el_chino"
const COME: StringName = &"come"
const STAY: StringName = &"stay"

var rig: PeopleRig = PeopleRig.new(self, "test_vente_conmigo_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


# A solo run on the island its lot stands El Chino on.
func _run() -> GameShell:
	for run_seed: int in range(1, 200):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		if plan.get(CHINO, 0) != 2:
			continue
		var shell := rig.shell(run_seed)
		await rig.go_to(shell, 2)
		if NpcKeeper.of(shell.session).body_of(CHINO) != null:
			return shell
		shell.free()
	return null


func _labels(panel: ChoicePanel) -> PackedStringArray:
	var labels := PackedStringArray()
	for choice: ChoiceData in panel.shown:
		labels.append(ChoicePanel.label_of(choice, "es"))
	return labels


func test_solo_he_waits_for_a_yes() -> void:
	var shell := await _run()
	assert_not_null(shell, "a seed stands El Chino on the coast cay")
	if shell == null:
		return
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	var companions := CompanionKeeper.of(shell.session)
	var heard: Array[StringName] = PeopleRig.talk(shell, CHINO)
	assert_eq(heard[heard.size() - 1], &"el_chino_join_1", "what he offers is the last thing he says")
	await wait_process_frames(2)
	assert_not_null(keeper.body_of(CHINO), "and he stays standing")
	assert_false(companions.has_joined(CHINO))
	# The question, as the panel puts it once his last line has been read.
	keeper.choices.talk_finished(CHINO)
	assert_true(keeper.choices.panel.is_open(), "he asks")
	assert_eq(_labels(keeper.choices.panel), PackedStringArray(["Vente conmigo", "Todavía no"]))
	assert_true(keeper.choices.panel.choose(1))
	await wait_process_frames(2)
	assert_not_null(keeper.body_of(CHINO), "told not yet, he stays")
	assert_true(companions.fates().is_empty(), "nobody joined, so nobody can be lost")
	# Asked again in short, by whoever heard him out already.
	heard = PeopleRig.talk(shell, CHINO)
	assert_eq(heard, [&"el_chino_join_again"] as Array[StringName])
	keeper.choices.talk_finished(CHINO)
	assert_eq(_labels(keeper.choices.panel), PackedStringArray(["Vente conmigo", "Todavía no"]))
	assert_true(keeper.choices.panel.choose(0))
	await wait_process_frames(2)
	assert_null(keeper.body_of(CHINO), "his standing figure is gone")
	assert_true(companions.has_joined(CHINO))
	assert_not_null(companions.body_of(CHINO), "and he walks after the lone player")
	assert_true(shell.session.run_record.has_flag(&"companion_el_chino_alive"))
	assert_false(keeper.choices.decide(1, CHINO, &"el_chino_join_again", COME), "one answer")
	assert_true(body.is_inside_tree())


func test_solo_going_on_without_him_is_no_loss() -> void:
	var shell := await _run()
	assert_not_null(shell)
	if shell == null:
		return
	PeopleRig.talk(shell, CHINO)
	await rig.go_to(shell, 3)
	assert_true(CompanionKeeper.of(shell.session).fates().is_empty(), "he was never aboard")
	assert_false(shell.session.run_record.has_flag(&"companion_el_chino_left_behind"))


func test_every_companion_who_joins_on_a_talk_asks_first() -> void:
	var asked: int = 0
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		if npc.companion == null or CompanionLot.joins_by_favour(npc) or npc.companion.follow_mode == CompanionData.FollowMode.FIRST_FEEDER:
			continue
		asked += 1
		var talk := NpcTalk.create(npc, GameState.content)
		for state: StringName in [CompanionKeeper.JOIN, CompanionKeeper.JOIN_AGAIN]:
			var lines: Array[StringName] = talk.state_lines(state, 1)
			assert_gt(lines.size(), 0, "%s has %s lines" % [id, state])
			if lines.is_empty():
				continue
			var entry := talk.entry_of(lines[lines.size() - 1])
			var ids: Array = entry.choices.map(func(choice: ChoiceData) -> StringName: return choice.id)
			assert_eq(ids, [COME, STAY], "%s, %s" % [id, state])
			var effect: EffectData = entry.choices[0].effects[0]
			assert_eq(effect.kind, EffectData.Kind.JOIN_PARTY)
			assert_eq(effect.ref_id, id, "each brings themselves")
	assert_eq(asked, 8, "the eight")
