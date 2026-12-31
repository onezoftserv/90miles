class_name ClaveWords
extends Resource
## la-clave (endings-progression "Four words for a run's number"): the 256 words a run's number is said with, one
## for each value of a byte, the same in both languages. THE LIST AND ITS ORDER NEVER CHANGE: a word moved or
## swapped gives other names to the trips already shared. A test holds its hash and so does the series' card.

const PATH: String = "res://resources/clave_words.tres"

@export var words: PackedStringArray = PackedStringArray()


static func standard() -> ClaveWords:
	return load(PATH) as ClaveWords
