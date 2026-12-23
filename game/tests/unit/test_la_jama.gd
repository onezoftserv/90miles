extends GutTest
## la-jama (npcs-dialogue "A companion's hunger", "Starving costs health", "Feeding a companion",
## "What a companion will not eat", "A hungry companion says so", "The companion state contract",
## "What a companion needs"; ui-shell "Companion badges"): the pure rules. Hunger drains at the
## players' rate times each companion's share of a ration; starving costs health and stops the
## healing; what a food gives and what a companion turns down come from the item's own data; the
## badge asks for food after water and before wounds and draws the hunger bar beside the thirst
## bar; the contract carries `hunger`; every companion has its lines in both languages.

const COMPANIONS: Array[StringName] = [&"papo", &"dayana", &"el_chino", &"yusnavy", &"tania", &"marisol", &"alfredo", &"tomas", &"ramon"]
const STATES: Array[StringName] = [CompanionKeeper.HUNGRY, CompanionKeeper.FED, CompanionKeeper.FOOD_FULL, CompanionKeeper.FOOD_REFUSED]
const SHARES: Dictionary[StringName, float] = {&"marisol": 1.25, &"tomas": 0.75}
const SURVIVAL: SurvivalTuning = preload("res://resources/survival_tuning.tres")
## A speech bubble's room (the call-out shows the hungry line over the head).
const BUBBLE_CHARS: int = 120

var tuning: CompanionBadgeTuning


func before_each() -> void:
	tuning = load(CompanionBadgeTuning.STANDARD_PATH) as CompanionBadgeTuning


func _npc(id: StringName) -> NpcData:
	return GameState.content.get_entry(&"npcs", id) as NpcData


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


# Steps `state` second by second for `seconds`, thirst kept full so only hunger tells.
func _live(state: CompanionState, block: CompanionData, seconds: int) -> void:
	for i: int in seconds:
		state.thirst = CompanionState.FULL
		CompanionVitals.step(state, block.flask_max, block, 1.0)


# --- the meter -------------------------------------------------------------------------------------

func test_every_companion_starts_full_and_drains_by_its_share() -> void:
	for id: StringName in COMPANIONS:
		var npc := _npc(id)
		assert_not_null(npc, "%s loads" % id)
		if npc == null:
			continue
		var block: CompanionData = npc.companion
		assert_true(block.has_meters, "%s has meters" % id)
		assert_eq(block.consumption_mult, SHARES.get(id, 1.0), "%s's share of a ration" % id)
		var state := CompanionState.starting(npc)
		assert_eq(state.hunger, CompanionState.FULL, "%s starts full" % id)
		_live(state, block, 100)
		assert_almost_eq(state.hunger, CompanionState.FULL - SURVIVAL.hunger_per_s * block.consumption_mult * 100.0, 0.001, "%s after 100 s" % id)


func test_a_full_companion_lasts_about_two_thousand_seconds() -> void:
	var npc := _npc(&"papo")
	var state := CompanionState.starting(npc)
	_live(state, npc.companion, 1990)
	assert_gt(state.hunger, 0.0, "not starving yet at 1,990 s")
	_live(state, npc.companion, 20)
	assert_eq(state.hunger, 0.0, "starving by 2,010 s")
	var marisol := CompanionState.starting(_npc(&"marisol"))
	_live(marisol, _npc(&"marisol").companion, 1610)
	assert_eq(marisol.hunger, 0.0, "eating for two, she empties by 1,600 s")


func test_starving_costs_health_and_nothing_heals() -> void:
	var npc := _npc(&"papo")
	var block: CompanionData = npc.companion
	var state := CompanionState.starting(npc)
	state.health = 50.0
	state.hunger = 0.0
	_live(state, block, 10)
	assert_almost_eq(state.health, 50.0 - block.starved_health_per_s * 10.0, 0.001, "0.1 a second, no healing")
	assert_eq(block.starved_health_per_s, 0.1)
	# Parched as well: both cost.
	state.health = 50.0
	state.thirst = 0.0
	CompanionVitals.step(state, 0.0, block, 10.0)
	assert_almost_eq(state.health, 50.0 - (block.starved_health_per_s + block.parched_health_per_s) * 10.0, 0.001, "parched stacks on it")
	# Fed, it heals as before.
	state.health = 50.0
	state.hunger = 50.0
	_live(state, block, 10)
	assert_almost_eq(state.health, minf(50.0 + block.health_regen_per_s * 10.0, state.max_health), 0.001, "fed, it heals")
	# Starving to the end.
	state.health = 0.5
	state.hunger = 0.0
	_live(state, block, 10)
	assert_false(state.alive, "starved to death")


