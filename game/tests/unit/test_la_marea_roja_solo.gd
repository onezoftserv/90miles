extends GutTest
## la-marea-roja with exactly 1 player, offline: one run in five has a red tide on its reefs; there
## the seafood (cooked fish here) can poison, the player says the water smells of it, and any other
## island clears it.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")


func after_each() -> void:
	EffectApplier.roll = Callable()
	NetManager.leave()


func _layout(family: DataEnums.ChainFamily) -> IslandLayoutData:
	var layout := IslandLayoutData.new()
	layout.chain_family = family
	return layout


## The first run seed from 1 on that the tide strikes (or spares, with `strikes` false).
func _seed(strikes: bool) -> int:
	var tuning := MareaRoja.standard()
	for run_seed: int in range(1, 500):
		if tuning.strikes(run_seed) == strikes:
			return run_seed
	return 0


func _solo(run_seed: int) -> Array:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	session.world_state["run_seed"] = run_seed
	var body := session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.meters.hunger = 40.0
	return [session, body]


func _eat(body: PlayerBody, id: StringName) -> void:
	body.inventory.add(id, 1)
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			assert_true(ItemUser.use(body, i, 0), "eats the %s" % id)
			return
	fail_test("no %s in the strip" % id)


func test_about_one_run_in_five_and_never_seed_zero() -> void:
	var tuning := MareaRoja.standard()
	assert_false(tuning.strikes(0), "an island as drawn has no red tide")
	var hit: int = 0
	for run_seed: int in range(1, 1001):
		if tuning.strikes(run_seed):
			hit += 1
	assert_between(hit, 150, 250, "about a fifth of runs")


func test_only_the_reefs_carry_it() -> void:
	var tuning := MareaRoja.standard()
	var red: int = _seed(true)
	assert_true(tuning.covers(_layout(DataEnums.ChainFamily.REEF), red), "a reef on a red-tide run")
	assert_false(tuning.covers(_layout(DataEnums.ChainFamily.COAST), red), "not the coast cay")
	assert_false(tuning.covers(_layout(DataEnums.ChainFamily.REEF), _seed(false)), "not on a clean run")
	var secret := _layout(DataEnums.ChainFamily.REEF)
	secret.off_graph = true
	assert_false(tuning.covers(secret, red), "never an off-graph island")


func test_solo_on_a_red_reef_cooked_fish_can_poison() -> void:
	var parts: Array = await _solo(_seed(true))
	var session: CoopSession = parts[0]
	var body: PlayerBody = parts[1]
	MareaRoja.mark(session, _layout(DataEnums.ChainFamily.REEF))
	assert_true(session.run_record.has_flag(MareaRoja.FLAG), "the reef is under the red tide")
	EffectApplier.roll = func() -> float: return 0.5
	_eat(body, &"fish_cooked")
	assert_true(body.meters.has_status(DataEnums.Status.POISON), "red-tide fish poisons, cooked or not")
	assert_gt(body.meters.hunger, 40.0, "and still feeds")


func test_solo_off_the_red_reef_the_fish_is_clean() -> void:
	var parts: Array = await _solo(_seed(true))
	var session: CoopSession = parts[0]
	var body: PlayerBody = parts[1]
	MareaRoja.mark(session, _layout(DataEnums.ChainFamily.REEF))
	MareaRoja.mark(session, _layout(DataEnums.ChainFamily.COAST))
	assert_false(session.run_record.has_flag(MareaRoja.FLAG), "the next island clears it")
	EffectApplier.roll = func() -> float: return 0.0
	_eat(body, &"fish_cooked")
	assert_false(body.meters.has_status(DataEnums.Status.POISON))


func test_solo_crabs_stay_safe_in_the_red_tide() -> void:
	var parts: Array = await _solo(_seed(true))
	var session: CoopSession = parts[0]
	var body: PlayerBody = parts[1]
	MareaRoja.mark(session, _layout(DataEnums.ChainFamily.REEF))
	EffectApplier.roll = func() -> float: return 0.0
	_eat(body, &"crab_cooked")
	assert_false(body.meters.has_status(DataEnums.Status.POISON), "crab is not touched by the tide")


