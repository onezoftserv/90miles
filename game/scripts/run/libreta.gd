class_name Libreta
extends RefCounted
## La libreta, one balsero's notebook for one run (la-travesia "The story: la libreta"). Pure state,
## local to a peer: the promise the run opens on, one entry per island reached (never two for the
## same one, so an island restarted after a capture has no second line of its own; letra-fresca: it has
## a note), and the line written on land. Every line comes from the LINES dialogue (game/resources/dialogue/libreta_lines.tres),
## one state per pool, and is picked from the run seed and the player's slot, so the same run reads
## the same and two co-op players read different ones. Changing a line is a content edit.
## An entry is a Dictionary: `index` (island index; 0 for the landing), `day`, `mile`, `id` (the
## line's id), `es` and `en`; lo-que-acaba-de-pasar: and `aside` when it is one more of several alike, which the
## libreta keeps and the book at the end leaves out.

const CONTENT_ID: StringName = &"libreta_lines"
## The pools (states of the dialogue).
const PROMISE: StringName = &"promise"
## The line that answers a promise on landing: the same position as the promise in its pool.
const PROMISE_KEPT: StringName = &"promise_kept"
## lo-prometido-es-deuda: what the shore says of the promise of a run its player did not come out of, by the same
## position, and how that page is headed.
const PROMISE_OWED: StringName = &"promise_owed"
const OWED_ES: String = "Pendiente"
const OWED_EN: String = "Still owed"
## a-las-claras: over the answer to it, once on land.
const KEPT_ES: String = "Lo prometido"
const KEPT_EN: String = "The promise"
## lo-prometido-es-deuda: a line for each time the guard caught the party.
const CAPTURED: StringName = &"captured"
## The same when it was the Americans, off the last islands.
const CAPTURED_US: StringName = &"captured_us"
const LANDING: StringName = &"landing"
## otra-vez-de-este-lado: what a player writes who has landed before: a line for each time from the second on,
## in order, then the others in turn.
const LANDED_AGAIN: StringName = &"landed_again"
const LANDED_OFTEN: StringName = &"landed_often"
## letra-fresca: what the first page adds when the run before ended with this player on land.
const AFTER_LANDING: StringName = &"after_landing"
## letra-fresca: the notes of a landing that is not a first visit, and of the one the coast guard makes by
## letting the party go.
const BACK_AGAIN: StringName = &"de_vuelta"
const LET_GO: StringName = &"soltaron"
## Arrival lines that answer what the peer already knows; each kind is told apart in `facts`.
const MOURNING: StringName = &"mourning"
const WORN: StringName = &"worn"
## lo-que-acaba-de-pasar: the raft that brought them here is no more.
const WRECKED: StringName = &"wrecked"
const NIGHT: StringName = &"night"
## The note left on the sandbar: the frame (with one %s) and the line of a first-ever run.
const LEFT_NOTE: StringName = &"left_note"
const LEFT_DEFAULT: StringName = &"left_default"
## A stop with no pool of its own (a longer journey) reads from DeathCause.OTHER, as death lines do.
const STOP_STATE: String = "stop_%d"
## The first island that writes a line: the run opens on the promise, on island 1.
const FIRST_STOP: int = 2
const HEADER_ES: String = "Día %d · Milla %d"
const HEADER_EN: String = "Day %d · Mile %d"
## Reading time, as the capture scene's panel: 1 s plus 1 s per 15 characters.
const READ_BASE_S: float = 1.0
const READ_CHARS_PER_S: float = 15.0

var lines: DeathLines
var run_seed: int = 0
## The player's slot (0 to 3), so each co-op player draws their own promise and lines.
var slot: int = 0
var entries: Array[Dictionary] = []
## te-conozco: ids of the lines read in runs before, the last read at the end (from the profile).
var read_before: PackedStringArray = []
## The line written on land; empty until `write_landing`.
var landing: Dictionary = {}
## la-ruta-marcada: the farthest stop the top of a lookout has shown this player this run (0: none);
## the route lists the forks up to it.
var seen_to: int = 0
## letra-fresca: this player's landings before this run, when the last run was one of them; else 0.
var landings_before: int = 0
# How many lines of each reacting kind are written, so the next one of a kind is another line.
var _used: Dictionary[StringName, int] = {}
# The deaths already mourned: a later arrival mourns only a new one.
var _mourned: int = 0


