class_name FeatLines
extends Resource
## la-hazana: the libreta's line for each feat a party can do (`game/resources/feat_lines.tres`):
## killing or driving off a boss, breaking a school. Keyed by feat; each value is the line in
## Spanish, then English, and after them the other ways to say it, in the same pairs
## (otra-vez-en-la-libreta). Handwritten.

const PATH: String = "res://resources/feat_lines.tres"

@export var lines: Dictionary[StringName, PackedStringArray] = {}

static var _standard: FeatLines = null


static func standard() -> FeatLines:
	if _standard == null:
		_standard = load(PATH) as FeatLines
	return _standard


## Whether `key` is a feat with a line.
func has_feat(key: StringName) -> bool:
	var pair: PackedStringArray = lines.get(key, PackedStringArray())
	return pair.size() >= 1 and not pair[0].is_empty()


## How many ways the feat's line has.
func ways(key: StringName) -> int:
	return ceili(lines.get(key, PackedStringArray()).size() / 2.0)


## Way `way` (from 0) of the feat's line as a libreta line, or null.
func line_for(key: StringName, way: int = 0) -> DialogueLineData:
	if not has_feat(key):
		return null
	var pairs: PackedStringArray = lines[key]
	var at: int = clampi(way, 0, ways(key) - 1) * 2
	var line := DialogueLineData.new()
	line.id = key if at == 0 else StringName("%s_%d" % [key, way + 1])
	line.text_es = pairs[at]
	line.text_en = pairs[at + 1] if pairs.size() > at + 1 else ""
	return line
