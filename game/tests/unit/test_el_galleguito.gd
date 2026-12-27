extends GutTest
## el-galleguito: the shipped gull of the last crossing (creatures-ai "Final gull", "The final gull's
## lines", "A perch rider's theft reaches every peer"; content-data "Perch lines on a creature";
## art-pass "The galleguito's frames").
##
## - the shipped file rides every final crossing once a run with the spec's numbers, its counters,
##   its words, its frames, its art entry and its libreta note
## - the content check reports perch lines that would never be said or are half written
## - a theft is counted with the peer it robbed
## - the watch says each line by the right player: the rider once, a witness a moment later, the
##   robbed at each theft, the rider after the dropping time (clean with clean speech); it hears
##   nothing of a gull already perched; a line waits for a bubble and a screen
## Riders are offline bodies on a crossing rig; one rider unless a test says otherwise.

const GULL: StringName = &"galleguito"
const FLAG: StringName = &"galleguito_a_bordo"
const FEATHER: StringName = &"pluma_galleguito"
const STEP_S: float = 0.1
const F := DataEnums.ChainFamily
const B := DataEnums.DistanceBand
const RIDER_ES: String = "Una gaviota se me sentó en la cabeza como si tuviera visa."
const SEEN_ES: String = "No lo espantes. Si un pájaro de costa se monta aquí, es que la costa 'tá cerca."
const THEFT_ES: String = "¡Oye, que eso era mío! ...Bueno. Peaje es peaje."
const DROPPING_ES: String = "¡Me cagó el galleguito! ...Bueno, dicen que es buena suerte."
const DROPPING_SOFT_ES: String = "¡Me ensució el galleguito! ...Bueno, dicen que es buena suerte."

var watch: PerchWatch


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Habla.soft = false


func after_each() -> void:
	Habla.soft = false
	NetManager.leave()


func _data() -> CreatureData:
	return GameState.content.get_entry(&"creatures", GULL) as CreatureData


# A final crossing of 200 s with `players` riders at morale 50, `food[i]` coconuts on rider i + 1,
# the shipped galleguito riding along (the coast band, so no other crossing creature comes) and a
# watch bound to the session. `sure_theft` makes every theft roll take.
func _crossing(players: int = 1, food: Array[int] = [], sure_theft: bool = false) -> CrossingCreatures:
	var session := CrossingRig.make_session(self, players)
	var ids: Array[int] = []
	for id: int in range(1, players + 1):
		ids.append(id)
	var crossing := CrossingRig.launch_on(session, &"raft", ids, 100.0, 200.0)
	for index: int in players:
		var body := crossing.body_of(index + 1)
		body.meters.morale = 50.0
		body.held_slot = ToolVerbs.NO_SLOT
		if index < food.size() and food[index] > 0:
			body.inventory.add(&"coco", food[index])
	var riders := CrossingCreatures.attach(crossing, F.FINAL, B.COAST)
	var gull := _gull(riders)
	if sure_theft and gull != null:
		var sure := gull.data.duplicate() as CreatureData
		sure.steal_chance = 1.0
		gull.data = sure
	watch = PerchWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session)
	return riders


func _gull(riders: CrossingCreatures) -> Creature:
	for creature: Creature in riders.creatures():
		if creature.data.id == GULL:
			return creature
	return null


