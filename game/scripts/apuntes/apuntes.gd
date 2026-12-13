class_name Apuntes
extends RefCounted
## apuntes: one balsero's notes on what they watched, for one run. Pure state, local to a peer,
## like the libreta they are written in: which creature kinds are written down, in the order
## written, and which of them are "in use" (at most the table's `max_in_use`; a note's small perk
## counts only while it is in use). A kind is written after `watch_s` seconds of unbroken watching;
## a frame in which it is not watched starts its count again. A new note goes in use while there
## is room. el-album: a kind the player wrote down in an earlier run (`known`, from the profile)
## takes `KNOWN_WATCH_FACTOR` of the watching: you know what to look for.

## The key of a kind's entry in the libreta (`Libreta.write_note`).
const NOTE_KEY: String = "apunte_%s"
## el-album: the share of the table's watch time a kind known from an earlier run takes.
const KNOWN_WATCH_FACTOR: float = 0.5

var table: ApuntesTable = null
## The kinds written, oldest first.
var written: Array[StringName] = []
## The kinds in use, oldest first.
var in_use: Array[StringName] = []
## Grows with every change, so a page knows when to redraw.
var version: int = 0
## el-album: the kinds written down in earlier runs (the profile's album).
var known: PackedStringArray = []

var _watched_s: Dictionary[StringName, float] = {}


func _init(from: ApuntesTable = null) -> void:
	table = from if from != null else ApuntesTable.standard()


static func note_key(creature_id: StringName) -> StringName:
	return StringName(NOTE_KEY % creature_id)


func has(creature_id: StringName) -> bool:
	return written.has(creature_id)


func is_in_use(creature_id: StringName) -> bool:
	return in_use.has(creature_id)


## How far the watching of `creature_id` is, 0 to 1 (1 once written).
func progress(creature_id: StringName) -> float:
	if has(creature_id):
		return 1.0
	if table == null or table.watch_s <= 0.0:
		return 0.0
	return clampf(_watched_s.get(creature_id, 0.0) / watch_s_for(creature_id), 0.0, 1.0)


## Seconds of watching `creature_id` takes: less for a kind known from an earlier run.
func watch_s_for(creature_id: StringName) -> float:
	var full: float = table.watch_s if table != null else 0.0
	return full * KNOWN_WATCH_FACTOR if known.has(String(creature_id)) else full


## One frame of `delta` seconds in which the kinds in `watched` were watched unseen and no other
## was. Returns the kinds written by it (each kind once a run, and only kinds the table has).
func observe(watched: Array[StringName], delta: float) -> Array[StringName]:
	var fresh: Array[StringName] = []
	if table == null:
		return fresh
	for id: StringName in _watched_s.keys():
		if not watched.has(id):
			_watched_s.erase(id)
	for id: StringName in watched:
		if has(id) or table.row_for(id) == null:
			continue
		var total: float = _watched_s.get(id, 0.0) + maxf(delta, 0.0)
		_watched_s[id] = total
		if total + 0.0001 >= watch_s_for(id):
			_watched_s.erase(id)
			written.append(id)
			if in_use.size() < table.max_in_use:
				in_use.append(id)
			version += 1
			fresh.append(id)
	return fresh


## Puts the note on `creature_id` in use, or takes it out. With every place taken, the note longest
## in use makes room. False, changing nothing, for a kind not written.
func toggle(creature_id: StringName) -> bool:
	if not has(creature_id) or table == null:
		return false
	if in_use.has(creature_id):
		in_use.erase(creature_id)
	else:
		while in_use.size() >= table.max_in_use and not in_use.is_empty():
			in_use.remove_at(0)
		in_use.append(creature_id)
	version += 1
	return true


## The row of `creature_id` when its note is in use and gives `perk`; null otherwise.
func active(creature_id: StringName, perk: Apunte.Perk) -> Apunte:
	if not in_use.has(creature_id) or table == null:
		return null
	var row: Apunte = table.row_for(creature_id)
	return row if row != null and row.perk == perk else null


## The notes for a page in `locale`, oldest first: each {id, name, perk, in_use}.
func listing(locale: String = Habla.locale) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for id: StringName in written:
		var row: Apunte = table.row_for(id) if table != null else null
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData if GameState.content != null else null
		var shown: String = String(id)
		if data != null:
			shown = data.name_en if locale.begins_with("en") and not data.name_en.is_empty() else data.name_es
		rows.append({"id": id, "name": shown, "perk": row.perk_for(locale) if row != null else "", "in_use": in_use.has(id)})
	return rows
