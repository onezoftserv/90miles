class_name GuestBook
extends RefCounted
## tu-parte-del-viaje (endings-progression "A guest's own part of a run"): what a run holds of a guest that only
## the guest's own game knows: the libreta, the apuntes, and what it has counted toward their profile. The host
## keeps their body and their bag, but none of this; before it, a dropped connection or a run left for another
## day gave the body back and lost the rest. It waits in the guest's own profile, under the run's seed, as plain
## values, and goes back on when they come back into that run. Solo and the host never use it: their run is kept
## whole (RunSaveKeeper).

const LIBRETA: StringName = RunSnapshot.LIBRETA
const APUNTES: StringName = RunSnapshot.APUNTES
const COUNTS: StringName = &"Recuerdos"
const PARTS: Array[StringName] = [LIBRETA, APUNTES, COUNTS]
const RUN: String = "run"
const ISLAND: String = "island"


## This peer's part of `travel`'s run as it is now; empty before the run has a seed.
static func take(travel: IslandTravel) -> Dictionary:
	if travel.run_seed() == 0:
		return {}
	var out: Dictionary = {RUN: travel.run_seed(), ISLAND: travel.history.current_index()}
	for part: StringName in PARTS:
		var thing: Object = _part(travel, part)
		if thing != null:
			out[String(part)] = RunSnapshot.fields_out(thing, RunSnapshot.KEPT[part])
	return out


## Whether `kept` is this peer's part of the run `travel` is on.
static func fits(travel: IslandTravel, kept: Dictionary) -> bool:
	return not kept.is_empty() and travel.run_seed() != 0 and kept.get(RUN) is int and kept[RUN] == travel.run_seed()


## Puts `kept` back on `travel`'s run. What this peer has counted since it came back in (the island it stands on
## now) is added only when the party has moved on meanwhile: the same island is one visit.
static func put(travel: IslandTravel, kept: Dictionary) -> void:
	var counts := travel.get_node_or_null(NodePath(COUNTS)) as RecuerdosKeeper
	var since: Dictionary = counts.run_counts.duplicate() if counts != null else {}
	for part: StringName in PARTS:
		var thing: Object = _part(travel, part)
		var values: Variant = kept.get(String(part))
		if thing != null and values is Dictionary:
			RunSnapshot.fields_in(thing, values, RunSnapshot.KEPT[part])
	if counts != null and kept.get(ISLAND) != travel.history.current_index():
		for key: String in since:
			counts.count(key, since[key])


static func _part(travel: IslandTravel, part: StringName) -> Object:
	match part:
		LIBRETA:
			return LibretaKeeper.of(travel.session).book()
		APUNTES:
			var notes := travel.get_node_or_null(^"Apuntes") as ApuntesKeeper
			return notes.apuntes if notes != null else null
	return travel.get_node_or_null(NodePath(part))
