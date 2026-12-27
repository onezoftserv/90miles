extends GutTest
## letra-fresca (npcs-dialogue "Found texts", island-generation "What a sign says next time" and "Painted slogans",
## libreta "Back on the same cay", "Let go by the coast guard" and "The page after a landing", content-data "What a
## keepsake says when it acts") with exactly 1 player, offline (no hosting, no port, no second peer), through the
## real shell: what is written in the world and in the notebook remembers what this player has read.

const SANDBAR: StringName = &"sandbar"
const COAST: StringName = &"coast_cay"
const DIARY: StringName = &"diario_periodo_especial"
const NOTE: StringName = &"bottle_note"
const VIRGIN: StringName = &"virgen_del_cayo"
const KNOT: StringName = &"nudo_pescador"
const CONSIGNAS_ISLAND: int = 5
const NEW_POOLS: Array[StringName] = [Libreta.AFTER_LANDING, Libreta.BACK_AGAIN, Libreta.LET_GO]
## The libreta card's caps for a line that is no promise (test_libreta.gd).
const LINE_CHARS: int = 125
const LINE_WRAP: int = 5

var rig: PeopleRig
var shell: GameShell


func before_each() -> void:
	rig = PeopleRig.new(self, "test_letra_fresca_solo")
	rig.before()
	ChainVariants.pin(SANDBAR, &"")
	ChainVariants.pin(COAST, &"")


func after_each() -> void:
	ChainVariants.unpin_all()
	rig.after()


func _start(run_seed: int = 7) -> void:
	shell = rig.shell(run_seed)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")


