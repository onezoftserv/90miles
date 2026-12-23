class_name FalseShoreView
extends Node2D
## fe-en-la-orilla (crossing "False lights"): the lights on the horizon of the last crossing, drawn
## for this peer's own player. The true shore: a low dark line with steady warm lights, dead ahead
## on the line the vessel sails; every rider sees it. The false one: brighter lights off to one
## side that flicker, drawn only while this peer's player sees them (FalseShore.believes), so a
## teammate without the effect sees the true ones alone. A small course mark sits under the lights
## this player trusts: under the false ones for a believer, under the true ones for anyone else.
## The crossing's own line says when the vessel has followed the false ones for a while.
## las-luces-se-ven: all of it stands in the band of the screen that the HUD leaves free at sea, under the
## objective row and over the crossing's strip (it stood at the top edge, under the day and mile panel).
## It reads its parent crossing every frame and changes nothing. Drawing only.

const NODE_NAME: StringName = &"FalseShoreView"
## Over the sea and the hazards, under the deck.
const Z: int = -28
## From the sea's top edge (4 px under the screen's) to the lights.
const HORIZON_INSET_PX: float = 50.0
## How near the sea's sides a shore's middle comes: clear of the raft's window on the left.
const HORIZON_SIDE_PX: float = 36.0
## What is drawn round a shore's middle reaches this far up, down, and past its outermost lights.
const REACH_UP_PX: float = 4.0
const REACH_DOWN_PX: float = 11.0
const REACH_SIDE_PX: float = 9.0
const SHORE: Color = Color("#222034")
const TRUE_LIGHT: Color = Color("#eec39a")
const TRUE_HEART: Color = Color("#ffedde")
const FALSE_LIGHT: Color = Color("#fbf236")
const FALSE_HEART: Color = Color("#ffffff")
const MARK: Color = Color("#ffedde")
## The true shore's land behind its lights, rows from the top: how far each reaches past the outermost lights.
const LAND_ROWS: Array[float] = [-6.0, 1.0, 5.0, 8.0]
## The course mark's rows from its tip, each this wide, and how far under the lights the tip is.
const MARK_ROWS: Array[float] = [1.0, 3.0, 5.0]
const MARK_DROP_PX: float = 7.0
## A light on the water: this many rows under its lamp, each fainter than the last.
const GLEAM_ROWS: int = 2
const GLEAM_ALPHA: float = 0.4

## The peer whose view this is; the session's own by default (tests set it).
var local_peer: int = 0
## Seconds this view has run: the false lights' flicker reads it, so peers need not agree on it.
var clock_s: float = 0.0

# The lamps and the mark, in their own colours: the night tints the land and not a light.
var _lamps: Node2D = Node2D.new()


static func create() -> FalseShoreView:
	var view := FalseShoreView.new()
	view.name = NODE_NAME
	view.z_as_relative = false
	view.z_index = Z
	return view


func _init() -> void:
	add_to_group(&"art_view")
	var bright := CanvasItemMaterial.new()
	bright.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_lamps.name = &"Lamps"
	_lamps.material = bright
	_lamps.draw.connect(_draw_lamps)
	add_child(_lamps)


func _process(delta: float) -> void:
	clock_s += delta
	queue_redraw()
	_lamps.queue_redraw()


## Whether this peer's player sees the true lights now, and the false ones.
func shows_true() -> bool:
	var crossing := get_parent() as Crossing
	return crossing != null and crossing.fe.true_shown(crossing) and crossing.peers().has(_viewer())


func shows_false() -> bool:
	var crossing := get_parent() as Crossing
	if crossing == null or not shows_true() or not crossing.fe.false_shown(crossing):
		return false
	return crossing.fe.believes(_viewer_meters(crossing))


## Where the course mark leans for this peer's player: FalseShore.WEST or EAST toward the false
## lights, 0 straight on.
func lean() -> int:
	var crossing := get_parent() as Crossing
	if crossing == null or not shows_true():
		return 0
	return crossing.fe.lean(crossing, _viewer_meters(crossing))


## The middle of the true shore's lights and of the false ones, in session coordinates: on the
## sea's north edge, over their lane beside the vessel's lateral position, kept inside the sea.
func true_center(crossing: Crossing) -> Vector2:
	return _on_horizon(crossing, 0.0)


func false_center(crossing: Crossing) -> Vector2:
	return _on_horizon(crossing, crossing.fe.false_lane(crossing))


## All that a shore round `center` draws, its mark included, in the same coordinates.
func shore_rect(center: Vector2) -> Rect2:
	var half: float = _half_span() + REACH_SIDE_PX
	return Rect2(center - Vector2(half, REACH_UP_PX), Vector2(half * 2.0, REACH_UP_PX + REACH_DOWN_PX))


