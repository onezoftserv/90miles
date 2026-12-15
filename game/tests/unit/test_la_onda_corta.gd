extends GutTest
## la-onda-corta (island-generation "The radio cave's battery", "El Loco's radio"; content-data "Radio
## data"; npcs-dialogue "Found texts"; audio "The radio tuning in"): the radio cave's radio and its four
## broadcasts, where the island lays its battery, and the radio fitting stood by hand in a started solo
## session beside a heavy-finds keeper of its own, both stepped by the test: power, the order from the
## run seed, the static, nothing left, the Ánimo once, the listeners, the quip, the contest's hours, its
## words, its look and its sound.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const CAVE: StringName = &"cueva_de_la_radio"
const BATTERY: StringName = &"wreck_battery"
const ROCK: StringName = &"rock_colony"
const QUARRY: StringName = &"cantera"
const SOUND: StringName = &"radio_sintonia"
const ORDER: Array[StringName] = [&"abandono", &"la_bola", &"el_parte_de_pesca", &"la_dedicatoria"]
## The stations a broadcast may name: generic, never a real one.
const STATIONS_ES: PackedStringArray = ["La emisora oficial", "Una emisora de Miami"]
const STATIONS_EN: PackedStringArray = ["The official station", "A Miami station"]
const MAX_BODY: int = 330
const INDEX: int = 4
const TILE: float = 16.0
const STEP_S: float = 0.1
## The radio's point in the test session.
const RADIO_AT := Vector2(200.0, 200.0)
const T := DataEnums.Terrain
const MORALE := DataEnums.Meter.MORALE

## Records what the radio asks of the audio service.
class AudioStub extends Node:
	var played: Array[StringName] = []

	func play_sfx(id: StringName) -> void:
		played.append(id)


var catalog: ContentCatalog
var cave: PoiData
var session: CoopSession
var me: PlayerBody
var keeper: HeavyLoads
var radio: RadioSet


func before_all() -> void:
	catalog = GameState.content


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	cave = catalog.get_entry(&"pois", CAVE) as PoiData


func after_each() -> void:
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()


# --- the data ------------------------------------------------------------------------------------

func test_the_cave_names_its_radio() -> void:
	assert_not_null(cave, "the radio cave loads")
	var data: RadioData = cave.radio
	assert_not_null(data, "it names a radio")
	if data == null:
		return
	assert_eq(data.battery_id, BATTERY, "the truck battery powers it")
	assert_true(HeavyLoads.is_heavy(data.battery_id), "a heavy find")
	assert_eq(data.battery_tiles, 2, "laid 2 tiles away")
	assert_eq(data.power_tiles, 1.5, "powers it within a tile and a half")
	assert_eq(data.hold_s, 3.0, "tuned in 3 s")
	assert_eq(data.between_s, 30.0, "an hour of clock between broadcasts")
	assert_eq(data.hear_tiles, 8.0, "heard within 8 tiles")
	assert_eq(data.morale_first_hear, 10, "10 Ánimo the first time")
	assert_eq(data.sound_id, SOUND)
	var ids: Array[StringName] = []
	for entry: TextEntryData in data.broadcasts:
		ids.append(entry.id)
	assert_eq(ids, ORDER, "four broadcasts, in order")
	for line: String in ContentValidator.validate(catalog):
		assert_false(line.contains(String(CAVE)), line)


func test_the_broadcasts_read_right() -> void:
	for entry: TextEntryData in cave.radio.broadcasts:
		var id: String = String(entry.id)
		assert_true(STATIONS_ES.has(entry.heading_es), "%s names a generic station (%s)" % [id, entry.heading_es])
		assert_true(STATIONS_EN.has(entry.heading_en), "%s in English too (%s)" % [id, entry.heading_en])
		assert_eq(STATIONS_ES.find(entry.heading_es), STATIONS_EN.find(entry.heading_en), "%s: the same station" % id)
		for body: String in [entry.body_es, entry.body_en, entry.body_es_soft, entry.body_en_soft]:
			assert_lte(body.length(), MAX_BODY, "%s: within %d characters" % [id, MAX_BODY])
		assert_false(entry.body_es.strip_edges().is_empty(), "%s has its words" % id)
		assert_false(entry.body_en.strip_edges().is_empty(), "%s in English" % id)
		var swears: bool = entry.body_es.to_lower().contains("coño") or entry.body_en.to_lower().contains("damn")
		if swears:
			assert_false(entry.body_es_soft.is_empty() or entry.body_en_soft.is_empty(), "%s swears, so it has its soft words" % id)
			assert_false(entry.body_es_soft.to_lower().contains("coño"), "%s: the soft words are clean" % id)
			assert_false(entry.body_en_soft.to_lower().contains("damn"), "%s: in English too" % id)
	var bola: TextEntryData = cave.radio.broadcast(&"la_bola")
	assert_false(bola.body_es_soft.is_empty(), "the call-in swears")
	assert_eq(cave.radio.broadcast(&"abandono").heading_es, "La emisora oficial", "the announcer's")
	assert_null(cave.radio.broadcast(&"radio_marti"), "no such broadcast")