func _end_run(landed: bool = false) -> void:
	shell.travel.landed = landed
	var made := RunSummary.collect(shell.session, shell.travel.islands_reached, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	LibretaKeeper.close(shell.session, made)
	shell.free()
	shell = null
	NetManager.leave()
	NetManager.start_solo()


func _profile() -> Perfil:
	return Perfil.load_from(Perfil.path_beside(rig.settings_path))


func _sign_saying(line: String) -> IslandSign:
	for child: Node in shell.session.get_children():
		if child is IslandSign and (child as IslandSign).line_es == line:
			return child as IslandSign
	return null


# What this peer's player reads at `at`.
func _read(at: IslandSign) -> String:
	shell.session.body(1).global_position = at.global_position + Vector2(8.0, 0.0)
	shell.hud.sign_note.open(at)
	assert_true(shell.hud.sign_note.is_open(), "the note opens")
	var said: String = shell.hud.sign_note.text_shown()
	shell.hud.sign_note.close()
	return said


static func _layout_sign(island: IslandLayoutData, text_id: StringName) -> IslandSignData:
	for data: IslandSignData in island.signs:
		if data.text_id == text_id:
			return data
	return null


func _island(id: StringName) -> IslandLayoutData:
	return GameState.content.get_entry(&"islands", id) as IslandLayoutData


# Every sign with more than one text, by what it is remembered by.
func _families() -> Array[Letreros.Ways]:
	var found: Array[Letreros.Ways] = []
	for id: StringName in GameState.content.list_ids(&"islands"):
		var layouts: Array[IslandLayoutData] = [_island(id)]
		for variant: ChainVariantData in layouts[0].variants:
			if variant.layout != null:
				layouts.append(variant.layout)
		for layout: IslandLayoutData in layouts:
			for data: IslandSignData in layout.signs:
				found.append(Letreros.of_sign(data))
	for id: StringName in GameState.content.list_ids(&"pois"):
		found.append(Letreros.of_poi(GameState.content.get_entry(&"pois", id) as PoiData))
	for id: StringName in GameState.content.list_ids(&"set_pieces"):
		found.append(Letreros.of_piece(GameState.content.get_entry(&"set_pieces", id) as SetPieceData))
	for id: StringName in GameState.content.list_ids(ParajeDresser.CATALOG_TYPE):
		found.append(Letreros.of_paraje(GameState.content.get_entry(ParajeDresser.CATALOG_TYPE, id) as ParajeData))
	return found.filter(func(ways: Letreros.Ways) -> bool: return ways != null)


# --- the page not read yet ---------------------------------------------------------------------------

func test_solo_a_text_goes_on_where_the_run_before_left_it() -> void:
	var text := GameState.content.get_entry(&"items", NOTE) as TextData
	var read := PackedStringArray()
	for run: int in 5:
		_start()
		var pages := PackedStringArray()
		var lectura := Lectura.of(shell.session)
		lectura.pages_received.connect(func(_id: StringName, ids: PackedStringArray) -> void: pages.append_array(ids))
		lectura.read(shell.session.body(1), text)
		assert_eq(pages.size(), 1, "one page a read")
		read.append_array(pages)
		if run == 1:
			lectura.read(shell.session.body(1), text)
			assert_eq(pages[1], String(text.entries[2].id), "another copy in the same run: the next one")
			read.append(pages[1])
		_end_run()
	var order := PackedStringArray()
	for entry: TextEntryData in text.entries:
		order.append(String(entry.id))
	assert_eq(read.slice(0, 4), order, "every page is read once before any comes back, in the text's order")
	assert_eq(read.slice(4), PackedStringArray([order[0], order[1]]), "then the ones read longest ago")


func test_a_page_goes_to_each_reader_on_their_own() -> void:
	var text := GameState.content.get_entry(&"items", DIARY) as TextData
	_start()
	var body := shell.session.body(1)
	assert_eq(Lectura.pages_for(text, body, [], null)[0], text.entries[0], "the diary keeps its order for a new reader")
	body.heard_before = {YaDicho.key_of(Lectura.page_key(DIARY, text.entries[0].id)): 1}
	assert_eq(Lectura.pages_for(text, body, [], null)[0], text.entries[1], "whoever read the first gets the second")
	assert_eq(Lectura.pages_for(text, null, [], null)[0], text.entries[0], "a reader nobody knows, the first")
	assert_eq(Lectura.pages_for(text, body, [text.entries[1].id], null)[0], text.entries[2], "of those not read this run")


# --- signs -------------------------------------------------------------------------------------------

func test_solo_the_first_board_says_something_else_each_run() -> void:
	var board: IslandSignData = _layout_sign(_island(SANDBAR), &"letrero_primero")
	var ways: Letreros.Ways = Letreros.of_sign(board)
	assert_eq(ways.count(), 3, "the plain one and two more")
	for run: int in 5:
		_start()
		var at: IslandSign = _sign_saying(board.text_es)
		assert_not_null(at, "it stands with its plain words")
		var said: String = _read(at)
		assert_eq(said, ways.es([0, 1, 2, 0, 1][run]), "run %d" % [run + 1])
		assert_eq(_read(at), said, "read again in the same run it says the same")
		_end_run()


func test_solo_the_twin_sandbars_board_is_the_same_board() -> void:
	var board: IslandSignData = _layout_sign(_island(SANDBAR), &"letrero_primero")
	_start()
	assert_eq(_read(_sign_saying(board.text_es)), board.text_es)
	_end_run()
	ChainVariants.pin(SANDBAR, &"gemelos")
	_start()
	assert_eq(shell.travel.chain_variant(), &"gemelos")
	assert_eq(_read(_sign_saying(board.text_es)), board.more_texts[0], "read on the other sandbar: the next one here")


func test_solo_a_sign_says_the_same_after_a_capture() -> void:
	var sticks: IslandSignData = _layout_sign(_island(COAST), &"palos_en_cruz")
	_start()
	await rig.go_to(shell, 2)
	assert_eq(_read(_sign_saying(sticks.text_es)), sticks.text_es)
	shell.travel.restart()
	await wait_process_frames(2)
	await rig.go_to(shell, 2)
	assert_eq(_read(_sign_saying(sticks.text_es)), sticks.text_es, "the same sign, the same run")
	_end_run()
	_start()
	await rig.go_to(shell, 2)
	var at: IslandSign = _sign_saying(sticks.text_es)
	assert_eq(_read(at), sticks.more_texts[0], "the next run, the other")
	assert_eq(at.line("en"), sticks.more_texts[1], "in English too")


# The camp's sign is rolled by the run (otro-cartel); what is read is what has not been.
func test_solo_a_camp_never_tells_the_same_twice_before_all_were_read() -> void:
	var camp := GameState.content.get_entry(ParajeDresser.CATALOG_TYPE, &"campamento") as ParajeData
	var ways: Letreros.Ways = Letreros.of_paraje(camp)
	var read: Array[int] = []
	for run_seed: int in [7, 7, 7]:
		_start(run_seed)
		var at := IslandSign.new()
		at.line_es = camp.sign_on(run_seed, 1, "es")
		at.line_en = camp.sign_on(run_seed, 1, "en")
		shell.session.add_child(at)
		read.append(ways.find(_read(at)))
		assert_eq(at.line_en, ways.en(read[-1]), "both languages change together")
		_end_run()
	assert_eq(read[0], ways.find(camp.sign_on(7, 1, "es")), "the first run reads the one that stands")
	for way: int in read:
		assert_eq(read.count(way), 1, "three runs with the same roll, three signs: %s" % [read])


func test_solo_a_second_virgin_in_the_run_is_another_one() -> void:
	var piece := GameState.content.get_entry(&"set_pieces", VIRGIN) as SetPieceData
	_start()
	var said: Array[String] = []
	for n: int in 2:
		var at := AnimoPlace.new()
		at.piece_id = VIRGIN
		at.line_es = piece.description_es
		at.line_en = piece.description_en
		at.position = Vector2(200.0 + 64.0 * n, 200.0)
		shell.session.add_child(at)
		said.append(_read(at))
	assert_eq(said, [piece.description_es, piece.more_descriptions[0]] as Array[String])


func test_a_sign_with_one_text_says_it_and_so_does_a_note_with_no_run() -> void:
	var plain := IslandSign.new()
	autofree(plain)
	plain.line_es = "Un letrero cualquiera."
	assert_null(Letreros.of(plain))
	var board := IslandSign.new()
	autofree(board)
	board.line_es = _layout_sign(_island(SANDBAR), &"letrero_primero").text_es
	Letreros.read(board, null)
	assert_eq(board.line_es, _layout_sign(_island(SANDBAR), &"letrero_primero").text_es, "no profile to ask: the plain one")


func test_every_text_of_a_sign_is_whole_and_fits_and_keeps_what_it_teaches() -> void:
	var families: Array[Letreros.Ways] = _families()
	var by_id: Dictionary[String, PackedStringArray] = {}
	for ways: Letreros.Ways in families:
		assert_false(ways.id.is_empty(), "remembered by something: %s" % ways.es(0))
		assert_eq(ways.texts.size() % 2, 0, "%s: each Spanish text has its English" % ways.id)
		assert_true(not by_id.has(ways.id) or by_id[ways.id] == ways.texts, "%s: one id, one list" % ways.id)
		by_id[ways.id] = ways.texts
		for text: String in ways.texts:
			assert_false(text.strip_edges().is_empty(), "%s in both languages" % ways.id)
			assert_lte(SignNote.wrap_count(text), SignNote.MAX_LINES, "%s fits the note: %s" % [ways.id, text])
	for id: String in ["letrero_primero", "radio_ruso", "muro_gusano", "muro_vigilancia", "palos_en_cruz", "casa_avanzada", "muro_el_plan",
			"muro_la_captura", "paso_del_canal", "cartel_antena", "cartel_palo_de_los_nombres", "cartel_faro_muerto", "cartel_refri",
			"letrero_hoyo_azul", "lugar_virgen_del_cayo", "lugar_balsa_rota", "cartel_campamento", "cartel_bote_varado", "cartel_se_vende_balsa"]:
		assert_true(by_id.has(id), "%s has more than one" % id)
	# What a sign teaches is in every way of it, and what is painted there does not change.
	var taught: Dictionary[String, Array] = {
		"letrero_primero": [["noventa millas", "ninety miles"], ["cámaras y soga", "tubes and rope"], ["de noche", "at night"]],
		"muro_gusano": [["EL GUSANO SE VA, LA PATRIA SE QUEDA", "THE WORM LEAVES, THE HOMELAND STAYS"]],
		"muro_vigilancia": [["VIGILANCIA REVOLUCIONARIA", "REVOLUTIONARY VIGILANCE"], ["amárrate contra el piso o rema pa' fuera de la luz", "tie yourself down flat or paddle out of it"]],
		"muro_el_plan": [["¡PESCADORES, A CUMPLIR EL PLAN!", "FISHERMEN, FULFILL THE PLAN!"], ["amárrate contra el piso o rema pa' fuera de la luz", "tie yourself down flat or paddle out of it"]],
		"casa_avanzada": [["AQUÍ VIVE UN TRABAJADOR DE AVANZADA", "A VANGUARD WORKER LIVES HERE"]],
		"muro_la_captura": [["TU CAPTURA ES DE LA PATRIA", "YOUR CATCH BELONGS TO THE HOMELAND"]],
		"palos_en_cruz": [["Dos palos en cruz", "Two crossed sticks"], ["cav", "ig"]],
		"paso_del_canal": [["seco", "dry"], ["arrastra los pies", "shuffle your feet"], ["rayas", "stingrays"]],
		"letrero_hoyo_azul": [["Chicho", "Chicho"], ["motor", "motor"], ["peces león", "lionfish"]],
		"cartel_se_vende_balsa": [["Dos cámaras", "Two tubes"], ["palos", "poles"], ["soga", "rope"]],
		"lugar_virgen_del_cayo": [["uno respira mejor", "You breathe easier"]],
	}
	for id: String in taught:
		for at: int in by_id[id].size():
			for words: Array in taught[id]:
				assert_string_contains(by_id[id][at], words[at % 2])
	# Half of the rafts for sale have no rope, so none of their signs swears to it.
	for at: int in by_id["cartel_se_vende_balsa"].size():
		var hedge: String = ["(si|según)", "(if|depending)"][at % 2]
		assert_not_null(RegEx.create_from_string("(soga|rope)[^.]*" + hedge).search(by_id["cartel_se_vende_balsa"][at]), by_id["cartel_se_vende_balsa"][at])


# --- the slogans -------------------------------------------------------------------------------------

func test_solo_only_the_first_slogan_of_a_run_tells_who_paints() -> void:
	_start()
	await rig.go_to(shell, CONSIGNAS_ISLAND)
	var consignas := NpcKeeper.of(shell.session).consignas
	var rows: PackedInt32Array = consignas.placement(CONSIGNAS_ISLAND)["rows"]
	var said: Array[String] = []
	for slot: int in [2, 0, 2]:
		consignas.advance(1.0)
		said.append(_read(consignas.slogan(slot)))
	assert_eq(said[0], consignas.table.sign_text(rows[2], "es"), "the first tells it")
	assert_eq(said[1], consignas.table.sign_text(rows[0], "es", true), "the second says it short")
	assert_lt(said[1].length() - consignas.table.slogans[rows[0]].text_es.length(), 50, said[1])
	assert_eq(said[2], said[0], "the first, read again, says the same")
	for row: int in consignas.table.slogans.size():
		for locale: String in ["es", "en"]:
			var words: String = consignas.table.sign_text(row, locale, true)
			assert_lte(SignNote.wrap_count(words), SignNote.MAX_LINES, words)
			assert_false(words.contains("%"))
		assert_false(consignas.table.libreta_line(row).text_es.contains("pintao"), "a lobster is not pintao")


# --- the libreta -------------------------------------------------------------------------------------

func _notes(prefix: String) -> Array[Dictionary]:
	return LibretaKeeper.of(shell.session).book().entries.filter(func(entry: Dictionary) -> bool:
		return String(entry.get("note", &"")).begins_with(prefix))


func test_solo_back_on_a_cay_after_a_capture_there_is_a_card() -> void:
	_start()
	var keeper := LibretaKeeper.of(shell.session)
	await rig.go_to(shell, 2)
	assert_eq(_notes("de_vuelta").size(), 0, "a first landing has its own line and no more")
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(keeper.book().entries.size(), 1, "the first beach has its page already, the promise")
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	var notes: Array[Dictionary] = _notes("de_vuelta")
	assert_eq(notes.size(), 1, "the second landing writes a note")
	assert_eq(keeper.card.text_shown(), notes[0]["es"], "and shows it")
	assert_eq(notes[0]["id"], &"libreta_de_vuelta_1")
	keeper.card.clear()
	assert_true(keeper.note_landing().is_empty(), "once a landing")
	shell.travel.restart()
	await wait_process_frames(2)
	await rig.go_to(shell, 2)
	assert_eq(_notes("de_vuelta")[-1]["id"], &"libreta_de_vuelta_2", "the third landing, in other words")
	assert_eq(keeper.book().entries.filter(func(entry: Dictionary) -> bool: return not entry.has("note")).size(), 1, "the island's own line is one")
	_end_run()
	_start()
	await rig.go_to(shell, 2)
	shell.travel.restart()
	await wait_process_frames(2)
	await rig.go_to(shell, 2)
	assert_eq(_notes("de_vuelta")[0]["id"], &"libreta_de_vuelta_3", "the next run goes on from there")


# A run left for later (la-pausa-larga) goes on with the notebook and the signs as they were.
func test_solo_a_run_gone_on_with_reads_the_same() -> void:
	RunSave.enabled = true
	var sticks: IslandSignData = _layout_sign(_island(COAST), &"palos_en_cruz")
	_start()
	await rig.go_to(shell, 2)
	_read(_sign_saying(sticks.text_es))
	_end_run()
	_start()
	await rig.go_to(shell, 2)
	shell.travel.restart()
	await wait_process_frames(2)
	await rig.go_to(shell, 2)
	assert_eq(_read(_sign_saying(sticks.text_es)), sticks.more_texts[0])
	assert_eq(_notes("de_vuelta").size(), 1)
	assert_true(RunSaveKeeper.of(shell.session).leave())
	shell.back_to_title()
	await wait_process_frames(2)
	assert_true(shell.go_on_solo())
	await wait_process_frames(4)
	var card := LibretaKeeper.of(shell.session).card
	assert_eq(_notes("de_vuelta").size(), 1, "one note of that landing")
	assert_eq(card.text_shown(), _notes("de_vuelta")[0]["es"], "the card opens on the last page written")
	card.dismiss()
	assert_ne(card.text_shown(), _notes("de_vuelta")[0]["es"], "and once")
	assert_eq(_read(_sign_saying(sticks.text_es)), sticks.more_texts[0], "the sign says what it said")
	RunSave.new(Perfil.path_beside(rig.settings_path)).forget()
	RunSave.enabled = false


# After a capture the party may head for another of the stop's cays: that one has its own line to write.
func test_another_cay_of_the_same_stop_writes_its_own_line() -> void:
	var book := Libreta.open(3, 0)
	assert_false(book.write_arrival(3, 2, {"isle": "reef_traps"}).is_empty())
	assert_true(book.write_arrival(3, 3, {"isle": "reef_traps"}).is_empty(), "the same cay again: nothing")
	assert_false(book.write_arrival(3, 3, {"isle": "mangrove_maze"}).is_empty(), "another one of the fork")
	assert_true(book.write_arrival(3, 4, {"isle": "reef_traps"}).is_empty())
	assert_eq(book.entries.size(), 2)


func test_solo_let_go_by_the_guard_the_libreta_says_so_once() -> void:
	_start()
	var keeper := LibretaKeeper.of(shell.session)
	await rig.go_to(shell, 2)
	shell.travel.release()
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 3, "set down on the next one")
	var notes: Array[Dictionary] = _notes(String(Libreta.LET_GO))
	assert_eq(notes.size(), 1, "a note of that boat")
	assert_eq(notes[0]["id"], &"libreta_soltaron_1")
	assert_true(keeper.book().has_entry(3), "and the cay has its own line all the same")
	await rig.go_to(shell, 4)
	assert_eq(_notes(String(Libreta.LET_GO)).size(), 1, "a crossing by raft is nobody's favour")
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(_notes(String(Libreta.LET_GO)).size(), 1, "nor is being sent back")
	assert_eq(_notes("de_vuelta").size(), 1, "that is coming back")


