extends GutTest
## yunior: the pure rules of the boy on the cay. His data (his own roll, half rations, found
## starving, a small flask, no seat, a short swim, sharks, El Niño), the roll outside the companion
## lot (the same for a seed, islands 2 to 5 or none, never counted toward its three), the boarding
## rule (the full turtle takes him, the long swim does not), the fear rule (a living reef shark or El
## Tigre within 6 tiles), the follow (his first feeder while they can be followed), the ending pick
## and his pages, and his lines in both languages.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const YUNIOR: StringName = &"yunior"
const TILE: float = 16.0

var npc: NpcData
var block: CompanionData


func before_each() -> void:
	npc = GameState.content.get_entry(&"npcs", YUNIOR) as NpcData
	block = npc.companion if npc != null else null


func test_he_is_content() -> void:
	assert_not_null(npc, "yunior.tres loads")
	if npc == null:
		return
	assert_eq(npc.age, 12)
	assert_eq(npc.presence, NpcData.Presence.STANDING)
	assert_eq(npc.dialogue_id, &"yunior_talk")
	var rule: NpcSpawnRuleData = npc.spawn_rules[0]
	assert_true(rule.own_roll, "his own roll")
	assert_almost_eq(rule.chance, 0.4, 0.0001)
	assert_eq([rule.min_island, rule.max_island], [2, 5], "any island after the first, before the last")
	assert_eq(rule.stand_terrains, [DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB] as Array[DataEnums.Terrain], "alone, hiding")
	assert_true(rule.route_id.is_empty(), "whatever the ways off")
	assert_eq(block.follow_mode, CompanionData.FollowMode.FIRST_FEEDER)
	assert_eq(block.max_health, 60.0)
	assert_eq(block.consumption_mult, 0.5, "half rations")
	assert_eq(block.start_hunger, 15.0, "found starving")
	assert_eq(block.flask_max, 40.0, "a small flask")
	var tania := GameState.content.get_entry(&"npcs", &"tania") as NpcData
	assert_eq(block.flask_fills, tania.companion.flask_fills, "it takes what the others' take")
	assert_eq(block.aura_id, &"company")
	assert_eq(block.seats, 0, "he fits anywhere")
	assert_eq(block.max_swim_tiles, 12, "he cannot swim far")
	assert_eq(block.left_behind_morale, -20.0)
	assert_eq(block.panic_creature_ids, [&"reef_shark", &"el_tigre"] as Array[StringName])
	assert_eq(block.panic_tiles, 6.0)
	assert_eq(block.panic_morale, -10.0)
	for id: StringName in block.panic_creature_ids:
		assert_not_null(GameState.content.get_entry(&"creatures", id), "%s is a creature" % id)
	assert_eq(npc.arrival_ending, DataEnums.Ending.EL_NINO, "his arrival picks El Niño")
	assert_eq(npc.ending_flags, [&"companion_yunior_alive", &"companion_yunior_left_behind"] as Array[StringName])
	assert_not_null(NpcLookData.frame_of(YUNIOR), "his figure, composed from the people parts")
	assert_not_null(GameState.content.get_entry(&"dialogue", &"yunior_libreta"), "his page in the libreta")
	var state := CompanionState.starting(npc)
	assert_eq(state.hunger, 15.0)
	assert_eq(state.health, 60.0)
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("yunior"), line)


# falta-en-la-lista: his rule names the cays with ground for him, so "Lo visto" sends nobody to look for him on another.
func test_his_rule_names_every_cay_with_dunes_or_scrub() -> void:
	var rule: NpcSpawnRuleData = npc.spawn_rules[0]
	var asked: Dictionary[StringName, bool] = {}
	for index: int in range(rule.min_island, rule.max_island + 1):
		for id: StringName in Journey.pool(index):
			if asked.has(id):
				continue
			asked[id] = true
			var cells: Dictionary[Vector2i, DataEnums.Terrain] = IslandLayout.build(IslandSource.resolve(id, index, 7)["layout"] as IslandLayoutData).terrain.cells
			var his: bool = cells.values().any(func(ground: DataEnums.Terrain) -> bool: return rule.stand_terrains.has(ground))
			assert_eq(rule.chain_ids.has(id) or rule.layout_ids.has(id), his, "%s: dunes or scrub" % id)
	assert_gt(asked.size(), 5, "every cay of the forks")


