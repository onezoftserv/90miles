extends GutTest
## candado-de-domino: the lock's sums and the box table as pure rules, and then exactly 1 player,
## offline, through the shell: a box and its clue stand on the table's islands, the clue reads in
## the sign note and names the code, a tap opens the dials, a wrong try is scored and silent, the
## right code opens the box quietly and drops the table's contents once; forcing it with a tool
## takes the tool verb's long hold and makes noise on the world's bus while it lasts.

const ISLAND: int = 4
const STEP_S: float = 1.0 / 60.0

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_candado_de_domino")
	rig.before()


func after_each() -> void:
	rig.after()


func _code(values: Array[int]) -> PackedInt32Array:
	return PackedInt32Array(values)


func test_the_locks_sums() -> void:
	assert_eq(DominoCode.roll(11, 3), DominoCode.roll(11, 3), "the same seed, the same code")
	var seen: Dictionary[String, bool] = {}
	for seed_value: int in 40:
		var code: PackedInt32Array = DominoCode.roll(seed_value, 3)
		assert_true(DominoCode.is_shaped(code, 3))
		seen[str(code)] = true
	assert_gt(seen.size(), 20, "codes differ by seed")
	assert_false(DominoCode.is_shaped(_code([1, 2]), 3), "too few dials")
	assert_false(DominoCode.is_shaped(_code([1, 2, 7]), 3), "a domino half has no seven")
	assert_false(DominoCode.is_shaped(_code([1, -1, 3]), 3))
	assert_eq(DominoCode.score(_code([6, 0, 3]), _code([6, 0, 3])), Vector2i(3, 0), "all in place")
	assert_eq(DominoCode.score(_code([6, 0, 3]), _code([6, 3, 1])), Vector2i(1, 1), "one in place, one out of place")
	assert_eq(DominoCode.score(_code([6, 0, 3]), _code([0, 3, 6])), Vector2i(0, 3))
	assert_eq(DominoCode.score(_code([6, 0, 3]), _code([1, 1, 1])), Vector2i(0, 0))
	assert_eq(DominoCode.score(_code([6, 6, 3]), _code([1, 6, 6])), Vector2i(1, 1), "each dial of the code counts once")
	assert_eq(DominoCode.clue(_code([6, 0, 3]), "%s, %s y %s", PackedStringArray(["cero", "uno", "dos", "tres", "cuatro", "cinco", "seis"])), "seis, cero y tres")
	assert_eq(DominoCode.clue(_code([6, 0, 3]), "%s y %s", PackedStringArray(["a", "b", "c", "d", "e", "f", "g"])), "", "a template needs one word a dial")


func test_the_table_is_data() -> void:
	var table := DominoBoxTable.standard()
	assert_gt(table.islands.size(), 0, "some islands hold a box")
	for index: int in table.islands:
		assert_true(index >= 1 and index <= Journey.island_count(), "island %d is on the journey" % index)
	assert_eq(table.pip_words_es.size(), DominoCode.FACES)
	assert_eq(table.pip_words_en.size(), DominoCode.FACES)
	assert_gt(table.clues_es.size(), 0)
	assert_eq(table.clues_es.size(), table.clues_en.size(), "every clue has its English")
	var digits := RegEx.create_from_string("[0-9]")
	for seed_value: int in 30:
		var code: PackedInt32Array = DominoCode.roll(seed_value, table.dials)
		for pick: int in table.clues_es.size():
			for pair: Array in [[table.clues_es[pick], table.pip_words_es], [table.clues_en[pick], table.pip_words_en]]:
				var line: String = DominoCode.clue(code, pair[0], pair[1])
				assert_false(line.is_empty(), "clue %d words a code of %d dials" % [pick, table.dials])
				if seed_value == 0:
					assert_lte(SignNote.wrap_count(line), SignNote.MAX_LINES, "the clue fits the sign note: %s" % line)
					assert_null(digits.search(line), "the clue is in words: %s" % line)
	assert_eq(table.loot_ids.size(), table.loot_counts.size())
	assert_eq(table.loot_ids.size(), table.loot_weights.size())
	for id: StringName in table.loot_ids:
		assert_not_null(GameState.content.get_entry(&"items", id), "%s is a real item" % id)
	var first: Array[Dictionary] = table.contents(5, GameState.content)
	assert_eq(first, table.contents(5, GameState.content), "the same seed, the same contents")
	assert_eq(first.size(), table.loot_picks)
	var ids: Dictionary[StringName, bool] = {}
	for entry: Dictionary in first:
		ids[entry["id"]] = true
		assert_gt(entry["count"], 0)
	assert_eq(ids.size(), first.size(), "different things")
	var kinds: Dictionary[StringName, bool] = {}
	for seed_value: int in 40:
		for entry: Dictionary in table.contents(seed_value, GameState.content):
			kinds[entry["id"]] = true
	assert_gt(kinds.size(), table.loot_picks, "boxes differ")
	# Forcing is loud enough for the shipped patrol's noise rule, and slower than any plain hold.
	var boat := GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData
	assert_gte(table.force_noise_tiles, boat.patrol.noise_alert_min_radius_tiles)
	var words := HudText.load_default()
	for key: StringName in [&"domino_title", &"domino_tried", &"domino_in_place", &"domino_out_of_place", &"domino_turn", &"domino_foot", &"domino_opened", &"domino_forced"]:
		assert_false(words.line(key, "es").is_empty(), "%s has Spanish" % key)
		assert_false(words.line(key, "en").is_empty(), "%s has English" % key)
		assert_lte(words.line(key, "es").replace("%s", "E").replace("%d", "3").length(), 40)
	assert_eq(words.prompt_verb(&"force_lock", "es"), "Forzar")
	assert_eq(words.prompt_verb(&"domino_lock", "en"), "Try")


