extends GutTest
## cuentas-claras: a line read back between runs says who it is about, claims only what the run knows, and what turns
## up in every other run is not told in the same words. Pure text and exactly one player, offline.

const DIALOGUE: String = "res://resources/dialogue"
const NOTES: String = "_libreta"
## A note without the name it is filed under says who it is about in these words.
const INTRODUCES: Dictionary[StringName, String] = {
	&"caridad_libreta_1": "una vieja que prende el faro",
	&"caridad_libreta_3": "La vieja del faro",
	&"caridad_libreta_known_2": "Volví al faro",
	&"caridad_libreta_known_3": "La maestra del faro",
	&"dayana_libreta_2": "Una enfermera",
	&"dayana_libreta_known_2": "La enfermera",
	&"alfredo_libreta_known_2": "al doctor",
	&"el_chino_libreta_2": "Un tipo escondido",
	&"los_del_motor_libreta_1": "Tres cubanos, una balsa rota",
	&"otros_balseros_libreta_1": "Otra balsa",
	&"ramon_libreta_1": "Un viejo cuida nasas",
	&"ramon_libreta_3": "un pescador",
	&"ramon_libreta_known_2": "El viejo de las nasas",
	&"senora_del_cayo_met_1": "Una señora vive en este cayo",
	&"turista_met_1": "un canadiense",
	&"turista_libreta_known_1": "El canadiense",
	&"turista_libreta_known_3": "al canadiense",
	&"yamile_libreta_known_2": "Suset",
}
## What each file is about, where its name is not the one people say.
const CALLED: Dictionary[String, String] = {
	"el_chino": "Chino", "los_del_motor": "Los del motor", "otros_balseros": "otros balseros", "senora_del_cayo": "señora",
	"tomas": "Tomás", "ramon": "Ramón", "yamile": "Yamilé",
}


func test_a_note_about_somebody_says_who() -> void:
	var read: int = 0
	for file: String in DirAccess.get_files_at(DIALOGUE):
		var id: String = file.trim_suffix(".remap").get_basename()
		if not id.ends_with(NOTES):
			continue
		var who: String = id.trim_suffix(NOTES)
		var called: String = CALLED.get(who, who.capitalize())
		for state: DialogueStateData in (load("%s/%s.tres" % [DIALOGUE, id]) as DialogueData).states:
			for line: DialogueLineData in state.lines:
				read += 1
				var told: String = INTRODUCES.get(line.id, called)
				assert_true(line.text_es.to_lower().contains(told.to_lower()), "%s says who it is about: %s" % [line.id, line.text_es])
	assert_gt(read, 40, "the check has something to check")


## Nobody is told who they are, nor that they were alone when there may have been four. Words these lines had.
func test_the_page_decides_nothing_about_the_player() -> void:
	var never: Dictionary[StringName, PackedStringArray] = {
		&"arrival_tabla_2": ["alone", "solo", "sola"],
		&"arrival_esperanza_nasas_1": ["lo cruzó"],
		&"death_lightning_1": ["paradito"],
		&"death_waterspout_1": ["lo subió"],
		&"death_cocodrilo_2": ["se lo llevó"],
		&"tip_fall_1": ["agachado"],
	}
	var found: Array[StringName] = []
	for file: String in ["survivor_one_liners", "death_one_liners", "death_tips"]:
		for state: DialogueStateData in (load("%s/%s.tres" % [DIALOGUE, file]) as DialogueData).states:
			for line: DialogueLineData in state.lines:
				if not never.has(line.id):
					continue
				found.append(line.id)
				for word: String in never[line.id]:
					assert_false((line.text_es + " " + line.text_en).to_lower().contains(word), "%s says «%s»" % [line.id, word])
	assert_eq(found.size(), never.size(), "every one of them is still there: %s" % [found])


func test_the_one_who_pointed_is_told_only_that() -> void:
	var nick := load("res://resources/nombretes.tres").get("rows").filter(func(row: Resource) -> bool: return row.get("id") == &"nick_dedo_largo")[0] as Resource
	for word: String in ["carg", "carr"]:
		assert_false((String(nick.get("why_es")) + String(nick.get("why_en"))).to_lower().contains(word), "nothing recorded who carried")


# Crossing.can_refloat_by counts what lies loose in the bag; what is tied in a bundle does not mend a raft.
func test_the_wood_that_saves_a_raft_is_loose() -> void:
	var tip := DeathLines.tips_of(&"drowning", GameState.content).filter(func(line: DialogueLineData) -> bool: return line.id == &"tip_drowning_3")[0] as DialogueLineData
	assert_string_contains(tip.text_es, "dos maderas sueltas en el bulto")
	assert_string_contains(tip.text_en, "two loose pieces of driftwood")
	var bag := Inventory.new()
	add_child_autofree(bag)
	bag.add(&"driftwood", 2)
	var tied: Array[InventorySlot] = [bag.slots[0].copy()]
	assert_eq(bag.count_id(&"driftwood"), 2, "loose, it counts")
	bag.remove_id(&"driftwood", 2)
	assert_true(bag.add_bundle(&"jaba_amarrada", tied))
	assert_eq(bag.count_id(&"driftwood"), 0, "tied up in a bundle it does not")


func test_the_bottle_is_told_in_several_ways() -> void:
	var ways: Array[DialogueLineData] = BottleTuning.standard().found_ways()
	assert_gte(ways.size(), 3)
	assert_eq(BottleTuning.standard().libreta_found.size() % 2, 0, "Spanish and English in step")
	var ids: Array[StringName] = []
	for way: DialogueLineData in ways:
		assert_false(ids.has(way.id), String(way.id))
		ids.append(way.id)
		assert_lte(maxi(way.text_es.length(), way.text_en.length()), 125, String(way.id))
		assert_string_contains(way.text_es, "palo", "it says what to look for")
		assert_string_contains(way.text_en, "pole", "it says what to look for")


func test_solo_the_next_bottle_is_written_down_in_other_words() -> void:
	var rig := PeopleRig.new(self, "test_cuentas_claras")
	rig.before()
	var written: Array[StringName] = []
	for run: int in 3:
		var shell := rig.shell()
		assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
		var beats: Array[RefCounted] = [CrossingBeat.create(40.0, CrossingBeat.Kind.FLOTSAM, 3, CrossingBottle.piece(CrossingTuning.standard()))]
		var crossing := CrossingRig.launch_on(shell.session, &"raft", [1] as Array[int], 100.0, 60.0, beats)
		CrossingRig.run(crossing, 39.0)
		assert_true(crossing.take_flotsam(0, 1), "fished out")
		shell.hud.sign_note.close()
		for entry: Dictionary in LibretaKeeper.of(shell.session).book().entries:
			if entry.get("note", &"") == BotellaKeeper.NOTE_KEY:
				written.append(entry["id"])
		crossing.queue_free()
		LibretaKeeper.close(shell.session, RunSummary.new())
		shell.free()
		NetManager.leave()
		NetManager.start_solo()
	assert_eq(written, [&"bottle_found_1", &"bottle_found_2", &"bottle_found_3"] as Array[StringName], "three runs, three ways")
	rig.after()
