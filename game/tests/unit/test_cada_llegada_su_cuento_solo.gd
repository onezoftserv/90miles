extends GutTest
## cada-llegada-su-cuento with exactly 1 player, offline (no hosting, no port, no second peer): an ending read
## before is told in other words, the second time and the third, and then as the first; a telling has every page
## the first has, in both languages; and through the real shell the profile counts the endings it read.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"
const SOLO: int = DataEnums.Ending.SOLO
const TELLINGS: int = 3
const PAGE_CHARS: int = 175
## The pages that belong to no telling: an ending's name and how to reach it.
const FIXED: Array[String] = ["_title", "_hint"]

var settings_path: String = UserTmp.path("test_cada_llegada_su_cuento_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	ShortJourney.use()


func after_each() -> void:
	ShortJourney.restore()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _scene(ending: int) -> DialogueData:
	return GameState.content.get_entry(EndingScene.CONTENT_TYPE, EndingScene.IDS[ending]) as DialogueData


func _texts(summary: RunSummary) -> Array[String]:
	var found: Array[String] = []
	for page: Dictionary in summary.ending_pages:
		found.append(page["text"])
	return found


# What a lone player who lands on the raft with the gull aboard reads, on the profile's next run.
func _landing(perfil: Perfil) -> Array[String]:
	var made := RunSummary.new()
	made.landed = true
	made.entries.append({"name": "Yuni", "dead": false, "route_id": &"raft"})
	made.flags = {&"galleguito_a_bordo": true} as Dictionary[StringName, bool]
	EndingScene.fill(made, false, GameState.content, "es", Finales.next_tellings(perfil))
	assert_eq(made.ending_id, SOLO)
	perfil.keep_ending(String(EndingScene.IDS[made.ending_id]), made.ending_telling)
	return _texts(made)


func test_every_ending_is_told_three_ways_page_for_page() -> void:
	var seen: Dictionary[String, StringName] = {}
	for ending: int in EndingScene.IDS:
		var scene := _scene(ending)
		assert_eq(EndingScene.tellings(scene), TELLINGS, String(EndingScene.IDS[ending]))
		var first: Dictionary[StringName, DialogueLineData] = {}
		for state: DialogueStateData in scene.states:
			if String(state.state).begins_with("telling_"):
				continue
			for line: DialogueLineData in state.lines:
				if line.slot.is_empty() and not FIXED.any(func(end: String) -> bool: return String(line.id).ends_with(end)):
					first[line.id] = line
		assert_eq(EndingScene.retelling(scene, 0).size() + EndingScene.retelling(scene, TELLINGS).size(), 0, "the first as written, and no fourth")
		for telling: int in range(1, TELLINGS):
			var retold := EndingScene.retelling(scene, telling)
			assert_eq(retold.size(), first.size(), "%s, telling %d: every page" % [EndingScene.IDS[ending], telling + 1])
			for id: StringName in first:
				assert_true(retold.has(id), "%s, telling %d" % [id, telling + 1])
				if not retold.has(id):
					continue
				var line: DialogueLineData = retold[id]
				assert_eq(line.speaker_id, first[id].speaker_id, String(line.id))
				assert_true(line.slot.is_empty() and line.conditions.is_empty(), "%s is shown when its first telling is" % line.id)
				for text: String in [line.text_es, line.text_en]:
					assert_false(text.is_empty(), String(line.id))
					assert_lte(text.length(), PAGE_CHARS, "a short page: %s" % text)
				assert_ne(line.text_es, first[id].text_es)
				# The four epilogue lines are the same in every landing, as their first tellings are.
				if not String(id).contains("_epilogue_"):
					assert_false(seen.has(line.text_es), "%s, twice: %s" % [line.id, line.text_es])
				seen[line.text_es] = line.id
				if String(id).contains("_shore") or String(id).contains("_down") or String(id).contains("_push") or String(id).contains("_vessel_"):
					assert_eq(line.text_es.to_lower().contains("balsa"), first[id].text_es.to_lower().contains("balsa"), "%s: the raft only where there was one" % line.id)


# The lines every state named `state` of `npc`'s talk has, one list a way.
func _ways(npc: NpcData, state: StringName) -> Array[Array]:
	var talk := GameState.content.get_entry(EndingScene.CONTENT_TYPE, npc.dialogue_id if not npc.dialogue_id.is_empty() else npc.id) as DialogueData
	var found: Array[Array] = []
	for entry: DialogueStateData in talk.states:
		if entry.state == state:
			found.append(entry.lines)
	return found


func test_everybody_in_an_ending_has_a_second_way() -> void:
	var seen: Dictionary[String, StringName] = {}
	for npc_id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", npc_id) as NpcData
		for role: EndingRoleData in npc.ending_roles:
			var ways: Array[Array] = _ways(npc, role.dialogue_state)
			assert_gte(ways.size(), 2, "%s, %s" % [npc_id, role.dialogue_state])
			for way: Array in ways:
				assert_eq(way.size(), ways[0].size(), "%s, %s: as many pages" % [npc_id, role.dialogue_state])
				for line: DialogueLineData in way:
					assert_false(line.text_es.is_empty() or line.text_en.is_empty(), String(line.id))
					assert_eq(seen.get(line.text_es, line.id), line.id, "%s, twice" % line.id)
					seen[line.text_es] = line.id
	assert_gt(seen.size(), 170, "88 pages, two ways each")


func test_solo_papo_steps_ashore_in_another_way_the_second_time() -> void:
	var fates: Dictionary[StringName, int] = {&"papo": EndingRoleData.NpcEndState.ARRIVED}
	var ways: Array[Array] = _ways(GameState.content.get_entry(&"npcs", &"papo") as NpcData, &"ending_beach")
	var places: Array[int] = []
	for telling: int in TELLINGS:
		var read: Array[String] = []
		for page: Dictionary in EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", fates, DataEnums.Vessel.RAFT, 0, {}, telling):
			read.append(page["text"])
		places.append(read.find((ways[telling % 2][0] as DialogueLineData).text_es))
		assert_does_not_have(read, (ways[(telling + 1) % 2][0] as DialogueLineData).text_es)
	assert_gt(places[0], 0, "after the ending's name")
	assert_eq(places, [places[0], places[0], places[0]] as Array[int], "in the same place of each telling")


func test_solo_four_landings_and_the_first_telling_comes_round() -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	var read: Array[Array] = []
	for run: int in 4:
		read.append(_landing(perfil))
	var scene := _scene(SOLO)
	for run: int in 3:
		assert_eq(read[run].size(), read[0].size(), "as many pages each time")
		assert_eq(read[run][0], "Solo.", "under the same name")
	assert_has(read[0], "—Mami, llegué.")
	for run: int in [1, 2] as Array[int]:
		var retold := EndingScene.retelling(scene, run)
		assert_eq(read[run][1], retold[&"ending_solo_shore"].text_es, "the raft")
		assert_has(read[run], retold[&"ending_solo_words"].text_es, "the call home")
		assert_has(read[run], retold[&"ending_solo_epilogue_galleguito"].text_es, "the gull that was aboard")
		for page: String in read[run].slice(1):
			assert_does_not_have(read[0], page, "landing %d: a page of the first" % (run + 1))
	assert_eq(read[3], read[0], "all read: the first again")
	assert_eq([perfil.times_read("ending_solo"), perfil.times_read("ending_solo", 1), perfil.times_read("ending_solo", 2)], [2, 1, 1])
	assert_eq(Finales.next_telling(perfil, &"ending_solo"), 1, "then the second")
	assert_eq(Finales.next_telling(perfil, &"ending_todos"), 0, "each ending is counted alone")
	assert_eq(Finales.telling_in(Finales.next_tellings(perfil), SOLO), TELLINGS + 1, "a round on")
	assert_eq(Finales.telling_in(-1, SOLO) + Finales.telling_in(0, SOLO) + Finales.telling_in(255, EndingScene.NONE), 0, "a number from nobody")


func test_solo_papo_never_lands_twice_running_in_the_same_words() -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	var ways: Array[Array] = _ways(GameState.content.get_entry(&"npcs", &"papo") as NpcData, &"ending_beach")
	for run: int in 7:
		var made := RunSummary.new()
		made.landed = true
		made.entries.append({"name": "Yuni", "dead": false})
		made.companion_fates = {&"papo": EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int]
		made.companions_saved = 1
		EndingScene.fill(made, false, GameState.content, "es", Finales.next_tellings(perfil))
		assert_eq(made.ending_telling, run % TELLINGS, "landing %d" % (run + 1))
		assert_has(_texts(made), (ways[run % 2][0] as DialogueLineData).text_es, "landing %d" % (run + 1))
		perfil.keep_ending(String(EndingScene.IDS[made.ending_id]), made.ending_telling)


func test_solo_an_ending_read_before_they_were_counted_was_read_once() -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.endings.append("ending_solo")
	assert_eq(perfil.times_read("ending_solo"), 1)
	assert_has(_landing(perfil), EndingScene.retelling(_scene(SOLO), 1)[&"ending_solo_words"].text_es, "the second telling")
	assert_eq([perfil.times_read("ending_solo"), perfil.times_read("ending_solo", 1)], [1, 1])


func test_read_with_friends_in_the_hosts_telling_it_is_not_read_again() -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.keep_ending("ending_solo", 1)
	assert_eq([perfil.times_read("ending_solo"), perfil.times_read("ending_solo", 1)], [0, 1], "the host's second telling, and not the first")
	assert_has(_landing(perfil), "—Mami, llegué.", "so alone they read the first")
	assert_has(_landing(perfil), EndingScene.retelling(_scene(SOLO), 2)[&"ending_solo_words"].text_es, "and then the third")


func test_without_a_profile_it_is_the_first_telling() -> void:
	var made := RunSummary.new()
	made.landed = true
	made.entries.append({"name": "Yuni", "dead": false})
	EndingScene.fill(made, false, GameState.content, "en")
	assert_has(_texts(made), "\"Mami, I made it.\"")


func test_solo_through_the_shell_the_third_landing_reads_the_third_telling() -> void:
	var before := Perfil.load_from(Perfil.path_beside(settings_path))
	before.keep_ending("ending_solo")
	before.keep_ending("ending_solo", 1)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	shell.island.with_creatures = false
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(60.0)
	crossing.tie(1)
	while not crossing.finished:
		CrossingRig.run(crossing, CrossingRig.STEP_S)
	for i: int in 12:
		await wait_process_frames(1)
		if shell.flow == GameShell.Flow.SUMMARY:
			break
	assert_eq(shell.flow, GameShell.Flow.SUMMARY, "the run is over")
	var summary: RunSummary = (shell.screen as SummaryScreen).summary
	assert_eq(summary.ending_id, SOLO)
	var retold := EndingScene.retelling(_scene(SOLO), 2)
	assert_has(_texts(summary), retold[&"ending_solo_words"].text_in(CoopSession.locale_of(shell.session)), "the third telling")
	assert_eq(Perfil.load_from(Perfil.path_beside(settings_path)).times_read("ending_solo", 2), 1, "and the profile counts it")