func _on_the_box_island() -> GameShell:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	return shell


func _box_pickups(shell: GameShell, at: Vector2) -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.position == at:
			found[item.item_id] = found.get(item.item_id, 0) + item.count
	return found


func test_solo_the_box_and_its_clue_stand_on_the_tables_islands() -> void:
	var shell := rig.shell()
	var locks := NpcKeeper.of(shell.session).locks
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_null(locks.box(), "the sandbar has no box")
	await rig.go_to(shell, 3)
	assert_null(locks.box(), "nor the first reef")
	await rig.go_to(shell, ISLAND)
	var box := locks.box()
	var clue := locks.clue()
	assert_not_null(box, "island %d holds a box" % ISLAND)
	assert_not_null(clue, "and its clue")
	assert_eq(box.get_parent(), shell.session, "with the island's furniture")
	assert_false(box.opened)
	var built: IslandLayout = shell.island.built
	var reachable: Dictionary[Vector2i, bool] = built.reachable_from(built.landing_cells()[0])
	var box_cell := Vector2i((box.position / float(IslandLayout.TILE)).floor())
	var clue_cell := Vector2i((clue.position / float(IslandLayout.TILE)).floor())
	assert_true(reachable.has(box_cell) and reachable.has(clue_cell), "a player can walk to both")
	assert_ne(box_cell, clue_cell)
	assert_lte(Vector2(box_cell - clue_cell).length(), locks.table.clue_tiles.y, "the clue is found nearby")
	assert_false(NpcKeeper.of(shell.session).cells_taken().has(box_cell), "not where somebody stands")
	var under: Array[Vector2i] = IslandLayout.raft_ground(built.raft_site, StructureArt.land_side(built.terrain, built.raft_site))
	assert_eq(under.size(), IslandLayout.RAFT_TILES * 2, "the raft's own ground: its length by two")
	assert_false(under.has(box_cell) or under.has(clue_cell), "nor under the raft (el-palo-a-la-vista)")
	# The clue names the host's code, in words, in both languages.
	var code: PackedInt32Array = locks.code_of(ISLAND)
	assert_eq(code.size(), locks.table.dials)
	for value: int in code:
		assert_string_contains(clue.line("es"), locks.table.pip_words_es[value])
		assert_string_contains(clue.line("en"), locks.table.pip_words_en[value])
	# It reads in the sign note, like any sign.
	var body := shell.session.body(1)
	body.global_position = clue.global_position + Vector2(8.0, 0.0)
	shell.hud.prompt.tick(STEP_S)
	assert_same(shell.hud.prompt.target, clue)
	assert_eq(shell.hud.prompt.lines(), PackedStringArray(["[E] Mirar"]))
	shell.hud.sign_note.open(clue)
	assert_true(shell.hud.sign_note.is_open(), "the clue opens the sign note")
	shell.hud.sign_note.close()
	# A restart puts them on the same cells with the same code.
	var box_at: Vector2 = box.position
	await rig.go_to(shell, ISLAND + 1)
	assert_null(locks.box(), "the next reef has none")
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(locks.box().position, box_at)
	assert_eq(locks.code_of(ISLAND), code)