func test_the_run_seed_picks_where_the_order_starts() -> void:
	var data: RadioData = cave.radio
	assert_eq(data.start_index(0), 0, "seed 0 starts at the first")
	assert_eq(data.start_index(2), 2, "seed 2 at the third")
	assert_eq(data.start_index(5), 1, "seed 5 at the second")
	assert_eq(data.start_index(-1), 3, "a negative seed counts back")
	assert_eq(RadioData.new().start_index(7), 0, "no broadcasts, 0")


# --- the battery ---------------------------------------------------------------------------------

func test_the_battery_lies_two_tiles_from_the_cave_on_both_looks() -> void:
	for look: StringName in [&"", QUARRY]:
		ChainVariants.pin(ROCK, look)
		for run_seed: int in range(1, 21):
			var built := _rocky_key(run_seed)
			var tag: String = "%s seed %d" % [look if not look.is_empty() else &"colony", run_seed]
			assert_true(built.poi_cells.has(CAVE), "%s: the cave stands" % tag)
			var finds: Array[Dictionary] = HeavyLoads.poi_finds(built, catalog)
			assert_eq(finds.size(), 1, "%s: one battery" % tag)
			if finds.size() != 1:
				continue
			var cell: Vector2i = finds[0]["cell"]
			assert_eq(finds[0]["item_id"], BATTERY, tag)
			assert_eq(HeavyLoads._apart(cell, built.poi_cells[CAVE]), 2, "%s: 2 tiles from the cave mouth" % tag)
			assert_true(built.walk_distances_from(built.landing_cells()[0]).has(cell), "%s: reachable on foot" % tag)
			assert_false(HeavyLoads._standing_cells(built).has(cell), "%s: on nothing that stands" % tag)
			assert_false(TerrainQuery.is_water(built.terrain.terrain_at(cell)), "%s: on land" % tag)
			assert_eq(HeavyLoads.poi_finds(_rocky_key(run_seed), catalog), finds, "%s: the same cell twice" % tag)


func test_an_island_without_the_cave_gets_no_battery() -> void:
	var sandbar := IslandLayout.build(preload("res://resources/islands/sandbar.tres"))
	assert_eq(HeavyLoads.poi_finds(sandbar, catalog), [] as Array[Dictionary], "none on the sandbar")
	var reef := IslandLayout.build(IslandSource.reef_island(_chain(&"reef_traps"), INDEX, 3, catalog).layout)
	assert_eq(HeavyLoads.poi_finds(reef, catalog), [] as Array[Dictionary], "none on a reef")


func test_the_rule_widens_when_the_ring_is_empty() -> void:
	var strip := _strip()
	assert_eq(HeavyLoads.battery_cell(strip, Vector2i(2, 1), 2), Vector2i(4, 1), "2 tiles along the beach")
	assert_eq(HeavyLoads.battery_cell(strip, Vector2i(8, 1), 2), Vector2i(4, 1), "out over the water: 4 tiles, the nearest land")
	assert_eq(HeavyLoads.battery_cell(strip, Vector2i(10, 1), 2), HeavyLoads.NO_CELL, "6 tiles is past the 3 more it may go")
	assert_eq(HeavyLoads.battery_cell(strip, Vector2i(2, 1), 0), HeavyLoads.NO_CELL, "0 lays none")