func test_solo_the_run_after_a_landing_opens_with_one_more_page() -> void:
	_start()
	assert_true(LibretaKeeper.of(shell.session).book().after_landing_entry().is_empty(), "nobody has landed yet")
	_end_run(true)
	_start()
	var keeper := LibretaKeeper.of(shell.session)
	var added: Dictionary = keeper.book().after_landing_entry()
	assert_eq(added.get("id"), &"libreta_after_landing_1", "the run before landed")
	assert_eq(keeper.card.text_shown(), Libreta.text(keeper.book().promise_entry()), "the promise first")
	keeper.card.dismiss()
	assert_eq(keeper.card.text_shown(), added["es"], "then that")
	assert_eq(keeper.card.header_shown(), "Día 1 · Milla 0")
	var pages: Array[Dictionary] = LibretaPage.pages_of(keeper.book(), "en")
	assert_eq(pages.size(), 2)
	assert_eq(pages[1]["text"], added["en"], "and the libreta keeps it on its first page")
	_end_run()
	_start()
	assert_true(LibretaKeeper.of(shell.session).book().after_landing_entry().is_empty(), "a run that did not land comes after nothing")
	var book := LibretaKeeper.of(shell.session).book()
	var ids: Array[StringName] = []
	for landings: int in range(1, 5):
		book.landings_before = landings
		ids.append(book.after_landing_entry()["id"])
	assert_eq(ids, [&"libreta_after_landing_1", &"libreta_after_landing_2", &"libreta_after_landing_3", &"libreta_after_landing_1"] as Array[StringName], "by turns")