func test_solo_the_player_smells_it_once() -> void:
	var parts: Array = await _solo(_seed(true))
	var session: CoopSession = parts[0]
	var watch := MareaWatch.new()
	add_child_autofree(watch)
	watch.bind(session, CoopSession.HOST_ID, null)
	assert_eq(watch.last_line, "", "nothing before the tide")
	MareaRoja.mark(session, _layout(DataEnums.ChainFamily.REEF))
	watch.step()
	assert_string_contains(watch.last_line, "marea roja")
	watch.last_line = ""
	watch.step()
	assert_eq(watch.last_line, "", "said once")
	# palabra-de-balsero: the words speak of this cay, and the next reef has it too. un-texto-a-la-vez: read by then.
	var bubble := (parts[1] as PlayerBody).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "over their head")
	bubble.free()
	session.terrain = GridTerrain.new()
	watch.step()
	assert_string_contains(watch.last_line, "marea roja", "and once more on the next red reef")
	watch.last_line = ""
	MareaRoja.mark(session, _layout(DataEnums.ChainFamily.COAST))
	session.terrain = GridTerrain.new()
	watch.step()
	assert_eq(watch.last_line, "", "never where the water is clean")


# palabra-de-balsero: "ni pescao ni ostiones" left out two more that the tide poisons, and "hoy" was the whole stay.
func test_the_smell_names_what_the_tide_poisons_and_no_day() -> void:
	var lines: Array[PackedStringArray] = [HudText.load_default().lines[&"marea_roja_smell"]]
	for state: DialogueStateData in (load("res://resources/dialogue/voz_propia.tres") as DialogueData).states:
		if state.state == &"marea_roja_smell":
			for line: DialogueLineData in state.lines:
				lines.append(PackedStringArray([line.text_es, line.text_en]))
	assert_eq(lines.size(), 3)
	for line: PackedStringArray in lines:
		for word: String in ["pescao", "ostiones", "cobo", "langosta"]:
			assert_string_contains(line[0].to_lower(), word)
		for word: String in ["fish", "oysters", "conch", "lobster"]:
			assert_string_contains(line[1].to_lower(), word)
		assert_false(line[0].to_lower().contains("hoy") or line[1].contains("today"), "it lasts the whole stay")


# por-encima-de-lo-dicho: raw fish read "A veces veneno · A veces veneno", and cooked fish, safe on every
# other shore, warned of the red tide all year round.
func test_solo_the_food_line_says_the_risk_there_is_and_once() -> void:
	var parts: Array = await _solo(_seed(true))
	var session: CoopSession = parts[0]
	var body: PlayerBody = parts[1]
	assert_eq(_risks(&"fish_raw", body), 1, "raw fish, on any shore")
	assert_eq(_risks(&"fish_cooked", body), 0, "a cooked one is safe")
	body.background_id = &"pescador"
	assert_eq(_risks(&"fish_raw", body), 0, "the Pescador eats it raw")
	MareaRoja.mark(session, _layout(DataEnums.ChainFamily.REEF))
	assert_eq(_risks(&"fish_raw", body), 1, "but nobody eats the red tide's")
	body.background_id = &""
	assert_eq(_risks(&"fish_raw", body), 1, "both ways to it, said once")
	assert_eq(_risks(&"fish_cooked", body), 1, "the fire does not take it out")
	assert_eq(_risks(&"crab_cooked", body), 0)


# How many times a food's row and its card say "A veces veneno"; both must agree.
func _risks(id: StringName, body: PlayerBody) -> int:
	var item := GameState.content.get_entry(&"items", id) as ItemData
	var words := HudText.load_default()
	var row: String = EffectLine.text(item.uses[0], body, null, words, "es")
	var card: String = ItemCardText.build(item, null, body, load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning, words, "es").text()
	assert_eq(card.count("A veces veneno"), row.count("A veces veneno"), "%s: the card and the row" % id)
	return row.count("A veces veneno")
