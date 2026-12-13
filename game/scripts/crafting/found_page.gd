class_name FoundPage
extends Resource
## One found text the run lays out (recetas-de-oficio "A found page"): which item, beside which
## point of interest, and on how many islands of a run. An entry of FoundPageTable.

# Holds this script until the engine's exit sweep reaches it: FoundPageTable's Array[FoundPage] default would free it out of turn (leak at exit).
const SELF: Script = FoundPage

## The item laid on the ground (a found text whose read teaches a recipe).
@export var item_id: StringName = &""
## The point of interest it lies beside; an island without it gets none.
@export var poi_id: StringName = &""
## Islands of one run that get it; the first ones the party reaches that have the point of interest.
## Rows that lay the same item share the count (la-foto: the photo beside either raft).
@export var islands_per_run: int = 1
## la-foto: the first island of a run it may lie on (1: any); Ramón's photo waits for island 4.
@export var from_island: int = 1
## la-foto: whether a companion who finds texts lays it on more islands (tania's TEXT_FIND_RATE);
## a one-off object (Ramón's photo) is false.
@export var scaled_by_finds: bool = true
## los-encargos: a run flag the page waits for: laid only on islands that load while the flag is set
## (Yunior's charger and his uncle's watch, while he travels with the party); an island that loads
## without it neither gets the page nor counts. Empty: no flag asked.
@export var while_flag: StringName = &""
