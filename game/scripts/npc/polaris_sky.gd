class_name PolarisSky
extends RefCounted
## la-leccion (npcs-dialogue "The night sky panel"): the northern sky one opening of Caridad's lesson
## shows, pure (no nodes, nothing sent). The named stars of `leccion_tuning.tres` sit at their true
## places and the run's faint field among them, around the pole at the spot of the panel this
## opening picks; the sea below the horizon hides every star under it. A flat projection: a star `d`
## degrees from the pole at hour angle H sits `d * deg_px` pixels from the pole, at 90° + 15° an hour
## of H counter-clockwise from the right (facing north, the sky turns that way round Polaris). The
## turn (degrees) is the sky's local sidereal angle: the run's season plus the clock (`turn_at`).
## The panel draws it; the host checks a pick against the ids it holds (`has_star`).

## One star of the sky.
class Star:
	extends RefCounted
	var id: StringName
	## Right ascension in hours.
	var ra_h: float
	## Degrees from the pole.
	var pole_deg: float
	## Apparent magnitude: the lower, the brighter.
	var mag: float
	## One of the run's faint field, not of the catalogue.
	var faint: bool

	func _init(star_id: StringName, ra: float, distance: float, magnitude: float, of_field: bool) -> void:
		id = star_id
		ra_h = ra
		pole_deg = distance
		mag = magnitude
		faint = of_field


## Degrees the sky turns an hour of right ascension (astronomy, not tuning).
const DEG_PER_RA_HOUR: float = 15.0
const RA_HOURS: float = 24.0
## A star this close to the panel's edge is out of view (px).
const EDGE_PX: float = 2.0
## The arrows look for a star within this angle of their direction (degrees).
const CONE_DEG: float = 60.0
## How many places a faint star tries before it is left out.
const FAINT_TRIES: int = 24
## The R2 sequence's steps: neighbouring openings put the pole far apart on the panel.
const VIEW_STEP: Vector2 = Vector2(0.7548776662, 0.5698402910)
## Mixed into the run seed for the season's angle, so it is not the faint field's first draw.
const SEASON_SALT: int = 0x51CA

var tuning: LeccionTuning
## Every star of this sky, the named ones first, then the faint field in its order.
var stars: Array[Star] = []
## Where the pole sits on the panel's sky (px).
var pole: Vector2 = Vector2.ZERO
## The panel's sky (px).
var size: Vector2 = Vector2.ZERO
var _by_id: Dictionary[StringName, Star] = {}


## The sky of the run with `field_seed` (its faint field) for the opening `view` (where the pole
## sits on the panel).
static func make(with_tuning: LeccionTuning, field_seed: int, view: int) -> PolarisSky:
	var sky := PolarisSky.new()
	sky.tuning = with_tuning
	sky.size = with_tuning.sky_size
	sky.pole = view_pole(with_tuning, view)
	sky._add_named()
	sky._add_faint(field_seed)
	return sky


## Where the pole sits on the panel for the opening `view`: the sky's middle moved by up to the
## tuning's offset either way, by an R2 sequence so that two neighbouring openings never share a spot.
static func view_pole(with_tuning: LeccionTuning, view: int) -> Vector2:
	var x: float = fposmod(0.5 + VIEW_STEP.x * float(view), 1.0) * 2.0 - 1.0
	var y: float = fposmod(0.5 + VIEW_STEP.y * float(view), 1.0) * 2.0 - 1.0
	return (with_tuning.sky_size * 0.5 + Vector2(x, y) * with_tuning.view_offset_px).round()


## The sky's turn (degrees, 0 to 360) on `day` at `time_s` since dawn in the run with `run_seed`:
## the season's angle from the seed, plus the tuning's turn an in-game hour and a day.
static func turn_at(with_tuning: LeccionTuning, run_seed: int, day: int, time_s: float) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed ^ SEASON_SALT
	var season: float = rng.randf() * 360.0
	var hours: float = time_s / DayClock.HOUR_S
	return fposmod(season + hours * with_tuning.turn_deg_per_hour + float(day) * with_tuning.turn_deg_per_day, 360.0)


## The star `id`, or null.
func star(id: StringName) -> Star:
	return _by_id.get(id, null)


## Whether this sky holds a star `id` (a named one or one of its faint field).
func has_star(id: StringName) -> bool:
	return _by_id.has(id)


## Where `of_star` sits on the panel at `turn` (px). The pole star sits at the pole.
func place(of_star: Star, turn: float) -> Vector2:
	if of_star == null or of_star.pole_deg <= 0.0:
		return pole
	var angle: float = deg_to_rad(90.0 + turn - DEG_PER_RA_HOUR * of_star.ra_h)
	return pole + Vector2(cos(angle), -sin(angle)) * of_star.pole_deg * tuning.deg_px


## The horizon's height on the panel (px): the latitude below the pole.
func horizon_y() -> float:
	return pole.y + tuning.latitude_deg * tuning.deg_px


## Whether `of_star` shows at `turn`: above the sea and inside the panel.
func visible(of_star: Star, turn: float) -> bool:
	if of_star == null:
		return false
	var at: Vector2 = place(of_star, turn)
	return at.y < horizon_y() and Rect2(Vector2(EDGE_PX, EDGE_PX), size - Vector2(EDGE_PX, EDGE_PX) * 2.0).has_point(at)


