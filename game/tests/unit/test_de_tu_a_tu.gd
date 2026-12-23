extends GutTest
## de-tu-a-tu (specs/npcs-dialogue "Una persona es una persona", specs/ui-shell): solo is a first-class
## mode, so what a lone player reads speaks to one person: the lines of the people of the cays, the HUD's
## notices, the descriptions. Where a scene has a variant for a party (PLAYERS_AT_LEAST), that one may say
## "ustedes". With exactly 1 player, offline, the keepsake a player chose fits its button, tick included.

const DIALOGUE: String = "res://resources/dialogue"
const RESOURCE_ROOT: String = "res://resources"
const RECUERDOS: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
## How Spanish speaks to several people: the word, an order with its pronoun, the plain orders.
const TO_A_CROWD: Array[String] = [
	"(?i)\\bustedes\\b",
	"(?i)\\b\\p{L}*[áéíóú]\\p{L}*[ae]n(se|me|lo|la|le|nos|los|las|les)\\b",
	"\\b(Pasen|Vayan|Miren|Suban|Cojan|Guarden|Sigan|Tomen|Oigan|Esperen|Apaguen|Remen|Corran)\\b",
]
## Lines that do speak to several, with why.
const TO_SEVERAL: Dictionary[StringName, String] = {
	&"caridad_el_queroseno_met_after_1": "said to a friend of whoever brought the drums",
	&"el_chino_ending_credits_2": "he signs off to his listeners",
	&"otros_balseros_call_thieves_1": "a shout to his own people",
}
## Files whose words speak to several on purpose, with why.
const OFFICIAL: Dictionary[String, String] = {
	"cutter_tuning.tres": "a loudhailer's official Spanish",
	"cutter_us_tuning.tres": "a loudhailer's official Spanish",
	"patrol_boat.tres": "a loudhailer's official Spanish",
	"net_backends.tres": "the host and the one who joins",
	"npc_domino_boxes.tres": "a note to whoever passes",
	"cueva_de_la_radio.tres": "a radio station to its listeners",
}

var perfil_path: String = UserTmp.path("test_de_tu_a_tu_perfil.cfg")
var rules: Array[RegEx] = []


func before_all() -> void:
	for pattern: String in TO_A_CROWD:
		rules.append(RegEx.create_from_string(pattern))


func after_each() -> void:
	Habla.set_locale("es")
	if FileAccess.file_exists(perfil_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))


func _to_a_crowd(text: String) -> bool:
	for rule: RegEx in rules:
		if rule.search(text) != null:
			return true
	return false


# A variant only a party of two or more hears.
func _needs_a_party(conditions: Array[ConditionData]) -> bool:
	for condition: ConditionData in conditions:
		if condition.kind == ConditionData.Kind.PLAYERS_AT_LEAST and condition.amount >= 2.0 and not condition.negate:
			return true
	return false


func _files(folder: String, into: PackedStringArray) -> PackedStringArray:
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".tres") and not OFFICIAL.has(file):
			into.append(folder.path_join(file))
	for child: String in DirAccess.get_directories_at(folder):
		_files(folder.path_join(child), into)
	return into


func test_the_rules_know_a_crowd_from_a_person() -> void:
	for words: String in ["Me voy con ustedes.", "Quédense, mijo.", "Díganle a mi cuñado", "Vayan, vayan.", "Tráiganme los dos."]:
		assert_true(_to_a_crowd(words), words)
	for words: String in ["Me voy contigo.", "Quédate, mijo.", "Dile a mi cuñado", "Dale, vete tú.", "Tráigame los dos.", "Los cangrejos se dieron banquete.", "También la leen."]:
		assert_false(_to_a_crowd(words), words)


## Every line a lone player can hear: a state or a line for a party of two or more is skipped.
func test_a_lone_player_is_spoken_to_as_one_person() -> void:
	var heard: int = 0
	var party: int = 0
	var broken := PackedStringArray()
	for path: String in _files(DIALOGUE, PackedStringArray()):
		var talk := load(path) as DialogueData
		if talk == null:
			continue
		for state: DialogueStateData in talk.states:
			for line: DialogueLineData in state.lines:
				if _needs_a_party(state.conditions) or _needs_a_party(line.conditions):
					party += 1
					continue
				heard += 1
				for text: String in [line.text_es, line.text_es_soft]:
					if _to_a_crowd(text) and not TO_SEVERAL.has(line.id):
						broken.append("%s: %s" % [line.id, text])
	assert_gt(heard, 500, "the talks were read")
	assert_gt(party, 5, "the scenes with a variant for a party were read")
	assert_eq(broken.size(), 0, " | ".join(broken))


## The notices, the descriptions and the labels: everything written that is not a talk.
func test_the_notices_speak_to_one_person() -> void:
	var quoted := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	var read: int = 0
	var broken := PackedStringArray()
	for path: String in _files(RESOURCE_ROOT, PackedStringArray()):
		if path.begins_with(DIALOGUE):
			continue
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			if line.contains("_en = "):
				continue
			for hit: RegExMatch in quoted.search_all(line):
				read += 1
				if _to_a_crowd(hit.get_string(1)):
					broken.append("%s: %s" % [path.get_file(), hit.get_string(1)])
	assert_gt(read, 3000, "the data was read")
	assert_eq(broken.size(), 0, " | ".join(broken))


## Solo: one offline player chooses each keepsake in turn, and its name and check box fit the button.
func test_a_chosen_keepsake_fits_its_button() -> void:
	var perfil := Perfil.load_from(perfil_path)
	var all := PackedStringArray()
	for keepsake: KeepsakeData in Recuerdos.all():
		all.append(String(keepsake.id))
	perfil.keepsakes = all
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var page := RECUERDOS.instantiate() as RecuerdosScreen
		add_child_autofree(page)
		page.show_profile(perfil)
		await wait_process_frames(2)
		var buttons := page.buttons()
		assert_eq(buttons.size(), all.size(), "a button for every keepsake")
		for i: int in buttons.size():
			var button: Button = buttons[i]
			var words: String = Habla.field(Recuerdos.data(page.ids[i]), "name")
			var box := button.get_theme_stylebox(&"normal")
			var room: float = button.size.x - box.get_margin(SIDE_LEFT) - box.get_margin(SIDE_RIGHT)
			var needs: float = button.get_theme_font(&"font").get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, button.get_theme_font_size(&"font_size")).x
			needs += button.icon.get_width() + button.get_theme_constant(&"h_separation")
			assert_lte(needs, room, "%s in %s" % [words, locale])
		page.queue_free()
