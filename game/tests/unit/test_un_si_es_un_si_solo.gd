extends GutTest
## un-si-es-un-si: what somebody said holds afterwards. A "yes" that Tomás gave on the last island holds in a kept
## run gone on with, and one who still asks to stay asks again; what he says of the piling's board is true before
## that "yes" and after it; Ramón knows, under Garrido's eye too, the traps in the player's hands and a player he has
## met; the lady of the cay offers no trade once her three stories are told; Marisol refuses the dolphins as a swim.
## With exactly 1 player, offline, no port. The robbery with nothing to take is in test_los_lancheros_solo.gd.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const TOMAS: StringName = &"tomas"
const RAMON: StringName = &"ramon"
const SENORA: StringName = &"senora_del_cayo"
const MARISOL: StringName = &"marisol"
const STAY: StringName = &"quedarse"
const LAST: int = 6
const WATCHED: String = "watched_"
const STORIES: Array[StringName] = [&"senora_cuento_barrio", &"senora_cuento_porque", &"senora_cuento_quien"]

var rig: PeopleRig
var shell: GameShell


func before_each() -> void:
	RunSave.enabled = true
	rig = PeopleRig.new(self, "test_un_si_es_un_si")
	rig.before()


func after_each() -> void:
	if is_instance_valid(shell):
		shell._end_run()
	get_tree().paused = false
	rig.after()
	RunSave.enabled = false


func _npc(id: StringName) -> NpcData:
	return GameState.content.get_entry(&"npcs", id) as NpcData


func _talk(id: StringName) -> NpcTalk:
	return NpcTalk.create(_npc(id), GameState.content, 5)


func _player() -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	PeopleRig.empty_hands(body)
	return body


func _keeper() -> CompanionKeeper:
	return CompanionKeeper.of(shell.session)


func _member() -> CompanionKeeper.Member:
	return _keeper().members.get(TOMAS)


# --- the kept yes ----------------------------------------------------------------------------------------

# A solo run on the last island with Tomás of the party, asking to stay; false when he could not be brought.
func _with_tomas_on_the_last_island() -> bool:
	for run_seed: int in range(1, 300):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		if not plan.has(TOMAS):
			continue
		shell = rig.shell(run_seed)
		await rig.go_to(shell, plan[TOMAS])
		if NpcKeeper.of(shell.session).body_of(TOMAS) != null:
			break
		shell._end_run()
	var body := shell.session.body(1)
	var standing := NpcKeeper.of(shell.session).body_of(TOMAS)
	assert_not_null(standing, "a run where he waits on a cay")
	if standing == null:
		return false
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	var boat := GameState.content.get_entry(&"routes", &"fishing_boat") as RouteData
	while shell.travel.history.current_index() < LAST:
		body = shell.session.body(1)
		_keeper().body_of(TOMAS).global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
		_keeper().board(boat, body.global_position, [body] as Array[PlayerBody])
		await rig.go_to(shell, shell.travel.history.current_index() + 1)
		await wait_process_frames(2)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(_member().state.statuses.has(STAY), "he asks to stay")
	return true


# As the game closed with no warning and opened again, going on with the run.
func _close_and_go_on() -> void:
	assert_true(RunSaveKeeper.of(shell.session).save())
	RunSaveKeeper.of(shell.session)._done = true
	shell.back_to_title()
	await wait_process_frames(2)
	assert_true(shell.go_on_solo())
	await wait_process_frames(3)


func test_solo_a_yes_paid_for_holds_in_a_kept_run() -> void:
	if not await _with_tomas_on_the_last_island():
		return
	var body := shell.session.body(1)
	body.meters.morale = 80.0
	var tomas := _keeper().body_of(TOMAS)
	body.global_position = tomas.global_position + Vector2(8.0, 0.0)
	tomas.interactable.use(body)
	assert_false(_member().state.statuses.has(STAY), "talked round")
	var paid: float = shell.session.body(1).meters.morale
	assert_lt(paid, 61.0, "for 20 morale")
	await _close_and_go_on()
	assert_true(shell.travel.on_last_island())
	assert_lte(shell.session.body(1).meters.morale, paid + 0.5, "the price stays paid")
	assert_false(_member().state.statuses.has(STAY), "and what it bought stays bought: he does not ask again")
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	tomas = _keeper().body_of(TOMAS)
	assert_eq(_keeper().staying_names(raft, tomas.global_position, 1, "es"), PackedStringArray(), "the raft's prompt names nobody")


func test_solo_whoever_still_asks_asks_again_in_a_kept_run() -> void:
	if not await _with_tomas_on_the_last_island():
		return
	await _close_and_go_on()
	assert_true(_member().state.statuses.has(STAY), "nobody insisted")
	assert_eq(_keeper().last_call, &"tomas_ask_stay_1", "and he says so")


# --- the words --------------------------------------------------------------------------------------------

func test_what_he_says_of_the_piling_holds_before_and_after_the_yes() -> void:
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", _npc(TOMAS).dialogue_id) as DialogueData).states:
		if state.state == &"call_sign_el_pilote":
			assert_false(state.lines[-1].text_es.contains("me quedo"), "he may have said that he comes")
			assert_false(state.lines[-1].text_en.contains("I'm staying"))


func test_ramon_under_the_eye_knows_the_traps_in_hand() -> void:
	var talk := _talk(RAMON)
	var body := _player()
	var state := StringName(WATCHED + "ramon_las_nasas_offer")
	assert_eq(talk.state_lines(state, 1, body)[0], &"ramon_watched_ramon_las_nasas_offer_1", "four traps in the shallows")
	body.inventory.add(&"nasa_de_ramon", 4)
	assert_eq(talk.state_lines(state, 1, body)[0], &"ramon_watched_ramon_las_nasas_offer_held_1", "they are in the player's hands")


func test_ramon_under_the_eye_knows_a_player_he_has_met() -> void:
	var talk := _talk(RAMON)
	var body := _player()
	var state := StringName(WATCHED + "ramon_la_nasa_done")
	assert_true(talk.state_lines(state, 1, body).has(&"ramon_watched_ramon_la_nasa_done_3"), "he teaches a stranger")
	body.known_by = {RAMON: 1}
	assert_true(talk.state_lines(state, 1, body).has(&"ramon_watched_ramon_la_nasa_done_b_3"), "and reminds whoever learnt it")


func test_the_senora_offers_no_trade_once_her_stories_are_told() -> void:
	shell = rig.shell()
	var record: RunRecord = shell.session.run_record
	var talk := _talk(SENORA)
	var body := shell.session.body(1)
	for flag: StringName in STORIES:
		assert_false(talk.state_lines(NpcTalk.GREET, 1, body)[0] == &"senora_del_cayo_greet_sin_cuentos_1", "a story is left")
		record.set_flag(flag)
	for known: int in 2:
		body.known_by = {SENORA: known}
		assert_eq(talk.state_lines(NpcTalk.GREET, 1, body)[0], &"senora_del_cayo_greet_sin_cuentos_1", "all three told by a friend")
		assert_eq(NpcChoices.offered(talk, &"senora_del_cayo_greet_sin_cuentos_2", body).size(), 0, "and nothing is asked for")


func test_marisol_refuses_the_dolphins_as_a_swim() -> void:
	var swim: Array[StringName] = _talk(MARISOL).state_lines(&"refuse_dolphins", 1)
	assert_false(swim.is_empty())
	assert_true(String(swim[0]).begins_with("marisol_refuse_binoculars_swim_"), "nobody asked her to climb on anything")