# Runs the crossing, its riders, the gull and the watch `seconds`.
func _run(riders: CrossingCreatures, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		riders.crossing.advance(STEP_S)
		for creature: Creature in riders.creatures():
			creature.advance(STEP_S)
		watch.step(STEP_S)


# Runs until the gull is perched (at most 30 s); the seconds it took.
func _until_perched(riders: CrossingCreatures) -> float:
	var gull := _gull(riders)
	var waited: float = 0.0
	while gull.state_name() != &"PERCH" and waited < 30.0:
		_run(riders, STEP_S)
		waited += STEP_S
	return waited


# The bubble over `body`'s head, or null.
func _bubble(body: PlayerBody) -> SpeechBubble:
	return body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble


# Takes any bubble off `body` at once, as its time running out would.
func _clear_bubble(body: PlayerBody) -> void:
	var bubble := _bubble(body)
	if bubble != null:
		body.remove_child(bubble)
		bubble.free()


# --- the shipped data ---------------------------------------------------------------------------

func test_the_shipped_gull_rides_every_final_crossing_once_a_run() -> void:
	var data := _data()
	assert_not_null(data, "galleguito.tres is a creature file")
	if data == null:
		return
	assert_eq(data.behavior, CreatureData.Behavior.PERCH_RIDE)
	assert_eq(data.disposition, CreatureData.Disposition.NEUTRAL)
	assert_eq(data.domains, [CreatureData.Domain.AIR] as Array[CreatureData.Domain])
	assert_true(data.follows_vessel)
	assert_eq(data.speed_tiles_s, 6.0)
	assert_eq(data.circle_time_s, Vector2(4.0, 4.0), "two laps of the deck")
	assert_eq(data.steal_from, [CreatureData.StealSource.HELD] as Array[CreatureData.StealSource])
	assert_eq(data.steal_item_tags, [DataEnums.ItemTag.FOOD] as Array[DataEnums.ItemTag])
	assert_eq(data.steal_interval_s, 60.0)
	assert_eq(data.steal_chance, 0.5)
	assert_eq(data.max_per_run, 1)
	assert_eq(data.spawn_rules.size(), 1)
	var rule: CreatureSpawnRuleData = data.spawn_rules[0]
	assert_eq(rule.context, DataEnums.SceneContext.CROSSING)
	assert_eq(rule.chain_families, [F.FINAL] as Array[DataEnums.ChainFamily])
	assert_eq(rule.chance, 1.0)
	assert_false(rule.hostile)
	var shipped: Array[CreatureData] = []
	for id: StringName in GameState.content.list_ids(&"creatures"):
		shipped.append(GameState.content.get_entry(&"creatures", id) as CreatureData)
	var record := RunRecord.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	var first := CrossingCreatures.roll(shipped, F.FINAL, B.FINAL, DataEnums.DayPhase.NIGHT, &"calm", dice, 2, record)
	assert_true(first.has(data), "out of the final island")
	assert_false(CrossingCreatures.roll(shipped, F.FINAL, B.FINAL, DataEnums.DayPhase.NIGHT, &"calm", dice, 2, record).has(data), "once a run")
	for family: DataEnums.ChainFamily in [F.SANDBAR, F.COAST, F.MANGROVE, F.REEF, F.ROCK, F.LIGHTHOUSE, F.STORM, F.SHIPWRECK]:
		assert_false(CrossingCreatures.roll(shipped, family, B.FAR, DataEnums.DayPhase.DAY, &"calm", dice, 2, RunRecord.new()).has(data), "never out of family %d" % family)


func test_its_sighting_pays_animo_and_the_flag_once_a_run() -> void:
	var effects: Array[EffectData] = _data().sighting_effects
	assert_eq(effects.size(), 2)
	assert_eq(effects[0].kind, EffectData.Kind.METER_ADD)
	assert_eq(effects[0].meter, DataEnums.Meter.MORALE)
	assert_eq(effects[0].amount, 10.0)
	assert_eq(effects[0].limit, EffectData.Limit.ONCE_PER_RUN)
	assert_eq(effects[1].kind, EffectData.Kind.SET_FLAG)
	assert_eq(effects[1].ref_id, FLAG)
	assert_eq(effects[1].limit, EffectData.Limit.ONCE_PER_RUN)


func test_a_shoo_and_the_feather_are_its_counters() -> void:
	var data := _data()
	var shoo := CreatureBrain.counter_for(data, CreatureCounterData.Trigger.INTERACT)
	assert_not_null(shoo, "it can be shooed")
	if shoo != null:
		assert_eq(shoo.duration_s, 5.0, "5 s round the deck when nobody else is aboard")
	var feather: CreatureCounterData = null
	for counter: CreatureCounterData in data.counters:
		if counter.trigger == CreatureCounterData.Trigger.ITEM_CARRIED:
			feather = counter
	assert_not_null(feather)
	if feather != null:
		assert_eq(feather.response, CreatureCounterData.Response.NEGATE)
		assert_eq(feather.item_ids, [FEATHER] as Array[StringName])


func test_its_words_lines_note_and_sound() -> void:
	var data := _data()
	assert_eq(data.name_es, "Galleguito")
	assert_false(data.name_en.is_empty())
	assert_lt(data.sight_line_es.length(), 70, "a short first-sight line")
	assert_false(data.sight_line_en.is_empty())
	for text: String in [data.description_es, data.description_en, data.hint_es, data.hint_en]:
		assert_false(text.is_empty())
	assert_string_contains(data.description_es, "El mismo que te robó el cangrejo en el primer cayo.")
	assert_eq(data.category, CreatureData.Category.LAND, "beside the island gull in the codex")
	assert_eq(data.codex_order, 36, "its BESTIARY number")
	assert_eq(data.perch_rider_line.text_es, RIDER_ES)
	assert_eq(data.perch_seen_line.text_es, SEEN_ES)
	assert_eq(data.perch_theft_line.text_es, THEFT_ES)
	assert_eq(data.perch_dropping_line.text_es, DROPPING_ES)
	assert_eq(data.perch_dropping_line.text_es_soft, DROPPING_SOFT_ES)
	for line: DialogueLineData in [data.perch_rider_line, data.perch_seen_line, data.perch_theft_line, data.perch_dropping_line]:
		assert_false(line.text_en.is_empty(), "%s in English" % line.id)
	assert_false(data.perch_dropping_line.text_en_soft.is_empty())
	assert_eq(data.perch_dropping_after_s, 40.0)
	assert_eq(data.state_sound_ids.get(&"PERCH", &""), &"gull_squawk", "it squawks as it lands")
	var note: Apunte = ApuntesTable.standard().row_for(GULL)
	assert_not_null(note, "a note in the libreta")


func test_its_frames_stand_on_a_head_and_fly_round_the_deck() -> void:
	var data := _data()
	var island_gull := GameState.content.get_entry(&"creatures", &"seagull") as CreatureData
	var frames: SpriteFrames = data.sprite_frames
	assert_ne(frames.resource_path, island_gull.sprite_frames.resource_path, "frames of its own")
	var names: PackedStringArray = frames.get_animation_names()
	for state: String in ["idle", "perch", "circle", "hop", "hover", "move"]:
		for facing: String in ["side", "down", "up"]:
			assert_true(names.has("%s_%s" % [state, facing]), "%s_%s" % [state, facing])
	for facing: String in ["side", "down", "up"]:
		var standing := frames.get_frame_texture(StringName("perch_" + facing), 0) as AtlasTexture
		var idle := island_gull.sprite_frames.get_frame_texture(StringName("idle_" + facing), 0) as AtlasTexture
		assert_eq([standing.atlas.resource_path, standing.region], [idle.atlas.resource_path, idle.region], "perched %s stands" % facing)
		for state: String in ["circle", "hop", "hover"]:
			var flying := frames.get_frame_texture(StringName("%s_%s" % [state, facing]), 0) as AtlasTexture
			var flight := island_gull.sprite_frames.get_frame_texture(StringName("return_" + facing), 0) as AtlasTexture
			assert_eq([flying.atlas.resource_path, flying.region], [flight.atlas.resource_path, flight.region], "%s %s flies" % [state, facing])
	assert_eq(CreatureAnim.pick(names, &"perch", Vector2.RIGHT, true), &"perch_side", "it stands on a walking rider's head")
	assert_eq(CreatureAnim.pick(names, &"circle", Vector2.DOWN, true), &"circle_down")
	var tuning := ArtTuning.standard()
	assert_eq(ArtChecks.check_frame_budget(String(GULL), frames, tuning.max_creature_frames, tuning.max_fps), PackedStringArray())
	var entry := (load(CreatureArt.STANDARD_PATH) as CreatureArt).entry(GULL)
	assert_eq(entry.airborne_states, PackedStringArray(["circle", "hop", "hover"]))
	assert_eq(entry.air_lift_px, 15.0)
	assert_eq(entry.perch_state, &"perch")


# --- the content check --------------------------------------------------------------------------

func _line(es: String, en: String) -> DialogueLineData:
	var line := DialogueLineData.new()
	line.text_es = es
	line.text_en = en
	return line


func test_the_content_check_reports_lines_never_said_or_half_written() -> void:
	assert_eq(ContentValidator.check_perch_lines("creatures/galleguito", _data()), PackedStringArray(), "the shipped gull passes")
	var crab := (GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData).duplicate() as CreatureData
	crab.perch_rider_line = _line("Hola.", "Hi.")
	var on_crab := ContentValidator.check_perch_lines("creatures/land_crab", crab)
	assert_eq(on_crab.size(), 1, "a crab never rides a head")
	if not on_crab.is_empty():
		assert_string_contains(on_crab[0], "land_crab")
		assert_string_contains(on_crab[0], "rider")
	var half := _data().duplicate() as CreatureData
	half.perch_theft_line = _line("¡Oye!", "")
	var one_language := ContentValidator.check_perch_lines("creatures/galleguito", half)
	assert_eq(one_language.size(), 1)
	if not one_language.is_empty():
		assert_string_contains(one_language[0], "theft")
	var timeless := _data().duplicate() as CreatureData
	timeless.perch_dropping_after_s = 0.0
	assert_eq(ContentValidator.check_perch_lines("creatures/galleguito", timeless).size(), 1, "a dropping line needs its time")
	var lineless := _data().duplicate() as CreatureData
	lineless.perch_dropping_line = null
	assert_eq(ContentValidator.check_perch_lines("creatures/galleguito", lineless).size(), 1, "a time needs its line")


# --- the theft count ----------------------------------------------------------------------------

func test_a_theft_is_counted_with_the_peer_it_robbed() -> void:
	var riders := _crossing(2, [1, 3] as Array[int], true)
	var gull := _gull(riders)
	_until_perched(riders)
	assert_eq(gull.perch_peer, 2, "on the rider with the most food")
	assert_eq([gull.theft_serial, gull.theft_peer], [0, 0], "nothing before the first roll")
	_run(riders, 60.0)
	assert_eq(riders.crossing.body_of(2).inventory.count_id(&"coco"), 2)
	assert_eq([gull.theft_serial, gull.theft_peer], [1, 2], "one theft, from player 2")


func test_only_a_perch_rider_sends_its_thefts() -> void:
	var gull := Creature.make(_data())
	gull.attach_sync()
	var crab := Creature.make(GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData)
	crab.attach_sync()
	var gull_config := (gull.get_node(^"Sync") as MultiplayerSynchronizer).replication_config
	var crab_config := (crab.get_node(^"Sync") as MultiplayerSynchronizer).replication_config
	assert_true(gull_config.has_property(^".:theft_serial") and gull_config.has_property(^".:theft_peer"))
	assert_false(crab_config.has_property(^".:theft_serial") or crab_config.has_property(^".:theft_peer"), "a crab sends nothing more")
	gull.free()
	crab.free()


# --- the lines ----------------------------------------------------------------------------------

func test_the_lone_rider_says_it_landed_then_the_dropping_then_the_theft() -> void:
	var riders := _crossing(1, [3] as Array[int], true)
	var body := riders.crossing.body_of(1)
	_run(riders, 3.0)
	assert_eq(watch.said, [] as Array[StringName], "nothing while it circles")
	_until_perched(riders)
	assert_eq(watch.said, [&"galleguito_rider"] as Array[StringName], "the rider line as it lands")
	assert_eq(watch.said_by, [1] as Array[int])
	assert_eq(_bubble(body).text if _bubble(body) != null else "", RIDER_ES, "over the lone player")
	_clear_bubble(body)
	_run(riders, 39.8)
	assert_eq(watch.said.size(), 1, "no witness alone, and no dropping before 40 s")
	_run(riders, 0.4)
	assert_eq(watch.said, [&"galleguito_rider", &"galleguito_dropping"] as Array[StringName], "the dropping at 40 s")
	assert_eq(watch.last_line, DROPPING_ES)
	_clear_bubble(body)
	_run(riders, 20.0)
	assert_eq(watch.said, [&"galleguito_rider", &"galleguito_dropping", &"galleguito_theft"] as Array[StringName], "the theft at 60 s")
	assert_eq(watch.last_line, THEFT_ES)
	_clear_bubble(body)
	_run(riders, 60.0)
	assert_eq(watch.said.count(&"galleguito_theft"), 2, "each theft is said")
	assert_eq(watch.said.count(&"galleguito_dropping"), 1, "the dropping once")


func test_with_clean_speech_the_dropping_is_clean() -> void:
	Habla.soft = true
	var riders := _crossing()
	_until_perched(riders)
	_clear_bubble(riders.crossing.body_of(1))
	_run(riders, 40.5)
	assert_eq(watch.last_line, DROPPING_SOFT_ES)


func test_a_rider_says_it_once_and_the_first_other_rider_answers() -> void:
	var riders := _crossing(3, [1, 3, 1] as Array[int])
	var gull := _gull(riders)
	_until_perched(riders)
	assert_eq(gull.perch_peer, 2)
	assert_eq(watch.said, [&"galleguito_rider"] as Array[StringName])
	assert_eq(watch.said_by, [2] as Array[int])
	_run(riders, 1.8)
	assert_eq(watch.said.size(), 1, "the witness waits a moment")
	_run(riders, 0.4)
	assert_eq(watch.said, [&"galleguito_rider", &"galleguito_seen"] as Array[StringName])
	assert_eq(watch.said_by, [2, 1] as Array[int], "the first other rider in peer order answers")
	assert_eq(_bubble(riders.crossing.body_of(1)).text if _bubble(riders.crossing.body_of(1)) != null else "", SEEN_ES)
	for peer: int in [1, 2, 3]:
		_clear_bubble(riders.crossing.body_of(peer))
	gull.shoo(riders.crossing.body_of(2))
	_run(riders, 1.0)
	var second: int = gull.perch_peer
	assert_ne(second, 2, "hopped to another head")
	assert_eq(watch.said.back(), &"galleguito_rider", "the new rider says it")
	assert_eq(watch.said_by.back(), second)
	_clear_bubble(riders.crossing.body_of(second))
	gull.shoo(riders.crossing.body_of(second))
	_run(riders, 1.0)
	var heads: Dictionary[int, bool] = {}
	for index: int in watch.said.size():
		if watch.said[index] == &"galleguito_rider":
			assert_false(heads.has(watch.said_by[index]), "player %d said it once" % watch.said_by[index])
			heads[watch.said_by[index]] = true
	assert_eq(watch.said.count(&"galleguito_seen"), 1, "the witness once")


func test_a_rider_out_of_sight_is_no_witness() -> void:
	var riders := _crossing(2, [0, 3] as Array[int])
	riders.crossing.body_of(1).global_position += Vector2(20.0 * CreatureNav.TILE, 0.0)
	_until_perched(riders)
	_run(riders, 3.0)
	assert_eq(watch.said, [&"galleguito_rider"] as Array[StringName], "nobody saw it land on player 2")


func test_a_gull_already_perched_is_told_nothing_but_its_thefts() -> void:
	var riders := _crossing(1, [3] as Array[int], true)
	var body := riders.crossing.body_of(1)
	_until_perched(riders)
	_clear_bubble(body)
	var late := PerchWatch.new()
	add_child_autofree(late)
	late.set_process(false)
	late.bind(riders.crossing.session())
	for i: int in roundi(45.0 / STEP_S):
		riders.crossing.advance(STEP_S)
		_gull(riders).advance(STEP_S)
		late.step(STEP_S)
	assert_eq(late.said, [] as Array[StringName], "no rider line and no dropping for a ride it did not see start")
	_clear_bubble(body)
	for i: int in roundi(20.0 / STEP_S):
		riders.crossing.advance(STEP_S)
		_gull(riders).advance(STEP_S)
		late.step(STEP_S)
	assert_eq(late.said, [&"galleguito_theft"] as Array[StringName], "the theft it saw")


func test_a_line_waits_for_a_bubble_and_a_screen() -> void:
	var riders := _crossing()
	var body := riders.crossing.body_of(1)
	riders.crossing.session().show_bubble(body, "Tengo sed.")
	_until_perched(riders)
	_run(riders, 1.0)
	assert_eq(watch.said, [] as Array[StringName], "the rider line waits for the bubble already there")
	watch.screen_shown = true
	_clear_bubble(body)
	_run(riders, 1.0)
	assert_eq(watch.said, [] as Array[StringName], "and for the screen")
	watch.screen_shown = false
	_run(riders, STEP_S)
	assert_eq(watch.said, [&"galleguito_rider"] as Array[StringName], "then it is said")


func test_a_line_waiting_goes_with_its_gull() -> void:
	var riders := _crossing()
	var body := riders.crossing.body_of(1)
	riders.crossing.session().show_bubble(body, "Tengo sed.")
	_until_perched(riders)
	_gull(riders).free()
	_clear_bubble(body)
	watch.step(STEP_S)
	assert_eq(watch.said, [] as Array[StringName], "nothing said for a gull that left")


func test_the_feather_holder_pays_no_toll_and_says_no_theft() -> void:
	var riders := _crossing(1, [2] as Array[int], true)
	var body := riders.crossing.body_of(1)
	body.inventory.add(FEATHER, 1)
	_until_perched(riders)
	_run(riders, 125.0)
	assert_eq(body.inventory.count_id(&"coco"), 2, "two sure rolls took nothing")
	assert_eq(_gull(riders).theft_serial, 0)
	assert_false(watch.said.has(&"galleguito_theft"))
