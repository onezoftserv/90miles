class_name CreatureMotionTuning
extends Resource
## los-bichos-vivos (art-pass "Animals move like animals"): the times and lengths of the beats every
## animal's body makes, in game/resources/creature_motion_tuning.tres. What differs from one animal to
## another is in its CreatureArtEntry. Drawing only: the simulation reads nothing here. Seconds and pixels.

const STANDARD_PATH: String = "res://resources/creature_motion_tuning.tres"

@export_group("On a client's screen")
## The dinghy's new synced place is reached in about this long: over the time between two of them, so
## the drawing never stops between two.
@export var glide_s: float = 0.12
## A jump longer than this is no walk: the drawing goes there at once.
@export var glide_snap_px: float = 48.0

@export_group("Its own time")
## The most a creature's own clock runs fast or slow.
@export var rate_spread: float = 0.1
## The fastest a walk's pictures change, and the least one picture of an uneven rest is held.
@export var max_step_fps: float = 12.0
@export var least_hold_s: float = 0.25

@export_group("Warning and bite")
## The windup's thirds: it draws back in the first, is as low as it goes from the second, and trembles
## one pixel from here on.
@export var tremble_from: float = 0.7
@export var tremble_s: float = 0.085
## A windup let go from at least this far along is a bite.
@export var release_from: float = 0.6
@export var bite_out_s: float = 0.05
@export var bite_hold_s: float = 0.12
@export var bite_back_s: float = 0.15
## The gap left between the mouth and the middle of the one bitten.
@export var bite_gap_px: float = 5.0
@export var bite_least_px: float = 4.0
## bicho-que-se-ve-venir: the longest a bite stays on a guest whose harm waits for their line (the host waits 0.35 s).
@export var bite_waits_s: float = 0.4
## One that holds somebody without dragging them slides round them in so many steps this long.
@export var coil_steps: int = 3
@export var coil_step_s: float = 0.08

@export_group("On one spot")
## Animals this near each other are drawn apart, and until they are this far.
@export var crowd_near_px: float = 6.0
@export var crowd_apart_px: float = 14.0
## Half as wide as their picture, but between these; the next one along stands this much lower; a pixel at a time.
@export var crowd_gap_px: Vector2 = Vector2(8.0, 12.0)
@export var crowd_row_px: float = 3.0
@export var crowd_step_s: float = 0.03

@export_group("Struck")
## How far a blow pushes the drawing at each step of `recoil_step_s`, and the same for one too big to push.
@export var recoil_px: PackedFloat32Array = [3.0, 2.0, 1.0]
@export var heavy_recoil_px: PackedFloat32Array = [1.0, 1.0]
@export var recoil_step_s: float = 0.066

@export_group("Startle and stop")
@export var startle_s: float = 0.12
@export var startle_back_s: float = 0.15
@export var startle_hop_px: float = 2.0
## Running this fast (pixels a second) for `run_s`, a stop is a skid: a pixel lower for `settle_s`.
@export var run_px_s: float = 40.0
@export var run_s: float = 0.25
@export var settle_s: float = 0.1
## Getting up and lying down, a pixel at a time.
@export var rise_step_s: float = 0.12
@export var rise_px: int = 3
## One that leaps at its prey: a hop of this height over this long.
@export var leap_s: float = 0.25
@export var leap_px: float = 5.0

@export_group("In hiding")
## How long a hidden head stays under when it dips, and between which times it does.
@export var dip_s: float = 0.2
@export var dip_every_s: Vector2 = Vector2(3.0, 6.0)
## A body going back under slides this fast; a spent one waits at this rate, this pale.
@export var sink_step_s: float = 0.05
@export var spent_rate: float = 0.5
@export var spent_alpha: float = 0.6
## la-ultima-mirada: what leaves for the deep goes down in this many steps, each this long.
@export var deep_steps: int = 6
@export var deep_step_s: float = 0.2

@export_group("Birds")
@export var crouch_s: float = 0.08
@export var take_off_s: float = 0.35
@export var land_s: float = 0.3
## The dive, from its first tick: wings folded a little higher, down, the splash, up out of it.
@export var dive_fold_s: float = 0.1
@export var dive_down_s: float = 0.3
@export var dive_splash_s: float = 0.42
@export var dive_up_s: float = 0.6
@export var dive_fold_px: float = 2.0
@export var dive_out_px: float = 8.0
## A bird that holds one place flies round it: after this long, an oval this wide and high in this time.
@export var hover_after_s: float = 0.3
@export var hover_px: Vector2 = Vector2(5.0, 2.5)
@export var hover_s: float = 4.0
## How long it holds its wings out, and how long it flaps between.
@export var glide_hold_s: Vector2 = Vector2(0.5, 1.2)
@export var flap_s: Vector2 = Vector2(0.6, 1.4)
## From this high its shadow is one size smaller.
@export var high_px: float = 7.0
## A dive's warning: how much lower the bird comes, in thirds, while it watches.
@export var stoop_px: float = 6.0

@export_group("Death")
@export var fall_flash_s: float = 0.05
@export var fall_s: float = 0.15
@export var fall_slide_px: float = 5.0
@export var fall_hop_px: float = 4.0
@export var lie_s: float = 0.35
## Lying time when something of value flies out of it, so the body never hides it.
@export var lie_with_loot_s: float = 0.25
@export var lie_in_water_s: float = 0.55
@export var fade_step_s: float = 0.08
@export var sink_px_s: float = 10.0
@export var big_sink_px_s: float = 22.0
@export var big_death_s: float = 1.5
@export var max_fallen: int = 8

static var _standard: CreatureMotionTuning = null


static func standard() -> CreatureMotionTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as CreatureMotionTuning
	return _standard
