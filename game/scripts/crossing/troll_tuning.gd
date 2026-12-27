class_name TrollTuning
extends Resource
## pesca-de-arrastre (crossing "Stern line"): game/resources/troll_tuning.tres. Every number of the
## feature lives there.

const PATH: String = "res://resources/troll_tuning.tres"

## How many fish may bite on one crossing (rolled between the two, both included).
@export var bites: Vector2i = Vector2i(1, 2)
## No bite in the first or the last seconds of a crossing, and bites at least this far apart.
@export var bite_margin_s: float = 12.0
@export var bite_apart_s: float = 20.0
## Seconds of holding to pay the line out, and its point's priority among the jobs in reach.
@export var cast_hold_s: float = 1.0
@export var priority: int = 0
## Where the line is worked: this far from the deck's centre, in tiles (the stern).
@export var point_offset_tiles: Vector2 = Vector2(1.0, 0.9)
## A bite waits this long for a hand before the fish spits the hook.
@export var bite_window_s: float = 6.0
## The fight: the fish rests `rest_s`, runs `run_s`, and so on (it starts resting). Reeling while it
## rests brings it in by `reel_per_s` (of the whole way). Reeling while it runs brings nothing in
## and loads the line by `run_tension_per_s`; easing (letting go) unloads it by `ease_per_s`, and
## while it runs the fish takes `slip_per_s` back. The line parts at a tension of 1.
@export var rest_s: float = 1.6
@export var run_s: float = 1.2
@export var reel_per_s: float = 0.3
@export var slip_per_s: float = 0.08
@export var run_tension_per_s: float = 0.9
@export var ease_per_s: float = 0.6
## A fight longer than this is lost: the fish throws the hook.
@export var fight_max_s: float = 25.0
## What a landed fish is, and how many of it.
@export var landed_item: StringName = &"fish_raw"
@export var landed_count: int = 2
## Uses the line item loses for a landed fish, and for a line that parted.
@export var land_wear: int = 1
@export var snap_wear: int = 3
## The blood of a landed fish draws a shark this many seconds later (never sooner than the shark's
## own warning), at most this many times a crossing.
@export var blood_delay_s: float = 8.0
@export var blood_sharks: int = 1
## la-neblina: this many more while no creature can see (fog): they hunt by smell alone.
@export var fog_blood_sharks: int = 1
## The host sends the fight this often while it runs.
@export var send_s: float = 0.2
## How long the lines show.
@export var line_s: float = 3.0
## Spanish then English: a bite, a landed fish, a parted line, a fish that got away.
@export var bite: PackedStringArray = PackedStringArray()
## a-bordo-con-nombre: the bite to a rider with friends aboard and no line in their own bag, who cannot take it.
@export var bite_seen: PackedStringArray = PackedStringArray()
@export var landed: PackedStringArray = PackedStringArray()
## con-el-oido-puesto: the landed fish when what did not fit in the bag floats astern.
@export var landed_over: PackedStringArray = PackedStringArray()
@export var snapped: PackedStringArray = PackedStringArray()
@export var got_away: PackedStringArray = PackedStringArray()
## a-bordo-con-nombre: the same two when somebody else had the line last (a %s for their name).
@export var snapped_friend: PackedStringArray = PackedStringArray()
@export var got_away_friend: PackedStringArray = PackedStringArray()

static var _standard: TrollTuning = null


## The most sharks blood may draw on a crossing now: `fogged` when no creature can see. With nothing
## said, the most any weather allows (what a client accepts from the host).
func most_blood_sharks(fogged: bool = true) -> int:
	return blood_sharks + (fog_blood_sharks if fogged else 0)


## The game's tuning, loaded once.
static func standard() -> TrollTuning:
	if _standard == null:
		_standard = load(PATH) as TrollTuning
		if _standard == null:
			_standard = TrollTuning.new()
	return _standard
