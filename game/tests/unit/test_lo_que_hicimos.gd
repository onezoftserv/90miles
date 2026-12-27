extends GutTest
## lo-que-hicimos (npcs-dialogue "What the party did"), with exactly 1 player, offline: each companion has a
## word for the things a party can boast of or be ashamed of; every one of them is something the game
## really marks; and on one island only one companion calls out the same thing.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PAPO: StringName = &"papo"
const CHINO: StringName = &"el_chino"
const RUN_SEED: int = 7
const MATES: Array[StringName] = [&"papo", &"dayana", &"el_chino", &"alfredo", &"marisol", &"tania", &"tomas", &"yusnavy", &"yunior", &"ramon"]
const DEEDS: Array[StringName] = [&"tigre", &"cocodrilo", &"chalupa", &"chapuzon", &"robo", &"boda", &"favor", &"concurso",
	&"avioneta", &"fardo", &"nevera", &"sala", &"cola", &"domino", &"multa"]
const TIGER: StringName = &"feat_drive_off_el_tigre"
const BALE_OWNERS: StringName = &"lancheros_del_fardo"
const WEDDING: StringName = &"set_piece:the_wedding:quedarse"

var settings_path: String = UserTmp.path("test_lo_que_hicimos_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A lone player on the first island with Papo and El Chino beside them.
func _open() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	for id: StringName in [PAPO, CHINO] as Array[StringName]:
		_keeper().talk_of(id)
	_keeper().companions._join(PAPO, body.global_position + Vector2(-16.0, 0.0))
	_keeper().companions._join(CHINO, body.global_position + Vector2(16.0, 0.0))
	_keeper().news.island_ready()
	return body


func _keeper() -> NpcKeeper:
	return NpcKeeper.of(shell.session)


# The lines of `person` about `topic`.
func _lines(person: StringName, topic: StringName) -> Array[DialogueLineData]:
	var found: Array[DialogueLineData] = []
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", StringName("%s_talk" % person)) as DialogueData).states:
		if state.state == NpcTalk.NEWS:
			found.append_array(state.lines.filter(func(line: DialogueLineData) -> bool: return line.slot == topic))
	return found


# Every flag that brings `line` up: its own, or the ones an ANY_OF holds. en-la-cosa: a negated one only says who
# may say it (somebody who was not there).
func _flags(line: DialogueLineData) -> Array[StringName]:
	var found: Array[StringName] = []
	for condition: ConditionData in line.conditions:
		if condition.kind == ConditionData.Kind.ANY_OF:
			for child: DataPart in condition.children:
				found.append((child as ConditionData).ref_id)
		elif not condition.negate:
			found.append(condition.ref_id)
	return found


# The flags the game sets for what a party does: feats, set-piece choices, favours, and the keepers' own.
func _real_flags() -> Dictionary[StringName, bool]:
	var real: Dictionary[StringName, bool] = {
		InspectorKeeper.FINED_FLAG: true, RunRecord.DOMINOES_FLAG: true, AvionetaTuning.standard().box_flag: true,
		ChalupaTuning.standard().flag: true, ChapuzonTuning.standard().robbed_flag: true, FardoTuning.standard().taken_flag: true,
		NeveraDeriva.flag(): true, SmugglersData.of(BALE_OWNERS).met_flag: true,
	}
	for key: StringName in FeatLines.standard().lines:
		real[StringName(RunRecord.FEAT_FLAG % key)] = true
	for id: StringName in GameState.content.list_ids(&"set_pieces"):
		for choice: ChoiceData in (GameState.content.get_entry(&"set_pieces", id) as SetPieceData).choices:
			real[SetPieceSites.flag_of(id, choice.id)] = true
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		for quest: QuestData in npc.quests:
			real[StringName(NpcTalk.DONE_FLAG % quest.id)] = true
		var camp := load("res://resources/npc_balseros_%s.tres" % id) as BalserosData if ResourceLoader.exists("res://resources/npc_balseros_%s.tres" % id) else null
		if camp != null:
			real[camp.robbed_flag] = true
	return real


func test_every_companion_has_a_word_for_each_deed_in_both_languages() -> void:
	for id: StringName in MATES:
		for deed: StringName in DEEDS:
			var lines := _lines(id, deed)
			assert_gte(lines.size(), 1, "%s on %s" % [id, deed])
			for line: DialogueLineData in lines:
				assert_false(line.conditions.is_empty(), String(line.id))
				for text: String in [line.text_es, line.text_en]:
					assert_ne(text, "", String(line.id))
					assert_lte(CallWindows.rows(text).size(), CallWindows.MAX_ROWS, "%s: %s" % [line.id, text])


func test_a_deed_is_something_the_game_marks_and_the_same_for_all() -> void:
	var real := _real_flags()
	for deed: StringName in DEEDS:
		var flags := _flags(_lines(PAPO, deed)[0])
		assert_gt(flags.size(), 0, String(deed))
		for flag: StringName in flags:
			assert_true(real.has(flag), "%s: nothing sets %s" % [deed, flag])
		for id: StringName in MATES:
			for line: DialogueLineData in _lines(id, deed):
				assert_eq(_flags(line), flags, "%s on %s" % [line.id, deed])


func test_nobody_thanks_the_player_for_a_favour_done_to_themselves() -> void:
	var flags := _flags(_lines(PAPO, &"favor")[0])
	for id: StringName in MATES:
		for quest: QuestData in (GameState.content.get_entry(&"npcs", id) as NpcData).quests:
			assert_false(flags.has(StringName(NpcTalk.DONE_FLAG % quest.id)), "%s is one of the companions" % id)


# palabra-de-balsero: "sleep with one eye open" is for whoever still has the package to be asked for.
func test_solo_nobody_warns_of_the_bale_once_its_owners_came_for_it() -> void:
	var body := _open()
	var record := shell.session.run_record
	var chino := _keeper().talk_of(CHINO)
	record.set_flag(FardoTuning.standard().taken_flag)
	assert_eq(chino.fresh_news(body.get_instance_id(), body).id, &"el_chino_noticias_fardo", "they are coming for it")
	record.set_flag(SmugglersData.of(BALE_OWNERS).met_flag)
	assert_null(chino.fresh_news(body.get_instance_id(), body), "they came, and never come back")


func test_a_companion_brings_it_up_and_on_this_island_only_one_does() -> void:
	var body := _open()
	var news := _keeper().news
	var companions := _keeper().companions
	assert_false(news.speak_up(), "nothing done yet")
	shell.session.run_record.set_flag(TIGER)
	assert_true(news.speak_up())
	assert_eq(companions.last_call, &"papo_noticias_tigre", "over his head, unasked")
	assert_false(news.speak_up(), "El Chino does not call out the same thing here")
	var chino := _keeper().talk_of(CHINO)
	var asked := chino.fresh_news(body.get_instance_id(), body)
	assert_eq(asked.id if asked != null else &"", &"el_chino_noticias_tigre", "though he has his word for whoever talks to him")
	news.island_ready()
	assert_true(news.speak_up(), "and on the next island he calls it out")
	assert_eq(companions.last_call, &"el_chino_noticias_tigre")
	news.island_ready()
	assert_false(news.speak_up(), "each of them once a run")


func test_two_deeds_are_two_voices() -> void:
	_open()
	var news := _keeper().news
	var companions := _keeper().companions
	shell.session.run_record.set_flag(TIGER)
	shell.session.run_record.set_flag(WEDDING)
	assert_true(news.speak_up())
	assert_eq(companions.last_call, &"papo_noticias_tigre")
	assert_true(news.speak_up())
	assert_eq(companions.last_call, &"el_chino_noticias_boda", "the other one, with the other thing")
	assert_eq(news.aired, [&"tigre", &"boda"] as Array[StringName])


func test_a_saved_run_does_not_say_it_again_on_the_same_island() -> void:
	assert_true((RunSnapshot.KEPT[&"Npcs/Noticias"] as Array).has(&"aired"))


func test_killed_or_driven_off_it_is_worth_a_word() -> void:
	for flag: StringName in [&"feat_kill_el_tigre", TIGER] as Array[StringName]:
		var body := _open()
		shell.session.run_record.set_flag(flag)
		var line := _keeper().talk_of(PAPO).fresh_news(body.get_instance_id(), body)
		assert_eq(line.id if line != null else &"", &"papo_noticias_tigre", String(flag))
		shell.free()
		NetManager.leave()
		NetManager.start_solo()
