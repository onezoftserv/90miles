class_name PerfilMerge
extends RefCounted
## dos-ventanas: two copies of the game open on one computer share one profile. When one saves over what
## the other saved, both keep what they earned: ids are put together, counts add up, and a run the two
## played together (the same seed: the owner's two windows, host and client) counts once.

## Ids kept for good, or put on and off: what one side added is added, what it took out goes.
const LISTS: Array[StringName] = [&"album_seen", &"album_noted", &"album_killed", &"places", &"keepsakes", &"chosen_keepsakes", &"taught_recipes", &"plants", &"looks", &"endings", &"unseen", &"raft_wares"]
## Lines that take turns: the order is when each was last read or heard (la-misma-piedra).
const TURNS: Array[StringName] = [&"read_lines", &"heard_lines"]
const COUNTS: Array[StringName] = [&"runs", &"landings", &"puntos", &"experiencia_level"]
const TABLES: Array[StringName] = [&"counts", &"carried_xp", &"boost_ranks"]
## Kept apart from the rest, which are the last writer's when it changed them.
const BESTS: Array[StringName] = [&"best_island", &"best_mile"]
const LOG: StringName = &"run_log"


## Puts into `theirs` (the profile in the file now) what `mine` changed since `base` (Perfil._fields).
## `same_run`: the other copy closes the run `mine` does, so what both gained from it counts once.
static func merge_into(theirs: Perfil, mine: Perfil, base: Dictionary[StringName, Variant], same_run: bool) -> void:
	var most: int = maxi(Puntos.tuning().max_banked, maxi(mine.puntos, theirs.puntos))
	for field: StringName in Perfil.FIELDS:
		var now: Variant = mine.get(field)
		var was: Variant = base[field]
		if now == was:
			continue
		if TURNS.has(field):
			theirs.set(field, _turns(now, was, theirs.get(field)))
		elif LISTS.has(field):
			theirs.set(field, _list(now, was, theirs.get(field)))
		elif COUNTS.has(field):
			theirs.set(field, _count(now, was, theirs.get(field), same_run))
		elif TABLES.has(field):
			_table(now, was, theirs.get(field), same_run)
		elif BESTS.has(field):
			theirs.set(field, maxi(now, theirs.get(field)))
		elif field == LOG:
			theirs.run_log = _log(now, was, theirs.run_log, theirs.runs)
		else:
			theirs.set(field, now)
	theirs.experiencia_level = Experiencia.clamp_level(theirs.experiencia_level)
	theirs.puntos = mini(theirs.puntos, most)
	# aunque-se-caiga: each side may have put on another; what is in the file already comes first.
	theirs.chosen_keepsakes = theirs.chosen_keepsakes.slice(0, Recuerdos.MAX_CHOSEN)
	theirs.run_key = mine.run_key


static func _count(now: int, was: int, there: int, same_run: bool) -> int:
	if same_run and now > was:
		return maxi(there, now)
	return maxi(there + now - was, 0)


static func _table(now: Dictionary, was: Dictionary, there: Dictionary, same_run: bool) -> void:
	for key: Variant in now.merged(was):
		if now.get(key, 0) == was.get(key, 0):
			continue
		var value: int = _count(now.get(key, 0), was.get(key, 0), there.get(key, 0), same_run)
		if value > 0:
			there[key] = value
		else:
			there.erase(key)


static func _list(now: PackedStringArray, was: PackedStringArray, there: PackedStringArray) -> PackedStringArray:
	var out: PackedStringArray = []
	for id: String in there:
		if now.has(id) or not was.has(id):
			out.append(id)
	for id: String in now:
		if not was.has(id) and not out.has(id):
			out.append(id)
	return out


# Lines in the order they were last read: what this side read since goes after everything the file has, those the
# file already had included.
static func _turns(now: PackedStringArray, was: PackedStringArray, there: PackedStringArray) -> PackedStringArray:
	var kept: int = 0
	for id: String in was:
		if kept < now.size() and now[kept] == id:
			kept += 1
	var since: PackedStringArray = now.slice(kept)
	var out: PackedStringArray = []
	for id: String in there:
		if not since.has(id):
			out.append(id)
	out.append_array(since)
	return out


# The log, newest first: this side's new runs go on top under their number in the shared count; one both
# played, or one whose ending was read since, takes its place.
static func _log(now: Array, was: Array, there: Array, runs: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.assign(there)
	for i: int in range(now.size() - 1, -1, -1):
		var entry: Dictionary = (now[i] as Dictionary).duplicate()
		if was.has(entry):
			continue
		var at: int = _place(entry, out)
		if at >= 0:
			entry["number"] = out[at]["number"]
			out[at] = entry
		elif not _holds(entry, was):
			entry["number"] = runs
			out.push_front(entry)
	if out.size() > Perfil.MAX_LOG:
		out.resize(Perfil.MAX_LOG)
	return out


# Where `entry`'s run stands in `log`: by its seed, or by its number for a run without one. -1: nowhere.
static func _place(entry: Dictionary, log: Array[Dictionary]) -> int:
	for i: int in log.size():
		if entry.has("run") and log[i].get("run", 0) == entry["run"]:
			return i
	return -1


# Whether `was` already had the run of `entry` (which has rolled off the other's log since).
static func _holds(entry: Dictionary, was: Array) -> bool:
	for old: Dictionary in was:
		if entry.has("run") and old.get("run", 0) == entry["run"]:
			return true
	return false