func test_the_island_lays_it_after_its_own_finds_with_nothing_sent() -> void:
	_session()
	var layout: IslandLayoutData = IslandSource.reef_island(_chain(ROCK), INDEX, 2, catalog).layout
	var built := IslandLayout.build(layout)
	var laid := HeavyLoads.furnish(session, built, layout, INDEX)
	var batteries: Array = laid.loads.filter(func(find: HeavyLoad) -> bool: return find.item_id == BATTERY)
	assert_eq(batteries.size(), 1, "one battery on the rocky key")
	assert_eq(laid.loads.back().item_id, BATTERY, "after the rolled finds")
	var cell: Vector2i = HeavyLoads.poi_finds(built, catalog)[0]["cell"]
	assert_eq(batteries[0].position, IslandLayout.cell_center(cell), "on its cell")
	assert_eq(laid.sent_count, 0, "solo: nothing sent")


# --- the radio -----------------------------------------------------------------------------------

func test_a_battery_within_a_tile_and_a_half_powers_it() -> void:
	_radio()
	assert_false(radio.powered(), "no battery, no power")
	var battery := _battery(RADIO_AT + Vector2(TILE, 0.0))
	assert_true(radio.powered(), "a tile away: powered")
	battery.position = RADIO_AT + Vector2(2.0 * TILE, 0.0)
	assert_false(radio.powered(), "2 tiles away: dead")
	battery.position = RADIO_AT + Vector2(1.4 * TILE, 0.0)
	keeper.take(battery, me)
	assert_true(radio.powered(), "carried there counts too")
	keeper.consume(battery)
	assert_false(radio.powered(), "a battery used up powers nothing")
	assert_not_null(keeper.lay(&"wreck_drum", RADIO_AT), "a drum laid at the radio")
	assert_false(radio.powered(), "only its battery")


func test_dead_it_says_so_and_plays_nothing() -> void:
	_radio()
	assert_eq(radio.tune(me), RadioSet.Tune.DEAD)
	assert_eq(radio.said, [RadioSet.DEAD_LINE] as Array[StringName], "the tuner reads the dead line")
	assert_eq(radio.shown, [] as Array[StringName], "no broadcast")
	assert_eq(radio.played, [] as Array[StringName])


func test_powered_it_plays_from_the_run_seed_then_hisses_an_hour_then_runs_out() -> void:
	_radio(2)
	me.meters.set_value(MORALE, 50.0)
	_battery(RADIO_AT + Vector2(TILE, 0.0))
	assert_eq(radio.tune(me), RadioSet.Tune.PLAYED)
	assert_eq(radio.shown, [&"el_parte_de_pesca"] as Array[StringName], "seed 2: the third, the fishing report")
	assert_eq(me.meters.value(MORALE), 60.0, "10 Ánimo the first time")
	assert_eq(radio.tune(me), RadioSet.Tune.HISS, "at once: only static")
	assert_eq(radio.said.back(), RadioSet.HISS_LINE)
	_run(29.0)
	assert_eq(radio.tune(me), RadioSet.Tune.HISS, "29 s on: still static")
	_run(1.1)
	assert_eq(radio.tune(me), RadioSet.Tune.PLAYED, "an hour on: the next")
	assert_eq(radio.shown.back(), &"la_dedicatoria", "the fourth")
	assert_eq(me.meters.value(MORALE), 60.0, "the Ánimo only once a stay")
	for expected: StringName in [&"abandono", &"la_bola"]:
		_run(30.1)
		assert_eq(radio.tune(me), RadioSet.Tune.PLAYED)
		assert_eq(radio.shown.back(), expected, "then round to the first")
	_run(30.1)
	assert_eq(radio.tune(me), RadioSet.Tune.DONE, "all four heard: nothing left")
	assert_eq(radio.said.back(), RadioSet.DONE_LINE)
	assert_eq(radio.played, [&"el_parte_de_pesca", &"la_dedicatoria", &"abandono", &"la_bola"] as Array[StringName])


func test_seed_zero_starts_at_the_announcer() -> void:
	_radio(0)
	_battery(RADIO_AT)
	radio.tune(me)
	assert_eq(radio.shown, [&"abandono"] as Array[StringName])


func test_a_dead_radio_refuses_first_whatever_else_holds() -> void:
	_radio()
	var battery := _battery(RADIO_AT)
	radio.tune(me)
	battery.position = RADIO_AT + Vector2(3.0 * TILE, 0.0)
	assert_eq(radio.tune(me), RadioSet.Tune.DEAD, "the battery carried off: dead before static")