func test_the_new_pools_are_in_both_languages_and_fit_the_card() -> void:
	var lines := DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID)
	assert_eq([lines.count(NEW_POOLS[0]), lines.count(NEW_POOLS[1]), lines.count(NEW_POOLS[2])], [3, 6, 2])
	for pool: StringName in NEW_POOLS:
		for line: DialogueLineData in lines.pool(pool):
			for text: String in [line.text_es, line.text_en]:
				assert_false(text.is_empty(), "%s in both languages" % line.id)
				assert_lte(text.length(), LINE_CHARS, "%s: %d characters" % [line.id, text.length()])
				assert_lte(SignNote.wrap_count(text), LINE_WRAP, "%s fits the card" % line.id)


# The ending reads the whole libreta in a row: a note about somebody says who (beto16).
func test_every_note_about_a_companion_says_whose_it_is() -> void:
	var names: Dictionary[StringName, String] = {&"marisol": "Marisol", &"alfredo": "Alfredo", &"tomas": "Tomás", &"tania": "Tania", &"yunior": "Yunior", &"yusnavy": "Yusnavy"}
	for id: StringName in names:
		for line: DialogueLineData in DeathLines.from_catalog(GameState.content, StringName(NpcKeeper.LIBRETA_ID % id)).pool(NpcKeeper.LIBRETA_STATE):
			for text: String in [line.text_es, line.text_en, line.text_es_soft, line.text_en_soft]:
				if not text.is_empty():
					assert_string_contains(text, names[id])


