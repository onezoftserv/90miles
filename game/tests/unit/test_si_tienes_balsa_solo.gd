extends GutTest
## si-tienes-balsa: before the hurricane nobody tells whoever has no raft to tie one, a raft that broke is told
## of in words that hold after the next one is built, and the libreta's first page on Ramón says nothing he did not
## tell whoever came with his son's photo in hand. Exactly one player, offline.

const CICLON: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const ROSITA: StringName = &"rosita"
const RAMON: StringName = &"ramon"
const PHOTO: StringName = &"foto_del_hijo"
## The state of a companion's news ("Word gets round"), and the topics read here.
const NEWS: StringName = &"noticias"
const SKY: StringName = &"cielo"
const BROKEN: StringName = &"rota"
## What says that there is a raft: "si hay balsa" and "¿Y balsa, tienes?" ask.
const ORDERS: Array[String] = ["marra la balsa", "marraste la balsa", "tu balsa", "al nudo", "ese nudo"]
const ORDERS_EN: Array[String] = ["tie the raft", "tie up the raft", "your raft", "that knot"]
## What only his greeting to a stranger with no photo tells: the question, the three years, the sea's answer.
const ONLY_ASKED: Array[String] = ["Preguntó", "busca una", "tres años", "vuelva mañana", "dice"]

var rig: PeopleRig = null


func before_each() -> void:
	rig = PeopleRig.new(self, "test_si_tienes_balsa_solo")
	rig.before()


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	rig.after()


func _lines(id: StringName, of_state: StringName, slot: StringName = &"") -> Array[DialogueLineData]:
	var found: Array[DialogueLineData] = []
	var talk := GameState.content.get_entry(&"dialogue", id) as DialogueData
	for state: DialogueStateData in talk.states:
		if state.state != of_state:
			continue
		for line: DialogueLineData in state.lines:
			if slot.is_empty() or line.slot == slot:
				found.append(line)
	return found


func _names_no_raft_to_tie(line: DialogueLineData) -> void:
	for order: String in ORDERS:
		assert_false(line.text_es.contains(order), "%s: %s" % [line.id, line.text_es])
	for order: String in ORDERS_EN:
		assert_false(line.text_en.contains(order), "%s: %s" % [line.id, line.text_en])


func test_solo_with_no_raft_rosita_asks_if_there_is_one() -> void:
	Journey.use(CICLON.storm_journey())
	ChainVariants.pin(&"storm_family", &"")
	var shell := rig.shell()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON.on_the_key(shell), 20.0)
	WeatherManager.stop()
	assert_null(shell.session.get_node_or_null(RaftChip.RAFT_NAME), "no raft on this beach")
	var heard := PeopleRig.talk(shell, ROSITA)
	heard.append_array(PeopleRig.talk(shell, ROSITA))
	assert_has(heard, &"rosita_greet_2")
	assert_has(heard, &"rosita_warn_bote", "and then the family's boat, still loose")
	var said := 0
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", &"rosita_talk") as DialogueData).states:
		for line: DialogueLineData in state.lines:
			if heard.has(line.id):
				said += 1
				_names_no_raft_to_tie(line)
	assert_gte(said, heard.size())


func test_whoever_she_knows_is_asked_too() -> void:
	var read := 0
	for line: DialogueLineData in _lines(&"rosita_talk", &"greet"):
		_names_no_raft_to_tie(line)
		if line.text_es.contains("palos gordos"):
			read += 1
			assert_true(line.text_es.contains("Si 'tá suelta") or line.text_es.contains("si hay balsa"), line.text_es)
			assert_true(line.text_en.contains("If it's loose") or line.text_en.contains("if there's a raft"), line.text_en)
	assert_gte(read, 2)


func test_no_companion_speaks_of_a_knot_nobody_may_have_tied() -> void:
	var read := 0
	for id: StringName in GameState.content.list_ids(&"dialogue"):
		if not String(id).ends_with("_talk"):
			continue
		for line: DialogueLineData in _lines(id, NEWS, SKY):
			read += 1
			_names_no_raft_to_tie(line)
	assert_gte(read, 10, "the ten companions")


func test_ramons_word_on_a_broken_raft_holds_with_the_next_one_built() -> void:
	var lines := _lines(&"ramon_talk", NEWS, BROKEN)
	assert_eq(lines.size(), 1)
	assert_false(lines[0].text_es.contains("Arma otra"), lines[0].text_es)
	assert_false(lines[0].text_en.contains("Build another"), lines[0].text_en)


func test_solo_met_with_the_photo_the_libreta_writes_only_what_he_told() -> void:
	var shell := rig.shell(33)
	var body := shell.session.body(1)
	await rig.go_to(shell, 3)
	body.inventory.add(PHOTO, 1)
	assert_eq(PeopleRig.talk(shell, RAMON)[0], &"ramon_greet_photo_1")
	var last: Dictionary = LibretaKeeper.of(shell.session).book().entries[-1]
	assert_eq(last["note"], &"npc_ramon")
	assert_string_contains(String(last["es"]), "Ramón")
	assert_string_contains(String(last["es"]), "balsa azul")
	var pages := DeathLines.from_catalog(GameState.content, &"ramon_libreta").pool(NpcKeeper.LIBRETA_STATE)
	assert_eq(pages.size(), 3)
	for page: DialogueLineData in pages:
		for told: String in ONLY_ASKED:
			assert_false(page.text_es.contains(told), "%s: %s" % [page.id, page.text_es])
		assert_between(page.text_es.length(), 1, 125)
		assert_between(page.text_en.length(), 1, 125)
