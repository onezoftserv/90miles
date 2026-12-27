class_name AnimoTuning
extends Resource
## animo-tiers: the Ánimo tiers, the forced visions and what los aparecidos look like, as data
## (res://resources/animo_tuning.tres). The script has no numbers of its own.

const PATH: String = "res://resources/animo_tuning.tres"

@export_group("Tiers")
## From the resting tier (index 0) down to the lowest.
@export var tiers: Array[AnimoTier] = []
## How fast the screen's veil moves to a tier's levels, per second (client drawing).
@export var veil_rate: float
## Depth of the veil's dark edge, in HUD pixels, and its colour.
@export var veil_edge_px: float
@export var veil_color: Color

@export_group("Forced visions")
## Seconds of visions from sunstroke, and from an item whose effect names no time of its own.
@export var forced_vision_s: float
## Seconds within which doses of the same thing add up (the second swig of rum).
@export var dose_window_s: float
## The HUD's word while visions are forced at a tier that has none, Spanish first.
@export var vision_es: String = ""
@export var vision_en: String = ""

@export_group("Aparecidos")
## The schedule: time is cut in slots this long and each slot holds at most one phantom.
@export var slot_s: float
## Chance that a slot holds one.
@export_range(0.0, 1.0) var appear_chance: float
## Shares of the three kinds; they need not add up to 1.
@export var world_weight: float
@export var arrow_weight: float
@export var patrol_weight: float
## How long a figure or a shape in the water stays, and how long a false HUD mark flickers.
@export var world_s: Vector2
@export var flicker_s: Vector2
## Where a figure stands from the player, in pixels: on the ellipse with these half-axes (the edge of
## a 640×360 view).
@export var edge_half_px: Vector2
## The player this close to a figure (pixels) dispels it.
@export var dispel_px: float
## Seconds a figure takes to fade in or out.
@export var fade_s: float
## A false mark's blink: on, then off.
@export var blink_on_s: float
@export var blink_off_s: float
## lo-chiquito: the looks a figure is taken from (people of the crowd, never one with a name), and its
## three tones (line, body, light) on land and in the water.
@export var figure_looks: Array[StringName] = []
@export var figure_tones: PackedColorArray = PackedColorArray()
@export var water_tones: PackedColorArray = PackedColorArray()
## The mark teammates see over a player who is seeing things.
@export var tell_color: Color

static var _standard: AnimoTuning = null


static func load_default() -> AnimoTuning:
	if _standard == null:
		_standard = load(PATH) as AnimoTuning
	return _standard


## The tier `morale` puts a player in who was in `current`: down while morale is under the next
## tier's `enter_below`, up while it is at the current tier's `leave_at` or more. Between the two it
## stays where it was.
func next_tier(current: int, morale: float) -> int:
	if tiers.is_empty():
		return 0
	var tier: int = clampi(current, 0, tiers.size() - 1)
	while tier + 1 < tiers.size() and morale < tiers[tier + 1].enter_below:
		tier += 1
	while tier > 0 and morale >= tiers[tier].leave_at:
		tier -= 1
	return tier


## The tier at `index`, clamped; null with no tiers.
func tier(index: int) -> AnimoTier:
	if tiers.is_empty():
		return null
	return tiers[clampi(index, 0, tiers.size() - 1)]


func vision_word(locale: String = Habla.locale) -> String:
	return Habla.both(vision_es, vision_en, locale)
