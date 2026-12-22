class_name FogOverlay
extends Node2D
## la-neblina (weather-daynight "Fog on screen"): the grey that closes round the viewed player in a
## weather with a `visibility_tiles`. A child of WeatherVfx under the day-night tint, so the night
## darkens it and a fire lights it. While such a weather is warned (its tell is GRAY_EDGES) the grey
## creeps in from the screen's edges; while it holds only the ground within its tiles is seen; in its
## last `LIFT_S` it opens again. It draws at z 10, over the actors and under the name tags, in whole
## bands like the rest of the pixel art: two layers that drift slowly past each other and a ring of puffs
## that breaks up their rim. Its state
## comes from the synced sky alone, so a peer that joins in the fog sees the same. Its process mode is
## ALWAYS, like the rain. Drawing only: it reads the sky and the viewed body and writes neither.

const NODE_NAME: StringName = &"FogOverlay"
const TILE_PX: float = 16.0
## The gradient's size: at eight tiles of sight it is drawn pixel for pixel.
const TEXTURE_PX: int = 256
## Seconds the fog takes to lift at its end.
const LIFT_S: float = 8.0
## How far out the grey starts while the fog is only coming, in tiles.
const OPEN_TILES: float = 24.0
## The bands: from this share of the radius the grey thickens to `BAND_ALPHA`'s last value at 1.
const BAND_FROM: PackedFloat32Array = [0.0, 0.62, 0.75, 0.88, 0.97]
const BAND_ALPHA: PackedFloat32Array = [0.0, 0.2, 0.4, 0.6, 0.8]
const COLOR: Color = Color(0.74, 0.79, 0.82, 1.0)
## Each layer drifts this far from the viewer, in px, once round in this many seconds.
const DRIFT_PX: float = 5.0
const DRIFT_S: float = 14.0
const LAYERS: int = 2
## Puffs that break up the rim: how many, their radius from and to (px), their alpha, how far they
## stand from the viewer (a share of the sight) and the seconds they take to go round.
const PUFFS: int = 18
const PUFF_PX: Vector2 = Vector2(26.0, 58.0)
const PUFF_ALPHA: float = 0.3
const PUFF_AT: Vector2 = Vector2(0.86, 1.12)
const PUFF_ROUND_S: float = 240.0

## Defaults to the WeatherVfx's sky, else the game's one sky.
var sky: WorldSky = null
## The overlay's own clock (the drift).
var time_s: float = 0.0

var _strength: float = 0.0
var _tiles: float = 0.0
var _texture: GradientTexture2D = null


func _init() -> void:
	name = NODE_NAME
	add_to_group(&"art_view")
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 10
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	step(delta)


## One frame: follows the sky and redraws while there is fog to draw, and once after it is gone.
func step(delta: float) -> void:
	time_s += maxf(delta, 0.0)
	var cycle: WeatherCycle = _cycle()
	var before: float = _strength
	_strength = strength_of(cycle)
	if _strength > 0.0:
		_tiles = float(_foggy(cycle).visibility_tiles)
	if _strength > 0.0 or before > 0.0:
		queue_redraw()


## How closed in `cycle`'s fog is, 0 (none) to 1: it comes in through its warning, holds, and lifts
## over its last LIFT_S.
static func strength_of(cycle: WeatherCycle) -> float:
	if cycle == null:
		return 0.0
	var now: WeatherData = cycle.current
	if now != null and now.visibility_tiles > 0:
		# A weather warned while the fog holds stops the fog's own count: it stays closed till then.
		if now.duration_s <= 0.0 or cycle.pending != null:
			return 1.0
		return clampf(cycle.current_left_s / LIFT_S, 0.0, 1.0)
	var next: WeatherData = cycle.pending
	if next != null and next.visibility_tiles > 0 and next.tell == WeatherData.Tell.GRAY_EDGES and next.warning_lead_s > 0.0:
		return clampf(1.0 - cycle.pending_in_s / next.warning_lead_s, 0.0, 1.0)
	return 0.0


## The fog's strength now.
func strength() -> float:
	return _strength