func test_his_own_roll_is_his_alone() -> void:
	assert_null(CompanionLot.lot_rule(npc), "he is not in the lot")
	assert_not_null(CompanionLot.own_rule(npc))
	assert_false(CompanionLot.counts(npc), "nor counted toward its three")
	for id: StringName in [&"dayana", &"el_chino", &"tania", &"papo", &"ramon"]:
		assert_null(CompanionLot.own_rule(GameState.content.get_entry(&"npcs", id) as NpcData), "%s does not roll on its own" % id)
	var stood: int = 0
	var islands: Dictionary[int, bool] = {}
	for run_seed: int in range(1, 401):
		assert_false(CompanionLot.plan_for(run_seed, GameState.content).has(YUNIOR), "never in the plan")
		var island: int = CompanionLot.own_island(run_seed, npc)
		assert_eq(CompanionLot.own_island(run_seed, npc), island, "the same seed, the same island")
		assert_true(island == -1 or (island >= 2 and island <= 5), "seed %d: island %d" % [run_seed, island])
		if island != -1:
			stood += 1
			islands[island] = true
	assert_between(float(stood) / 400.0, 0.3, 0.5, "about 4 runs in 10 meet him")
	assert_eq(islands.size(), 4, "on each island of his range in some run")
	assert_eq(CompanionLot.own_island(1, GameState.content.get_entry(&"npcs", &"dayana") as NpcData), -1, "a lot companion has no roll of its own")


func test_he_fits_anywhere_but_cannot_swim_far() -> void:
	var turtle := GameState.content.get_entry(&"routes", &"turtle") as RouteData
	var tania := GameState.content.get_entry(&"npcs", &"tania") as NpcData
	assert_true(CompanionKeeper.may_ride(block, turtle, turtle.capacity), "the full turtle still takes him")
	assert_false(CompanionKeeper.may_ride(tania.companion, turtle, turtle.capacity), "but not one who takes a seat")
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	assert_true(CompanionKeeper.may_ride(block, raft, raft.capacity), "nor the full raft")
	var swim := GameState.content.get_entry(&"routes", &"binoculars_swim") as RouteData
	assert_true(CompanionKeeper.swims_too_far(block, swim), "the long swim is beyond his 12 tiles")
	assert_false(CompanionKeeper.may_ride(block, swim, 1))
	assert_true(CompanionKeeper.refuses(block, swim), "and he says so as it leaves")
	assert_false(CompanionKeeper.swims_too_far(block, raft), "nobody swims a raft crossing")


func test_sharks_frighten_him() -> void:
	var shark := _creature(&"reef_shark", Vector2(5.0 * TILE, 0.0))
	var far_shark := _creature(&"reef_shark", Vector2(7.0 * TILE, 0.0))
	var tiger := _creature(&"el_tigre", Vector2(0.0, -2.0 * TILE))
	var crab := _creature(&"land_crab", Vector2(1.0 * TILE, 0.0))
	var dead := _creature(&"reef_shark", Vector2(2.0 * TILE, 0.0))
	dead.slain = true
	var all: Array[Node] = [shark, far_shark, tiger, crab, dead]
	var found: Array[Creature] = CompanionKeeper.panic_sources(block, Vector2.ZERO, all)
	assert_eq(found.size(), 2, "the shark and El Tigre within 6 tiles")
	assert_true(found.has(shark) and found.has(tiger))
	var tania := GameState.content.get_entry(&"npcs", &"tania") as NpcData
	assert_true(CompanionKeeper.panic_sources(tania.companion, Vector2.ZERO, all).is_empty(), "Tania fears no shark")
	assert_true(CompanionKeeper.panic_sources(null, Vector2.ZERO, all).is_empty())


func test_he_follows_his_first_feeder_while_they_can_be_followed() -> void:
	var keeper := CompanionKeeper.new()
	autofree(keeper)
	var member := CompanionKeeper.Member.new()
	member.npc = npc
	member.state = CompanionState.starting(npc)
	assert_null(keeper._feeder_of(member), "nobody fed him yet: the nearest player leads")
	var feeder := _player()
	member.feeder = feeder
	assert_eq(keeper._feeder_of(member), feeder, "the one who fed him")
	feeder.left_island = true
	assert_null(keeper._feeder_of(member), "gone from the island: the nearest player leads")
	feeder.left_island = false
	feeder.meters.dead = true
	assert_null(keeper._feeder_of(member), "dead: the nearest player leads")


