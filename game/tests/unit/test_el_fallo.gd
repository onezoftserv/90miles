extends GutTest
## el-fallo (island-generation "A POI's sign", "A POI's sign rewards its reading", "Flavour signs";
## content-data "A POI's sign read effects"): the rules with no shell. The piling's board names its read
## effects in data (+5 Ánimo once a run to each reader, the flag `pilote_leido`) and the content check
## wants a sign for them; a POI's sign names its POI in the island's text as a fifth word, read back
## (a four-word line names none, an unknown POI is refused); on the host a read lands the effects on a
## reader who is alive, standing, on the island and in reach, once a run, and any other sign lands
## nothing. The real shell is test_el_fallo_solo.gd's, the network test_el_fallo_net.gd's.

const PILING: StringName = &"el_pilote"
const FLAG: StringName = &"pilote_leido"
const CHAIN: StringName = &"final_sandbar"
## The final bar as island 6 has the piling on this seed (test_las_noventa_millas.gd's).
const INDEX: int = 6
const PILING_SEED: int = 1
const M := DataEnums.Meter

var _island_cache: Dictionary[int, GeneratedIsland] = {}


func _bar(seed_value: int = PILING_SEED) -> GeneratedIsland:
	if not _island_cache.has(seed_value):
		_island_cache[seed_value] = IslandGenerator.generate(seed_value, INDEX, GameState.content.get_entry(&"chains", CHAIN) as ChainData)
	return _island_cache[seed_value]


# A started bare session, its host player at the middle, and the board standing 1 tile east of it.
func _board(session: CoopSession, poi_id: StringName = PILING) -> IslandSign:
	var board := IslandSign.new()
	board.name = "Sign0"
	board.poi_id = poi_id
	board.line_es = "AVISO OFICIAL."
	session.add_child(board)
	board.global_position = session.body(1).global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	return board


func _morale(body: PlayerBody) -> float:
	return body.meters.value(M.MORALE)


# --- data and the check ------------------------------------------------------------------------

func test_the_boards_read_effects_live_in_data() -> void:
	var poi := GameState.content.get_entry(&"pois", PILING) as PoiData
	assert_eq(poi.sign_read_effects.size(), 2, "two: the Ánimo and the flag")
	var animo: EffectData = poi.sign_read_effects[0]
	assert_eq(animo.kind, EffectData.Kind.METER_ADD)
	assert_eq(animo.meter, M.MORALE)
	assert_eq(animo.amount, 5.0, "morale +5")
	assert_eq(animo.target, EffectData.Target.ACTOR, "to the reader")
	assert_eq(animo.limit, EffectData.Limit.ONCE_PER_RUN, "on each reader's first read")
	var flag: EffectData = poi.sign_read_effects[1]
	assert_eq(flag.kind, EffectData.Kind.SET_FLAG)
	assert_eq(flag.ref_id, FLAG)
	for id: StringName in GameState.content.list_ids(&"pois"):
		if id != PILING:
			assert_eq((GameState.content.get_entry(&"pois", id) as PoiData).sign_read_effects.size(), 0, "%s reads nothing" % id)


func test_read_effects_want_a_sign_and_no_empty_slot() -> void:
	assert_eq(ContentValidator.check_sign_reads("el_pilote", GameState.content.get_entry(&"pois", PILING) as PoiData).size(), 0, "the board is fine")
	var bad := PoiData.new()
	bad.id = &"tablon"
	bad.sign_read_effects = [EffectData.new()] as Array[EffectData]
	var errors := ContentValidator.check_sign_reads("tablon", bad)
	assert_eq(errors.size(), 1, "no sign")
	assert_string_contains(errors[0], "no sign")
	bad.sign_es = "Un tablón."
	bad.sign_read_effects = [null] as Array[EffectData]
	errors = ContentValidator.check_sign_reads("tablon", bad)
	assert_eq(errors.size(), 1, "an empty slot")
	assert_string_contains(errors[0], "sign_read_effects[0]")


# --- the sign knows its POI, in the island's text ------------------------------------------------

func test_the_piling_bar_names_its_poi_in_the_text() -> void:
	var island := _bar()
	assert_eq(island.built.signs.size(), 1, "the piling stands on this seed")
	if island.built.signs.size() != 1:
		return
	var board := island.built.signs[0]["sign"] as IslandSignData
	assert_eq(board.poi_id, PILING, "the board knows its POI")
	var text: String = IslandLayoutWriter.write(island.layout)
	var sign_lines := Array(text.split("\n")).filter(func(line: String) -> bool: return line.begins_with("sign "))
	assert_eq(sign_lines.size(), 1)
	assert_string_ends_with(String(sign_lines[0]), " el_pilote", "a fifth word names the POI")
	var parsed := IslandLayoutWriter.parse(text, GameState.content)
	assert_not_null(parsed, "the text reads back")
	if parsed == null:
		return
	assert_eq(parsed.signs.size(), 1)
	assert_eq((parsed.signs[0] as IslandSignData).poi_id, PILING, "and keeps the POI")
	assert_eq(IslandLayoutWriter.digest(parsed), island.island_hash, "the same hash round trip")


