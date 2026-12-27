extends GutTest
## first-voices through the shell with exactly 1 player, offline (no hosting, no port, no second
## peer): Ramón stands on island 3 only, beside the lobster traps; the prompt names him in reach; a
## held interact talks; the first talk plays the intro and later talks rotate; the favour takes 2
## driftwood and pays a lobster and 2 rope once, and is refused with his own line without them;
## nothing that hunts players sees him; the libreta gains his line once; nothing pauses.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RAMON: StringName = &"ramon"
const REEF: StringName = &"reef_traps"
const COAST: StringName = &"coast_cay"
const RUN_SEED: int = 7
const STEP_S: float = 1.0 / 60.0
## Where the player stands to talk to him: half a tile south of him. Re-pinned 2026-12-14
## (lo-que-flota): the reef's new finds moved its pickups, and on run seed 7 a trap's rope now lies
## one tile east of him, nearer than he is from half a tile east.
const BESIDE: Vector2 = Vector2(0.0, 8.0)

var settings_path: String = UserTmp.path("test_first_voices_solo_settings.cfg")


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	# No creatures unless a test asks: a patrol's capture is another spec's rule.
	shell.island.with_creatures = false
	return shell


func _go(shell: GameShell, id: StringName) -> void:
	shell.travel.travel(id)
	await wait_process_frames(2)


# The run on its first reef (island 3), the libreta's arrival card put away.
func _on_the_reef() -> GameShell:
	var shell := _shell()
	await _go(shell, COAST)
	await _go(shell, REEF)
	LibretaKeeper.of(shell.session).card.clear()
	return shell


func _ramon(shell: GameShell) -> NpcBody:
	return NpcKeeper.of(shell.session).body_of(RAMON)


# The host's completed hold on his talk point, as InteractionHold ends it.
func _talk(shell: GameShell) -> Array[StringName]:
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	body.global_position = _ramon(shell).global_position + BESIDE
	_ramon(shell).interactable.use(body)
	var heard: Array[StringName] = keeper.last_heard.duplicate()
	keeper.panel.close()
	return heard


func test_he_stands_on_island_three_only_beside_the_traps() -> void:
	var shell := _shell()
	var keeper := NpcKeeper.of(shell.session)
	assert_not_null(keeper, "the run has its NPC keeper")
	assert_null(_ramon(shell), "not on the sandbar")
	await _go(shell, COAST)
	# las-botellas, 2026-12-16: the coast cay's new wall slogan changed its island hash, so seed 7
	# now rolls his cove (la-caleta, 40%): there he stands by La Esperanza II, nowhere else on it.
	if IslandRoutes.offered_ids(ChainVariants.layout_on(shell.session)).has(&"esperanza_ii"):
		assert_not_null(_ramon(shell), "on the coast cay only by his rolled cove")
	else:
		assert_null(_ramon(shell), "not on the coast cay")
	await _go(shell, REEF)
	assert_eq(shell.travel.history.current_index(), 3)
	var ramon := _ramon(shell)
	assert_not_null(ramon, "on the first reef")
	assert_eq(ramon.get_parent(), shell.session, "in the session, with the island's furniture")
	# 2026-12-12, la-tabla and el-almendron: the reef's route draws moved, and seed 7's first reef now
	# offers the wreck, so Papo stands there too; only Ramón is counted.
	var ramones: int = 0
	for node: Node in get_tree().get_nodes_in_group(NpcBody.GROUP):
		if node is NpcBody and (node as NpcBody).data != null and (node as NpcBody).data.id == RAMON:
			ramones += 1
	assert_eq(ramones, 1, "one Ramón")
	var chain := GameState.content.get_entry(&"chains", REEF) as ChainData
	var island: GeneratedIsland = IslandSource.generated_island(chain, 3, RUN_SEED, GameState.content)
	var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, &"lobster_traps")
	assert_ne(anchor, NpcPlacement.NO_CELL)
	assert_eq(ramon.position, IslandLayout.cell_center(NpcPlacement.cell_for(shell.island.built, anchor)), "beside the lobster traps")
	assert_lte(ramon.position.distance_to(IslandLayout.cell_center(anchor)), 6.0 * IslandLayout.TILE)
	assert_not_null(ramon.sprite.texture, "drawn")
	await _go(shell, REEF)
	assert_eq(shell.travel.history.current_index(), 4)
	assert_null(_ramon(shell), "not on the second reef: one reef a run")
	# Re-pinned 2026-12-10 (trade): the second reef is no longer empty of people. Mirta, a trader,
	# stands there; the rule this test keeps is that Ramón does not.
	for node: Node in get_tree().get_nodes_in_group(NpcBody.GROUP):
		assert_ne((node as NpcBody).data.id, RAMON, "nobody on the second reef is Ramón")


