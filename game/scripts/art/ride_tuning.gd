class_name RideTuning
extends Resource
## la-balsa-se-mece (art-pass "The vessel rides the sea"): how a vessel rides a crossing's sea, in whole
## pixels and steps. Drawing only. `ride_tuning.tres` is the game's; a heavier vessel or a rougher sea is a
## change of data. In every table a rise is negative (up the screen) and a roll is positive when the east
## side goes down.

const PATH: String = "res://resources/ride_tuning.tres"

@export_group("The sea")
## The waves of an easy sea, a step an entry: x how far the hull rises or sinks, y how far it rolls.
@export var calm: Array[Vector2i] = []
## The same for a sea that has got up: a squall about to land, a wind, a norte. Its steps take the easy
## sea's time in all, so one follows the other without a jump.
@export var rough: Array[Vector2i] = []
## Seconds the whole of `calm`, or of `rough`, takes.
@export var calm_cycle_s: float = 6.4
## A squall's blow, faster and harder.
@export var blow: Array[Vector2i] = []
@export var blow_cycle_s: float = 2.4
## Seconds before a squall's blow that the sea gets up.
@export var rough_lead_s: float = 12.0
## The weather's `sea_pace` from which the sea is rough.
@export var rough_sea_pace: float = 1.2
## The weathers whose air stands still: a set sail hangs in them (SailCloth).
@export var still_air: Array[StringName] = []
## The most each vessel (DataEnums.Vessel) rises (x) and rolls (y): a car is heavier than a raft, a board
## has no width to roll on. One not listed takes `most`.
@export var most_by_vessel: Dictionary[int, Vector2i] = {}
@export var most: Vector2i = Vector2i(3, 2)
## How far apart two boards ride the same wave, as a share of a cycle.
@export var board_phase: float = 0.17

@export_group("The big swell")
## The big swell under the hull: the first step comes this long before the swell lands.
@export var swell_from_s: float = 0.6
@export var swell_step_s: float = 0.1
## The water under the vessel, and the vessel with it, a step an entry.
@export var swell_lift: PackedInt32Array = PackedInt32Array()
## Its roll, positive toward the side the swell goes to.
@export var swell_roll: PackedInt32Array = PackedInt32Array()
## Seconds the sea takes to be drawn where the shove has already put the vessel.
@export var slip_s: float = 0.6

@export_group("Blows")
@export var knock_step_s: float = 0.05
## What a blow does to the hull, a step an entry: x away from what struck it, y down, z the roll toward the
## side struck.
@export var knock_rock: Array[Vector3i] = []
@export var knock_debris: Array[Vector3i] = []
@export var knock_squall: Array[Vector3i] = []
@export var knock_shark: Array[Vector3i] = []
@export var knock_spout: Array[Vector3i] = []
## A raft floated again comes up in these steps.
@export var rise: PackedInt32Array = PackedInt32Array()
@export var rise_step_s: float = 0.08

static var _standard: RideTuning = null


## The game's tuning, loaded once.
static func standard() -> RideTuning:
	if _standard == null:
		_standard = load(PATH) as RideTuning
		if _standard == null:
			_standard = RideTuning.new()
	return _standard


## The most `vessel` rises and rolls.
func most_of(vessel: int) -> Vector2i:
	return most_by_vessel.get(vessel, most)