func test_the_quip_once_a_stay_the_first_moment_it_has_power() -> void:
	_radio()
	radio.advance(STEP_S)
	assert_false(radio.said.has(RadioSet.ALIVE_LINE), "no power, no quip")
	var battery := _battery(RADIO_AT + Vector2(TILE, 0.0))
	radio.advance(STEP_S)
	assert_eq(radio.said, [RadioSet.ALIVE_LINE] as Array[StringName], "El Loco crows once")
	battery.position = RADIO_AT + Vector2(4.0 * TILE, 0.0)
	radio.advance(STEP_S)
	battery.position = RADIO_AT
	radio.advance(STEP_S)
	assert_eq(radio.said.count(RadioSet.ALIVE_LINE), 1, "brought back, he says nothing")


func test_only_players_on_the_island_within_8_tiles_hear_it() -> void:
	_radio(1, 2)
	var near: PlayerBody = session.body(1)
	var far: PlayerBody = session.body(2)
	far.global_position = RADIO_AT + Vector2(12.0 * TILE, 0.0)
	for body: PlayerBody in [near, far]:
		body.meters.set_value(MORALE, 50.0)
	_battery(RADIO_AT)
	assert_eq(radio.listeners(), [1] as Array[int], "12 tiles away is too far")
	radio.tune(near)
	assert_eq(near.meters.value(MORALE), 60.0, "the one at the radio gains the Ánimo")
	assert_eq(far.meters.value(MORALE), 50.0, "the far one does not")
	far.global_position = RADIO_AT + Vector2(7.5 * TILE, 0.0)
	assert_eq(radio.listeners(), [1, 2] as Array[int], "7.5 tiles: heard")
	far.left_island = true
	assert_eq(radio.listeners(), [1] as Array[int], "gone from the island: not")


func test_who_may_tune_it() -> void:
	_radio()
	assert_true(radio.usable_by(me), "a player who can act")
	me.downed = true
	assert_false(radio.usable_by(me), "not when down")
	me.downed = false
	me.captive = true
	assert_false(radio.usable_by(me), "nor a captive")
	me.captive = false
	me.left_island = true
	assert_false(radio.usable_by(me), "nor one gone from the island")
	me.left_island = false
	assert_false(radio.usable_by(null), "nor nobody")
	assert_eq(radio.tune(null), RadioSet.Tune.NONE)


func test_not_offered_while_the_contest_is_on_the_air() -> void:
	_radio()
	_battery(RADIO_AT)
	var contest := ConcursoKeeper.new()
	contest.name = ConcursoKeeper.NAME
	session.add_child(contest)
	var clock := ClimateState.new()
	clock.time_of_day_s = DayClock.NIGHT_START_S + 30.0
	clock.phase = DayClock.phase_at(clock.time_of_day_s)
	contest.climate = clock
	contest.setup(session, Vector2i(12, 12))
	contest.set_physics_process(false)
	contest.view.set_process(false)
	contest.step(STEP_S)
	assert_true(contest.on_air(), "the show is on")
	assert_false(radio.usable_by(me), "tuning is not offered")
	assert_eq(radio.tune(me), RadioSet.Tune.NONE, "nor taken")
	assert_eq(radio.look_state(), 0, "and it draws nothing over the contest's glow")
	for i: int in roundi(200.0 / STEP_S):
		clock.time_of_day_s += STEP_S
		clock.phase = DayClock.phase_at(clock.time_of_day_s)
		contest.step(STEP_S)
	assert_false(contest.on_air(), "the show is over")
	assert_true(radio.usable_by(me), "offered again")


func test_the_fitting_stands_at_the_cave_on_every_rocky_key() -> void:
	_session()
	var built := _rocky_key(3)
	var placed: Array[Node] = PoiFittings.furnish(session, built, catalog)
	var radios: Array = placed.filter(func(node: Node) -> bool: return node is RadioSet)
	assert_eq(radios.size(), 1, "one radio")
	if radios.is_empty():
		return
	var stood := radios[0] as RadioSet
	assert_eq(String(stood.name), "Radio_cueva_de_la_radio", "named for its POI on every peer")
	assert_eq(stood.position, IslandLayout.cell_center(built.poi_cells[CAVE]), "at the cave mouth")
	assert_eq(stood.prompt_id, &"tune_radio")
	assert_eq(stood.hold_time_s, 3.0)
	assert_eq(stood.priority, 0, "El Loco's talk beside it stays reachable")


