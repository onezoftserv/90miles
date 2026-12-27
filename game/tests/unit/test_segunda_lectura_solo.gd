extends GutTest
## segunda-lectura, one player, offline: what whoever lies on the deck in a last stand reads of the cutter, of the
## jellyfish and of the far squall (crossing "A danger called to whoever is down"); a fall while the course is held
## (crossing "Overshoot warning line"); the flag of a danger (ui-shell); and what the notice says of
## Yoyo's tow once it is spent (npcs-dialogue).

const K := CrossingBeat.Kind
const FOG: StringName = &"neblina"
const CALM: StringName = &"calm"
const YOYO: StringName = &"yoyo"
const ISLAND: int = 4

var text: CrossingText = CrossingText.standard()
var rig: PeopleRig = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.start_weather(CALM)


func after_each() -> void:
	if rig != null:
		rig.after()
		rig = null
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	Letra.size = Letra.Size.NORMAL


# A raft with the lone player in a last stand on it.
func _down(beats: Array[RefCounted] = []) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 120.0, beats)
	assert_eq(crossing.peers().size(), 1, "exactly one player")
	assert_true(crossing.multiplayer.get_peers().is_empty(), "no second peer")
	crossing.body_of(1).meters.last_stand = true
	return crossing


func _says(crossing: Crossing, locale: String = "es") -> String:
	var hud := crossing.get_node(^"Hud") as CrossingHud
	hud._refresh()
	return hud.current_line(locale)


# --- the cutter -------------------------------------------------------------------------------------

func test_solo_whoever_is_down_reads_that_the_cutter_sees_nothing_in_fog() -> void:
	for kind: int in [CrossingBeat.Side.EAST, CrossingBeat.CUTTER_AMERICAN]:
		var crossing := _down([CrossingBeat.create(40.0, K.CUTTER, 0, kind)])
		var cutter: CutterTuning = CutterTuning.of_americans() if kind == CrossingBeat.CUTTER_AMERICAN else CutterTuning.standard()
		CrossingRig.run(crossing, 0.2)
		if kind == CrossingBeat.CUTTER_AMERICAN:
			assert_eq(_says(crossing), cutter.warn_start[0], "that the plane called them in asks nothing")
			assert_eq(_says(crossing, "en"), cutter.warn_start[1])
		else:
			assert_eq(_says(crossing), "", "how to keep out of its light is not for whoever is down")
			crossing.body_of(1).meters.last_stand = false
			assert_eq(_says(crossing), cutter.warn_start[0], "and it is on their feet")
			crossing.body_of(1).meters.last_stand = true
		WeatherManager.sky.weather.start_weather(FOG)
		assert_eq(_says(crossing), cutter.warn_fog[0])
		assert_eq(_says(crossing, "en"), cutter.warn_fog[1])
		WeatherManager.sky.weather.start_weather(CALM)


func test_solo_whoever_is_down_reads_the_whole_fog_call() -> void:
	WeatherManager.sky.weather.start_weather(FOG)
	var cutter: CutterTuning = CutterTuning.standard()
	var crossing := _down([CrossingBeat.create(30.0, K.CUTTER, 0, CrossingBeat.Side.WEST)])
	CrossingRig.run(crossing, 30.0 - cutter.lead_s + 0.5)
	assert_eq(_says(crossing), cutter.called_fog_west[0])
	assert_eq(_says(crossing, "en"), cutter.called_fog_west[1])


func test_no_words_of_the_cutter_in_fog_give_an_order() -> void:
	for path: String in [CutterTuning.PATH, CutterTuning.AMERICAN_PATH]:
		var cutter := load(path) as CutterTuning
		for order: String in ["pa'lante", "going", "Tú", "tú"]:
			assert_false(cutter.warn_fog[0].contains(order) or cutter.warn_fog[1].contains(order), "%s: %s" % [order, cutter.warn_fog])


# --- the jellyfish and the far squall ------------------------------------------------------------------

func test_solo_whoever_is_down_is_not_told_to_turn_from_the_jellyfish() -> void:
	var data := (GameState.content.get_entry(&"creatures", &"medusas") as CreatureData).duplicate() as CreatureData
	var rules: Array[CreatureSpawnRuleData] = []
	for rule: CreatureSpawnRuleData in data.spawn_rules:
		var sure := rule.duplicate() as CreatureSpawnRuleData
		sure.chance = 1.0
		rules.append(sure)
	data.spawn_rules = rules
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 10.0)
	WeatherManager.sky.weather.apply(CALM, 600.0, &"", -1.0)
	var session := CrossingRig.make_session(self, 1)
	session.creature_catalog = GameState.content
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 120.0)
	crossing.body_of(1).climate = WeatherManager.sky.climate
	# Somebody who reads the water calls it out: the compass and the charts, and a hand for them.
	for id: StringName in [&"compass", &"charts"] as Array[StringName]:
		crossing.body_of(1).inventory.add(id, 1)
	crossing.body_of(1).held_slot = ToolVerbs.NO_SLOT
	assert_true(crossing.drift.is_navigator(crossing.body_of(1)))
	var riders := CrossingCreatures.attach(crossing, DataEnums.ChainFamily.COAST, DataEnums.DistanceBand.FAR, [data] as Array[CreatureData])
	assert_false(riders == null or riders.creatures().is_empty(), "a bloom rides along")
	if riders == null or riders.creatures().is_empty():
		return
	CrossingRig.run(crossing, 14.0)
	var bloom: Creature = riders.creatures()[0]
	bloom.advance(0.1)
	var brain := bloom.brain as DriftField
	brain.start_s = crossing.elapsed_s + 1.0
	brain.lane = crossing.steer.position + crossing.vessel_span_tiles().y
	bloom.advance(0.1)
	crossing.body_of(1).meters.last_stand = true
	assert_not_null(DriftField.called_on(crossing), "it is called")
	assert_eq(_says(crossing), "¡Medusas al frente!")
	assert_eq(_says(crossing, "en"), "Jellyfish ahead!")
	crossing.body_of(1).meters.last_stand = false
	assert_eq(_says(crossing), text.bloom_ahead[0], "on their feet, all of it")


