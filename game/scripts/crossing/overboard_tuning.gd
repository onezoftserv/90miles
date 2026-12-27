class_name OverboardTuning
extends Resource
## lo-que-se-lleva-el-mar (crossing "What the sea takes"): game/resources/overboard_tuning.tres.
## Every number of the feature lives there.

const PATH: String = "res://resources/overboard_tuning.tres"

## Seconds a dropped thing floats before it sinks for good.
@export var float_s: float = 6.0
## Where it lands: this many tiles astern (south) of the deck's edge, in the lane the rider fell in.
@export var astern_tiles: float = 1.25
## It falls further astern this many tiles a second while it floats.
@export var drift_tiles_per_s: float = 0.2
## A swimmer this close (tiles) takes it back by touch.
@export var touch_tiles: float = 0.6
## Seconds a rider aboard holds to fish it out, when it floats within their reach; the point they
## reach for sits this many tiles nearer the deck than the thing itself (an arm's length), so a mate
## at the stern has a moment to save it.
@export var grab_hold_s: float = 0.5
@export var reach_in_tiles: float = 0.5
## The fish-out point's priority among the jobs in reach: above the pull handle of the swimmer
## beside it (the thing sinks in seconds; the swimmer can still be pulled after).
@export var grab_priority: int = 4
## bota-algo: the same for a thing thrown over to make room: under what they made it for and a swimmer, over the
## lashing and the paddles, which are always in reach (a leak and a fish on the line go first by `AdriftPoint.usable_by`).
@export var thrown_priority: int = 1
## Its last seconds, through which it goes under a pixel at a time.
@export var sink_s: float = 2.0
## At most this many things float at once (the oldest sinks first).
@export var max_adrift: int = 8
## How long the rider's own line shows.
@export var line_s: float = 3.0
## a-bordo-con-nombre: Spanish then English: a floating thing's name with its owner's, to another rider.
@export var whose: PackedStringArray = PackedStringArray()
## Spanish then English: the line a rider reads when what they held went into the water, and when
## it sank.
@export var dropped: PackedStringArray = PackedStringArray()
## lo-que-dice-la-mar: the same when they went in because the vessel broke: nothing to climb back on.
@export var dropped_broken: PackedStringArray = PackedStringArray()
## The same when what carried them is alive (the turtle) and dived.
@export var dropped_dived: PackedStringArray = PackedStringArray()
@export var sank: PackedStringArray = PackedStringArray()

static var _standard: OverboardTuning = null


## The game's tuning, loaded once.
static func standard() -> OverboardTuning:
	if _standard == null:
		_standard = load(PATH) as OverboardTuning
		if _standard == null:
			_standard = OverboardTuning.new()
	return _standard
