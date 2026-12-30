class_name GuestBook
extends RefCounted
## tu-parte-del-viaje (endings-progression "A guest's own part of a run"): what a run holds of a guest that only
## the guest's own game knows: the libreta, the apuntes, and what it has counted toward their profile. The host
## keeps their body and their bag, but none of this; before it, a dropped connection or a run left for another
## day gave the body back and lost the rest. It waits in the guest's own profile, under the run's name (RunKind), as plain
## values, and goes back on when they come back into that run. Solo and the host never use it: their run is kept
## whole (RunSaveKeeper).

const LIBRETA: StringName = RunSnapshot.LIBRETA
const APUNTES: StringName = RunSnapshot.APUNTES
const COUNTS: StringName = &"Recuerdos"
const PARTS: Array[StringName] = [LIBRETA, APUNTES, COUNTS]
const RUN: String = "run"
const ISLAND: String = "island"
## el-que-se-va-primero: whose computer has the run, when it was left, and whether the player was told so as they
## went to host another.
const HOST: String = "host"
const AT: String = "at"
const TOLD: String = "told"
## A run nobody has opened for this long is not spoken of any more.
const STALE_S: float = 30.0 * 24.0 * 3600.0


## This peer's part of `travel`'s run as it is now; empty before the run has a seed.
static func take(travel: IslandTravel) -> Dictionary:
	if travel.run_seed() == 0:
		return {}
	var out: Dictionary = {RUN: RunKind.run_id(travel.session), ISLAND: travel.history.current_index(),
			HOST: travel.session.player_name(CoopSession.HOST_ID), AT: Time.get_unix_time_from_system()}
	for part: StringName in PARTS:
		var thing: Object = _part(travel, part)
		if thing != null:
			out[String(part)] = RunSnapshot.fields_out(thing, RunSnapshot.KEPT[part])
	return out


## Whether `kept` is this peer's part of the run `travel` is on.
static func fits(travel: IslandTravel, kept: Dictionary) -> bool:
	return not kept.is_empty() and travel.run_seed() != 0 and kept.get(RUN) is int and kept[RUN] == RunKind.run_id(travel.session)


## el-que-se-va-primero: {host, island} of the run in `kept`, for a title to speak of; empty with none, with one
## left too long ago, or with one kept before runs said whose they were.
static func whose(kept: Dictionary) -> Dictionary:
	if not (kept.get(HOST) is String and kept.get(AT) is float and kept.get(ISLAND) is int):
		return {}
	if (kept[HOST] as String).is_empty() or Time.get_unix_time_from_system() - kept[AT] > STALE_S:
		return {}
	return {HOST: kept[HOST], ISLAND: maxi(kept[ISLAND], 1)}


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
