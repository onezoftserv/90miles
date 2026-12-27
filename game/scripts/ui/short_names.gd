class_name ShortNames
extends RefCounted
## cual-es-cual: the friends' names where a whole one has no room (the arrows of whoever is out of view, the map's
## legend), short and never the same for two of them: "José" said the same of José Luis and of José Ángel, and "Y" of
## Yuni, Yoel and Yanet. Drawing only.

## Words that a name cut short does not end in.
const HANGING: PackedStringArray = ["de", "del", "la", "las", "los", "el", "y", "of", "the"]
## What was said of a party last, by what was asked: the arrows ask every frame, and a party changes twice an evening.
const KEPT: int = 16

static var _said: Dictionary[String, PackedStringArray] = {}


## con-ojos-frescos: the start of `whole`, `glyphs` letters at most: its first words, with no "de" or "la" left
## hanging ("Ñico de los Palotes" is "Ñico"), or the start of a first word that is longer.
static func start_of(whole: String, glyphs: int) -> String:
	var kept: String = whole.strip_edges()
	if kept.length() <= glyphs:
		return kept
	var words: PackedStringArray = kept.left(glyphs + 1).split(" ")
	# The last one is cut, or what is after the last whole one: nothing.
	words.remove_at(words.size() - 1)
	while words.size() > 1 and HANGING.has(words[-1].to_lower()):
		words.remove_at(words.size() - 1)
	return kept.left(glyphs) if words.is_empty() else " ".join(words)


## The start of each of `names`, `glyphs` letters at most, and more only where that is the start of another of them too.
static func starts_of(names: PackedStringArray, glyphs: int) -> PackedStringArray:
	var asked: String = "%d\n%s" % [glyphs, "\n".join(names)]
	if _said.has(asked):
		return _said[asked]
	var starts := PackedStringArray()
	for i: int in names.size():
		var room: int = glyphs
		var start: String = start_of(names[i], room)
		while room < names[i].length() and _begins_another(start, names, i):
			room += 1
			start = start_of(names[i], room)
		starts.append(start)
	return _keep(asked, starts)


## The letter each of `names` begins with, and as many more as tell it from the others: "Yu", "Yo" and "Ya". Of two
## of one name, told apart by a number (CoopSession.free_name), the number goes with it: "Y" and "Y2".
static func letters_of(names: PackedStringArray) -> PackedStringArray:
	var asked: String = "\n".join(names)
	if _said.has(asked):
		return _said[asked]
	var stems := PackedStringArray()
	for whole: String in names:
		stems.append(whole.left(whole.length() - _number_of(whole).length()).strip_edges())
	var letters := PackedStringArray()
	for i: int in names.size():
		var others := PackedStringArray()
		var shared: bool = false
		for j: int in stems.size():
			if j != i and GameSettings.same_name(stems[j], stems[i]):
				shared = true
			elif j != i:
				others.append(stems[j])
		var length: int = 1
		while length < stems[i].length() and (_begins_another(stems[i].left(length), others) or stems[i][length - 1] == " "):
			length += 1
		letters.append(stems[i].left(length) + (_number_of(names[i]) if shared else ""))
	return _keep(asked, letters)


## `letters_of` in `glyphs` letters at most: where what tells two of them apart comes later than that, the first
## letters, "…" and what does: "Mari…Lo" and "Mari…Lu" of Mariana López and Mariana Luz. In six letters or fewer two
## names that part late may still come out the same.
static func marks_of(names: PackedStringArray, glyphs: int) -> PackedStringArray:
	var marks := PackedStringArray()
	var letters: PackedStringArray = letters_of(names)
	for i: int in letters.size():
		var whole: String = letters[i]
		if whole.length() <= glyphs:
			marks.append(whole)
			continue
		# Where the first of those that begin the same way parts from it.
		var parts: int = whole.length()
		for j: int in names.size():
			var shared: int = 0
			while shared < mini(names[i].length(), names[j].length()) and GameSettings.same_name(names[i][shared], names[j][shared]):
				shared += 1
			if j != i and shared >= glyphs:
				parts = mini(parts, shared)
		# From the start of its word where that is short.
		var word: int = whole.rfind(" ", parts) + 1
		var tail: String = whole.substr(word if word > 0 and whole.length() - word <= glyphs / 2 else parts).right(glyphs / 2)
		marks.append(whole.left(glyphs - 1 - tail.length()).strip_edges() + "…" + tail)
	return marks


static func _keep(asked: String, said: PackedStringArray) -> PackedStringArray:
	if _said.size() >= KEPT:
		_said.clear()
	_said[asked] = said
	return said


# The number at the end of `whole`, after a space, or "".
static func _number_of(whole: String) -> String:
	var tail: String = whole.get_slice(" ", whole.get_slice_count(" ") - 1)
	return tail if tail.length() < whole.length() and tail.is_valid_int() else ""


# Whether another of `names` than the one at `own` begins as `start` reads.
static func _begins_another(start: String, names: PackedStringArray, own: int = -1) -> bool:
	for j: int in names.size():
		if j != own and GameSettings.same_name(names[j].left(start.length()), start):
			return true
	return false