func test_no_word_of_the_far_squall_gives_an_order() -> void:
	for line: String in text.squall_far:
		for order: String in ["Amarra ", "Tie ", "Agárra", "Hold "]:
			assert_false(line.contains(order), line)


# --- a fall while the course is held --------------------------------------------------------------------

# The wind takes the course after a fall that cost nobody the course: they are not told of climbing back dripping.
func test_solo_a_fall_while_the_course_is_held_is_forgotten() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 120.0)
	var drift: CrossingDrift = crossing.drift
	drift.mode = CrossingDrift.Mode.HELD
	crossing.throw_in(1)
	drift._note_overboard(crossing)
	crossing.bring_aboard(1)
	assert_true(drift._overboard.is_empty(), "the course is held: it is not one to come back from")
	drift.mode = CrossingDrift.Mode.PUSHED
	drift._note_overboard(crossing)
	assert_true(drift._overboard.is_empty())
	crossing.throw_in(1)
	drift._note_overboard(crossing)
	assert_true(drift._overboard.has(1), "with nobody holding it, it is")


# --- the flag -------------------------------------------------------------------------------------------

func test_solo_the_flag_of_a_danger_has_a_box_only_while_it_hangs() -> void:
	Letra.size = Letra.Size.LARGE
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 120.0, [CrossingBeat.create(60.0, K.SHARK_PASS, 0, CrossingBeat.Side.WEST)])
	var hud := crossing.get_node(^"Hud") as CrossingHud
	hud._refresh()
	assert_eq(hud.flag_rect(), Rect2(), "with no danger called")
	hud._danger.tell(Rect2(141.0, 87.0, 358.0, 16.0), -1, 3.0, 350.0)
	var flag: Rect2 = hud.flag_rect()
	assert_eq(flag.size.x, DangerMark.flag_px())
	assert_almost_eq(flag.end.x, 141.0, 1.0, "outside the line's window")
	hud._danger.tell(Rect2(141.0, 87.0, 358.0, 16.0), 0, 3.0, 350.0)
	assert_eq(hud.flag_rect(), Rect2(), "nowhere to row")
	hud._danger.tell(Rect2(141.0, 87.0, 358.0, 16.0), -1, 3.0, 350.0)
	hud._danger.visible = false
	assert_eq(hud.flag_rect(), Rect2(), "and gone with it")


# --- Yoyo -----------------------------------------------------------------------------------------------

func test_solo_yoyo_waits_out_at_sea_only_while_his_tow_is_there() -> void:
	rig = PeopleRig.new(self, "test_segunda_lectura_solo")
	rig.before()
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	var data := BoatmanData.of(YOYO)
	var talk := keeper.talk_of(YOYO)
	var with_tow: String = talk.form_text(BoatmanKeeper.LEFT_FIXED_NOTICE, "es")
	var spent: String = talk.form_text(BoatmanKeeper.LEFT_SPENT_NOTICE, "es")
	assert_string_contains(with_tow, "Te espera")
	assert_false(spent.contains("espera") or spent.contains("remolque"), spent)
	assert_false(talk.form_text(BoatmanKeeper.LEFT_SPENT_NOTICE, "en").contains("wait"))
	shell.session.run_record.clear_flag(data.tow_flag)
	PeopleRig.talk(shell, YOYO)
	keeper.boatmen.leave(String(YOYO), true)
	assert_eq(keeper.boatmen.last_notice, spent, "his tow went with a raft that left before")


func test_solo_whoever_never_talked_to_him_reads_of_a_boatman() -> void:
	rig = PeopleRig.new(self, "test_segunda_lectura_solo")
	rig.before()
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var keeper := NpcKeeper.of(shell.session)
	assert_false(keeper.met(YOYO))
	var talk := keeper.talk_of(YOYO)
	for state: StringName in [BoatmanKeeper.LEFT_NOTICE, BoatmanKeeper.LEFT_FIXED_NOTICE, BoatmanKeeper.LEFT_SPENT_NOTICE]:
		for locale: String in ["es", "en"]:
			var known: String = talk.form_text(state, locale)
			var told: String = talk.form_text(StringName(state + BoatmanKeeper.TO_A_STRANGER), locale)
			assert_string_contains(known, "Yoyo")
			assert_false(told.contains("Yoyo"), told)
			assert_string_contains(told, "Un lanchero" if locale == "es" else "A boatman")
	keeper.boatmen.leave(String(YOYO), false)
	assert_eq(keeper.boatmen.last_notice, "Un lanchero se fue a remo. El motor va con él, de pasajero.")