# --- the words, the look and the sound -----------------------------------------------------------

func test_its_words_in_both_languages() -> void:
	var words := HudText.load_default()
	assert_eq(words.prompt_verb(&"tune_radio", "es"), "Sintonizar")
	assert_eq(words.prompt_verb(&"tune_radio", "en"), "Tune")
	assert_eq(words.prompt_label(&"tune_radio", "es"), "el radio")
	assert_eq(words.prompt_label(&"tune_radio", "en"), "the radio")
	for key: StringName in [RadioSet.DEAD_LINE, RadioSet.HISS_LINE, RadioSet.DONE_LINE, RadioSet.ALIVE_LINE]:
		var pair: PackedStringArray = words.lines.get(key, PackedStringArray())
		assert_eq(pair.size(), 2, "%s in two languages" % key)
		if pair.size() == 2:
			assert_false(pair[0].strip_edges().is_empty() or pair[1].strip_edges().is_empty(), "%s has its words" % key)
	assert_true(words.line(RadioSet.ALIVE_LINE, "es").contains("Loco no"), "El Loco's quip plays on his talk")


func test_the_note_reads_the_station_then_the_words() -> void:
	var entry: TextEntryData = cave.radio.broadcast(&"la_bola")
	var text: PackedStringArray = RadioSet.text_of(entry)
	assert_eq(text[0], "%s: %s" % [entry.heading_es, entry.body_es])
	assert_eq(text[1], "%s: %s" % [entry.heading_en, entry.body_en])
	assert_eq(text[2], "%s: %s" % [entry.heading_es, entry.body_es_soft], "the soft words")
	assert_eq(text[3], "%s: %s" % [entry.heading_en, entry.body_en_soft])
	var clean: PackedStringArray = RadioSet.text_of(cave.radio.broadcast(&"el_parte_de_pesca"))
	assert_eq(clean[2], "", "already clean: no soft version")
	assert_eq(RadioSet.text_of(null), PackedStringArray(["", "", "", ""]))


func test_it_draws_its_dial_while_powered_and_waves_after_a_broadcast() -> void:
	_radio()
	assert_eq(radio.look_state(), 0, "dead and quiet")
	var battery := _battery(RADIO_AT)
	assert_eq(radio.look_state(), RadioSet.DIAL_SHOWN, "powered: the dial")
	radio.tune(me)
	assert_eq(radio.look_state(), RadioSet.DIAL_SHOWN | RadioSet.WAVES_SHOWN, "a broadcast heard: the waves")
	radio.step_look(RadioSet.WAVE_S + 0.1)
	assert_eq(radio.look_state(), RadioSet.DIAL_SHOWN, "the waves fade")
	battery.position = RADIO_AT + Vector2(3.0 * TILE, 0.0)
	assert_eq(radio.look_state(), 0, "carried off: dark")


func test_every_listener_hears_the_tuning_sound() -> void:
	_radio()
	var stub := AudioStub.new()
	add_child_autofree(stub)
	radio.audio = stub
	_battery(RADIO_AT)
	radio.tune(me)
	assert_eq(stub.played, [SOUND] as Array[StringName], "the tuning sound once")
	radio.tune(me)
	assert_eq(stub.played.size(), 1, "static plays no sound of its own")
	assert_not_null((load(SoundBank.STANDARD_PATH) as SoundBank).entry(SOUND), "the bank holds it")


# --- the content check ---------------------------------------------------------------------------

