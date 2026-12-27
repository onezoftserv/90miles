extends GutTest
## con-otras-palabras: what a player hears most in a run (the favour asked, the favour still open, a meal, a
## drink, hunger, a dry flask) has more than one way to be said, each asks for the same things, and the
## way not heard yet comes first. With exactly 1 player, offline.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const RUN_SEED: int = 7
const TALK: String = "%s_talk"
## "person|state" -> how many ways to ask, and the words none of them may leave out.
const ASKS: Dictionary[String, String] = {
	"ramon|ramon_la_nasa_offer": "3|dos palos",
	"ramon|watched_ramon_la_nasa_offer": "2|os palos",
	"ramon|esperanza_ii_greet": "3|res clavos;próximo cayo;aben cuatro;más cerca;e noche",
	"otros_balseros|balseros_la_soga_offer": "3|os rollos;cámara",
	"los_del_motor|motor_de_la_discordia_offer": "3|mecánico;cuatro clavos;dos cámaras",
	"yamile|yamile_la_lona_offer": "3|lona;manglar;sal",
	"turista|turista_el_coco_offer": "3|coco;teléfono;minuto",
	"caridad|caridad_el_queroseno_offer": "2|queroseno;dos;bajos",
}
## State -> how many lines each companion who has it holds at least.
const DAILY: Dictionary[StringName, int] = {
	&"fed": 5, &"hungry": 4, &"flask_filled": 3, &"flask_empty": 2, &"food_full": 2, &"food_refused": 2,
}


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	NetManager.leave()


func _ways(person: StringName, state: StringName) -> Array[DialogueStateData]:
	var found: Array[DialogueStateData] = []
	for each: DialogueStateData in (GameState.content.get_entry(&"dialogue", StringName(TALK % person)) as DialogueData).states:
		if each.state == state:
			found.append(each)
	return found


func _listener(perfil: Perfil) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.heard_before = YaDicho.places(YaDicho.row(perfil))
	return body


func test_every_way_of_asking_asks_for_the_same() -> void:
	for ask: String in ASKS:
		var ways := _ways(StringName(ask.get_slice("|", 0)), StringName(ask.get_slice("|", 1)))
		assert_eq(ways.size(), int(ASKS[ask].get_slice("|", 0)), ask)
		for way: DialogueStateData in ways:
			var told: String = " ".join(PackedStringArray(way.lines.map(func(line: DialogueLineData) -> String: return line.text_es)))
			for word: String in ASKS[ask].get_slice("|", 1).split(";"):
				assert_true(told.contains(word), "%s, '%s': %s" % [ask, word, told])
			assert_eq(way.choices, ways[0].choices, "%s: the same answers to give" % ask)


func test_a_lone_player_is_asked_in_other_words_the_next_run() -> void:
	for ask: String in ASKS:
		var person := StringName(ask.get_slice("|", 0))
		var state := StringName(ask.get_slice("|", 1))
		var perfil := Perfil.new(UserTmp.path("test_con_otras_palabras.cfg"))
		var opened: Array[StringName] = []
		for run: int in int(ASKS[ask].get_slice("|", 0)):
			var body := _listener(perfil)
			# gente-con-memoria: whoever heard them in an earlier run has met them (Ramón at his boat reads it).
			body.known_by = {person: run}
			var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", person) as NpcData, GameState.content, RUN_SEED)
			var lines: Array[StringName] = talk.state_lines(state, body.get_instance_id(), body)
			assert_gt(lines.size(), 0, ask)
			assert_false(opened.has(lines[0]), "%s, run %d: %s" % [ask, run + 1, lines[0]])
			opened.append(lines[0])
			for line: StringName in lines:
				perfil.keep_heard(PackedStringArray([String(line)]))


func test_a_meal_and_a_drink_are_thanked_in_more_than_two_ways() -> void:
	var eaters: int = 0
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		if npc.companion == null:
			continue
		eaters += 1
		# la-foto: Ramón eats like the rest once he joins, so he says so like the rest.
		for state: StringName in [CompanionKeeper.HUNGRY, CompanionKeeper.FED, CompanionKeeper.FOOD_FULL, CompanionKeeper.FOOD_REFUSED]:
			assert_eq(_ways(id, state).size(), 1, "%s has %s" % [id, state])
		for state: StringName in DAILY:
			for way: DialogueStateData in _ways(id, state):
				assert_gte(way.lines.size(), DAILY[state], "%s: %s" % [id, state])
				assert_eq(way.pick, DialogueStateData.Pick.CYCLE, "%s: %s take turns" % [id, state])
		# Whoever carries a flask says so at the prompt, thanks for the water and asks for it.
		for state: StringName in [CompanionKeeper.PROMPT_FLASK, CompanionKeeper.FLASK_FILLED, CompanionKeeper.FLASK_FULL, CompanionKeeper.FLASK_EMPTY]:
			assert_eq(_ways(id, state).size(), 1 if npc.companion.flask_max > 0.0 else 0, "%s has %s" % [id, state])
	assert_eq(eaters, 10)
