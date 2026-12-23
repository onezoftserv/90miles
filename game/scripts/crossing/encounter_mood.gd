class_name EncounterMood
extends Resource
## la-balsa-de-al-lao (crossing "The other balseros' raft"): how an encounter goes in a run that did
## something: while the run flag `flag` is set, these numbers and words stand in for the encounter's own
## (EncounterTuning.moods, the first whose flag is set). An empty line or gift list says and gives
## nothing.

@export var flag: StringName = &""
## They want nothing with the party: nobody can hail them, and they go by.
@export var closed: bool = false
@export var cheer: float = 0.0
@export var sorrow: float = 0.0
@export var gifts: Array[StringName] = []
## Spanish then English, in as many ways (LineWays: pairs, flattened).
@export var sight_line: PackedStringArray = PackedStringArray()
@export var taken_line: PackedStringArray = PackedStringArray()
@export var lost_line: PackedStringArray = PackedStringArray()
## lo-que-trae-la-mar: heard in place of the encounter's own `sight_sound_id` (empty: the encounter's own).
@export var sight_sound_id: StringName = &""
