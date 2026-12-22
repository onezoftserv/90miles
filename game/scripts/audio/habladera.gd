class_name Habladera
extends RefCounted
## la-habladera: a line said on an instrument. Nobody in the game has a voice yet: each person talks with an
## instrument of the band (`habla_*` in the sound bank, a take a vowel), a note a syllable, while the words
## show on the screen. This is the tune of one line, made from its own text: its vowels pick the takes, its
## accents lean up, its question marks rise, its full stops come home to the tonic, and the line's emotion
## sets how high, how wide and how loud. Pure and with no dice: the same line is always said the same way, in
## any language, and nothing here reads or writes the run.
##
## Whoever shows the line walks it with `due`, by the characters shown so far: the talk panel and the capture
## scene as they reveal it, WorldSounds for a call over a head. Whose instrument it is said on is HablaVoice's.

## The least characters between two notes: at the panels' 40 a second, about eight notes, as fast as anybody can
## be followed.
const GAP_CHARS: float = 5.0
const VOWELS: String = "aeiou"
const PLAIN: Dictionary[String, String] = {"á": "a", "é": "e", "í": "i", "ó": "o", "ú": "u", "ü": "u"}
const ENDS: String = ".!?…"
## The notes of a line: a pentatonic, major for most moods and minor for the sore ones, so a talk over the
## island's music never sounds wrong. In semitones from the voice's own note.
const MAJOR: Array[int] = [0, 2, 4, 7, 9]
const MINOR: Array[int] = [0, 3, 5, 7, 10]
## How each emotion says its lines: how many notes higher, how wide the tune moves, how much louder (dB) and
## whether its notes are the minor ones.
const MOODS: Dictionary[DataEnums.Emotion, Array] = {
	DataEnums.Emotion.NEUTRAL: [0, 1.0, 0.0, false],
	DataEnums.Emotion.HAPPY: [1, 1.4, 0.0, false],
	DataEnums.Emotion.SAD: [-1, 0.6, -2.0, true],
	DataEnums.Emotion.ANGRY: [0, 1.6, 2.0, true],
	DataEnums.Emotion.SCARED: [2, 1.5, 0.0, true],
	DataEnums.Emotion.JOKING: [0, 1.7, 0.0, false],
	DataEnums.Emotion.TIRED: [-1, 0.5, -2.0, false],
	DataEnums.Emotion.TENDER: [0, 0.7, -1.5, false],
}
## The laugh after a joke: its notes, how long after the line it starts and how close they come, in characters.
const LAUGH: Array[int] = [4, 3, 4, 2]
const LAUGH_AFTER_CHARS: float = 7.0
const LAUGH_GAP_CHARS: float = 4.0


## One note: when it comes, in characters shown, which vowel it says (the voice's take), how high (1 is the
## voice's own note) and how loud beside the others.
class Syllable extends RefCounted:
	var at: float = 0.0
	var vowel: int = 0
	var pitch: float = 1.0
	var volume_db: float = 0.0


var syllables: Array[Syllable] = []
var _next: int = 0


## The tune of `text` said with `emotion`; `most` notes at the most (0: the whole line), the last of them
## still the line's own ending.
static func of(text: String, emotion: DataEnums.Emotion = DataEnums.Emotion.NEUTRAL, most: int = 0) -> Habladera:
	var line := Habladera.new()
	var mood: Array = MOODS[emotion]
	var seed_of: int = text.hash()
	var start: int = 0
	while start < text.length():
		var end: int = start
		while end < text.length() and not ENDS.contains(text[end]):
			end += 1
		var mark: String = ""
		while end < text.length() and ENDS.contains(text[end]):
			mark += text[end]
			end += 1
		line._sing(text.substr(start, end - start), start, mark, mood, seed_of)
		start = end
	if most > 0 and line.syllables.size() > most:
		var last: Syllable = line.syllables[-1]
		line.syllables.resize(most)
		last.at = line.syllables[most - 1].at
		line.syllables[most - 1] = last
	if emotion == DataEnums.Emotion.JOKING and most == 0 and not line.syllables.is_empty() and posmod(seed_of, 2) == 0:
		line._laugh(text.length(), posmod(seed_of, 3), mood)
	return line


## The note reached once `chars` characters are shown, or null for none. Several reached at once (a long
## frame) are one: the latest.
func due(chars: float) -> Syllable:
	var found: Syllable = null
	while _next < syllables.size() and syllables[_next].at <= chars:
		found = syllables[_next]
		_next += 1
	return found


## Says no more: the player pressed on, or whoever spoke is gone.
func hush() -> void:
	_next = syllables.size()


func is_over() -> bool:
	return _next >= syllables.size()


# --- the tune --------------------------------------------------------------------------------------

# Adds the notes of one sentence, which starts at character `offset` and ends with `mark`.
func _sing(sentence: String, offset: int, mark: String, mood: Array, seed_of: int) -> void:
	var found: Array[Syllable] = []
	var leans: Array[bool] = []
	var was_vowel: bool = false
	for i: int in sentence.length():
		var letter: String = sentence[i].to_lower()
		var accent: bool = PLAIN.has(letter)
		var vowel: int = VOWELS.find(PLAIN.get(letter, letter))
		var last_at: float = found[-1].at if not found.is_empty() else (syllables[-1].at if not syllables.is_empty() else -INF)
		if vowel >= 0 and (not was_vowel or accent) and offset + i - last_at >= GAP_CHARS:
			var note := Syllable.new()
			note.at = offset + i
			note.vowel = vowel
			found.append(note)
			leans.append(accent)
		was_vowel = vowel >= 0
	for i: int in found.size():
		# A sentence starts up and comes down as the breath goes.
		var tune: float = lerpf(2.0, 0.0, float(i) / maxf(found.size() - 1, 1.0))
		tune += (posmod(hash(Vector2i(seed_of, offset + i)), 5) - 2) * 0.6 * float(mood[1])
		if leans[i]:
			tune += 1.0
		found[i].volume_db = float(mood[2]) + (1.0 if leans[i] else 0.0)
		if i == found.size() - 1:
			tune = 0.0
			if mark.contains("?"):
				tune = 4.0
			elif mark.contains("!"):
				tune = 3.0
			elif mark.contains("…") or mark.length() > 1:
				tune = -2.0
		if mark.contains("!"):
			found[i].volume_db += 1.5
		found[i].pitch = pitch_of(roundi(tune) + int(mood[0]), bool(mood[3]))
	syllables.append_array(found)


func _laugh(length: int, vowel: int, mood: Array) -> void:
	for i: int in LAUGH.size():
		var note := Syllable.new()
		note.at = length + LAUGH_AFTER_CHARS + LAUGH_GAP_CHARS * i
		note.vowel = vowel
		note.pitch = pitch_of(LAUGH[i], bool(mood[3]))
		note.volume_db = -1.0 - i
		syllables.append(note)


## How high the note `degree` steps up its pentatonic is, 1 at the voice's own.
static func pitch_of(degree: int, minor: bool = false) -> float:
	var steps: Array[int] = MINOR if minor else MAJOR
	return pow(2.0, (steps[posmod(degree, steps.size())] + 12 * floori(float(degree) / steps.size())) / 12.0)