func test_hunger_waits_on_a_dead_or_meterless_companion() -> void:
	var state := CompanionState.starting(_npc(&"papo"))
	state.alive = false
	CompanionVitals.step(state, 0.0, _npc(&"papo").companion, 100.0)
	assert_eq(state.hunger, CompanionState.FULL, "the dead do not get hungry")
	var block := CompanionData.new()
	block.has_meters = false
	var plain := CompanionState.new()
	plain.has_meters = false
	CompanionVitals.step(plain, 0.0, block, 100.0)
	assert_eq(plain.hunger, CompanionState.FULL, "no meters, no hunger")


# --- food ------------------------------------------------------------------------------------------

func test_a_food_gives_a_companion_what_it_gives_a_player() -> void:
	var gains: Dictionary[StringName, float] = {&"fish_cooked": 35.0, &"crab_cooked": 25.0, &"hutia_cooked": 40.0, &"mango": 20.0, &"guanabana": 25.0, &"sea_grapes": 5.0, &"coco": 5.0, &"fish_raw": 30.0}
	for id: StringName in gains:
		assert_not_null(_item(id), "%s exists" % id)
		assert_eq(CompanionVitals.food_gain(_item(id)), gains[id], "%s gives %d" % [id, gains[id]])
	for id: StringName in [&"rain_cup", &"machete", &"cloth"]:
		assert_eq(CompanionVitals.food_gain(_item(id)), 0.0, "%s is no food" % id)
	assert_eq(CompanionVitals.food_gain(null), 0.0)


func test_what_can_poison_or_hurt_is_turned_down() -> void:
	for id: StringName in [&"fish_raw", &"crab_raw", &"hutia_raw", &"turtle_eggs", &"hongo_playa"]:
		assert_true(CompanionVitals.harmful_food(_item(id)), "%s can poison or hurt" % id)
	for id: StringName in [&"fish_cooked", &"crab_cooked", &"turtle_eggs_cooked", &"mango", &"guanabana", &"sea_grapes", &"compota", &"canned_food"]:
		# Re-pinned (lo-que-dice-la-tarjeta): what a can holds is neither raw, rotten nor unknown, which is
		# all their refusals speak of, so they eat it. It was "canned_food can poison or hurt".
		assert_false(CompanionVitals.harmful_food(_item(id)), "%s is safe" % id)
	assert_false(CompanionVitals.harmful_food(null))
	# la-marea-roja: on a red-tide run the sea's food can poison a companion too.
	var record := RunRecord.new()
	record.set_flag(MareaRoja.FLAG)
	assert_true(CompanionVitals.harmful_food(_item(&"fish_cooked"), record), "red-tide fish is turned down")
	assert_false(CompanionVitals.harmful_food(_item(&"crab_cooked"), record), "crab stays safe in the red tide")


func test_the_numbers_are_data() -> void:
	var block := _npc(&"papo").companion
	assert_eq(block.start_hunger, 100.0)
	assert_eq(block.fed_full_at, 90.0)
	assert_eq(tuning.hunger_need_at, 30.0)
	assert_eq(tuning.hunger_ramp.resource_path, "res://assets/art/ui/ramp_hunger.png", "the Hambre bar's own ramp")
	assert_true(tuning.problems().is_empty(), "\n".join(tuning.problems()))
	var hud_text := HudText.load_default()
	assert_eq(hud_text.line(CompanionKeeper.FEED_PROMPT, "es") % "Papo", "Darle de comer a Papo")
	assert_eq(hud_text.line(CompanionKeeper.FEED_PROMPT, "en") % "Papo", "Feed Papo")


# --- the badge -------------------------------------------------------------------------------------

func test_the_badge_asks_for_food_after_water_and_before_wounds() -> void:
	var npc := _npc(&"papo")
	var block: CompanionData = npc.companion
	var state := CompanionState.starting(npc)
	state.statuses.clear()
	state.hunger = tuning.hunger_need_at + 1.0
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.NONE, "over the line: nothing")
	state.hunger = tuning.hunger_need_at
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.FOOD)
	assert_eq(CompanionNeed.line(state, block, tuning, "es"), "Tiene hambre")
	assert_eq(CompanionNeed.line(state, block, tuning, "en"), "Hungry")
	state.health = 10.0
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.FOOD, "food before wounds")
	state.thirst = tuning.thirst_need_at
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.WATER, "water before food")
	var plain := CompanionState.starting(npc)
	plain.has_meters = false
	plain.hunger = 0.0
	assert_ne(CompanionNeed.of(plain, block, tuning), CompanionNeed.Kind.FOOD, "no meters, no hunger shown")


