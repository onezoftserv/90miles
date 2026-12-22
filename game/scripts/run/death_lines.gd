class_name DeathLines
extends RefCounted
## The death one-liners (endings-progression "Death one-liners"): the lines of the DEATH_LINES
## dialogue (game/resources/dialogue/death_one_liners.tres), one state per cause id. A cause picks
## its line from the run seed: (run seed + n) modulo the cause's line count, where n counts the
## players before it with the same cause, so every peer shows the same line. A cause with no lines
## uses the `other` lines. Changing a line is a content edit, not a code edit.

const CONTENT_TYPE: StringName = &"dialogue"
const CONTENT_ID: StringName = &"death_one_liners"
## The survivor one-liners (endings-progression "Survivor one-liners"): the same picking, one state
## per route id, `other` for a route with no lines of its own (menu-clarity design D2).
const SURVIVOR_ID: StringName = &"survivor_one_liners"

## State (cause id) to its lines in file order. The values are Array[DialogueLineData].
var _by_cause: Dictionary = {}


## The lines of the line set `id` in `catalog` (the death lines unless told), or none if it is missing.
static func from_catalog(catalog: ContentCatalog, id: StringName = CONTENT_ID) -> DeathLines:
	if catalog == null:
		return DeathLines.new()
	return from_dialogue(catalog.get_entry(CONTENT_TYPE, id) as DialogueData)


## Every state of `data` keyed by its cause, with the lines that are not null.
static func from_dialogue(data: DialogueData) -> DeathLines:
	var lines := DeathLines.new()
	if data == null:
		return lines
	for state: DialogueStateData in data.states:
		if state == null:
			continue
		var found: Array[DialogueLineData] = lines._by_cause.get(state.state, [] as Array[DialogueLineData])
		for line: DialogueLineData in state.lines:
			if line != null:
				found.append(line)
		lines._by_cause[state.state] = found
	return lines


## How many lines `cause` has of its own.
func count(cause: StringName) -> int:
	var found: Array[DialogueLineData] = _by_cause.get(cause, [] as Array[DialogueLineData])
	return found.size()


## The lines of `cause` in file order, or of `other` when it has none.
func pool(cause: StringName) -> Array[DialogueLineData]:
	return _by_cause.get(cause if count(cause) > 0 else DeathCause.OTHER, [] as Array[DialogueLineData])


## The line the `nth` player (from 0) with `cause` gets under `run_seed`, or null with no content.
func line_for(cause: StringName, run_seed: int, nth: int) -> DialogueLineData:
	var picked: StringName = cause if count(cause) > 0 else DeathCause.OTHER
	var found: Array[DialogueLineData] = _by_cause.get(picked, [] as Array[DialogueLineData])
	if found.is_empty():
		return null
	return found[posmod(run_seed + nth, found.size())]


## The text of `line` in `locale` (English falls back to Spanish). `soft` asks for the clean
## variant, which falls back to the normal text, as does this install's "Sin malas palabras"
## (Habla.soft); null gives "".
static func text(line: DialogueLineData, locale: String = Habla.locale, soft: bool = false) -> String:
	if line == null:
		return ""
	return line.text_in(locale, soft)