func test_the_content_check_reads_a_radio() -> void:
	assert_eq(ContentValidator._check_radio("pois/%s" % CAVE, cave), PackedStringArray(), "the cave's radio is sound")
	var poi := PoiData.new()
	poi.id = &"radio_malo"
	poi.radio = RadioData.new()
	poi.radio.battery_id = &"plastic_jug"
	poi.radio.power_tiles = 0.0
	poi.radio.hold_s = -1.0
	poi.radio.between_s = 0.0
	poi.radio.hear_tiles = 0.0
	poi.radio.sound_id = &"no_such_sound"
	poi.radio.broadcasts.append(_entry(&"abandono"))
	poi.radio.broadcasts.append(_entry(&"abandono"))
	var wordless := _entry(&"el_parte_de_pesca")
	wordless.body_en = ""
	poi.radio.broadcasts.append(wordless)
	var stationless := _entry(&"la_dedicatoria")
	stationless.heading_es = " "
	poi.radio.broadcasts.append(stationless)
	poi.radio.broadcasts.append(TextEntryData.new())
	var problems: PackedStringArray = ContentValidator._check_radio("pois/radio_malo", poi)
	for wanted: String in [
		"battery plastic_jug is not a heavy find", "power_tiles is not positive", "hold_s is not positive",
		"between_s is not positive", "hear_tiles is not positive", "sound no_such_sound is not in the sound bank",
		"two broadcasts abandono", "broadcast el_parte_de_pesca has no words", "broadcast la_dedicatoria has no station",
		"broadcast 4 has no id",
	]:
		assert_true(_any_contains(problems, wanted), "reports: %s (%s)" % [wanted, problems])
	poi.radio.broadcasts.clear()
	assert_true(_any_contains(ContentValidator._check_radio("pois/radio_malo", poi), "has no broadcasts"), "no broadcasts")
	var plain := PoiData.new()
	assert_eq(ContentValidator._check_radio("pois/plain", plain), PackedStringArray(), "a POI with no radio")


# --- helpers -------------------------------------------------------------------------------------

# A started solo session (`players` bodies, the first the test's), stepped by hand, the run seed set.
func _session(run_seed: int = 1, players: int = 1) -> CoopSession:
	session = CrossingRig.make_session(self, players)
	session.world_state["run_seed"] = run_seed
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		body.auto_advance = false
		body.set_physics_process(false)
		body.global_position = RADIO_AT
	me = session.body(CoopSession.HOST_ID)
	return session


# The cave's radio on RADIO_AT in a solo session with an empty heavy-finds keeper, both stepped by hand.
func _radio(run_seed: int = 1, players: int = 1) -> RadioSet:
	_session(run_seed, players)
	keeper = HeavyLoads.new()
	keeper.name = HeavyLoads.NAME
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, null, 0, 0, false)
	radio = RadioSet.new()
	radio.name = RadioSet.NAME_PREFIX + String(CAVE)
	radio.position = RADIO_AT
	session.add_child(radio)
	radio.setup(session, cave)
	radio.set_physics_process(false)
	radio.set_process(false)
	return radio


# A battery laid by the host at `at`.
func _battery(at: Vector2) -> HeavyLoad:
	var laid := keeper.lay(BATTERY, at)
	assert_not_null(laid, "the battery is laid")
	return laid


# The radio's host steps on `seconds`.
func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		radio.advance(STEP_S)


# The rocky key (its look as pinned) as island INDEX of run `run_seed`.
func _rocky_key(run_seed: int) -> IslandLayout:
	return IslandLayout.build(IslandSource.reef_island(_chain(ROCK), INDEX, run_seed, catalog).layout)


# A beach strip of four cells (x 1 to 4 on row 1), the landing at its west end, open water east of it.
static func _strip() -> IslandLayout:
	var data := IslandLayoutData.new()
	data.rows = PackedStringArray(["~~~~~~~~~~~~~~", "~1...~~~~~~~~~", "~~~~~~~~~~~~~~"])
	data.terrain_glyphs = {"~": T.DEEP, ".": T.BEACH, "1": T.BEACH}
	data.solo_spawn_glyph = "1"
	data.coop_spawn_glyphs = "1"
	return IslandLayout.build(data)


func _chain(id: StringName) -> ChainData:
	return catalog.get_entry(&"chains", id) as ChainData


# A broadcast `id` with a station and words in both languages.
static func _entry(id: StringName) -> TextEntryData:
	var made := TextEntryData.new()
	made.id = id
	made.heading_es = "Una emisora"
	made.heading_en = "A station"
	made.body_es = "Palabras."
	made.body_en = "Words."
	return made


static func _any_contains(lines: PackedStringArray, part: String) -> bool:
	for line: String in lines:
		if line.contains(part):
			return true
	return false
