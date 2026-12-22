extends GutTest
## agua-pa-todos (npcs-dialogue "Companions"): Dayana and El Chino carry a flask the party fills, as
## Papo does, so a recruit no longer dies of thirst at about 1,200 s with nothing a player can do.
## The pure rules (the flask's swigs keep them alive past that, what pours in, the company aura
## kept with a full or a dry flask, the badge asking for the flask), then one player, offline,
## through the real shell: hold a cup of rain out to Dayana, the prompt says so, the cup goes in,
## and she drinks.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const DAYANA: StringName = &"dayana"
const CHINO: StringName = &"el_chino"
const WATERS: Array[StringName] = [&"coco", &"rain_cup", &"still_cup", &"suero_casero", &"well_cup"]
const REEF: StringName = &"reef_traps"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const FRAME_S: float = 1.0 / 60.0
## Where a companion with no flask was dead (100 thirst at 0.1/s, then 100 health at 0.5/s).
const DRY_DEATH_S: int = 1250

var settings_path: String = UserTmp.path("test_agua_pa_todos_settings.cfg")
var shell: GameShell
var tuning: CompanionBadgeTuning


func before_each() -> void:
	tuning = load("res://resources/companion_badge_tuning.tres") as CompanionBadgeTuning


func after_each() -> void:
	Engine.time_scale = 1.0
	if shell != null:
		WeatherManager.stop()
		NetManager.leave()
		shell = null
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _npc(id: StringName) -> NpcData:
	return GameState.content.get_entry(&"npcs", id) as NpcData


# Steps `state` second by second for `seconds` and returns the flask left.
func _live(state: CompanionState, flask: float, block: CompanionData, seconds: int) -> float:
	for i: int in seconds:
		flask = CompanionVitals.step(state, flask, block, 1.0)
	return flask


# --- the pure rules --------------------------------------------------------------------------------

func test_both_carry_a_full_flask_from_the_start() -> void:
	for id: StringName in [DAYANA, CHINO]:
		var npc := _npc(id)
		assert_not_null(npc, "%s loads" % id)
		assert_gt(npc.companion.flask_max, 0.0, "%s carries a flask" % id)
		assert_eq(CompanionState.starting(npc).flask, 1.0, "%s starts with it full" % id)


func test_the_flask_keeps_them_alive_past_the_old_death() -> void:
	for id: StringName in [DAYANA, CHINO]:
		var block: CompanionData = _npc(id).companion
		var dry := CompanionState.starting(_npc(id))
		_live(dry, 0.0, block, DRY_DEATH_S)
		assert_false(dry.alive, "%s with a dry flask is dead by %d s, as before" % [id, DRY_DEATH_S])
		var kept := CompanionState.starting(_npc(id))
		var left: float = _live(kept, block.flask_max, block, DRY_DEATH_S)
		assert_true(kept.alive, "%s with a full flask is alive at %d s" % [id, DRY_DEATH_S])
		assert_gt(kept.thirst, 0.0, "%s is not parched yet" % id)
		assert_lt(left, block.flask_max, "%s drank from it" % id)


func test_every_water_pours_in_and_the_rum_does_not() -> void:
	for id: StringName in [DAYANA, CHINO]:
		var block: CompanionData = _npc(id).companion
		for water: StringName in WATERS:
			assert_gt(CompanionVitals.fill_of(block, water), 0.0, "%s takes %s" % [id, water])
			assert_lte(CompanionVitals.fill_of(block, water), block.flask_max, "never more than the flask holds")
			assert_not_null(GameState.content.get_entry(&"items", water), "%s exists" % water)
		assert_eq(CompanionVitals.fill_of(block, &"rum"), 0.0, "%s's flask is no place for rum" % id)


func test_a_full_or_a_dry_flask_keeps_their_company() -> void:
	for id: StringName in [DAYANA, CHINO]:
		var block: CompanionData = _npc(id).companion
		var state := CompanionState.starting(_npc(id))
		assert_eq(CompanionVitals.aura_of(state, block), &"company", "%s keeps company with a full flask" % id)
		state.flask = 0.0
		assert_true(state.flask_empty())
		assert_eq(CompanionVitals.aura_of(state, block), &"company", "%s keeps company with a dry one" % id)
	var chino := CompanionState.starting(_npc(CHINO))
	chino.afraid = true
	assert_eq(CompanionVitals.aura_of(chino, _npc(CHINO).companion), &"candela_de_noche", "his fear comes first")
	var papo := _npc(&"papo")
	var dry := CompanionState.starting(papo)
	dry.flask = 0.0
	assert_eq(CompanionVitals.aura_of(dry, papo.companion), &"pomo_vacio", "Papo's dry flask still sinks Ánimo")