## A libreta for a run with `seed_value`, for the player in `player_slot`, reading `from` (the
## content's libreta lines when null).
static func open(seed_value: int, player_slot: int, from: DeathLines = null) -> Libreta:
	var made := Libreta.new()
	made.run_seed = seed_value
	made.slot = player_slot
	made.lines = from if from != null else DeathLines.from_catalog(GameState.content, CONTENT_ID)
	return made


## la-ruta-marcada: a lookout's top showed this player the stops up to `index`; only raises.
func see_ahead(index: int) -> void:
	seen_to = maxi(seen_to, index)


## Seconds `text` stays on a card: 1 s plus 1 s per 15 characters.
static func reading_time(text: String) -> float:
	return READ_BASE_S + float(text.length()) / READ_CHARS_PER_S


## "Día 2 · Milla 20" for `entry` in `locale`.
static func header(entry: Dictionary, locale: String = Habla.locale) -> String:
	return Habla.both(HEADER_ES, HEADER_EN, locale) % [entry.get("day", 1), entry.get("mile", 0)]


## The text of `entry` in `locale` (English falls back to Spanish).
static func text(entry: Dictionary, locale: String = Habla.locale) -> String:
	var english: String = entry.get("en", "")
	if locale.begins_with("en") and not english.is_empty():
		return Habla.pick(english, entry.get("en_soft", ""))
	return Habla.pick(entry.get("es", ""), entry.get("es_soft", ""))


## The promise this run opens on: (run seed + slot) modulo the pool, so slots differ, or the first one from there
## on that no run before opened on (cada-viaje-su-promesa), and once all were read the one read longest ago.
func promise() -> DialogueLineData:
	return DeathLines.least_read(lines.pool(PROMISE), run_seed + slot, read_before)


## The promise as an entry of day 1 at mile 0 (it is not one of `entries`).
func promise_entry() -> Dictionary:
	return _entry(0, 1, 0, promise())


## letra-fresca: what the first page adds to the promise, as an entry of day 1 at mile 0 (it is not one of
## `entries`): a line in turn, landing by landing, or empty when the last run did not end on land.
func after_landing_entry() -> Dictionary:
	var ways: Array[DialogueLineData] = _pool_of(AFTER_LANDING)
	return _entry(0, 1, 0, ways[(landings_before - 1) % ways.size()]) if landings_before > 0 and not ways.is_empty() else {}


## The line that answers this run's promise once on land.
func promise_kept() -> DialogueLineData:
	return lines.line_for(PROMISE_KEPT, lines.pool(PROMISE).find(promise()), 0)


## lo-prometido-es-deuda: this run's promise as it was left, a page to read first ({header, text}); empty with no line.
func promise_owed(locale: String = Habla.locale) -> Dictionary:
	var line := lines.line_for(PROMISE_OWED, lines.pool(PROMISE).find(promise()), 0)
	if line == null:
		return {}
	return {"header": OWED_EN if locale.begins_with("en") else OWED_ES, "text": DeathLines.text(line, locale)}


## Whether island `index` already has its line. letra-fresca: with `isle` (LoVisto.key_of), that cay's: after a
## capture the party may head for another of the stop's.
func has_entry(index: int, isle: String = "") -> bool:
	for entry: Dictionary in entries:
		if entry["index"] == index and not entry.has("note") and (isle.is_empty() or entry.get("isle", isle) == isle):
			return true
	return false


## Whether the note `key` is already written.
func has_note(key: StringName) -> bool:
	for entry: Dictionary in entries:
		if entry.get("note", &"") == key:
			return true
	return false


