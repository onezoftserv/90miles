class_name JourneyData
extends Resource
## The run's journey as data (la-travesia "The journey"): which island each stop is, how many miles
## from Cuba it lies, and the acts the story and the difficulty ramp hang on. One file,
## `res://resources/journey.tres`; adding a stop or another chain is a data edit.

## Miles from the Cuban coast to land on the other side.
@export var total_miles: int = 90
## The island (a handmade layout id or a chain id) of each stop, island 1 first: the journey's main
## line, the island a stop holds when it is not a fork.
@export var islands: Array[StringName] = []
## los-rumbos: each stop as a pool (JourneyStopData), island 1 first, one per island in `islands`;
## the run seed deals what each stop offers, and a stop offered more than one island is a fork. Empty
## (or not one per island) keeps the journey a line: every stop holds its `islands` entry alone.
@export var stops: Array[JourneyStopData] = []
## Miles from Cuba at each stop, island 1 first. Same length as `islands`, rising, under `total_miles`.
@export var island_miles: PackedInt32Array = PackedInt32Array()
## The island index (1-based) each act starts on, rising, the first being 1.
@export var act_starts: PackedInt32Array = PackedInt32Array()
## Each act's name, in Spanish and English. Same length as `act_starts`.
@export var act_names_es: PackedStringArray = PackedStringArray()
@export var act_names_en: PackedStringArray = PackedStringArray()
## The first island index the ramp counts from: `Journey.stage` is 0 up to it and 1 more per island
## after it.
@export var ramp_from_index: int = 2
