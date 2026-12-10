class_name SailTuning
extends Resource
## The tarp sail's numbers at sea (vela-de-lona, crossing "Tarp sail"): game/resources/sail_tuning.tres.
## How much faster the crossing runs is the fitting's own VESSEL_CROSSING_PACE modifier
## (game/resources/recipes/raft_vela.tres); everything else about the sail is here.

const PATH: String = "res://resources/sail_tuning.tres"

## Seconds a rider at the mast holds to furl or set the sail.
@export var furl_hold_s: float = 2.0
## A lone rider furls from where they stand, for this many times the mast's hold.
@export var solo_hold_factor: float = 2.0
## The lone rider's furl-from-the-seat point outranks every other job aboard while it is offered.
@export var solo_priority: int = 5
## The mast point's priority among the jobs in reach (the nearest wins a tie).
@export var mast_priority: int = 0
## Where the mast stands from the deck's centre, in tiles (south of the lashing).
@export var mast_offset_tiles: Vector2 = Vector2(0.0, 0.75)
## Integrity the raft loses when a set sail rips in a squall's blow, on top of the squall's hit.
@export var rip_hit: float = 10.0

static var _standard: SailTuning = null


## The game's tuning, loaded once.
static func standard() -> SailTuning:
	if _standard == null:
		_standard = load(PATH) as SailTuning
		if _standard == null:
			_standard = SailTuning.new()
	return _standard
