class_name LanchaArt
extends Resource
## los-lancheros (art-pass "The smugglers' boat beached beside them"): the smugglers' go-fast boat,
## drawn side-on with its bow toward +x, run up on the sand with its two outboards tilted out of the
## surf. LanchaLook lays it beside the crew's figure, its bow toward them and its stern toward the
## nearer water. Art data only: nothing here changes the simulation.

const STANDARD_PATH: String = "res://assets/art/creatures/lancha_art.tres"
## The one loop: beached, the surf lapping at the stern.
const BEACHED: StringName = &"beached"

## The boat's frames, 96x48, bow toward +x, its keel on the frame's last rows.
@export var frames: SpriteFrames = null
## Pixels between the crew's feet and the boat's bow.
@export var gap_px: float = 6.0
## The frame's top, from the crew's feet: its keel lies a little nearer than their feet.
@export var top_px: float = -43.0
## barcos-de-verdad: its shadow on the sand: the half size, and the middle from the frame's top left
## (bow toward +x).
@export var shadow_half: Vector2 = Vector2(40.0, 5.0)
@export var shadow_px: Vector2 = Vector2(48.0, 46.0)
## la-gente-tambien: while it is on the water (LanchaTrip): the row of its water line, its near rail from the
## stern to the bow (what is under it hides the legs of who stands in it), and where they stand.
@export var water_row: int = 40
@export var rail: PackedVector2Array = PackedVector2Array()
@export var stand_px: Vector2 = Vector2(63.0, 30.0)
## The water is looked for this many tiles east and west of the crew.
@export var reach_tiles: int = 6

static var _standard: LanchaArt = null


## The shipped boat art.
static func standard() -> LanchaArt:
	if _standard == null:
		_standard = load(STANDARD_PATH) as LanchaArt
	return _standard


## The width of one frame in pixels (0 with no frames).
func frame_width() -> float:
	if frames == null or not frames.has_animation(BEACHED) or frames.get_frame_count(BEACHED) == 0:
		return 0.0
	return float(frames.get_frame_texture(BEACHED, 0).get_width())


## The frame's offset from the crew's feet when the boat lies to their `side` (+1 east, -1 west):
## its bow `gap_px` from them either way.
func offset_for(side: int) -> Vector2:
	var x: float = gap_px if side > 0 else -gap_px - frame_width()
	return Vector2(x, top_px)


## barcos-de-verdad: the middle of its shadow from the crew's feet, on their `side`.
func shadow_at(side: int) -> Vector2:
	var x: float = frame_width() - shadow_px.x if side > 0 else shadow_px.x
	return offset_for(side) + Vector2(x, shadow_px.y)


## la-gente-tambien: where who rides in it stands, from the crew's feet ashore, on their `side`.
func aboard_at(side: int) -> Vector2:
	var x: float = frame_width() - stand_px.x if side > 0 else stand_px.x
	return offset_for(side) + Vector2(x, stand_px.y)
