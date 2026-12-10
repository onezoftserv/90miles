class_name CreaturePostTable
extends Resource
## The creatures that stand at posts (noisy-nests: the gull colony and the fisherman's dog;
## perro-flaco: the stray dog): game/resources/creature_posts.tres.

const PATH: String = "res://resources/creature_posts.tres"

@export var rules: Array[CreaturePostRule] = []

static var _standard: CreaturePostTable = null


## The game's table, loaded once.
static func standard() -> CreaturePostTable:
	if _standard == null:
		_standard = load(PATH) as CreaturePostTable
		if _standard == null:
			_standard = CreaturePostTable.new()
	return _standard
