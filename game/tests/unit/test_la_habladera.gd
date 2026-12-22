extends GutTest
## la-habladera (specs/audio "People talk with an instrument"): the tune of a line comes from its own text and
## emotion, always the same, and everybody who says a line has an instrument the bank holds.

const BANK: SoundBank = preload("res://resources/sound_bank.tres")
const Mood := DataEnums.Emotion


func _pitches(line: Habladera) -> Array[float]:
	var found: Array[float] = []
	for note: Habladera.Syllable in line.syllables:
		found.append(note.pitch)
	return found


func _loudest(line: Habladera) -> float:
	var best: float = -INF
	for note: Habladera.Syllable in line.syllables:
		best = maxf(best, note.volume_db)
	return best


func test_a_line_is_said_the_same_way_every_time() -> void:
	var text: String = "Oye, ¿tú sabes remar? Porque yo no."
	var once := Habladera.of(text)
	var again := Habladera.of(text)
	assert_gt(once.syllables.size(), 3)
	assert_eq(_pitches(once), _pitches(again))
	assert_ne(_pitches(once), _pitches(Habladera.of("Oye, ¿tú sabes nadar? Porque yo no.")), "and another line another way")


func test_its_notes_are_the_texts_own_vowels_with_room_between_them() -> void:
	var text: String = "Ay, qué calor hace aquí, compadre."
	var line := Habladera.of(text)
	var last: float = -INF
	for note: Habladera.Syllable in line.syllables:
		var letter: String = text[int(note.at)].to_lower()
		assert_eq(Habladera.PLAIN.get(letter, letter), Habladera.VOWELS[note.vowel], "it says the letter at %d" % note.at)
		assert_gte(note.at - last, Habladera.GAP_CHARS, "nobody talks faster than can be followed")
		assert_between(note.pitch, 0.4, 3.0)
		last = note.at


func test_a_question_rises_and_a_statement_comes_home() -> void:
	for text: String in ["Tú vienes conmigo", "El motor no quiere", "Se acabó la gasolina"]:
		var says := Habladera.of(text + ".")
		var asks := Habladera.of("¿" + text + "?")
		var shouts := Habladera.of("¡" + text + "!")
		assert_almost_eq(says.syllables[-1].pitch, 1.0, 0.001, "%s. ends on the voice's own note" % text)
		assert_gt(asks.syllables[-1].pitch, 1.5, "%s? goes up" % text)
		assert_gt(_loudest(shouts), _loudest(says), "%s! is louder" % text)


func test_each_mood_says_it_its_own_way() -> void:
	var text: String = "Mañana mismo salimos pa'l norte, con motor o sin motor."
	for emotion: Mood in Mood.values():
		assert_true(Habladera.MOODS.has(emotion), "%d has a way of talking" % emotion)
	assert_gt(_loudest(Habladera.of(text, Mood.ANGRY)), _loudest(Habladera.of(text)), "angry is louder")
	assert_lt(_loudest(Habladera.of(text, Mood.TIRED)), _loudest(Habladera.of(text)), "tired is softer")
	assert_gt(Habladera.of(text, Mood.SCARED).syllables[-1].pitch, Habladera.of(text, Mood.SAD).syllables[-1].pitch, "fear is higher than grief")


func test_some_jokes_end_in_a_laugh_and_nothing_else_does() -> void:
	var laughed: int = 0
	for i: int in 20:
		var text: String = "Chiste número %d de la noche" % i
		var joke := Habladera.of(text, Mood.JOKING)
		laughed += 1 if joke.syllables[-1].at > text.length() else 0
		assert_lte(Habladera.of(text).syllables[-1].at, float(text.length()), "said straight, it ends with its text")
	assert_between(laughed, 4, 16, "not every joke is laughed at by who tells it")


func test_a_call_is_its_start_and_its_ending() -> void:
	var text: String = "¡Oye, mi hermano, dale pa'cá que esto se está poniendo feo de verdad y no hay quien lo aguante!"
	var whole := Habladera.of(text)
	var call := Habladera.of(text, Mood.NEUTRAL, 6)
	assert_eq(call.syllables.size(), 6)
	assert_eq(call.syllables[0].at, whole.syllables[0].at)
	assert_almost_eq(call.syllables[-1].pitch, whole.syllables[-1].pitch, 0.001, "it still ends as the line does")
	assert_eq(Habladera.of("Ey.", Mood.NEUTRAL, 6).syllables.size(), 1, "a short one is whole")


func test_it_is_walked_by_the_letters_shown() -> void:
	var line := Habladera.of("Vamos a ver qué pasa con el motor.")
	assert_null(line.due(line.syllables[0].at - 0.5), "nothing before its first vowel")
	assert_eq(line.due(line.syllables[0].at), line.syllables[0])
	assert_null(line.due(line.syllables[0].at), "each note once")
	assert_eq(line.due(line.syllables[3].at), line.syllables[3], "a long frame says the latest only")
	assert_false(line.is_over())
	line.hush()
	assert_true(line.is_over())
	assert_null(line.due(1000.0))


func test_text_with_nothing_to_say_is_silent() -> void:
	for text: String in ["", "...", "¡¿?!", "Pfff, tch"]:
		var line := Habladera.of(text, Mood.JOKING)
		assert_eq(line.syllables.size(), 0, text)
		assert_true(line.is_over())


func test_everybody_with_lines_has_an_instrument_and_no_two_talk_alike() -> void:
	var heard: Dictionary[String, StringName] = {}
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		if id == &"el_ahogado":
			assert_eq(npc.talk_sound_id, &"", "the drowned man does not talk: his letters do")
			continue
		var sound := BANK.entry(npc.talk_sound_id)
		assert_not_null(sound, "%s talks" % id)
		if sound == null:
			continue
		assert_eq(sound.bus, SoundData.Bus.TALK, "%s on an instrument that talks" % id)
		var way: String = "%s %.2f" % [npc.talk_sound_id, npc.talk_pitch]
		assert_false(heard.has(way), "%s talks like %s" % [id, heard.get(way, &"")])
		heard[way] = id


func test_the_guard_and_the_party_have_theirs() -> void:
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		if data.patrol != null:
			assert_not_null(BANK.entry(data.talk_sound_id), "%s calls out in words" % id)
	assert_not_null(BANK.entry((GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData).talk_sound_id))
	var party: Dictionary[StringName, bool] = {}
	for slot: int in CoopSession.MAX_PLAYERS:
		var voice := HablaVoice.of_player(slot)
		assert_not_null(BANK.entry(voice.id), "player %d talks" % slot)
		party[voice.id] = true
	assert_eq(party.size(), CoopSession.MAX_PLAYERS, "four players are four instruments")
	assert_false(HablaVoice.of(null).talks(), "nobody has no voice")


func test_a_voice_has_a_take_a_vowel() -> void:
	var voices: int = 0
	for entry: SoundData in BANK.entries:
		if entry.bus != SoundData.Bus.TALK:
			continue
		voices += 1
		var files: PackedStringArray = [entry.stream.resource_path.get_file()]
		for take: AudioStream in entry.takes:
			files.append(take.resource_path.get_file())
		for i: int in Habladera.VOWELS.length():
			assert_eq(files[i], "%s_%s.wav" % [entry.id, Habladera.VOWELS[i]])
	assert_eq(voices, 12)
	var bank := SoundBank.new()
	var mute := (BANK.entry(&"habla_tuba")).duplicate() as SoundData
	mute.takes = []
	bank.entries = [mute]
	assert_eq(bank.problems(), PackedStringArray(["habla_tuba talks, so it has a take a vowel"]))