func test_solo_the_dials_score_a_try_and_the_code_opens_it_quietly() -> void:
	var shell := await _on_the_box_island()
	var locks := NpcKeeper.of(shell.session).locks
	var body := shell.session.body(1)
	var box := locks.box()
	var code: PackedInt32Array = locks.code_of(ISLAND)
	body.global_position = box.global_position
	shell.hud.prompt.tick(STEP_S)
	assert_same(shell.hud.prompt.target, box.interactable)
	assert_eq(shell.hud.prompt.lines(), PackedStringArray(["[E] Probar el candado"]))
	assert_eq(box.interactable.hold_time_for(body), 0.0, "a tap, with no tool in hand")
	# The tap opens the dials on this player's HUD; nothing pauses.
	box.interactable.use(body)
	assert_true(locks.panel.is_open())
	assert_true(shell.hud.list_open)
	assert_true(body.hud_holds_interact)
	assert_false(get_tree().paused)
	assert_eq(locks.panel.dials.size(), code.size())
	assert_true(Rect2(0.0, 0.0, 640.0, 360.0).encloses(locks.panel.panel_rect()))
	assert_eq(locks.panel.row_texts()[0], "Candado de dominó")
	# A wrong try: turn the dials to something that is not the code.
	var wrong := PackedInt32Array()
	for value: int in code:
		wrong.append(posmod(value + 1, DominoCode.FACES))
	var noises: int = shell.session.events.noise_count
	for index: int in wrong.size():
		for turn: int in wrong[index]:
			locks.panel.turn(1)
		var sent: bool = locks.panel.set_dial()
		assert_eq(sent, index == wrong.size() - 1, "the last dial sends the try")
	assert_eq(locks.last_score, DominoCode.score(code, wrong), "the host scores it")
	assert_lt(locks.last_score.x, code.size())
	assert_false(box.opened)
	assert_true(locks.panel.is_open(), "the panel stays for another try")
	assert_string_contains("\n".join(locks.panel.row_texts()), "En su sitio: %d" % locks.last_score.x)
	assert_eq(shell.session.events.noise_count, noises, "a wrong try makes no noise")
	# Too soon, out of shape, or out of reach: the host does nothing.
	locks.last_score = Vector2i(-1, -1)
	locks.send_try(code)
	assert_eq(locks.last_score, Vector2i(-1, -1), "one try at a time")
	locks.advance(locks.table.try_gap_s + 0.1)
	locks.send_try(PackedInt32Array([1, 2]))
	locks.send_try(PackedInt32Array([1, 2, 9]))
	assert_eq(locks.last_score, Vector2i(-1, -1), "a guess of the wrong shape is ignored")
	body.global_position = box.global_position + Vector2(8.0 * IslandLayout.TILE, 0.0)
	locks.send_try(code)
	assert_false(box.opened, "out of reach nothing opens")
	locks.panel.step(STEP_S)
	assert_false(locks.panel.is_open(), "walking away closes the dials")
	# The code, as the clue says it: the box opens without a sound and drops its contents.
	body.global_position = box.global_position
	box.interactable.use(body)
	locks.advance(locks.table.try_gap_s + 0.1)
	watch_signals(locks)
	for index: int in code.size():
		locks.panel.dials[index] = code[index]
	locks.panel.selected = code.size() - 1
	assert_true(locks.panel.set_dial())
	assert_true(box.opened, "the code opens it")
	assert_signal_emitted_with_parameters(locks, "box_opened", [ISLAND, false])
	assert_false(locks.panel.is_open())
	assert_false(box.interactable.enabled, "an open box takes no more presses")
	assert_eq(shell.session.events.noise_count, noises, "quietly")
	assert_eq(shell.hud.notice.shown_text(), "El candado cedió sin un ruido.")
	var expected: Dictionary[StringName, int] = {}
	for entry: Dictionary in locks.table.contents(hash(Vector2i(shell.travel.run_seed(), ISLAND)), GameState.content):
		expected[entry["id"]] = entry["count"]
	assert_eq(_box_pickups(shell, box.position), expected, "the table's contents lie at the box")
	# A restart of the island leaves it open and empty.
	await rig.go_to(shell, ISLAND + 1)
	shell.travel.restart()
	await wait_process_frames(2)
	assert_true(locks.box().opened, "still open")
	assert_true(_box_pickups(shell, locks.box().position).is_empty(), "and nothing drops twice")


