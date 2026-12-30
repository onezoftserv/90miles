class_name RunRecord
extends RefCounted
## What the host remembers for one run (creature-perch-ride): the run's flags, how many of each
## creature the run has placed (`max_per_run`), and the day each limited effect last fired. The host
## decides all of it; limits and counts are never sent. los-finales: the flags are mirrored to every
## client (coop-networking "Run flags on every peer": the session sends each change and a joiner the
## whole set), so every peer's ending reads the same flags; a client never sets one itself. The
## session holds one, so a new run starts empty.

## los-finales: a flag was set (`now_set`) or cleared; only a change emits.
signal flag_changed(id: StringName, now_set: bool)

## lo-vivido-cuenta: what the host marks for the run's end to count (LifetimeCounts). The coast guard took one of
## the party, freed later or not (CaptureScene).
const CAUGHT_FLAG: StringName = &"nos_cogieron"
## The party killed an animal, or caught one for its meat: by hand, in a trap, by kicking in its nest.
const HUNTED_FLAG: StringName = &"cazamos"
## The party did the feat so named (CoopSession.tell_feat).
const FEAT_FLAG: String = "feat_%s"
## A whole night at the dominoes table, until dawn (DominoNight).
const DOMINOES_FLAG: StringName = &"domino_hasta_que_amanezca"

var flags: Dictionary[StringName, bool] = {}
var creature_counts: Dictionary[StringName, int] = {}
## la-pelea: creature id -> how many a player killed this run. A client counts the kills the host
## shows it (coop-full-run), for its album.
var kills: Dictionary[StringName, int] = {}
## la-misma-mar: "island index|route id" -> how many crossings left there by it (SeaDice).
var launches: Dictionary[String, int] = {}
## la-misma-suerte: "island index|seat|action" -> how many times that seat rolled that there (RunDice).
var rolls: Dictionary[String, int] = {}
## Claim key to the day it was last claimed.
var claims: Dictionary[String, int] = {}


## Whether an effect limited by `limit` may fire for `key` on `day`; marks it fired if so.
## ONCE_PER_READER is once per run for its key (the key names the player).
func claim(key: String, limit: EffectData.Limit, day: int) -> bool:
	match limit:
		EffectData.Limit.NONE:
			return true
		EffectData.Limit.ONCE_PER_DAY:
			if claims.get(key, -1) == day:
				return false
		_:
			if claims.has(key):
				return false
	claims[key] = day
	return true


func set_flag(id: StringName) -> void:
	if flags.get(id, false):
		return
	flags[id] = true
	flag_changed.emit(id, true)


func clear_flag(id: StringName) -> void:
	if not flags.has(id):
		return
	flags.erase(id)
	flag_changed.emit(id, false)


func has_flag(id: StringName) -> bool:
	return flags.get(id, false)


func count_creature(id: StringName) -> void:
	creature_counts[id] = creature_counts.get(id, 0) + 1


func creature_count(id: StringName) -> int:
	return creature_counts.get(id, 0)


## la-pelea: a player killed a creature of `id`.
func count_kill(id: StringName) -> void:
	kills[id] = kills.get(id, 0) + 1


func kill_count(id: StringName) -> int:
	return kills.get(id, 0)


## la-misma-mar: a crossing by `route_id` leaves island `left_index`. Returns how many did before it.
func count_launch(left_index: int, route_id: StringName) -> int:
	var key: String = "%d|%s" % [left_index, route_id]
	var before: int = launches.get(key, 0)
	launches[key] = before + 1
	return before


## la-misma-suerte: `key` ("island index|seat|action") is rolled now. Returns which time it is, from 1.
func count_roll(key: String) -> int:
	rolls[key] = rolls.get(key, 0) + 1
	return rolls[key]


## la-misma-mar: how many crossings the run has launched.
func launched() -> int:
	var total: int = 0
	for key: String in launches:
		total += launches[key]
	return total
