class_name SmallLifeTuning
extends Resource
## la-tierra-viva: the small things that live on an island (SmallLife) and what they are drawn from,
## res://resources/small_life_tuning.tres. Drawing only; retuning it edits only that file.

const STANDARD_PATH: String = "res://resources/small_life_tuning.tres"

static var _standard: SmallLifeTuning = null

@export_group("Fish in the shallows")
## One shoal at most in each block of this many tiles, in this share of the blocks.
@export var shoal_block_tiles: int = 9
@export_range(0.0, 1.0) var shoal_share: float = 0.75
## Fish in a shoal, least and most.
@export var shoal_fish: Vector2i = Vector2i(4, 7)
@export var fish_colour: Color = Color("#222034")
@export var fish_alpha: float = 0.5
@export var fish_px_s: float = 7.0
## A player this near (px) scatters them: how fast they dart, for how long, how fast they gather again.
@export var fish_scare_px: float = 40.0
@export var dart_px_s: float = 120.0
@export var dart_s: float = 0.4
@export var gather_px_s: float = 34.0
## Seconds between two rings one of them leaves on the top of the water, least and most.
@export var rise_s: Vector2 = Vector2(9.0, 20.0)
## foot_ring.png: the ring of what stands in the water, or comes up to it.
@export var ring_art: Texture2D = null

@export_group("Butterflies and dragonflies")
@export var flutter_block_tiles: int = 7
@export_range(0.0, 1.0) var flutter_share: float = 0.75
## butterfly.png (a row a colour) and dragonfly.png.
@export var butterfly_art: Texture2D = null
@export var dragonfly_art: Texture2D = null
@export var butterfly_px_s: float = 20.0
@export var dragonfly_px_s: float = 85.0
## Seconds a butterfly sits, and a dragonfly hangs in the air, least and most.
@export var butterfly_rest_s: Vector2 = Vector2(2.0, 6.0)
@export var dragonfly_rest_s: Vector2 = Vector2(0.8, 3.0)
## A player this near (px) makes one leave its flower.
@export var flutter_scare_px: float = 26.0
@export var butterfly_phases: Array[DataEnums.DayPhase] = [DataEnums.DayPhase.DAWN, DataEnums.DayPhase.DAY]
@export var dragonfly_phases: Array[DataEnums.DayPhase] = [DataEnums.DayPhase.DAY, DataEnums.DayPhase.DUSK]

@export_group("Birds passing over")
## passing_bird.png.
@export var bird_art: Texture2D = null
## Seconds between two flocks, least and most, and birds in one.
@export var flock_every_s: Vector2 = Vector2(40.0, 90.0)
@export var flock_birds: Vector2i = Vector2i(4, 8)
@export var flock_px_s: float = 66.0
## How far below them (px) their shadows run over the ground.
@export var flock_height_px: float = 56.0

@export_group("Cocuyos")
@export var cocuyo_block_tiles: int = 3
@export_range(0.0, 1.0) var cocuyo_share: float = 0.6
@export var cocuyo_light: Color = Color("#99e550")
@export var cocuyo_dim: Color = Color("#6abe30")
## Seconds one shows its light and seconds it is dark, least and most.
@export var cocuyo_lit_s: Vector2 = Vector2(0.9, 1.8)
@export var cocuyo_dark_s: Vector2 = Vector2(1.0, 3.5)
@export var cocuyo_px_s: float = 7.0
## It goes dark with a player this near (px), and none is out this near a lit fire.
@export var cocuyo_shy_px: float = 22.0
@export var cocuyo_fire_px: float = 80.0

@export_group("Cloud shadows")
## cloud_shadow.png: its clouds side by side.
@export var cloud_art: Texture2D = null
@export var cloud_kinds: int = 3
@export var cloud_alpha: float = 0.16
## The same with "Reducir destellos".
@export var cloud_alpha_still: float = 0.1
@export var cloud_px_s: float = 12.0
## One cloud at most in each block of the sky this large (px); its width divides the way the clouds go in a
## day, so the day's turn moves none of them.
@export var cloud_block_px: Vector2 = Vector2(320.0, 180.0)
## The share of the blocks with a cloud in the trade wind, and on a still morning or afternoon.
@export_range(0.0, 1.0) var cloud_share_wind: float = 0.6
@export_range(0.0, 1.0) var cloud_share_calm: float = 0.35

@export_group("Water marks")
## Seconds between two rings of what stands in the water, and seconds a step of one.
@export var ring_every_s: float = 1.8
@export var ring_step_s: float = 0.3
## The ring's tint over the mangrove's black water.
@export var black_ring_tint: Color = Color("#847e87")
## mud_bubble.png; one cell in so many blocks of the black water lets bubbles out.
@export var bubble_art: Texture2D = null
@export var bubble_block_tiles: int = 3
@export_range(0.0, 1.0) var bubble_share: float = 0.7
@export var bubble_every_s: Vector2 = Vector2(4.0, 9.0)
## The light on still water: seconds between two of a pool, seconds one lasts, how far it slides (px), its
## colour.
@export var glint_every_s: Vector2 = Vector2(5.0, 9.0)
@export var glint_s: float = 0.6
@export var glint_px: float = 6.0
@export var glint_colour: Color = Color("#cbdbfc")


static func standard() -> SmallLifeTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as SmallLifeTuning
	return _standard