## Writes `line` as an extra entry of island `index` on `day` (first-voices: someone met on the
## way) and returns it; the entry also carries `note` = `key`, and it is not the island's own line
## (`has_entry` does not count it). Once per `key` a run: a second call returns an empty Dictionary.
func write_note(key: StringName, index: int, day: int, line: DialogueLineData, sea_progress: float = -1.0, aside: bool = false) -> Dictionary:
	if line == null or key.is_empty() or has_note(key):
		return {}
	var mile: int = Journey.mile_at(index) if sea_progress < 0.0 else Journey.mile_between(index, sea_progress)
	var entry: Dictionary = _entry(index, day, mile, line)
	entry["note"] = key
	if aside:
		entry["aside"] = true
	entries.append(entry)
	return entry


## Writes island `index`'s line on `day` and returns its entry, or an empty Dictionary when the
## island writes none: island 1, or an island that already has its line. `facts` is what the peer
## holds on arrival: `deaths` (how many teammates have died so far), `isle` (the cay's place in the
## profile's counts, LoVisto.key_of), `wrecked` (the raft they came on is no more), `worn` (the raft is badly
## worn) and `night`. A new death is always written, with respect; then, once a run, the raft that broke up
## (lo-que-acaba-de-pasar); then a cay this player has never written about (cada-cayo-su-linea); a worn raft
## and a night arrival take the stop's line at most once per kind a run, so most stops still read their own.
## cuarenta-viajes: and only with a line read no later than the stop's, or never: those two pools came round
## twice as fast as the rest, while the first cay's own lines were never read.
func write_arrival(index: int, day: int, facts: Dictionary = {}) -> Dictionary:
	if index < FIRST_STOP or has_entry(index, String(facts.get("isle", ""))):
		return {}
	var line: DialogueLineData = null
	var deaths: int = facts.get("deaths", 0)
	var isle: Array[DialogueLineData] = _pool_of(StringName(facts.get("isle", "")))
	# el-que-vuelve: whoever came back is mourned again if they die again.
	_mourned = mini(_mourned, deaths)
	if deaths > _mourned and lines.count(MOURNING) > 0:
		_mourned = deaths
		line = _next_of(MOURNING)
	elif facts.get("wrecked", false) and _used.get(WRECKED, 0) == 0 and lines.count(WRECKED) > 0:
		line = _next_of(WRECKED)
	elif not isle.is_empty() and _unread(isle).size() == isle.size():
		line = isle[slot % isle.size()]
	else:
		line = _stop_line(index, isle)
		for kind: StringName in [WORN, NIGHT] as Array[StringName]:
			if facts.get(String(kind), false) and _used.get(kind, 0) == 0 and lines.count(kind) > 0 and _read_at(_fresh(kind, run_seed + slot)) <= _read_at(line):
				line = _next_of(kind)
				break
	if line == null:
		return {}
	var entry: Dictionary = _entry(index, day, Journey.mile_at(index), line)
	if facts.has("isle"):
		entry["isle"] = String(facts["isle"])
	entries.append(entry)
	return entry


## Writes the line of the landing on `day` (once) and returns its entry.
func write_landing(day: int) -> Dictionary:
	if landing.is_empty():
		var line := _fresh(LANDING, _roll(0, lines.count(LANDING)))
		if line != null:
			landing = _entry(0, day, Journey.total_miles(), line)
	return landing


## otra-vez-de-este-lado: the line of this player's landing number `nth` (1: the first ever, which has none).
static func landed_again(from: DeathLines, nth: int) -> DialogueLineData:
	var at: int = nth - 2
	var numbered: Array[DialogueLineData] = from.pool(LANDED_AGAIN)
	if at < 0:
		return null
	if at < numbered.size():
		return numbered[at]
	var often: Array[DialogueLineData] = from.pool(LANDED_OFTEN)
	return often[(at - numbered.size()) % often.size()] if not often.is_empty() else null


func landed() -> bool:
	return not landing.is_empty()


## The last line written: the landing's, else the last island's; empty for an empty libreta.
func last_entry() -> Dictionary:
	if landed():
		return landing
	return entries[-1] if not entries.is_empty() else {}


## lo-que-acaba-de-pasar: the last line worth telling whoever comes next: not one set aside, while there is another.
func last_told() -> Dictionary:
	if landed():
		return landing
	var told: Array[Dictionary] = entries.filter(func(entry: Dictionary) -> bool: return not entry.get("aside", false))
	return told[-1] if not told.is_empty() else last_entry()


