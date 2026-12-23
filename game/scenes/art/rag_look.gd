class_name RagLook
extends Sprite2D
## la-tierra-viva: a rag tied to a pole or a masthead, in the wind that bends the trees (LandWind): it hangs in
## still air, stirs as a puff goes by, and flies from the side the wind comes from, fast in a storm. Its origin
## is the pole's middle at the knot. It is see-through where the thing it hangs on is. Drawing only: it reads
## the sky and never writes it, and every peer sees the same rag.

const NODE: StringName = &"Rag"
## Where the pole's middle and the knot's first row are in a picture (tools/art/tierra_adentro.py, RAG_POLE).
const KNOT := Vector2(15.0, 2.0)
## The sheet (`trapo.png`, which the pole's scene names): hanging, stirred, flying, each with its first picture, how many it has, and how many a second.
const HANGS: int = 0
const STIRS := Vector2i(1, 2)
const FLIES := Vector2i(3, 4)
const STIRS_FPS: float = 3.0
const FLIES_FPS: float = 8.0
const STORM_FPS: float = 12.0
## The wind each needs, in the trade wind's measure (PalmWind.blow).
const STIR_WIND: float = 0.12
const FLY_WIND: float = 0.5
const STORM_WIND: float = 1.2

## Defaults to the game's one sky.
var sky: WorldSky = null


## Ties one of `sheet` to `pole` at `knot`, in the pole's own px, and returns it.
static func tie(pole: Node2D, knot: Vector2, sheet: Texture2D) -> RagLook:
	var rag := RagLook.new()
	rag.texture = sheet
	rag.name = NODE
	rag.position = knot
	pole.add_child(rag)
	return rag


func _init() -> void:
	hframes = FLIES.x + FLIES.y
	centered = false
	offset = -KNOT
	use_parent_material = true


func _ready() -> void:
	if sky == null:
		sky = WeatherManager.sky
	step()


func _process(_delta: float) -> void:
	step()


## The picture for the wind here now.
func step() -> void:
	if sky == null or sky.weather == null:
		return
	var time_s: float = sky.clock.time_of_day_s
	var wind: float = LandWind.at(sky.weather, global_position.x, time_s, ArtTuning.standard(), HurtCues.reduce_flashes)
	frame = picture(wind, time_s)
	# The pole's three pixels are the picture's middle, so the mirror turns the rag round the pole.
	if absf(wind) >= STIR_WIND:
		flip_h = wind < 0.0


## Which picture a wind this strong shows at `time_s` of the day clock.
static func picture(wind: float, time_s: float) -> int:
	var strong: float = absf(wind)
	if strong < STIR_WIND:
		return HANGS
	if strong < FLY_WIND:
		return STIRS.x + posmod(floori(time_s * STIRS_FPS), STIRS.y)
	return FLIES.x + posmod(floori(time_s * (STORM_FPS if strong >= STORM_WIND else FLIES_FPS)), FLIES.y)
