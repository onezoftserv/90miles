class_name Flutters
extends LifePart
## la-tierra-viva: the butterflies of an island's flowers and the dragonflies over its sweet water and its
## pools. A butterfly sits on a flower with its wings shut, opens them once, and goes to another, up and
## down in the air; one a player walks up to leaves early. A dragonfly hangs in the air and darts. Each
## keeps its shadow under it (the `Shadows` child, under whoever walks). Never the look of an item: a few
## pixels that do not stay where they are.

const SHADOW: Color = Color("#222034")
const SHADOW_ALPHA: float = 0.25
const BUTTERFLY: Vector2i = Vector2i(5, 5)
const DRAGONFLY: Vector2i = Vector2i(7, 5)
const WING_FPS: float = 10.0
## The frame of a butterfly with its wings shut, and how long it opens them for.
const SHUT: int = 2
const OPEN_S: float = 0.4
## How high they fly over their spot.
const HEIGHT_PX: float = 9.0
const PERCH_PX: float = 3.0
## How far the next perch of one is, at most.
const HOP_TILES: float = 7.0
const AIR_PACE: float = 24.0


class Flyer:
	var dragon: bool = false
	var row: int = 0
	var home: Vector2 = Vector2.ZERO
	var from: Vector2 = Vector2.ZERO
	var to: Vector2 = Vector2.ZERO
	var at: Vector2 = Vector2.ZERO
	var height: float = PERCH_PX
	var flying: bool = false
	## Seconds into the flight or the rest, and how long it lasts.
	var clock_s: float = 0.0
	var lasts_s: float = 1.0
	var phase_s: float = 0.0
	var side: float = 1.0
	var frame: int = SHUT


var flyers: Array[Flyer] = []

var _perches: Dictionary[bool, PackedVector2Array] = {}
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
var _shown: Array[Flyer] = []
var _busy: bool = false
var _hours: Dictionary[bool, bool] = {false: true, true: true}

@onready var _shadows: Node2D = $Shadows


func _ready() -> void:
	_shadows.draw.connect(_draw_shadows)


func lay(ground: LifeGround) -> void:
	flyers.clear()
	_shown.clear()
	_perches.clear()
	if ground == null:
		return
	_dice.seed = ground.key + 1
	_lay_kind(ground, ground.flowers, false, 0xB7F1)
	_lay_kind(ground, ground.pools, true, 0xD4A9)


func _lay_kind(ground: LifeGround, cells: Array[Vector2i], dragon: bool, salt: int) -> void:
	var perches := PackedVector2Array()
	for cell: Vector2i in cells:
		perches.append(LifeGround.centre(cell))
	_perches[dragon] = perches
	for cell: Vector2i in ground.scatter(cells, tuning.flutter_block_tiles, tuning.flutter_share, salt):
		var flyer := Flyer.new()
		flyer.dragon = dragon
		flyer.row = posmod(TerrainArt.mix32(ground.key ^ (cell.x * 31 + cell.y)), 2)
		flyer.home = LifeGround.centre(cell)
		flyer.at = flyer.home
		flyer.to = flyer.home
		flyer.phase_s = _dice.randf() * 10.0
		_rest(flyer)
		flyers.append(flyer)


func wanted(seen: LifeSeen) -> bool:
	_hours[false] = tuning.butterfly_phases.has(seen.phase)
	_hours[true] = tuning.dragonfly_phases.has(seen.phase)
	return not seen.rough and (_hours[false] or _hours[true])


func pace() -> float:
	return AIR_PACE if _busy else 10.0


func advance(delta: float, seen: LifeSeen) -> bool:
	var changed: bool = false
	_busy = false
	var shown: Array[Flyer] = []
	for flyer: Flyer in flyers:
		if not seen.near_view(flyer.at) or not _hours[flyer.dragon]:
			continue
		shown.append(flyer)
		changed = _step(flyer, delta, seen) or changed
		_busy = _busy or flyer.flying
	changed = changed or shown.size() != _shown.size()
	_shown = shown
	if changed:
		_shadows.queue_redraw()
	return changed


func _step(flyer: Flyer, delta: float, seen: LifeSeen) -> bool:
	flyer.clock_s += delta
	flyer.phase_s += delta
	if not flyer.flying:
		var scare: Vector2 = LifeSeen.nearest(seen.players, flyer.at, tuning.flutter_scare_px)
		if flyer.clock_s >= flyer.lasts_s or scare != Vector2.INF:
			_fly(flyer, scare)
	var was_at: Vector2 = _drawn(flyer)
	var was_frame: int = flyer.frame
	if flyer.flying:
		_travel(flyer)
	flyer.frame = _frame(flyer)
	return _drawn(flyer) != was_at or flyer.frame != was_frame