func test_a_four_word_sign_line_names_no_poi_and_an_unknown_poi_is_refused() -> void:
	var island := _bar()
	var text: String = IslandLayoutWriter.write(island.layout)
	var four: String = text.replace(" el_pilote\n", "\n") if text.contains(" el_pilote\n") else text.trim_suffix(" el_pilote")
	assert_ne(four, text, "the fifth word was there to take away")
	var parsed := IslandLayoutWriter.parse(four, GameState.content)
	assert_not_null(parsed, "a four-word sign line still reads")
	if parsed != null:
		assert_eq((parsed.signs[0] as IslandSignData).poi_id, &"", "naming no POI")
	var unknown: String = four.replace(String(_sign_line(four)), String(_sign_line(four)) + " no_such_poi")
	assert_null(IslandLayoutWriter.parse(unknown, GameState.content), "a POI the catalog lacks is refused")


func _sign_line(text: String) -> String:
	for line: String in text.split("\n"):
		if line.begins_with("sign "):
			return line
	return ""


func test_a_bar_without_the_piling_writes_no_poi_sign() -> void:
	# test_las_noventa_millas.gd's bare seed: no piling, no board, no sign line.
	var island := _bar(2)
	assert_eq(island.built.signs.size(), 0)
	assert_false(IslandLayoutWriter.write(island.layout).contains("\nsign "), "no sign line")


# --- the host's read -----------------------------------------------------------------------------

func test_solo_a_read_in_reach_lands_five_once_and_the_flag() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	var board := _board(session)
	body.meters.set_value(M.MORALE, 50.0)
	assert_eq(board.read_effects().size(), 2)
	board.note_opened()
	assert_almost_eq(_morale(body), 55.0, 0.001, "+5 on the first read")
	assert_true(session.run_record.has_flag(FLAG), "the flag for the exchange")
	board.note_opened()
	board.note_opened()
	assert_almost_eq(_morale(body), 55.0, 0.001, "nothing more on later reads")


func test_out_of_reach_downed_or_off_the_island_lands_nothing() -> void:
	var session := CrossingRig.make_session(self, 2)
	var host := session.body(1)
	var board := _board(session)
	var other := session.body(2)
	other.global_position = board.global_position + Vector2(3.0 * PlayerBody.TILE_SIZE, 0.0)
	assert_false(board.may_read(other), "3 tiles away is out of reach")
	other.global_position = board.global_position + Vector2(0.5 * PlayerBody.TILE_SIZE, 0.0)
	assert_true(board.may_read(other), "half a tile away is in reach")
	other.downed = true
	assert_false(board.may_read(other), "downed")
	other.downed = false
	other.left_island = true
	assert_false(board.may_read(other), "off the island")
	other.left_island = false
	assert_false(board.may_read(null), "nobody")
	# The host's own read from 3 tiles: refused on the host, nothing lands.
	host.meters.set_value(M.MORALE, 40.0)
	host.global_position = board.global_position + Vector2(3.0 * PlayerBody.TILE_SIZE, 0.0)
	board.note_opened()
	assert_almost_eq(_morale(host), 40.0, 0.001, "out of reach: nothing")
	assert_false(session.run_record.has_flag(FLAG), "and no flag")


func test_each_reader_gains_once_for_themselves() -> void:
	var session := CrossingRig.make_session(self, 2)
	var host := session.body(1)
	var other := session.body(2)
	var board := _board(session)
	other.global_position = board.global_position + Vector2(0.0, PlayerBody.TILE_SIZE)
	host.meters.set_value(M.MORALE, 30.0)
	other.meters.set_value(M.MORALE, 30.0)
	var effect: EffectData = board.read_effects()[0]
	# The host's read lands the host's own +5; the other player's claim is still theirs to spend.
	board.note_opened()
	assert_almost_eq(_morale(host), 35.0, 0.001)
	assert_almost_eq(_morale(other), 30.0, 0.001, "a read lands on its reader only")
	assert_true(EffectApplier.claimed(effect, other), "the other player's first read is still to come")
	assert_false(EffectApplier.claimed(effect, host), "the host's is spent")


func test_any_other_sign_reads_nothing() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	body.meters.set_value(M.MORALE, 50.0)
	for poi_id: StringName in [&"", &"hoyo_azul", &"mastil_de_la_boya", &"no_such_poi"]:
		var board := _board(session, poi_id)
		assert_eq(board.read_effects().size(), 0, "%s names no read effects" % poi_id)
		board.note_opened()
		board.free()
	assert_almost_eq(_morale(body), 50.0, 0.001, "nothing changed")
	assert_false(session.run_record.has_flag(FLAG))
