class_name ToolVerbTable
extends Resource
## Every tool verb (tool-verbs): game/resources/tool_verbs.tres, in order. Where two rows fit the
## same tool on the same target the first wins.

const PATH: String = "res://resources/tool_verbs.tres"

@export var verbs: Array[ToolVerb] = []

static var _standard: ToolVerbTable = null


## The game's table, loaded once.
static func standard() -> ToolVerbTable:
	if _standard == null:
		_standard = load(PATH) as ToolVerbTable
		if _standard == null:
			_standard = ToolVerbTable.new()
	return _standard


## The first verb for a target of `kind` that a tool with `capabilities` gives, or null.
func verb_for(kind: StringName, capabilities: Array[DataEnums.Capability]) -> ToolVerb:
	if kind.is_empty():
		return null
	for verb: ToolVerb in verbs:
		if verb != null and verb.target_kind == kind and capabilities.has(verb.capability):
			return verb
	return null