## Which of the false lights are lit at this view's clock: `lights` flags, changing `flicker_hz`
## times a second. The true lights are always all lit. la-candela-viva: with "Reducir destellos" they do not
## blink: once a second one of them goes out and the one before comes back, so they are still told apart.
func false_lit(tuning: FeTuning) -> Array[bool]:
	var flags: Array[bool] = []
	if HurtCues.reduce_flashes:
		for nth: int in maxi(tuning.lights, 0):
			flags.append(nth != posmod(floori(clock_s) * 2, maxi(tuning.lights, 1)))
		return flags
	var tick: int = int(floorf(clock_s * tuning.flicker_hz))
	for nth: int in maxi(tuning.lights, 0):
		var roll: float = float(hash(Vector2i(tick, nth)) & 0xffff) / 65536.0
		flags.append(roll < tuning.flicker_lit_share)
	return flags


## mar-de-luna: the lights this peer's player sees, glinting through the night's dark (drawing only),
## in world px as (x, y, radius): the true shore's while shown, the false ones' while believed, each
## its span's half plus `extra_px`.
func glints(extra_px: float) -> Array[Vector3]:
	var found: Array[Vector3] = []
	var crossing := get_parent() as Crossing
	if crossing == null or not shows_true():
		return found
	var to_world: Transform2D = (crossing.get_parent() as Node2D).global_transform if crossing.get_parent() is Node2D else Transform2D.IDENTITY
	var tuning: FeTuning = crossing.fe.tuning
	var radius: float = float(maxi(tuning.lights - 1, 0)) * tuning.light_gap_px * 0.5 + extra_px
	var centers: Array[Vector2] = [true_center(crossing)]
	if shows_false():
		centers.append(false_center(crossing))
	for center: Vector2 in centers:
		var at: Vector2 = to_world * center
		found.append(Vector3(at.x, at.y, radius))
	return found


func _draw() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or not shows_true():
		return
	var half: float = _half_span()
	var here: Vector2 = (true_center(crossing) - global_position).round()
	for row: int in LAND_ROWS.size():
		var reach: float = half + LAND_ROWS[row]
		draw_rect(Rect2(here.x - reach, here.y - 1.0 + float(row), reach * 2.0 + 1.0, 1.0), SHORE)


func _draw_lamps() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or not shows_true():
		return
	var here: Vector2 = (true_center(crossing) - global_position).round()
	for nth: int in maxi(crossing.fe.tuning.lights, 0):
		_draw_lamp(_light_at(here, nth), TRUE_LIGHT, TRUE_HEART, float(LAND_ROWS.size()) - 1.0)
	var trusted: Vector2 = here
	if shows_false():
		trusted = (false_center(crossing) - global_position).round()
		var lit: Array[bool] = false_lit(crossing.fe.tuning)
		for nth: int in lit.size():
			if lit[nth]:
				_draw_lamp(_light_at(trusted, nth), FALSE_LIGHT, FALSE_HEART, 2.0)
	# The course mark: a small caret under the lights this player trusts, on a dark one so it shows on foam.
	for row: int in MARK_ROWS.size():
		var wide: float = MARK_ROWS[row]
		var at := Vector2(trusted.x - floorf(wide / 2.0), trusted.y + MARK_DROP_PX + float(row))
		_lamps.draw_rect(Rect2(at - Vector2(1.0, 0.0), Vector2(wide + 2.0, 1.0)), SHORE)
		_lamps.draw_rect(Rect2(at, Vector2(wide, 1.0)), MARK)


# One lamp, 2 px each way, its heart brighter, and its gleam on the water `drop` px under it.
func _draw_lamp(at: Vector2, color: Color, heart: Color, drop: float) -> void:
	_lamps.draw_rect(Rect2(at.x, at.y - 1.0, 2.0, 2.0), color)
	_lamps.draw_rect(Rect2(at.x, at.y - 1.0, 1.0, 1.0), heart)
	for row: int in GLEAM_ROWS:
		_lamps.draw_rect(Rect2(at.x, at.y + drop + float(row), 2.0, 1.0), Color(color, GLEAM_ALPHA / float(row + 1)))


# Half the way between a shore's outermost lights.
func _half_span() -> float:
	var crossing := get_parent() as Crossing
	var tuning: FeTuning = crossing.fe.tuning if crossing != null else FeTuning.standard()
	return float(maxi(tuning.lights - 1, 0)) * tuning.light_gap_px * 0.5


func _light_at(center: Vector2, nth: int) -> Vector2:
	return Vector2(center.x - _half_span() + float(nth) * FeTuning.standard().light_gap_px, center.y)


func _on_horizon(crossing: Crossing, lane: float) -> Vector2:
	var sea: Rect2 = crossing.sea_rect()
	var x: float = crossing.deck_center().x + (lane - crossing.steer.position) * Crossing.TILE_PX + CrossingRide.slip_px(crossing)
	return Vector2(clampf(x, sea.position.x + HORIZON_SIDE_PX, sea.end.x - HORIZON_SIDE_PX), sea.position.y + HORIZON_INSET_PX)


func _viewer() -> int:
	if local_peer != 0:
		return local_peer
	var crossing := get_parent() as Crossing
	var session: CoopSession = crossing.session() if crossing != null else null
	return session.multiplayer.get_unique_id() if is_instance_valid(session) else 1


func _viewer_meters(crossing: Crossing) -> SurvivalMeters:
	var body: PlayerBody = crossing.body_of(_viewer())
	return body.meters if is_instance_valid(body) else null
