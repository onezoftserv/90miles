class_name Clave
extends RefCounted
## la-clave (endings-progression "Four words for a run's number", "What can be typed as a clave"): a run's number
## said in four words, and what a text somebody typed or pasted is. Nothing is stored: every number has one name
## and every name one number. The rule that reads a text never changes either, or a phrase anybody shared would
## open another trip, so it is written here letter by letter and takes nothing from the engine's own tables.

enum State { NOTHING, CLAVE, SLIP, PHRASE }

const WORDS: int = 4
## What goes before a phrase when it is hashed. For good.
const PHRASE_SALT: String = "clave|"
## The words after which a number is the message's series.
const SERIES_WORDS: PackedStringArray = ["serie", "series"]
## Past this many digits a number is nobody's series.
const SERIES_DIGITS: int = 9
## The accented letters, small and capital, by the plain one they are read as.
const ACCENTED: Dictionary[String, String] = {
	"a": "áàâäãåÁÀÂÄÃÅ", "e": "éèêëÉÈÊË", "i": "íìîïÍÌÎÏ", "o": "óòôöõÓÒÔÖÕ", "u": "úùûüÚÙÛÜ", "n": "ñÑ", "c": "çÇ",
}
## A loose accent, as some keyboards and phones write one.
const LOOSE_FIRST: int = 0x300
const LOOSE_LAST: int = 0x36F


## The name of `number`, the highest byte first.
static func words_of(number: int) -> String:
	var list: PackedStringArray = ClaveWords.standard().words
	var out := PackedStringArray()
	for at: int in WORDS:
		out.append(list[(number >> (8 * (WORDS - 1 - at))) & 0xFF])
	return " ".join(out)


## `text` as it is read: small letters a to z and digits, one space between, none at the ends.
static func clean(text: String) -> String:
	var out := PackedStringArray()
	var word := PackedStringArray()
	for at: int in text.length():
		var code: int = text.unicode_at(at)
		if code >= LOOSE_FIRST and code <= LOOSE_LAST:
			continue
		var letter: String = _plain(code)
		if not letter.is_empty():
			word.append(letter)
		elif not word.is_empty():
			out.append("".join(word))
			word.clear()
	if not word.is_empty():
		out.append("".join(word))
	return " ".join(out)


## What `text` is: {state (State), number, word, guess, series}. `number` is 0 for a slip and for nothing;
## `word` is the word of a slip that is not on the list and `guess` the only one a letter away, or ""; `series`
## is the one a clave's message names, or 0. `daily` is for lo-que-toca-hoy, which reads a day's code with it.
static func read(text: String, daily: Callable = Callable()) -> Dictionary:
	var said: String = clean(text)
	var tokens: PackedStringArray = said.split(" ", false)
	var list: PackedStringArray = ClaveWords.standard().words
	var places := PackedInt32Array()
	for token: String in tokens:
		places.append(list.find(token))
	var out: Dictionary = {"state": State.NOTHING, "number": 0, "word": "", "guess": "", "series": 0}
	var at: int = _first_name(places)
	if at >= 0:
		var number: int = 0
		for i: int in WORDS:
			number = number << 8 | places[at + i]
		out["state"] = State.CLAVE
		out["number"] = maxi(number, 1)
		out["series"] = _series_in(tokens)
	elif tokens.size() == WORDS and places.count(-1) == 1:
		var unknown: String = tokens[places.find(-1)]
		out["state"] = State.SLIP
		out["word"] = unknown
		out["guess"] = _guess(unknown, list)
	elif not said.is_empty():
		out["state"] = State.PHRASE
		out["number"] = maxi((PHRASE_SALT + said).sha256_text().substr(0, 8).hex_to_int(), 1)
	return out


static func _plain(code: int) -> String:
	if (code >= 0x61 and code <= 0x7A) or (code >= 0x30 and code <= 0x39):
		return String.chr(code)
	if code >= 0x41 and code <= 0x5A:
		return String.chr(code + 0x20)
	if code < 0x80:
		return ""
	var letter: String = String.chr(code)
	for plain: String in ACCENTED:
		if ACCENTED[plain].contains(letter):
			return plain
	return ""


# Where four words of the list stand in a row, or -1.
static func _first_name(places: PackedInt32Array) -> int:
	var run: int = 0
	for at: int in places.size():
		run = run + 1 if places[at] >= 0 else 0
		if run == WORDS:
			return at - WORDS + 1
	return -1


static func _series_in(tokens: PackedStringArray) -> int:
	for at: int in tokens.size() - 1:
		var next: String = tokens[at + 1]
		if SERIES_WORDS.has(tokens[at]) and next.length() <= SERIES_DIGITS and next.is_valid_int():
			return next.to_int()
	return 0


# The only word of `list` one letter away from `word` (changed, added or left out); "" with none or several.
static func _guess(word: String, list: PackedStringArray) -> String:
	var found: String = ""
	for other: String in list:
		if not _one_apart(word, other):
			continue
		if not found.is_empty():
			return ""
		found = other
	return found


static func _one_apart(a: String, b: String) -> bool:
	if absi(a.length() - b.length()) > 1 or a == b:
		return false
	var head: int = 0
	while head < a.length() and head < b.length() and a[head] == b[head]:
		head += 1
	if a.length() == b.length():
		return a.substr(head + 1) == b.substr(head + 1)
	return a.substr(head + 1) == b.substr(head) if a.length() > b.length() else a.substr(head) == b.substr(head + 1)
