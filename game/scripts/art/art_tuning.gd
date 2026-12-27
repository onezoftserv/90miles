class_name ArtTuning
extends Resource
## Every readable-art number and the palette files, only in res://resources/art_tuning.tres (the
## script has no defaults, like CrossingTuning). design.md D21 and C1 D7: the checks read the
## thresholds, budgets and outline set from here, and the palette textures are referred to by this
## resource like every other tracked image.

const STANDARD_PATH: String = "res://resources/art_tuning.tres"

## Contrast ratio (WCAG) an actor needs against each ground it can be on.
@export var contrast_min: float
## Contrast ratio between any two look slots' mid tones.
@export var slot_contrast_min: float
## Hue difference, in degrees, between any two look slots' mid tones.
@export var slot_hue_min_deg: float
## Unique frames per actor or structure animation (per facing), per creature animation, and per
## character (a part sheet or a composed look), and the fastest frame rate.
@export var max_unique_frames: int
@export var max_creature_frames: int
@export var max_character_frames: int
@export var max_fps: float
## The palette's darkest colours, used for every outline (design.md D7, D8).
@export var outline_colors: PackedColorArray
## Mean colour of each land ground (sand, dune, brush) and each water ground (shallows, deep,
## brackish), measured from the made art in task 4.5 (design.md K47): sand and dune the mean of
## the full-tile picks every whole cell draws, weighted as `TerrainArtData.variant_weights` picks
## them (art-terrain-polish D4), brush its full tile, and each sea step the mean
## world_sea.gdshader draws (the lighter of two water samples, in that step's ramp).
@export var land_grounds: Dictionary[StringName, Color]
@export var water_grounds: Dictionary[StringName, Color]
## art-mood-pass D2: the fire's light. Its energy at full darkness (below 1), its colour (a palette
## warm tone), its number of hard rings and their values from the centre out, and one flicker factor
## per frame of the lit flame, so the light moves with the flame and nothing is random.
@export var fire_light_energy: float
@export var fire_light_color: Color
@export var fire_light_steps: int
@export var fire_ring_values: PackedFloat32Array
@export var fire_flicker: PackedFloat32Array
## art-mood-pass D3, D4: the seconds over which the sea's and the foam's paces ease to a new
## weather's, the seconds a squall's rain shows its light stage before the heavy one, and the most
## splashes shown at once.
@export var pace_ease_s: float
@export var rain_light_s: float
@export var rain_splashes: int
## art-mood-pass D6: the crests' lattice cell in tiles, the share of a cell's time slots that show a
## crest, and a slot's seconds (one rise, peak and fall).
@export var crest_cell_tiles: int
@export var crest_density: float
@export var crest_slot_s: float
## art-mood-pass D7: the wake's frame steps per scroll wrap (a multiple of the bow's 2 frames and the
## stern's 3, so the wrap never shows).
@export var wake_steps: int
## art-mood-pass D8: a flotsam icon is cut this many rows above its lowest opaque row, keeping at
## least `flotsam_min_rows` of it; it bobs 1 px every `flotsam_bob_s`.
@export var flotsam_cut_rows: int
@export var flotsam_min_rows: int
@export var flotsam_bob_s: float
## art-crossing-hazards D2-D5: the crossing hazards' collar and leak-jet frames per second of plan
## time, and the most a rock's or debris's collar may reach past its body a side, in px.
@export var hazard_fps: float
@export var hazard_collar_px: int
## palmas-al-viento D3-D5: in a weather that tells PALMS_LEAN a palm's crown leans downwind by
## `palm_lean_rad` (a skew about its trunk base), easing in over the weather's first
## `palm_lean_ease_s` and out over its last, and sways `palm_sway_rad` either side of the lean every
## `palm_sway_period_s` of the day clock (a whole number of sways per 720 s day, so the day's wrap
## never jerks a crown).
@export var palm_lean_rad: float
@export var palm_lean_ease_s: float
@export var palm_sway_rad: float
@export var palm_sway_period_s: float
## One pixel per colour: DawnBringer's 32 and the added colours (at most 64 in all).
@export var master_palette: Texture2D
## Row 0 the clothing key ramp, rows 1-4 the look slots azul, rojo, amarillo and verde; columns
## highlight, base (the mid tone), shade and line.
@export var player_ramps: Texture2D
## Rows 0 claro (the body sheets are drawn in it), 1 trigueño and 2 moreno; same columns.
@export var skin_ramps: Texture2D
## The sea's seamless 32×32 water texture, drawn in the deep ramp's four colours (design.md K38).
@export var sea_water: Texture2D
## Rows 0 deep (the water texture's own colours), 1 shallows and 2 brackish; columns dark to light.
@export var sea_ramps: Texture2D

static var _standard: ArtTuning = null


static func standard() -> ArtTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as ArtTuning
	return _standard