func test_a_restart_of_his_island_keeps_him() -> void:
	var shell := await _on_the_reef()
	var at: Vector2 = _ramon(shell).position
	await _go(shell, REEF)
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 3, "back on the first reef")
	assert_not_null(_ramon(shell))
	assert_eq(_ramon(shell).position, at, "on the same cell")


func test_the_prompt_names_him_in_reach_and_a_hold_talks() -> void:
	var shell := await _on_the_reef()
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	var ramon := _ramon(shell)
	body.global_position = ramon.global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	shell.hud.prompt.tick(STEP_S)
	assert_ne(shell.hud.prompt.target, ramon.interactable, "out of reach: no prompt on him")
	body.global_position = ramon.global_position + BESIDE
	shell.hud.prompt.tick(STEP_S)
	assert_same(shell.hud.prompt.target, ramon.interactable)
	assert_eq(shell.hud.prompt.lines(), PackedStringArray(["[E] Hablar con Ramón"]))
	assert_gt(ramon.interactable.hold_time_s, 0.0, "a hold, not a tap")
	# The real hold: the intent's interact, counted by the host's InteractionHold.
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	body.advance(ramon.interactable.hold_time_s * 0.5)
	assert_false(keeper.panel.is_open(), "half a hold says nothing")
	body.advance(ramon.interactable.hold_time_s * 0.6)
	assert_true(keeper.panel.is_open(), "the hold opens the talk")
	assert_eq(keeper.panel.shown_name(), "Ramón")
	assert_eq(keeper.panel.shown_id(), &"ramon_greet_1")
	assert_not_null(keeper.panel.shown_portrait())
	assert_true(body.hud_holds_interact, "a press now belongs to the panel")
	assert_false(get_tree().paused, "the world keeps running")
	shell.hud.prompt.tick(STEP_S)
	assert_false(shell.hud.prompt.visible, "no prompt under the talk")
	assert_true(Rect2(0.0, 0.0, 640.0, 360.0).encloses(keeper.panel.panel_rect()), "the card is on screen")
	assert_lte(keeper.panel.panel_rect().end.y, 302.0, "above the inventory band")


func test_the_first_talk_plays_the_intro_then_later_talks_rotate() -> void:
	var shell := await _on_the_reef()
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	watch_signals(keeper)
	body.global_position = _ramon(shell).global_position + BESIDE
	_ramon(shell).interactable.use(body)
	var intro: Array[StringName] = keeper.last_heard.duplicate()
	assert_between(intro.size(), 5, 7, "5 to 7 lines")
	assert_eq(intro[0], &"ramon_greet_1")
	assert_eq(intro[3], &"ramon_greet_4", "he asks about the blue raft")
	assert_eq(intro[-1], &"ramon_la_nasa_offer_2")
	assert_signal_emitted_with_parameters(keeper, "heard", [RAMON, intro, true])
	# The panel paces them: each line stays its hold, a press shows it whole and a second goes on.
	var panel := keeper.panel
	var first_text: String = DeathLines.text(keeper.talk_of(RAMON).line(intro[0]), "es")
	assert_eq(panel.shown_text(), first_text)
	assert_almost_eq(panel.hold_s(), CaptureScene.hold_s(first_text), 0.001, "1 s and 1 s per 15 characters")
	panel.step(0.1)
	assert_eq(panel.revealed_chars(), 4, "40 characters a second")
	panel.press()
	assert_eq(panel.revealed_chars(), first_text.length(), "a press shows the whole line")
	assert_eq(panel.shown_id(), intro[0])
	panel.press()
	assert_eq(panel.shown_id(), intro[1], "the next press goes to the next line")
	panel.step(panel.hold_s() + 0.01)
	assert_eq(panel.shown_id(), intro[2], "a line left alone goes on by itself")
	for left: int in intro.size():
		panel.press()
		panel.press()
	assert_false(panel.is_open(), "it closes after the last line")
	shell.hud.prompt.tick(STEP_S)
	assert_false(body.hud_holds_interact and Input.is_action_pressed(&"interact"))
	# Later talks: one line of the rotation and his closing line, a new one each time.
	var seen: Array[StringName] = []
	for visit: int in 7:
		var later: Array[StringName] = _talk(shell)
		assert_eq(later.size(), 2)
		assert_false(seen.has(later[0]), "talk %d is a new line" % (visit + 2))
		seen.append(later[0])
	assert_eq(_talk(shell)[0], seen[0], "then the rotation starts again")
	assert_false(keeper.talk_of(RAMON).quest_done)