func test_his_endings() -> void:
	var arrived: Dictionary[StringName, int] = {YUNIOR: EndingRoleData.NpcEndState.ARRIVED}
	assert_eq(EndingScene.arrival_of(arrived, GameState.content), DataEnums.Ending.EL_NINO, "he made it")
	var with_dayana: Dictionary[StringName, int] = {&"dayana": EndingRoleData.NpcEndState.ARRIVED, YUNIOR: EndingRoleData.NpcEndState.ARRIVED}
	assert_eq(EndingScene.arrival_of(with_dayana, GameState.content), DataEnums.Ending.EL_NINO, "whoever came with him")
	var died: Dictionary[StringName, int] = {&"dayana": EndingRoleData.NpcEndState.ARRIVED, YUNIOR: EndingRoleData.NpcEndState.DIED}
	assert_eq(EndingScene.arrival_of(died, GameState.content), EndingScene.NONE, "his death picks nothing")
	var chair: String = "En la silla vacía hay un teléfono con la pantalla rajada, puesto al sol pa' que cargue. No carga. «Bueno, pero el sol hay que aprovecharlo», diría Yunior."
	assert_has(_texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", died)), chair, "his phone on the empty chair")
	var left: Dictionary[StringName, int] = {YUNIOR: EndingRoleData.NpcEndState.LEFT_BEHIND}
	var solo: Array[String] = _texts(EndingScene.pages(DataEnums.Ending.SOLO, GameState.content, "en", left))
	assert_has(solo, "Back on the cay there's a goal made of two sticks, and a name in the sand: Yunior, number ten. Under it, the score: Yunior twelve, crabs one.", "Solo keeps the last trace he left")
	assert_does_not_have(_texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", arrived)), chair, "no chair while he is here")


func test_his_lines_in_both_languages() -> void:
	var dialogue := GameState.content.get_entry(&"dialogue", &"yunior_talk") as DialogueData
	assert_not_null(dialogue)
	if dialogue == null:
		return
	var states: Array[StringName] = []
	for state: DialogueStateData in dialogue.states:
		states.append(state.state)
		for line: DialogueLineData in state.lines:
			assert_false(line.text_es.is_empty() or line.text_en.is_empty(), String(line.id))
			for text: String in [line.text_es, line.text_en]:
				assert_false(text.contains("Messi"), "no real people: %s" % line.id)
			# Said over his head or in a bubble: they fit (the ending card's lines are not bubbles; en-la-cosa: nor the small talk).
			if state.state != &"greet" and state.state != NpcTalk.CHAT and not String(state.state).begins_with("ending_"):
				assert_lte(line.text_es.length(), 120, String(line.id))
				assert_lte(line.text_en.length(), 120, String(line.id))
	for wanted: StringName in [&"greet", &"ask_food", &"join", &"prompt", &"prompt_flask", &"chat", &"flask_filled", &"flask_full", &"flask_empty", &"hungry", &"fed", &"food_full", &"food_refused", &"shark_panic", &"refuse_vessel", &"ending_chair", &"ending_last_wall"]:
		assert_true(states.has(wanted), String(wanted))
	var talk := NpcTalk.new()
	talk.npc = npc
	talk.dialogue = dialogue
	assert_eq(talk.prompt_text("es"), "Hablar con Yunior")
	assert_eq(talk.form_text(&"prompt_flask", "en"), "Give Yunior water")


# A creature `id` at `at`, standing still (no world).
func _creature(id: StringName, at: Vector2) -> Creature:
	var creature := (load("res://scenes/creatures/creature.tscn") as PackedScene).instantiate() as Creature
	creature.data = GameState.content.get_entry(&"creatures", id) as CreatureData
	creature.health_left = float(creature.data.health)
	add_child_autofree(creature)
	creature.set_physics_process(false)
	creature.global_position = at
	creature.brain = CreatureBrain.new()
	return creature


func _player() -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	body.auto_advance = false
	return body


func _texts(pages: Array[Dictionary]) -> Array[String]:
	var found: Array[String] = []
	for page: Dictionary in pages:
		found.append(page["text"])
	return found