func test_solo_forcing_it_is_slow_and_loud() -> void:
	var shell := await _on_the_box_island()
	var locks := NpcKeeper.of(shell.session).locks
	var body := shell.session.body(1)
	var box := locks.box()
	body.global_position = box.global_position
	PeopleRig.hold(body, &"pliers", 1)
	shell.hud.prompt.tick(STEP_S)
	assert_eq(shell.hud.prompt.lines(), PackedStringArray(["[E] Forzar candado (suena, 8 s)"]), "the tool in hand changes the verb, la-primera-pagina: and says how long")
	var hold_s: float = box.interactable.hold_time_for(body)
	assert_gte(hold_s, 6.0, "slowly")
	var uses_before: int = body.inventory.slots[body.held_slot].uses_left
	var noises: int = shell.session.events.noise_count
	watch_signals(locks)
	# The real hold: the intent's interact, counted by the host's InteractionHold, while the keeper
	# listens for it each tick.
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	var elapsed: float = 0.0
	while elapsed < hold_s * 0.5:
		body.advance(0.25)
		locks.step(0.25)
		elapsed += 0.25
	assert_false(box.opened, "half a hold opens nothing")
	var during: int = shell.session.events.noise_count - noises
	assert_gte(during, 2, "it is loud for as long as it lasts")
	assert_eq(shell.session.events.last_noise.source, DominoKeeper.NOISE_SOURCE)
	assert_eq(shell.session.events.last_noise.position, box.global_position)
	assert_eq(shell.session.events.last_noise.radius_tiles, locks.table.force_noise_tiles)
	# Letting go stops the noise, and the lock is as shut as before.
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	body.advance(0.25)
	locks.step(5.0)
	assert_eq(shell.session.events.noise_count - noises, during, "no hold, no noise")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	elapsed = 0.0
	while elapsed < hold_s + 0.5 and not box.opened:
		body.advance(0.25)
		locks.step(0.25)
		elapsed += 0.25
	assert_true(box.opened, "the whole hold breaks it open")
	assert_signal_emitted_with_parameters(locks, "box_opened", [ISLAND, true])
	assert_gt(shell.session.events.noise_count - noises, during)
	assert_eq(shell.hud.notice.shown_text(), "El candado saltó. Lo oyó medio cayo.")
	assert_false(_box_pickups(shell, box.position).is_empty(), "the same contents, the loud way")
	if uses_before > 0:
		assert_lt(body.inventory.slots[body.held_slot].uses_left, uses_before, "and the tool wears")
	# In sight and in reach, the patrol hears a noise this loud by its own rule.
	var patrol: PatrolData = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	var triggers := PatrolTriggers.new()
	triggers.use_numbers_of(patrol)
	var at: Vector2 = box.global_position / PatrolTriggers.TILE
	assert_true(triggers.noise_heard(at + Vector2(locks.table.force_noise_tiles - 1.0, 0.0), at, locks.table.force_noise_tiles, true))


# lo-que-hay-aqui: a run with two boxes reads two papers, whatever its seed.
func test_solo_no_two_boxes_of_a_run_have_the_same_paper() -> void:
	var table := DominoBoxTable.standard()
	assert_gte(table.clues_es.size(), table.islands.size(), "a paper for each box")
	for run_seed: int in [3, 7, 11]:
		var seen: Dictionary[int, bool] = {}
		for index: int in table.islands:
			var pick: int = DominoKeeper.paper_of(table, run_seed, index)
			assert_between(pick, 0, table.clues_es.size() - 1)
			assert_false(seen.has(pick), "seed %d, island %d: a paper of its own" % [run_seed, index])
			seen[pick] = true
	var first: Dictionary[int, bool] = {}
	for run_seed: int in 40:
		first[DominoKeeper.paper_of(table, run_seed, table.islands[0])] = true
	assert_eq(first.size(), table.clues_es.size(), "and every paper opens some run")
