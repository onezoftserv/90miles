class_name DominoCode
extends RefCounted
## candado-de-domino (island-generation "The domino lock"): the lock's sums. A code is one pip
## value (0 to 6, the faces of a domino half) per dial. Pure: the host rolls a code from the run
## seed, scores a guess, and words the clue; a client never sees the code, only the clue's text
## and the score of its own guesses.

## Pip values 0..6.
const FACES: int = 7
const MAX_DIALS: int = 6


## The code of `dials` dials for `seed_value`: the same seed, the same code.
static func roll(seed_value: int, dials: int) -> PackedInt32Array:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(Vector2i(seed_value, 6066))
	var code := PackedInt32Array()
	for index: int in clampi(dials, 1, MAX_DIALS):
		code.append(dice.randi_range(0, FACES - 1))
	return code


## Whether `guess` is a guess at a code of `dials` dials: that many values, each a pip value.
static func is_shaped(guess: PackedInt32Array, dials: int) -> bool:
	if guess.size() != dials:
		return false
	for value: int in guess:
		if value < 0 or value >= FACES:
			return false
	return true


## How `guess` scores against `code`: x dials right and in place, y more that are in the code but
## on another dial (each dial of the code counted once).
static func score(code: PackedInt32Array, guess: PackedInt32Array) -> Vector2i:
	var in_place: int = 0
	var code_left: PackedInt32Array = PackedInt32Array()
	var guess_left: PackedInt32Array = PackedInt32Array()
	code_left.resize(FACES)
	guess_left.resize(FACES)
	for index: int in mini(code.size(), guess.size()):
		if code[index] == guess[index]:
			in_place += 1
		else:
			code_left[code[index]] += 1
			guess_left[guess[index]] += 1
	var out_of_place: int = 0
	for face: int in FACES:
		out_of_place += mini(code_left[face], guess_left[face])
	return Vector2i(in_place, out_of_place)


## The clue for `code`: `template`'s %s, one per dial in order, filled with the pips' `words`.
## "" when the template does not have one %s per dial or a word is missing.
static func clue(code: PackedInt32Array, template: String, words: PackedStringArray) -> String:
	if template.count("%s") != code.size():
		return ""
	var named: Array[String] = []
	for value: int in code:
		if value < 0 or value >= words.size():
			return ""
		named.append(words[value])
	return template % named