## The stars that show at `turn`, in the sky's order.
func in_view(turn: float) -> Array[Star]:
	var shown: Array[Star] = []
	for each: Star in stars:
		if visible(each, turn):
			shown.append(each)
	return shown


## The brightest star in view at `turn` that is not the pole star (where the highlight starts), or "".
func brightest(turn: float) -> StringName:
	var best: Star = null
	for each: Star in in_view(turn):
		if each.id != tuning.pole_star and (best == null or each.mag < best.mag):
			best = each
	return best.id if best != null else &""


## The star nearest the star `from_id` within CONE_DEG of `direction` at `turn` (the arrows), or ""
## when none lies that way.
func nearest_toward(from_id: StringName, direction: Vector2, turn: float) -> StringName:
	var origin: Vector2 = place(star(from_id), turn) if has_star(from_id) else pole
	var best: StringName = &""
	var best_px: float = INF
	for each: Star in in_view(turn):
		if each.id == from_id:
			continue
		var offset: Vector2 = place(each, turn) - origin
		var distance: float = offset.length()
		if distance <= 0.0 or absf(rad_to_deg(direction.angle_to(offset))) > CONE_DEG:
			continue
		if distance < best_px:
			best_px = distance
			best = each.id
	return best


## The segments of the shapes her asks draw at `turn`, each [a, b] in px; a segment with an end
## under the sea or out of the panel is left out.
func shape_segments(turn: float) -> Array[PackedVector2Array]:
	var segments: Array[PackedVector2Array] = []
	for shape: String in tuning.shapes:
		var ends: PackedStringArray = shape.split(":")
		if ends.size() != 2:
			continue
		var a: Star = star(StringName(ends[0]))
		var b: Star = star(StringName(ends[1]))
		if visible(a, turn) and visible(b, turn):
			segments.append(PackedVector2Array([place(a, turn), place(b, turn)]))
	return segments


## The guide of her first ask at `turn`, [start, end] in px: from the pointer through the pointed
## star on toward the pole, or, when either pointer is under the sea, from Cassiopeia's middle star
## toward the pole; it stops the tuning's share of the way. Empty when neither shows.
func guide(turn: float) -> PackedVector2Array:
	var from_star: Star = star(tuning.pointer_from)
	var to_star: Star = star(tuning.pointer_to)
	if visible(from_star, turn) and visible(to_star, turn):
		var a: Vector2 = place(from_star, turn)
		var b: Vector2 = place(to_star, turn)
		return PackedVector2Array([a, b + (b - a).normalized() * b.distance_to(pole) * tuning.guide_reach])
	var middle: Star = star(tuning.cassiopeia_middle)
	if visible(middle, turn):
		var c: Vector2 = place(middle, turn)
		return PackedVector2Array([c, c + (pole - c) * tuning.guide_reach])
	return PackedVector2Array()


## Whether the guide runs from Cassiopeia at `turn` (the Dipper's pointer under the sea).
func guide_from_cassiopeia(turn: float) -> bool:
	return not (visible(star(tuning.pointer_from), turn) and visible(star(tuning.pointer_to), turn))


func _add_named() -> void:
	var ids: Array[StringName] = []
	ids.assign(tuning.stars.keys())
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	for id: StringName in ids:
		var row: Vector3 = tuning.stars[id]
		var distance: float = 0.0 if id == tuning.pole_star else maxf(row.y, 0.0)
		_add(Star.new(id, fposmod(row.x, RA_HOURS), distance, row.z, false))


# The run's faint field: each star tries places at random (more of them near the pole's distance
# limit, as on a disc) until one is clear of the pole and of every named star.
func _add_faint(field_seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = field_seed
	var named: Array[Star] = stars.duplicate()
	for index: int in maxi(tuning.faint_count, 0):
		for _try: int in FAINT_TRIES:
			var ra: float = rng.randf() * RA_HOURS
			var distance: float = tuning.faint_max_deg * sqrt(rng.randf())
			var magnitude: float = rng.randf_range(tuning.faint_mag.x, tuning.faint_mag.y)
			if distance >= tuning.faint_clear_pole_deg and _clear_of(named, ra, distance):
				_add(Star.new(LeccionTuning.faint_id(index), ra, distance, magnitude, true))
				break


# Whether a place at `ra` hours and `distance` degrees from the pole is clear of every star of
# `others` by the tuning's clearance (measured on the flat projection, in degrees).
func _clear_of(others: Array[Star], ra: float, distance: float) -> bool:
	var here: Vector2 = _flat(ra, distance)
	for other: Star in others:
		if here.distance_to(_flat(other.ra_h, other.pole_deg)) < tuning.faint_clear_star_deg:
			return false
	return true


static func _flat(ra: float, distance: float) -> Vector2:
	var angle: float = deg_to_rad(DEG_PER_RA_HOUR * ra)
	return Vector2(cos(angle), sin(angle)) * distance


func _add(each: Star) -> void:
	stars.append(each)
	_by_id[each.id] = each