# --- the station's kitchen and the keepsakes ---------------------------------------------------------

func test_solo_the_station_never_serves_the_same_breakfast_twice_running() -> void:
	var words := SinGasolinaTuning.standard()
	assert_eq([LineWays.count(words.party_line), LineWays.count(words.jabita_line)], [3, 3])
	_start()
	for time: int in 4:
		shell.hud._return_lines.clear()
		shell.hud._on_back_from_the_station()
		assert_eq(shell.hud._return_lines, [words.of_party("es", time), words.of_jabita("es", time)] as Array[String], "capture %d" % [time + 1])
	for locale: String in ["es", "en"]:
		for nth: int in 3:
			for line: String in [words.of_party(locale, nth), words.of_jabita(locale, nth)]:
				assert_lte(Letra.wrap(line, HudNotice.TEXT_PX).size(), HudNotice.ROWS_MAX, line)


func test_solo_a_keepsake_says_it_in_other_words_the_next_run() -> void:
	var read: Array[String] = []
	for run: int in 4:
		_start()
		shell.hud.notice.clear()
		shell.hud._on_keepsake_acted(KNOT)
		read.append(shell.hud.notice.shown_text())
		_end_run()
	assert_eq(read, [Recuerdos.acted_text(KNOT, 0), Recuerdos.acted_text(KNOT, 1), Recuerdos.acted_text(KNOT, 2), Recuerdos.acted_text(KNOT, 0)] as Array[String])
	for keepsake: KeepsakeData in Recuerdos.all():
		assert_eq(Recuerdos.acted_ways(keepsake.id), 0 if keepsake.acted_es.is_empty() else 3, "%s" % keepsake.id)
		for nth: int in Recuerdos.acted_ways(keepsake.id):
			for locale: String in ["es", "en"]:
				Habla.set_locale(locale)
				assert_lte(Letra.wrap(Recuerdos.acted_text(keepsake.id, nth), HudNotice.TEXT_PX).size(), HudNotice.ROWS_MAX, Recuerdos.acted_text(keepsake.id, nth))
			Habla.set_locale("es")