func test_the_badge_draws_hunger_beside_thirst_in_the_same_row() -> void:
	var badge := CompanionBadge.new()
	badge.tuning = tuning
	add_child_autofree(badge)
	var rects: Array[Rect2] = badge.bar_rects()
	assert_eq(rects.size(), 3, "health, thirst, hunger")
	var health: Rect2 = rects[0]
	var thirst: Rect2 = rects[1]
	var hunger: Rect2 = rects[2]
	assert_eq([thirst.position.y, thirst.size.y], [hunger.position.y, hunger.size.y], "one row, one height")
	assert_gt(thirst.position.y, health.end.y - 0.001, "under the health bar")
	assert_eq(thirst.position.x, health.position.x, "thirst on the left")
	assert_eq(hunger.position.x, thirst.end.x + 1.0, "hunger a pixel after it")
	assert_eq(hunger.end.x, health.end.x, "and out to the health bar's end")
	assert_eq(thirst.size.x + 1.0 + hunger.size.x, health.size.x)
	var state := CompanionState.starting(_npc(&"papo"))
	state.hunger = 25.0
	badge.show_state(state, "Papo", CompanionNeed.Kind.FOOD, "Tiene hambre")
	assert_almost_eq(badge.hunger_share, 0.25, 0.001)
	assert_eq(badge.summary(), "Papo 100 100 Tiene hambre", "the row text keeps its form")
	state.alive = false
	badge.show_state(state, "Papo", CompanionNeed.Kind.GONE, "Ya no 'tá")
	assert_eq(badge.hunger_share, 0.0, "no bars for one who is gone")


# --- the contract ----------------------------------------------------------------------------------

func test_the_contract_carries_hunger_and_reads_full_without_it() -> void:
	assert_true(CompanionState.KEYS.has("hunger"))
	var state := CompanionState.starting(_npc(&"tomas"))
	state.hunger = 42.0
	assert_eq(state.to_dict()["hunger"], 42.0)
	assert_eq(CompanionState.from_variant(state.to_dict()).hunger, 42.0, "round trip")
	assert_eq(CompanionState.from_variant({"npc_id": "tomas"}).hunger, CompanionState.FULL, "an answer without it reads full")
	assert_eq(CompanionState.from_variant({"npc_id": "tomas", "hunger": 140.0}).hunger, CompanionState.FULL, "kept in range")
	assert_eq(CompanionState.from_variant({"npc_id": "tomas", "hunger": -5.0}).hunger, 0.0)
	assert_null(CompanionState.from_variant({"npc_id": "tomas", "hunger": "lots"}), "a bad answer")
	assert_null(CompanionState.from_variant({"npc_id": "tomas", "hunger": NAN}))
	assert_almost_eq(state.hunger_share(), 0.42, 0.001)


# --- the lines -------------------------------------------------------------------------------------

func test_every_companion_speaks_of_its_hunger_in_both_languages() -> void:
	for id: StringName in COMPANIONS:
		var talk := GameState.content.get_entry(&"dialogue", StringName("%s_talk" % id)) as DialogueData
		assert_not_null(talk, "%s_talk loads" % id)
		if talk == null:
			continue
		for state_id: StringName in STATES:
			var state: DialogueStateData = null
			for each: DialogueStateData in talk.states:
				if each.state == state_id:
					state = each
			assert_not_null(state, "%s has %s" % [id, state_id])
			if state == null:
				continue
			# con-otras-palabras: how many of each is test_con_otras_palabras.gd's.
			assert_gte(state.lines.size(), 2, "%s %s" % [id, state_id])
			for line: DialogueLineData in state.lines:
				assert_eq(line.speaker_id, id, "%s speaks as %s" % [line.id, id])
				for text: String in [line.text_es, line.text_en]:
					assert_false(text.is_empty(), "%s in both languages" % line.id)
				for text: String in [line.text_es, line.text_en, line.text_es_soft, line.text_en_soft]:
					assert_lte(text.length(), BUBBLE_CHARS, "%s fits a bubble" % line.id)