func test_walking_away_ends_the_talk() -> void:
	var shell := await _on_the_reef()
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	body.global_position = _ramon(shell).global_position + BESIDE
	_ramon(shell).interactable.use(body)
	keeper.panel.step(0.1)
	assert_true(keeper.panel.is_open())
	body.global_position = _ramon(shell).global_position + Vector2(NpcTalkPanel.LEAVE_PX + 8.0, 0.0)
	keeper.panel.step(0.1)
	assert_false(keeper.panel.is_open(), "more than 3 tiles away")
	assert_true(keeper.met(RAMON), "he was met all the same")


func test_without_the_wood_he_refuses_with_his_own_line() -> void:
	var shell := await _on_the_reef()
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	_talk(shell)
	body.inventory.add(&"driftwood", 1)
	var before: Dictionary[StringName, int] = CaptureScene.item_counts(body.inventory)
	var heard: Array[StringName] = _talk(shell)
	assert_eq(heard[-1], &"ramon_la_nasa_active_1")
	assert_eq(keeper.talk_of(RAMON).line(heard[-1]).text_es, "Sin los dos palos no arreglo ni una jaula de grillos.")
	assert_eq(CaptureScene.item_counts(body.inventory), before, "nothing is taken and nothing is paid")
	assert_false(keeper.talk_of(RAMON).quest_done)
	assert_false(shell.session.run_record.has_flag(&"ramon_la_nasa_done"))
	shell.hud.prompt.tick(STEP_S)
	assert_eq(shell.hud.prompt.lines(), PackedStringArray(["[E] Hablar con Ramón"]), "one piece is not the favour")


func test_the_favour_takes_the_wood_and_pays_once() -> void:
	var shell := await _on_the_reef()
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	watch_signals(keeper)
	body.inventory.add(&"driftwood", 3)
	shell.hud.prompt.tick(STEP_S)
	var intro: Array[StringName] = _talk(shell)
	assert_eq(intro[0], &"ramon_greet_1", "he introduces himself first")
	assert_eq(body.inventory.count_id(&"driftwood"), 3, "and takes nothing before he has asked")
	body.global_position = _ramon(shell).global_position + BESIDE
	shell.hud.prompt.tick(STEP_S)
	assert_eq(shell.hud.prompt.lines(), PackedStringArray(["[E] Darle la madera a Ramón"]), "the prompt says what the hold will do")
	var rope: int = body.inventory.count_id(&"rope")
	var paid: Array[StringName] = _talk(shell)
	# Re-pinned 2026-12-10 (recetas-de-oficio): Ramón also teaches salting the catch, in one more line.
	# Re-pinned 2026-12-13 (las-nasas): and asks for his four traps right after.
	assert_eq(paid, [&"ramon_la_nasa_done_1", &"ramon_la_nasa_done_2", &"ramon_la_nasa_done_teach", &"ramon_la_nasa_done_3", &"ramon_las_nasas_offer_1", &"ramon_las_nasas_offer_2"] as Array[StringName])
	assert_eq(body.inventory.count_id(&"driftwood"), 1, "2 driftwood taken")
	assert_eq(body.inventory.count_id(&"lobster"), 1, "a lobster")
	assert_eq(body.inventory.count_id(&"rope"), rope + 2, "and 2 rope")
	assert_true(keeper.talk_of(RAMON).quest_done, "one player did it alone")
	assert_true(shell.session.run_record.has_flag(&"ramon_la_nasa_done"))
	assert_signal_emitted_with_parameters(keeper, "quest_changed", [RAMON, true])
	# Once a run: more wood buys nothing more, and his farewell is another line.
	body.inventory.add(&"driftwood", 2)
	var after: Array[StringName] = _talk(shell)
	# Re-pinned 2026-12-13 (las-nasas): it talks of the traps still out.
	assert_eq(after[-1], &"ramon_las_nasas_active_1", "his farewell changed")
	assert_eq(body.inventory.count_id(&"driftwood"), 3, "nothing more is taken")
	assert_eq(body.inventory.count_id(&"lobster"), 1, "and nothing more is paid")
	shell.hud.prompt.tick(STEP_S)
	assert_eq(shell.hud.prompt.lines(), PackedStringArray(["[E] Hablar con Ramón"]))