## How far the viewer sees now, in tiles (0 while there is no fog).
func sight_tiles() -> float:
	return lerpf(OPEN_TILES, _tiles, _strength) if _strength > 0.0 else 0.0


## Where the clear ground lies, in this node's own coordinates: round the body the current camera
## follows, else the middle of `view`.
func eye(view: Rect2) -> Vector2:
	var camera: Camera2D = get_viewport().get_camera_2d() if is_inside_tree() else null
	var followed: Variant = camera.get_parent() if camera != null and is_instance_valid(camera) else null
	if is_instance_valid(followed) and followed is PlayerBody:
		return to_local((followed as PlayerBody).global_position)
	return view.get_center()


## The rect the camera shows, in this node's own coordinates.
func visible_rect() -> Rect2:
	if not is_inside_tree():
		return Rect2()
	return get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()


## The parts of `view` outside `clear`, as at most four rects that never overlap.
static func around(view: Rect2, clear: Rect2) -> Array[Rect2]:
	var inside: Rect2 = view.intersection(clear)
	if not inside.has_area():
		return [view] as Array[Rect2]
	var found: Array[Rect2] = []
	for rect: Rect2 in [
		Rect2(view.position, Vector2(view.size.x, inside.position.y - view.position.y)),
		Rect2(view.position.x, inside.end.y, view.size.x, view.end.y - inside.end.y),
		Rect2(view.position.x, inside.position.y, inside.position.x - view.position.x, inside.size.y),
		Rect2(inside.end.x, inside.position.y, view.end.x - inside.end.x, inside.size.y),
	] as Array[Rect2]:
		if rect.has_area():
			found.append(rect)
	return found


func _draw() -> void:
	if _strength <= 0.0:
		return
	var view: Rect2 = visible_rect()
	if not view.has_area():
		return
	if _texture == null:
		_texture = _bands()
	var radius: float = roundf(sight_tiles() * TILE_PX)
	var centre: Vector2 = eye(view)
	var outer := Color(COLOR, BAND_ALPHA[BAND_ALPHA.size() - 1])
	for layer: int in LAYERS:
		var turn: float = TAU * (time_s / DRIFT_S + float(layer) / LAYERS)
		var at: Vector2 = (centre + Vector2(cos(turn), sin(turn) * 0.5) * DRIFT_PX).round()
		var clear := Rect2(at - Vector2(radius, radius), Vector2(radius, radius) * 2.0)
		draw_texture_rect(_texture, clear, false)
		for rect: Rect2 in around(view, clear):
			draw_rect(rect, outer)
	for index: int in PUFFS:
		var puff := puff_of(index)
		var way: float = TAU * (float(index) / PUFFS + time_s / PUFF_ROUND_S)
		draw_circle((centre + Vector2(cos(way), sin(way)) * radius * puff.x).round(), puff.y, Color(COLOR, PUFF_ALPHA))


## Puff `index`: how far from the viewer it stands (a share of the sight) and its radius in px, the
## same every time (TerrainArt.mix32, no dice).
static func puff_of(index: int) -> Vector2:
	var mixed: int = TerrainArt.mix32(index * 0x9e3779b1 + 0x27d4eb2f)
	return Vector2(lerpf(PUFF_AT.x, PUFF_AT.y, (mixed & 0xff) / 255.0), lerpf(PUFF_PX.x, PUFF_PX.y, ((mixed >> 8) & 0xff) / 255.0))


# The bands as a radial texture: see-through in the middle, its corners as grey as its rim.
static func _bands() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var colors := PackedColorArray()
	for alpha: float in BAND_ALPHA:
		colors.append(Color(COLOR, alpha))
	gradient.offsets = BAND_FROM
	gradient.colors = colors
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = TEXTURE_PX
	texture.height = TEXTURE_PX
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


func _cycle() -> WeatherCycle:
	var from: WorldSky = sky
	if from == null:
		var vfx := get_parent() as WeatherVfx
		from = vfx._sky() if vfx != null else WeatherManager.sky
	return from.weather if from != null else null


static func _foggy(cycle: WeatherCycle) -> WeatherData:
	return cycle.current if cycle.current != null and cycle.current.visibility_tiles > 0 else cycle.pending
