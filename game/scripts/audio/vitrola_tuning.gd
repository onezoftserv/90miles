class_name VitrolaTuning
extends Resource
## la-vitrola: what the run's calm music plays where, and how long it rests (Vitrola), saved as
## res://resources/vitrola_tuning.tres. Sound only: nothing here is read by the simulation. A new kind of island
## gets its tune by a row here, and a tune is a loop of the sound bank.

const STANDARD_PATH: String = "res://resources/vitrola_tuning.tres"

@export_group("Tunes")
## By day on an island: its kind's own tunes. One of them plays first on landing: the first one in this install's first
## run, and with more than one the next of them in the next run (otra-conga).
@export var islands: Array[IslandTunes] = []
## By day on any island, between its own.
@export var anywhere: Array[StringName] = []
## con-otra-melodia: the lists below are a whole run's and not one island's: its first run opens each with the first tune,
## the next run with the second, and within a run each goes on from the last one heard of it, in this order and round.
## On any island while a squall blows.
@export var squall: Array[StringName] = []
## At night on any island.
@export var night: Array[StringName] = []
## On a crossing by day, by night, and in a squall whatever the hour.
@export var sea_day: Array[StringName] = []
@export var sea_night: Array[StringName] = []
@export var sea_squall: Array[StringName] = []

@export_group("Rests")
## Seconds of quiet before the first tune of a place (just landed, just pushed off, night just fallen).
@export var first_rest_s: float = 5.0
## Seconds of quiet between tunes, at the least and at the most: on an island by day, at night, and at sea.
@export var day_rest_s: Vector2 = Vector2(70.0, 130.0)
@export var night_rest_s: Vector2 = Vector2(40.0, 80.0)
@export var sea_rest_s: Vector2 = Vector2(10.0, 20.0)
## Seconds of quiet on an island after another music took the turn (the danger, a song, the radio) and gave it back.
@export var after_other_s: float = 25.0
## con-otra-melodia: at sea a tune does not end there: it waits where it was, and so does a rest. One with fewer seconds
## left than these has as good as ended, and is not brought back to say its last bar.
@export var sea_least_s: float = 8.0
## que-la-musica-respire: a tune stopped before it has been heard this long counts as not heard, whatever stopped it, and none
## is begun on an island, by day or by night, when a patrol boat's march would stop it before that.
@export var heard_after_s: float = 20.0


## What may play on an island of `family` by day. otra-conga: its own first, and of those the `turn`th (from 0, and round).
func island_pool(family: int, turn: int = 0) -> Array[StringName]:
	var own: Array[StringName] = []
	for row: IslandTunes in islands:
		if row != null and int(row.family) == family:
			own.append_array(row.tunes)
	return by_turn(own, turn) + anywhere


## otra-conga: `tunes` from the `turn`th on, and round.
static func by_turn(tunes: Array[StringName], turn: int) -> Array[StringName]:
	var first: int = posmod(turn, maxi(tunes.size(), 1))
	return tunes.slice(first) + tunes.slice(0, first)


## Every tune named here, once each.
func every_tune() -> Array[StringName]:
	var found: Array[StringName] = []
	var named: Array[StringName] = anywhere + squall + night + sea_day + sea_night + sea_squall
	for row: IslandTunes in islands:
		named.append_array(row.tunes)
	for id: StringName in named:
		if not found.has(id):
			found.append(id)
	return found


## What is wrong with the numbers and the tunes, one line each; empty when they are sound.
func problems(bank: SoundBank) -> PackedStringArray:
	var found: PackedStringArray = []
	for id: StringName in every_tune():
		var sound: SoundData = bank.entry(id)
		if sound == null or not sound.loop:
			found.append("%s is not a loop of the sound bank" % id)
		elif sound.turn < 1:
			found.append("%s has no turn, so it would play over the danger" % id)
	for family: int in DataEnums.ChainFamily.values():
		if island_pool(family).is_empty():
			found.append("no tune by day on %s" % DataEnums.ChainFamily.find_key(family))
	for rest: Vector2 in [day_rest_s, night_rest_s, sea_rest_s]:
		if rest.x <= 0.0 or rest.y < rest.x:
			found.append("a rest must be above 0, the least first")
	if minf(minf(first_rest_s, after_other_s), minf(heard_after_s, sea_least_s)) < 0.0:
		found.append("first_rest_s, after_other_s, heard_after_s and sea_least_s must not be below 0")
	for list: Array[StringName] in [squall, night, sea_day, sea_night, sea_squall]:
		for id: StringName in list:
			if list.count(id) > 1:
				found.append("%s is in one list twice, so it could play twice running" % id)
				break
	return found