## What the sandbar note reads in `locale`, from `from`'s frame: the line a run before left
## (`left_es`, `left_en`), or the default line when there is none. mijo-y-mija: as it is written: the island
## makes the note before this peer's player stands on it, and the sign says it when it is read.
static func left_note(from: DeathLines, locale: String, left_es: String = "", left_en: String = "") -> String:
	var frame := from.line_for(LEFT_NOTE, 0, 0)
	var first := from.line_for(LEFT_DEFAULT, 0, 0)
	var left: String = Habla.raw(left_es, left_en, locale)
	if left_es.is_empty():
		left = first.raw_in(locale) if first != null else ""
	var form: String = frame.raw_in(locale) if frame != null else ""
	if not form.contains("%s"):
		return left
	# lo-que-acaba-de-pasar: what somebody says inside the page keeps the marks that go inside others.
	return form % (left.replace("\"", "'") if locale.begins_with("en") else left.replace("«", "“").replace("»", "”"))


# The stop's own line: what is left unread about the cay (`isle`), then its pool (or the shared one), by a
# roll of the run seed, the slot and the island, so two runs whose seeds differ by the pool's size still
# read differently.
func _stop_line(index: int, isle: Array[DialogueLineData]) -> DialogueLineData:
	var left: Array[DialogueLineData] = _unread(isle)
	if not left.is_empty():
		return left[slot % left.size()]
	var state := StringName(STOP_STATE % index)
	var pool: Array[DialogueLineData] = lines.pool(state if lines.count(state) > 0 else DeathCause.OTHER)
	return _oldest(pool, _roll(index, pool.size()), isle)


# When `line` was read, from the first line ever on: -1 for never, and past them all with no line.
func _read_at(line: DialogueLineData) -> int:
	return _read().rfind(String(line.id)) if line != null else _read().size()


func _next_of(kind: StringName) -> DialogueLineData:
	var nth: int = _used.get(kind, 0)
	_used[kind] = nth + 1
	return _fresh(kind, run_seed + slot + nth)


# te-conozco: the line of `pool` at `start`, or the first after it that no run before and no entry of
# this one has read; when all of them were, the one read longest ago.
func _fresh(pool: StringName, start: int) -> DialogueLineData:
	return _oldest(lines.pool(pool), start)


# The lines of `pool`, none when the content has no such pool.
func _pool_of(pool: StringName) -> Array[DialogueLineData]:
	return lines.pool(pool) if lines.count(pool) > 0 else ([] as Array[DialogueLineData])


# The lines of `found` that no run before and no entry of this one has read.
func _unread(found: Array[DialogueLineData]) -> Array[DialogueLineData]:
	var read: PackedStringArray = _read()
	return found.filter(func(line: DialogueLineData) -> bool: return not read.has(String(line.id)))


func _read() -> PackedStringArray:
	return read_before + read_ids()


# The first of `found`, from `start` on, that was never read, or the one read longest ago; the lines of `after`
# are looked at last.
func _oldest(found: Array[DialogueLineData], start: int, after: Array[DialogueLineData] = []) -> DialogueLineData:
	return DeathLines.least_read(found, start, _read(), after)


## te-conozco: the ids of the lines of the libreta's own pools read this run, in order (a note about
## somebody met is not one).
func read_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for entry: Dictionary in entries:
		if not entry.has("note"):
			ids.append(String(entry["id"]))
	if landed():
		ids.append(String(landing["id"]))
	return ids


# A number from 0 to `count` - 1 that depends only on the run seed, the slot and `salt`.
func _roll(salt: int, count: int) -> int:
	if count <= 0:
		return 0
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(run_seed, slot, salt))
	return rng.randi_range(0, count - 1)


static func _entry(index: int, day: int, mile: int, line: DialogueLineData) -> Dictionary:
	return {
		"index": index, "day": day, "mile": mile,
		"id": line.id if line != null else &"",
		"es": line.text_es if line != null else "",
		"en": line.text_en if line != null else "",
		"es_soft": line.text_es_soft if line != null else "",
		"en_soft": line.text_en_soft if line != null else "",
	}