func _travel(flyer: Flyer) -> void:
	var share_of: float = clampf(flyer.clock_s / flyer.lasts_s, 0.0, 1.0)
	flyer.at = flyer.from.lerp(flyer.to, share_of)
	# Up from the flower, along, and down on the next; a butterfly is never on a straight line.
	var lift: float = minf(minf(share_of, 1.0 - share_of) * flyer.lasts_s * 3.0, 1.0)
	if flyer.dragon:
		flyer.height = HEIGHT_PX
	else:
		flyer.height = lerpf(PERCH_PX, HEIGHT_PX + 4.0 * sin(flyer.phase_s * 5.3), lift)
		flyer.at += Vector2(sin(flyer.phase_s * 2.9) * 7.0, sin(flyer.phase_s * 1.7) * 4.0) * lift
	if share_of >= 1.0:
		flyer.at = flyer.to
		_rest(flyer)


func _frame(flyer: Flyer) -> int:
	if flyer.dragon:
		return floori(flyer.phase_s * WING_FPS) % 2
	if flyer.flying:
		return floori(flyer.phase_s * WING_FPS) % 2
	# At rest: shut, and once open for a moment.
	return 0 if absf(flyer.clock_s - flyer.lasts_s * 0.5) < OPEN_S * 0.5 else SHUT


func _rest(flyer: Flyer) -> void:
	var rest: Vector2 = tuning.dragonfly_rest_s if flyer.dragon else tuning.butterfly_rest_s
	flyer.flying = false
	flyer.clock_s = 0.0
	flyer.lasts_s = _dice.randf_range(rest.x, rest.y)
	flyer.height = HEIGHT_PX if flyer.dragon else PERCH_PX


# To another perch of its kind near its home; the farthest of a few from a scare.
func _fly(flyer: Flyer, scare: Vector2) -> void:
	var perches: PackedVector2Array = _perches[flyer.dragon]
	var goal: Vector2 = flyer.home
	var best: float = -1.0
	for attempt: int in 10:
		var at: Vector2 = perches[_dice.randi_range(0, perches.size() - 1)]
		if at.distance_to(flyer.home) > HOP_TILES * LifeGround.TILE or at.distance_to(flyer.at) < 12.0:
			continue
		var far: float = at.distance_to(scare) if scare != Vector2.INF else _dice.randf()
		if far > best:
			best = far
			goal = at
	if best < 0.0:
		# No other flower near: a turn in the air and back, a little to the side.
		goal = flyer.home + Vector2(_dice.randf_range(-14.0, 14.0), _dice.randf_range(-6.0, 6.0)).round()
	flyer.from = flyer.at
	flyer.to = goal
	flyer.side = 1.0 if goal.x >= flyer.at.x else -1.0
	flyer.flying = true
	flyer.clock_s = 0.0
	var pace_px: float = tuning.dragonfly_px_s if flyer.dragon else tuning.butterfly_px_s
	flyer.lasts_s = maxf(flyer.from.distance_to(goal) / pace_px, 0.4 if flyer.dragon else 1.4)


static func _drawn(flyer: Flyer) -> Vector2:
	return (flyer.at - Vector2(0.0, flyer.height)).round()


func _draw() -> void:
	var tint := Color(1.0, 1.0, 1.0, faded(1.0))
	for flyer: Flyer in _shown:
		var size: Vector2 = Vector2(DRAGONFLY if flyer.dragon else BUTTERFLY)
		var art: Texture2D = tuning.dragonfly_art if flyer.dragon else tuning.butterfly_art
		var spot := Rect2(_drawn(flyer) - (size / 2.0).floor(), size)
		if flyer.dragon and flyer.side < 0.0:
			spot.size.x = -size.x
		draw_texture_rect_region(art, spot, Rect2(Vector2(float(flyer.frame), 0.0 if flyer.dragon else float(flyer.row)) * size, size), tint)


func _draw_shadows() -> void:
	var colour := Color(SHADOW, faded(SHADOW_ALPHA))
	for flyer: Flyer in _shown:
		if flyer.height > PERCH_PX:
			_shadows.draw_rect(Rect2((flyer.at + Vector2(-1.0, 3.0)).round(), Vector2(4.0 if flyer.dragon else 3.0, 1.0)), colour)