func test_the_badge_asks_for_the_flask_then_for_water() -> void:
	var block: CompanionData = _npc(DAYANA).companion
	var state := CompanionState.starting(_npc(DAYANA))
	state.statuses.clear()
	state.flask = 0.0
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.FLASK)
	assert_eq(CompanionNeed.line(state, block, tuning, "es"), "El pomo vacío")
	state.thirst = tuning.thirst_need_at
	assert_eq(CompanionNeed.line(state, block, tuning, "es"), "Tiene sed", "thirst first")


func test_their_flask_lines_are_spanish_first_with_english() -> void:
	for id: StringName in [DAYANA, CHINO]:
		var talk := GameState.content.get_entry(&"dialogue", StringName("%s_talk" % id)) as DialogueData
		assert_not_null(talk, "%s_talk loads" % id)
		for state_id: StringName in [CompanionKeeper.FLASK_FILLED, CompanionKeeper.FLASK_FULL, CompanionKeeper.FLASK_EMPTY, CompanionKeeper.PROMPT_FLASK]:
			var state: DialogueStateData = null
			for each: DialogueStateData in talk.states:
				if each.state == state_id:
					state = each
			assert_not_null(state, "%s has %s" % [id, state_id])
			if state == null:
				continue
			assert_false(state.lines.is_empty(), "%s %s has lines" % [id, state_id])
			for line: DialogueLineData in state.lines:
				assert_false(line.text_es.is_empty(), "%s Spanish" % line.id)
				assert_false(line.text_en.is_empty(), "%s English" % line.id)
				assert_lte(line.text_es.length(), 120, "%s fits a bubble" % line.id)


# --- one player, offline, through the real shell ---------------------------------------------------

# The first run seed whose lot stands Dayana somewhere, and her island.
func _seed() -> Vector2i:
	for run_seed: int in range(1, 200):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		if plan.has(DAYANA):
			return Vector2i(run_seed, plan[DAYANA])
	return Vector2i.ZERO


func test_solo_a_cup_of_rain_goes_in_her_flask_and_she_drinks() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var lot: Vector2i = _seed()
	assert_gt(lot.x, 0, "a seed stands her somewhere")
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = lot.x
	var island: GeneratedIsland = ReefSamples.dressed(shell.travel.run_seed(), lot.y)
	shell.session.travel_to(String(REEF), lot.y, island.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var standing := NpcKeeper.of(shell.session).body_of(DAYANA)
	assert_not_null(standing, "the lot stood her on island %d" % lot.y)
	if standing == null:
		return
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	assert_true(PeopleRig.say_yes(body, standing), "she asks, and the lone player says yes")
	await wait_process_frames(2)
	var keeper := CompanionKeeper.of(shell.session)
	var dayana := keeper.body_of(DAYANA)
	assert_not_null(dayana, "one talk and she joins")
	if dayana == null:
		return
	var member: CompanionKeeper.Member = keeper.members[DAYANA]
	var block: CompanionData = member.npc.companion
	assert_eq(member.flask, block.flask_max, "she joins with a full flask")
	# The flask runs dry and she is thirsty.
	member.flask = 0.0
	member.state.flask = 0.0
	member.state.thirst = 30.0
	dayana.show_state(member.state)
	dayana.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	assert_true(AnimoAuras.around(body).has(&"company"), "a dry flask keeps her company")
	# A cup of rain held out: the prompt says it, and the cup goes in.
	body.inventory.add(&"rain_cup", 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"rain_cup":
			body.held_slot = index
	assert_eq(keeper.prompt_for(dayana, body, "es"), "Darle agua a Dayana")
	dayana.interactable.use(body)
	assert_eq(body.inventory.count_id(&"rain_cup"), 0, "the cup is poured in")
	assert_almost_eq(member.flask, CompanionVitals.fill_of(block, &"rain_cup"), 0.001)
	var talk := NpcKeeper.of(shell.session)
	assert_true(String(talk.last_heard[0]).begins_with("dayana_flask_filled"), "she thanks the lone balsero")
	# She drinks it down to above her line, and the flask shows what is left.
	for i: int in 3:
		keeper._physics_process(FRAME_S)
	assert_gt(member.state.thirst, block.flask_sip_below, "she drank")
	assert_lt(member.flask, CompanionVitals.fill_of(block, &"rain_cup"), "from the flask")
	assert_false(CompanionState.of_node(dayana).flask_empty())
	# A full flask takes no more: the cup stays in hand.
	member.flask = block.flask_max
	member.state.flask = 1.0
	dayana.show_state(member.state)
	body.inventory.add(&"coco", 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"coco":
			body.held_slot = index
	assert_ne(keeper.prompt_for(dayana, body, "es"), "Darle agua a Dayana", "no pouring into a full flask")
	dayana.interactable.use(body)
	assert_eq(body.inventory.count_id(&"coco"), 1, "nothing taken")
	assert_eq(talk.last_heard, [&"dayana_flask_full"] as Array[StringName])
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
