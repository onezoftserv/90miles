class_name StayData
extends DataPart
## los-que-se-quedan (island-generation "The chair on the family's porch", content-data "Stay data"): a
## place a POI names (PoiData.stay) where a party can choose to end its journey and stay to live: an empty
## chair stood beside the POI. The StayChair fitting reads it. Its words are HUD text keys (`stay_here`,
## `stay_said`, `stay_said_other`, `stay_taken_back`).

## Seconds of holding interact to say yes. Long, because it ends the run.
@export var hold_s: float = 4.0
## A player who said yes takes it back by walking further than this many tiles from the chair.
@export var within_tiles: float = 5.0
## The run flags that must all hold before the chair is offered (the hurricane passed, a day slept in the
## family's bed).
@export var needs_flags: Array[StringName] = []
## Where it stands, from the POI's cell: the first of these cells that is dry open ground with nothing on it.
@export var cell_offsets: Array[Vector2i] = []
