class_name FeatLines
extends Resource
## la-hazana: the libreta's line for each feat a party can do (`game/resources/feat_lines.tres`):
## killing or driving off a boss, breaking a school. Keyed by feat; each value is the line in
## Spanish, then English. Handwritten.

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


## The feat's line as a libreta line, or null.
func line_for(key: StringName) -> DialogueLineData:
	if not has_feat(key):
		return null
	var pair: PackedStringArray = lines[key]
	var line := DialogueLineData.new()
	line.id = key
	line.text_es = pair[0]
	line.text_en = pair[1] if pair.size() > 1 else ""
	return line
