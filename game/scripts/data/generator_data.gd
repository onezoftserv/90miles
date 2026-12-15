class_name GeneratorData
extends DataPart
## el-apagon (island-generation "The resort's generator", content-data "Generator data"): a generator a
## POI names (PoiData.generator): a fitting that a fuel item starts and that lights a place while it
## runs in a lit phase (the resort's generator shed lights the hotel). Every number of it is here; the
## Generator fitting reads it.

## The item a start pours in, whole: each use it has left is `seconds_per_use` of running (the fuel jug).
@export var fuel_item_id: StringName = &"bidon"
## Seconds of running each use of the fuel item gives (75: a full jug of 4 uses runs one night).
@export var seconds_per_use: float = 75.0
## Seconds of holding interact to start it (with fuel left, or pouring a jug in).
@export var start_hold_s: float = 6.0
## Seconds of holding interact to stop it while it runs (its fuel is kept).
@export var stop_hold_s: float = 0.5
## Seconds of holding interact to fix it once cut, before a companion who mends faster shortens it.
@export var fix_hold_s: float = 10.0
## The POI on whose cell its light stands (the hotel); empty, or a POI the island does not hold,
## stands the light on the generator itself.
@export var light_poi_id: StringName = &""
## The light it gives while it runs in a lit phase: a light kind with no item and no fuel of its own.
@export var light: LightKind = null
## The set piece (a SetPieceData id) whose start effects cut it: the apagón. Empty, nothing cuts it.
@export var outage_piece_id: StringName = &""


## Seconds of running a fuel item with `uses` uses left gives.
func run_s_for(uses: int) -> float:
	return maxf(float(uses), 0.0) * maxf(seconds_per_use, 0.0)


## The ids it holds (a part inside a POI file, so ContentValidator checks them where it walks parts).
func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {&"fuel_item_id": &"items", &"light_poi_id": &"pois", &"outage_piece_id": &"set_pieces"}
