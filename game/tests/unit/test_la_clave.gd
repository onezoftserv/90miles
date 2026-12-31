extends GutTest
## la-clave (endings-progression "Four words for a run's number", "What can be typed as a clave"): the list, a
## number's name both ways, what any text is, and the message a player copies. No session and no player: the same
## with exactly 1 player offline.

## SHA-256 of the list joined by single spaces, as openspec/changes/la-clave/palabras.md says it. THE LIST NEVER
## CHANGES: if this fails, undo the change to the list, not this line.
const LIST_HASH: String = "d5bdf8c49de8030593d5df158b18c977029ce16760e4d968912d5ea279b5f711"
const NAMED: String = "guagua mango chancleta bolero"
const NUMBER: int = 1922252571


func after_each() -> void:
	Habla.set_locale("es")


func _list() -> PackedStringArray:
	return ClaveWords.standard().words


func _state(text: String) -> int:
	return Clave.read(text)["state"]


func _number(text: String) -> int:
	return Clave.read(text)["number"]


func test_the_list_is_the_one_shared() -> void:
	var list := _list()
	assert_eq(list.size(), 256)
	assert_eq(" ".join(list).sha256_text(), LIST_HASH)
	var letters := RegEx.create_from_string("^[a-z]{4,10}$")
	var odd := PackedStringArray()
	for word: String in list:
		if letters.search(word) == null or list.count(word) != 1:
			odd.append(word)
	assert_eq(odd, PackedStringArray(), "4 to 10 letters from a to z, each word once")


func test_no_two_words_are_one_letter_apart() -> void:
	var list := _list()
	var near := PackedStringArray()
	for i: int in list.size():
		for j: int in range(i + 1, list.size()):
			if Clave._one_apart(list[i], list[j]):
				near.append("%s %s" % [list[i], list[j]])
	assert_eq(near, PackedStringArray())
	assert_true(Clave._one_apart("chancleta", "chancleto"))
	assert_true(Clave._one_apart("chancleta", "chanclet"))
	assert_true(Clave._one_apart("chancleta", "cchancleta"))
	assert_false(Clave._one_apart("chancleta", "chancletas2"))


func test_known_names() -> void:
	assert_eq(Clave.words_of(1), "abanico abanico abanico abrazo")
	assert_eq(Clave.words_of(305419896), "azotea carnaval croqueta guitarra")
	assert_eq(Clave.words_of(NUMBER), NAMED)


func test_every_number_goes_and_comes_back() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 30
	var numbers: Array[int] = [1, 0xFFFFFFFF, 0x80000000, 256]
	for i: int in 5000:
		numbers.append(maxi(dice.randi(), 1))
	var wrong: Array[int] = []
	for number: int in numbers:
		var read: Dictionary = Clave.read(Clave.words_of(number))
		if read["state"] != Clave.State.CLAVE or read["number"] != number:
			wrong.append(number)
	assert_eq(wrong, [] as Array[int])
	assert_eq(_number("abanico abanico abanico abanico"), 1, "the name of no run opens 1")


func test_the_spec_table() -> void:
	assert_eq(_number("Guagua  MANGO chancleta, boléro"), NUMBER)
	var message: Dictionary = Clave.read("90 MILLAS · Te paso la clave de mi viaje: %s · serie 3 · A ver hasta dónde llegas." % NAMED)
	assert_eq([message["state"], message["number"], message["series"]], [Clave.State.CLAVE, NUMBER, 3])
	var slip: Dictionary = Clave.read("guagua mango chancleto bolero")
	assert_eq([slip["state"], slip["word"], slip["guess"], slip["number"]], [Clave.State.SLIP, "chancleto", "chancleta", 0])
	slip = Clave.read("guagua mango pasaporte bolero")
	assert_eq([slip["state"], slip["word"], slip["guess"]], [Clave.State.SLIP, "pasaporte", ""])
	for text: String in ["PAN CON TIMBA", "pan con timba", "pan  con\ttimba"]:
		assert_eq([_state(text), _number(text)], [Clave.State.PHRASE, 333184448], text)
	assert_eq(_number("¡El último que apague la luz!"), 2266186332)
	assert_eq([_state("···"), _number("···")], [Clave.State.NOTHING, 0])


func test_the_ene_and_the_accents_read_the_same_however_typed() -> void:
	for text: String in ["El niño", "EL NINO", "el nin\u0303o", "EL NIÑO", "  él   niño!! "]:
		assert_eq(_number(text), 4038249410, text)


func test_a_strangers_text() -> void:
	for text: String in ["", "   ", "\n\t\r", "Привет", "🦀🦀", "[b][/b]".replace("b", "·"), "…¿¡!"]:
		assert_eq(_state(text), Clave.State.NOTHING, text.c_escape())
	var long: String = "abc ".repeat(20000)
	assert_eq(_state(long), Clave.State.PHRASE)
	assert_eq(_state("guagua\nmango\r\nchancleta\u0007bolero"), Clave.State.CLAVE, "line breaks and control characters")
	assert_eq(_state("../../[url=x]res://[/url] 🦀"), Clave.State.PHRASE)
	assert_eq(Clave.read("%s serie 99999999999999999999" % NAMED)["series"], 0)
	assert_eq(Clave.read("%s series 7" % NAMED)["series"], 7)
	assert_eq(Clave.read("serie %s" % NAMED)["series"], 0)


func test_slips_need_exactly_four_words() -> void:
	assert_eq(_state("guagua mango chancleto"), Clave.State.PHRASE)
	assert_eq(_state("guagua mango chancleto bolero ya"), Clave.State.PHRASE)
	assert_eq(_state("guagua manga chancleto bolero"), Clave.State.PHRASE, "two wrong words make a phrase")
	assert_eq(_state("la %s" % NAMED), Clave.State.CLAVE, "four in a row anywhere")


func test_the_message_reads_back_and_none_of_its_words_is_on_the_list() -> void:
	for locale: String in ["es", "en"]:
		var message: String = ShareText.clave(NUMBER, locale)
		assert_false(message.contains("\n"), "one line")
		var read: Dictionary = Clave.read(message)
		assert_eq([read["state"], read["number"], read["series"]], [Clave.State.CLAVE, NUMBER, Serie.NUMBER], locale)
		var own: String = message.replace(NAMED, "|")
		for token: String in Clave.clean(own).split(" ", false):
			assert_false(_list().has(token), "%s: %s" % [locale, token])
	assert_eq(ShareText.clave(NUMBER, "es"), "90 MILLAS · Te paso la clave de mi viaje: %s · serie %d · A ver hasta dónde llegas." % [NAMED, Serie.NUMBER])
	assert_eq(ShareText.clave(NUMBER, "en"), "90 MILLAS · Here's the code for my run: %s · series %d · Let's see how far you get." % [NAMED, Serie.NUMBER])


# The card's script lives with the build tools, outside the project (test_la_serie_solo.gd).
func test_the_card_holds_the_words() -> void:
	var script := load(ProjectSettings.globalize_path("res://").path_join("../tools/build/serie_card.gd").simplify_path()) as GDScript
	var card: Node = script.new()
	autofree(card)
	var lines: PackedStringArray = await card.make([1], [1])
	assert_has(lines, "words 256 %s" % LIST_HASH.substr(0, 16))