func test_a_reward_that_does_not_fit_lies_at_his_feet() -> void:
	var shell := await _on_the_reef()
	var body := shell.session.body(1)
	_talk(shell)
	# Every slot full of something else but the two that hold the wood.
	body.inventory.add(&"driftwood", 2)
	var fillers: Array[StringName] = [&"coco", &"conch", &"cloth", &"nails", &"dry_grass", &"hardwood", &"resin", &"mango", &"noni", &"aloe", &"oysters", &"hicaco"]
	for id: StringName in fillers:
		while body.inventory.add(id, 1) > 0:
			pass
	var lobsters_before: int = body.inventory.count_id(&"lobster")
	_talk(shell)
	var on_ground: Dictionary[StringName, int] = {}
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.position.distance_to(_ramon(shell).position) < 1.0:
			on_ground[item.item_id] = on_ground.get(item.item_id, 0) + item.count
	var lobster: int = body.inventory.count_id(&"lobster") - lobsters_before + on_ground.get(&"lobster", 0)
	assert_eq(lobster, 1, "the lobster is paid, in hand or on the sand")
	assert_true(NpcKeeper.of(shell.session).talk_of(RAMON).quest_done)


func test_nothing_that_hunts_players_sees_him() -> void:
	var shell := await _on_the_reef()
	var ramon := _ramon(shell)
	assert_null((ramon as Node) as PlayerBody, "not a player body")
	assert_false(ramon.is_in_group(PlayerBody.GROUP), "not in the players' group creatures read")
	assert_false(ramon.is_in_group(PlayerBody.FIRE_GROUP))
	assert_false(ramon.has_node(^"SurvivalMeters") or ramon.get(&"meters") != null, "no meters: he cannot be hurt")
	var world := CreatureWorld.new()
	for found: PlayerBody in world.players():
		assert_ne(found as Node, ramon as Node)
	assert_eq(world.players().size(), 1, "creatures see the one player")
	assert_eq(world.all_players().size(), 1, "and patrols too")
	assert_eq(CaptureRules.members_of(shell.session).size(), 1, "the capture rules count the player alone")
	assert_eq(shell.session.peer_ids().size(), 1)


func test_the_libreta_gains_his_line_once() -> void:
	var shell := await _on_the_reef()
	var keeper := NpcKeeper.of(shell.session)
	var libreta := LibretaKeeper.of(shell.session)
	var body := shell.session.body(1)
	var before: int = libreta.book().entries.size()
	watch_signals(libreta)
	body.global_position = _ramon(shell).global_position + BESIDE
	_ramon(shell).interactable.use(body)
	assert_eq(libreta.book().entries.size(), before, "nothing while he is still talking")
	keeper.panel.close()
	assert_eq(libreta.book().entries.size(), before + 1, "one line after the first talk")
	var entry: Dictionary = libreta.book().entries[-1]
	var pool := DeathLines.from_catalog(GameState.content, &"ramon_libreta")
	var expected := pool.line_for(&"met", RUN_SEED + body.look_slot, 0)
	assert_eq(entry["id"], expected.id, "picked from the run seed and the player's slot")
	assert_eq(entry["es"], expected.text_es)
	assert_eq(entry["en"], expected.text_en)
	assert_eq(entry["index"], 3)
	assert_eq(entry["mile"], Journey.mile_at(3))
	assert_eq(entry["note"], &"npc_ramon")
	assert_signal_emit_count(libreta, "line_written", 1)
	assert_eq(libreta.card.text_shown(), expected.text_es, "shown on the libreta's card")
	for visit: int in 3:
		_talk(shell)
	assert_eq(libreta.book().entries.size(), before + 1, "later talks write nothing")
	assert_true(libreta.book().has_entry(3), "the island's own line is still its line")
	# The next reef still writes its own line.
	await _go(shell, REEF)
	assert_eq(libreta.book().entries.size(), before + 2)
	assert_eq(libreta.book().entries[-1]["index"], 4)


func test_a_new_run_remembers_nothing() -> void:
	var shell := await _on_the_reef()
	var body := shell.session.body(1)
	_talk(shell)
	body.inventory.add(&"driftwood", 2)
	_talk(shell)
	assert_true(NpcKeeper.of(shell.session).talk_of(RAMON).quest_done)
	shell.back_to_title()
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	var keeper := NpcKeeper.of(shell.session)
	assert_false(keeper.met(RAMON), "a new run has not met him")
	assert_false(keeper.talk_of(RAMON).quest_done, "and owes him nothing")
	await _go(shell, COAST)
	await _go(shell, REEF)
	assert_eq(_talk(shell)[0], &"ramon_greet_1", "he introduces himself again")
