class_name VitrolaTuning
extends Resource
## la-vitrola: what the run's calm music plays where, and how long it rests (Vitrola), saved as
## res://resources/vitrola_tuning.tres. Sound only: nothing here is read by the simulation. A new kind of island
## gets its tune by a row here, and a tune is a loop of the sound bank.

const STANDARD_PATH: String = "res://resources/vitrola_tuning.tres"

@export_group("Tunes")
## By day on an island: its kind's own tunes. One of them plays first on landing: the first one in this install's first
## run, and with more than one the next of them in the next run (otra-conga). So it is with the pools of a place below.
@export var islands: Array[IslandTunes] = []
## By day on any island, between its own.
@export var anywhere: Array[StringName] = []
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
## Seconds of quiet after another music took the turn (the danger, a song, the radio) and gave it back.
@export var after_other_s: float = 25.0
## que-la-musica-respire: a tune stopped by another music before `heard_after_s` counts as not heard. So none is begun
## on an island, by day or by night, with less than `quiet_before_s` until a patrol boat comes over the horizon, or
## less than `heard_after_s` until one's lap brings it within earshot.
@export var quiet_before_s: float = 30.0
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
	if first_rest_s < 0.0 or after_other_s < 0.0:
		found.append("first_rest_s and after_other_s must not be below 0")
	if heard_after_s < 0.0 or quiet_before_s < heard_after_s:
		found.append("quiet_before_s must leave a tune the time to be heard (heard_after_s), and neither be below 0")
	return found
