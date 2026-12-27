class_name FaroBeamView
extends Node2D
## la-farera (crossing "Caridad's beam on the final crossing"): the lighthouse's beam on a Strait
## Caridad's lamp lights, drawn for this peer. Its lamp stands beyond the sea's south edge, on the line
## the vessel sails (where the true shore's lights are ahead, fe-en-la-orilla), and a pale wedge from
## it swings back and forth about the north on this view's own clock, so peers need not agree on it.
## By day the pale wedge is all that shows; through a night crossing it glints like the cutter's
## searchlight (`glints`, read by NightDarkness.sea_glints). It reads its parent crossing every frame
## and changes nothing. Drawing only.

const NODE_NAME: StringName = &"FaroBeamView"
## Over the sea, under the hazards, the far lights and the deck.
const Z: int = -29
## The wedge and its core: the lamp's warm white, master palette colours.
const BEAM: Color = Color("#ffedde")
const CORE: Color = Color("#fbf236")
## The core's share of the wedge's opacity.
const CORE_ALPHA_SHARE: float = 0.6
## Lamps a glint never shrinks below, in tiles.
const MIN_GLINT_TILES: float = 0.75

var tuning: EstrechoTuning = EstrechoTuning.standard()
## Seconds this view has run: the swing reads it.
var clock_s: float = 0.0


static func create(with_tuning: EstrechoTuning = null) -> FaroBeamView:
	var view := FaroBeamView.new()
	view.name = NODE_NAME
	view.z_as_relative = false
	view.z_index = Z
	if with_tuning != null:
		view.tuning = with_tuning
	return view


func _init() -> void:
	add_to_group(&"art_view")


func _process(delta: float) -> void:
	clock_s += delta
	queue_redraw()


## The beam's angle from north now, in radians, east positive: a sine swing of `beam_sweep_deg`
## either side, one sweep there and back every `beam_period_s`.
func angle() -> float:
	var period: float = maxf(tuning.beam_period_s, 0.1)
	return deg_to_rad(tuning.beam_sweep_deg) * sin(TAU * clock_s / period)


## The lamp, in session coordinates: `beam_lamp_below_px` below the sea's south edge, on the line the
## vessel sails (lane 0 against the vessel's own lateral place), kept over the sea.
func lamp_point(crossing: Crossing) -> Vector2:
	var sea: Rect2 = crossing.sea_rect()
	var x: float = crossing.deck_center().x - crossing.steer.position * Crossing.TILE_PX + CrossingRide.slip_px(crossing)
	return Vector2(clampf(x, sea.position.x, sea.end.x), sea.end.y + maxf(tuning.beam_lamp_below_px, 0.0))


## The wedge now, in session coordinates: the lamp, then its two edges where they reach the sea's
## north edge (east edge first).
func wedge(crossing: Crossing) -> PackedVector2Array:
	var lamp: Vector2 = lamp_point(crossing)
	var reach: float = lamp.y - crossing.sea_rect().position.y
	var middle: float = angle()
	var half: float = deg_to_rad(maxf(tuning.beam_half_width_deg, 0.0))
	return PackedVector2Array([
		lamp,
		lamp + Vector2(tan(middle + half), -1.0) * reach,
		lamp + Vector2(tan(middle - half), -1.0) * reach,
	])


## Where the beam's middle crosses the sea at height `y` (session coordinates).
func ray_x(crossing: Crossing, y: float) -> float:
	var lamp: Vector2 = lamp_point(crossing)
	return lamp.x + tan(angle()) * (lamp.y - y)


## What the beam lights through the night's dark (drawing only), in world px as (x, y, radius): a
## glint every `step_tiles` up its middle, from the sea's south edge to its north one, as wide as the
## wedge there (never under MIN_GLINT_TILES). Only the points over the sea.
func glints(step_tiles: float) -> Array[Vector3]:
	var found: Array[Vector3] = []
	var crossing := get_parent() as Crossing
	if crossing == null:
		return found
	var to_world: Transform2D = (crossing.get_parent() as Node2D).global_transform if crossing.get_parent() is Node2D else Transform2D.IDENTITY
	var sea: Rect2 = _wide_sea(crossing)
	var lamp: Vector2 = lamp_point(crossing)
	var half: float = deg_to_rad(maxf(tuning.beam_half_width_deg, 0.0))
	var step_px: float = maxf(step_tiles, 0.5) * Crossing.TILE_PX
	var y: float = sea.end.y
	while y >= sea.position.y:
		var x: float = ray_x(crossing, y)
		if x >= sea.position.x and x <= sea.end.x:
			var width: float = maxf(tan(half) * (lamp.y - y), MIN_GLINT_TILES * Crossing.TILE_PX)
			var at: Vector2 = to_world * Vector2(x, y)
			found.append(Vector3(at.x, at.y, width))
		y -= step_px
	return found


func _draw() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null:
		return
	var alpha: float = clampf(tuning.beam_alpha, 0.0, 1.0)
	if alpha <= 0.0:
		return
	var local := PackedVector2Array()
	for point: Vector2 in wedge(crossing):
		local.append(point - global_position)
	# The sea's frame clips the wedge: it starts at the south edge and ends at the north one. por-donde-viene-la-ola:
	# to the sides it goes on to the picture's.
	var clipped: Array[PackedVector2Array] = Geometry2D.intersect_polygons(local, _sea_polygon(crossing))
	for part: PackedVector2Array in clipped:
		draw_colored_polygon(part, Color(BEAM, alpha))
	var sea: Rect2 = crossing.sea_rect()
	var from := Vector2(ray_x(crossing, sea.end.y), sea.end.y) - global_position
	var to := Vector2(ray_x(crossing, sea.position.y), sea.position.y) - global_position
	for core: PackedVector2Array in Geometry2D.clip_polyline_with_polygon(PackedVector2Array([from, to]), _sea_polygon(crossing)):
		if core.size() >= 2:
			draw_line(core[0], core[core.size() - 1], Color(CORE, alpha * CORE_ALPHA_SHARE), 1.0)


# The sea's rectangle in this node's coordinates, as wide as the picture.
func _sea_polygon(crossing: Crossing) -> PackedVector2Array:
	var sea: Rect2 = _wide_sea(crossing)
	var at: Vector2 = sea.position - global_position
	return PackedVector2Array([at, at + Vector2(sea.size.x, 0.0), at + sea.size, at + Vector2(0.0, sea.size.y)])


# The sea from its south edge to its north one, as wide as the picture shows it.
static func _wide_sea(crossing: Crossing) -> Rect2:
	var sea: Rect2 = crossing.sea_rect()
	var picture: Rect2 = CrossingArt.picture(crossing)
	return Rect2(picture.position.x, sea.position.y, picture.size.x, sea.size.y)
