class_name DeathLines
extends RefCounted
## The death one-liners (endings-progression "Death one-liners"): the lines of the DEATH_LINES
## dialogue (game/resources/dialogue/death_one_liners.tres), one state per cause id. A cause picks
## its line from the run seed: (run seed + n) modulo the cause's line count, where n counts the
## players before it with the same cause, so every peer shows the same line. A creature with no lines
## uses the `creature` lines, and anything else with none the `other` lines. Changing a line is a content edit, not a code edit.

const CONTENT_TYPE: StringName = &"dialogue"
const CREATURE_TYPE: StringName = &"creatures"
const CONTENT_ID: StringName = &"death_one_liners"
## The survivor one-liners (endings-progression "Survivor one-liners"): the same picking, one state
## per route id, `other` for a route with no lines of its own (menu-clarity design D2).
const SURVIVOR_ID: StringName = &"survivor_one_liners"
## que-no-te-pase (endings-progression "What to do next time"): the tips, one state per cause.
const TIPS_ID: StringName = &"death_tips"
## The lines of a creature that has none of its own, so a named killer never reads as an unknown one.
const CREATURE: StringName = &"creature"
## lo-prometido-es-deuda: the tips of whoever a cutter took home from the last crossing.
const RETURNED: StringName = &"devuelto"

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


## The id of every line, of any cause.
func line_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for found: Array[DialogueLineData] in _by_cause.values():
		for line: DialogueLineData in found:
			ids.append(String(line.id))
	return ids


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


## la-misma-piedra: the first line of `found`, from `start` on, that `read` (the last read at the end) does not
## hold, or the one read longest ago; the lines of `after` are looked at last. Null with neither.
static func least_read(found: Array[DialogueLineData], start: int, read: PackedStringArray, after: Array[DialogueLineData] = []) -> DialogueLineData:
	var best: DialogueLineData = null
	var best_at: int = 0
	for i: int in found.size() + after.size():
		var line: DialogueLineData = found[posmod(start + i, found.size())] if i < found.size() else after[i - found.size()]
		var at: int = read.rfind(String(line.id))
		if best == null or at < best_at:
			best = line
			best_at = at
	return best


## The pool `cause` reads from: its own lines, else `creature`'s for a creature in `catalog`.
func state_of(cause: StringName, catalog: ContentCatalog) -> StringName:
	if count(cause) == 0 and count(CREATURE) > 0 and catalog != null and catalog.has_entry(CREATURE_TYPE, cause):
		return CREATURE
	return cause


## The tips `cause` has of its own, from the first thing to know on; none for a creature that only has its
## counter text.
static func tips_of(cause: StringName, catalog: ContentCatalog) -> Array[DialogueLineData]:
	var tips := from_catalog(catalog, TIPS_ID)
	return tips.pool(cause) if tips.count(cause) > 0 else ([] as Array[DialogueLineData])


## What `cause` could have been met with (que-no-te-pase): its tip under `run_seed`, else the
## creature's own counter text (CreatureData.hint_es, hint_en), else "" (a disconnect, an unknown cause).
static func tip_for(cause: StringName, run_seed: int, catalog: ContentCatalog, locale: String = Habla.locale) -> String:
	if catalog == null:
		return ""
	var tips := from_catalog(catalog, TIPS_ID)
	if tips.count(cause) > 0:
		return text(tips.line_for(cause, run_seed, 0), locale)
	var creature := catalog.get_entry(CREATURE_TYPE, cause) as CreatureData
	if creature == null:
		return ""
	return Habla.both(creature.hint_es, creature.hint_en, locale)


## The text of `line` in `locale` (English falls back to Spanish). `soft` asks for the clean
## variant, which falls back to the normal text, as does this install's "Sin malas palabras"
## (Habla.soft); null gives "". `her` is as in DialogueLineData.text_in.
static func text(line: DialogueLineData, locale: String = Habla.locale, soft: bool = false, her: bool = Habla.woman) -> String:
	if line == null:
		return ""
	return line.text_in(locale, soft, her)
