class_name CreatureArtEntry
extends Resource
## How one creature is drawn (art-pass "Creature frames from data"; design.md D16, D19, K1, K4):
## art data, not content, held by CreatureArt under the creature's id. Frames are centred on the
## creature's x; every length is in pixels and every state name in lower case.

## The frame's bottom edge (the feet) this far below the creature's position.
@export var foot_px: float = 5.0
@export var has_shadow: bool = true
@export var shadow_size: DropShadow.Size = DropShadow.Size.SMALL
## The shadow's centre this far below the creature's position, on the ground in every state.
@export var shadow_y_px: float = 4.0
## States drawn in the air: the frames lifted by `air_lift_px`, the shadow left on the ground, and
## `move` frames whatever the motion (SPD CrystalWispSprite).
@export var airborne_states: PackedStringArray = []
@export var air_lift_px: float = 8.0
## The perched state: the feet stand `perch_lift_px` above the creature's position, or, when a palm's
## trunk base is that position, on that palm's own nest point (las-matas-de-verdad), with no shadow;
## the look sorts 1 px south of the position (design.md K4).
@export var perch_state: StringName = &""
@export var perch_lift_px: float = 0.0
## Drawn at the water line (waterline.gdshader): the frame's rows from `water_line_px` (counted
## from its top) are the ripple and the fading body under the surface; no shadow.
@export var water_line: bool = false
@export var water_line_px: float = 0.0
## los-bichos-de-nuevo: how much of the body shows through the water below the line, 0 (cut off) to 1: a
## shark is seen whole, a dark shape in the water under its fin.
@export_range(0.0, 1.0) var under_water: float = 0.0
## la-ultima-mirada: in these, which are its last, it goes for the deep: lower in the water and fainter, a step at a
## time, until it is not seen.
@export var deep_states: PackedStringArray = []
## So long into them it starts, and so many pixels lower at each step: enough to have all of it under by the last.
@export var deep_after_s: float = 0.0
@export var deep_px: float = 2.0
## A creature that is a tree (the manchineel, las-matas-de-verdad): see-through round whoever stands
## behind it, as the growth's trees are (SeeThrough).
@export var see_through: bool = false
## One-shots, keyed by the state entered: the animation plays once as a peer sees the state
## change to that one, then the picked animation again (`retreat` -> `strike`). Two states in a row with the
## same one play it once.
@export var one_shots: Dictionary[StringName, StringName] = {}

## los-bichos-vivos (art-pass "Animals move like animals"): how it moves. A creature with none of this
## set is drawn as it always was.
## SHAPE: the old raised claws or fin over it. BODY: its own body gives the warning.
enum Tell {SHAPE, BODY}
## How a killed one ends: it falls and fades on the ground, sinks, floats belly up, goes down slowly as a
## boss does, or only its puff shows (a nest, a cloud).
enum Death {PUFF, FALL, SINK, FLOAT, BIG}

@export_group("Gait")
## Ground covered by each picture of its walk; 0 plays it by the clock.
@export var stride_px: float = 0.0
## The animations (without their facing) that are a walk.
@export var gait: PackedStringArray = ["move"]
## How long it holds the first picture of its idle between two looks round; 0 loops it evenly.
@export var idle_rest_s: Vector2 = Vector2.ZERO

@export_group("Warning and bite")
@export var tell: Tell = Tell.SHAPE
## How far the body draws back, and how much lower it goes (below 0: how much of it stands out of the
## water).
@export var tell_back_px: float = 2.0
@export var tell_low_px: float = 2.0
## One whose windup is the leap itself flies this high at the middle of it.
@export var arc_px: float = 0.0
## The top of the drawn body over its feet: where a mark stands.
@export var head_px: float = 12.0
## A small mark over the head from this far into the windup, for a body that cannot say it all: 0 from
## the start, 1 never.
@export var mark_from: float = 0.7
## The farthest a bite throws the drawing (0: it never does), how far its mouth is from its middle, and
## the states that are a bite as it enters them (a dart through somebody): with any, it bites there and not
## as its warning ends.
@export var bite_px: float = 0.0
@export var mouth_px: float = 7.0
@export var bite_states: PackedStringArray = []
## Too big for a blow to push more than a pixel.
@export var heavy: bool = false

@export_group("Beats")
## Entering one of these from any other is a fright: a hop on the spot, then after its body.
@export var startle_states: PackedStringArray = []
## Entering one of these is a leap.
@export var leap_states: PackedStringArray = []
## In these it leans this far to the nearest player.
@export var lean_states: PackedStringArray = []
@export var lean_px: float = 0.0
## In these its head goes this far under now and then.
@export var dip_states: PackedStringArray = []
@export var dip_px: float = 0.0
## A one-shot that ends while its state goes on (`sink` -> `hidden`): what is shown from then on, slower
## and paler, after its body has slid this far down.
@export var after: Dictionary[StringName, StringName] = {}
@export var sink_px: float = 0.0

@export_group("Air")
## The picture of its flight with the wings held out, or -1.
@export var glide_frame: int = -1
## The state that is its dive.
@export var dive_state: StringName = &""

@export_group("What it carries off")
## bicho-que-se-ve-venir: where the foot of what it stole stands (CarriedLook), from the middle of its picture's
## lower edge, as it looks right; mirrored as it looks left, in the middle as it looks up or down. ZERO: it is not
## seen on it (a bird that swallows it, a fish under the water). In the air it may hang somewhere else.
@export var carry_px: Vector2 = Vector2.ZERO
@export var carry_fly_px: Vector2 = Vector2.ZERO
## It is held before the body, and not on its back behind its eyes and claws.
@export var carry_front: bool = false

@export_group("Death")
@export var death: Death = Death.FALL


## The shadow's size: a flying creature's own is the one it casts from high up, and one size larger under
## it as it stands or comes down.
func shadow_under(high: bool) -> DropShadow.Size:
	if high or airborne_states.is_empty() or shadow_size == DropShadow.Size.LARGE or shadow_size > DropShadow.Size.SMALL:
		return shadow_size
	return (shadow_size - 1) as DropShadow.Size
