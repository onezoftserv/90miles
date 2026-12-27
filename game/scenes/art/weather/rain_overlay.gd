class_name RainOverlay
extends Node2D
## A storm's rain (art-mood-pass "Squall on screen", design D3): a weather's vfx_scene, which
## WeatherVfx puts under the day-night tint, so the sky's tint multiplies it and a fire's light
## lights it with no code of its own. It draws at z 10, over the actors and under the name tags.
## The squall's is rain_overlay.tscn, the hurricane's gale_overlay.tscn: the same script, other planes.
## - Streaks: its planes (RainPlane), over the camera's visible rect and anchored to the screen: some from
##   the start, the heavy ones from ArtTuning.rain_light_s after the storm starts, and one inside the
##   gusts (WindGust). It comes on over its first ENTER_S, over StormOverlay's drizzle, and when the storm
##   ends it thins out over LEAVE_S (`leave`): never all of it in one frame.
## - Splashes: at most ArtTuning.rain_splashes at once (half of them in the light stage, half as many
##   again inside a gust), each in its own time slot on a world cell that TerrainArt.mix32 picks from
##   (slot, index, view), so there is no random roll. A splash keeps its cell for its whole slot, and
##   lands as its cell takes it: a crown on the ground, a ring on the water, a bounce on a roof.
## Its process mode is ALWAYS, so the rain keeps falling under solo pause. Drawing only: it reads
## the sky and the viewed body's ground and never writes them.

## What a drop lands on: the row of the splash sheet.
enum Lands {
	GROUND,
	WATER,
	ROOF,
}

const CELL_PX: int = 16
const SPLASH_SIZE: Vector2i = Vector2i(7, 5)
const SPLASH_FRAMES: int = 3
## A slot is the splash's frames and then this many empty frames, so a cell rests between splashes.
const SPLASH_REST_FRAMES: int = 2
## The rain comes on and leaves in this many steps of alpha, over these seconds.
const FADE_STEPS: int = 4
const ENTER_S: float = 1.6
const LEAVE_S: float = 2.4
## The heavy planes come in over this long, in three steps.
const HEAVY_S: float = 2.0
const HEAVY_STEPS: int = 3
## A gust this strong at a cell has the extra splashes land on it.
const GUST_SPLASH_FROM: float = 0.5

## The rain's planes, back to front.
@export var planes: Array[RainPlane] = []
## fx/rain_splash.png: 3 frames of 7×5 a row, a row for each `Lands`.
@export var splash: Texture2D
## The splashes' frame rate, at most 12 (design D3).
@export var splash_fps: float = 10.0

## Defaults to the game's one sky.
var sky: WorldSky
## The overlay's own clock, in seconds since it entered.
var time_s: float = 0.0
## The ground the drops land on, in cells of `ground_origin`: the viewed body's unless a test hands one.
var ground: TerrainQuery = null
var ground_origin: Vector2 = Vector2.ZERO

var _tuning: ArtTuning
var _view: Rect2 = Rect2()
# lo-que-el-ciclon-se-lleva: where the view ended as the storm broke in front of it (WindGust.first_front).
var _broke_at_x: float = -INF
# Seconds since the storm ended (`leave`), or below 0 while it falls.
var _leaving_s: float = -1.0
# The last elapsed time read while it fell.
var _left_at_s: float = 0.0
var _reads_ground: bool = true
# The splashes' own canvas over the streaks, drawn anew only as they step a frame, and what it last drew.
var _splashes: Node2D = null
var _splash_step: int = -1
## Per splash index: the slot it is in, and the cell and the kind of ground it holds for that slot.
var _splash_slot: Dictionary[int, int] = {}
var _splash_cell: Dictionary[int, Vector2i] = {}
var _splash_lands: Dictionary[int, Lands] = {}


func _init() -> void:
	add_to_group(&"art_view")
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 10
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED


func _ready() -> void:
	if sky == null:
		sky = WeatherManager.sky
	_reads_ground = ground == null
	_tuning = ArtTuning.standard()
	_view = visible_rect()
	if elapsed_s() < ENTER_S:
		_broke_at_x = WindGust.edge_of(_view)
	_splashes = Node2D.new()
	_splashes.name = &"Splashes"
	_splashes.draw.connect(_draw_splashes)
	add_child(_splashes)


func _process(delta: float) -> void:
	time_s += delta
	if _leaving_s >= 0.0:
		_leaving_s += delta
		if _leaving_s >= LEAVE_S:
			queue_free()
			return
	_view = visible_rect()
	_read_ground()
	queue_redraw()
	var step: int = floori(time_s * minf(splash_fps, 12.0))
	if step != _splash_step:
		_splash_step = step
		_splashes.queue_redraw()


## The storm is over: what is left thins out and the overlay frees itself.
func leave() -> void:
	if _leaving_s < 0.0:
		_leaving_s = 0.0


## Whether it is thinning out.
func is_leaving() -> bool:
	return _leaving_s >= 0.0


## How much of the rain is drawn now, 0 to 1, in whole steps: coming on after the storm starts, and
## thinning out once it has left.
func fade() -> float:
	if _leaving_s >= 0.0:
		return 1.0 - float(mini(floori(_leaving_s / LEAVE_S * FADE_STEPS) + 1, FADE_STEPS)) / float(FADE_STEPS)
	return float(mini(floori(elapsed_s() / ENTER_S * FADE_STEPS) + 1, FADE_STEPS)) / float(FADE_STEPS)


## The rect the camera shows, in this node's own coordinates.
func visible_rect() -> Rect2:
	if not is_inside_tree():
		return Rect2()
	return get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()


## 0 for the light stage, 1 for the heavy one: light for ArtTuning.rain_light_s after the squall
## starts.
func stage() -> int:
	return 1 if elapsed_s() >= _tuning.rain_light_s else 0


## How much of the heavy planes is drawn now: none in the light stage, then all of it in three steps.
func heavy_share() -> float:
	var since: float = elapsed_s() - _tuning.rain_light_s
	if since < 0.0:
		return 0.0
	return float(mini(floori(since / HEAVY_S * HEAVY_STEPS) + 1, HEAVY_STEPS)) / float(HEAVY_STEPS)


## Seconds since the weather started: the synced weather's own (its duration less what is left)
## when it has a duration, so a peer that joins late sees the same stage; otherwise the overlay's
## clock. The rain that leaves keeps the stage it left in.
func elapsed_s() -> float:
	if _leaving_s >= 0.0:
		return _left_at_s
	var cycle: WeatherCycle = sky.weather if sky != null else null
	if cycle != null and cycle.current != null and cycle.current.duration_s > 0.0 and cycle.current.vfx_scene != null:
		_left_at_s = maxf(cycle.current.duration_s - cycle.current_left_s, 0.0)
	else:
		_left_at_s = time_s
	return _left_at_s


## How many splashes the current stage shows at once.
func splash_count() -> int:
	var most: int = maxi(_tuning.rain_splashes, 0)
	@warning_ignore("integer_division")
	return most if stage() == 1 else most / 2


## The world cell that splash `index` lands on in time slot `slot`, inside `view` (in cells): the
## same for the same inputs on every peer and every run, mixed by TerrainArt.mix32 with no random
## generator.
static func splash_cell(slot: int, index: int, view: Rect2i) -> Vector2i:
	if view.size.x <= 0 or view.size.y <= 0:
		return view.position
	var across: int = TerrainArt.mix32(slot * 0x9e3779b1 + index * 0x85ebca77 + 0x165667b1)
	var down: int = TerrainArt.mix32(across ^ 0x27d4eb2f)
	return view.position + Vector2i(across % view.size.x, down % view.size.y)


## Where splash `index` sits inside its cell, in px (the splash stays whole inside the cell).
static func splash_offset(slot: int, index: int) -> Vector2i:
	var mixed: int = TerrainArt.mix32(slot * 0x7feb352d + index * 0x846ca68b + 0x5bd1e995)
	return Vector2i(mixed % (CELL_PX - SPLASH_SIZE.x + 1), (mixed >> 8) % (CELL_PX - SPLASH_SIZE.y + 1))


## What a drop on `cell` of `query` lands on (bare ground with none).
static func lands_on(query: TerrainQuery, cell: Vector2i) -> Lands:
	if query == null:
		return Lands.GROUND
	if query.is_indoors(cell):
		return Lands.ROOF
	return Lands.WATER if TerrainQuery.is_water(query.terrain_at(cell)) else Lands.GROUND


## The view in whole cells: every cell the camera's rect touches.
static func view_cells(rect: Rect2) -> Rect2i:
	var start := Vector2i(floori(rect.position.x / CELL_PX), floori(rect.position.y / CELL_PX))
	var end := Vector2i(ceili(rect.end.x / CELL_PX), ceili(rect.end.y / CELL_PX))
	return Rect2i(start, end - start)


# The ground under the view: the terrain of the body the current camera follows, and where its cells start.
func _read_ground() -> void:
	if not _reads_ground or not is_inside_tree():
		return
	var camera: Camera2D = get_viewport().get_camera_2d()
	var found: Variant = camera.get_parent() if camera != null and is_instance_valid(camera) else null
	if not is_instance_valid(found) or not found is PlayerBody:
		ground = null
		ground_origin = Vector2.ZERO
		return
	var body := found as PlayerBody
	ground = body.terrain
	ground_origin = to_local(body.global_position) - body.position


func _storm() -> StormRampTuning:
	var current: WeatherData = sky.weather.current if sky != null and sky.weather != null else null
	return StormRampTuning.for_weather(current.id) if current != null else null


## The gusts of `storm` drawn in the view now, in rows: those that came into it since it broke.
func gust_rows(storm: StormRampTuning) -> Array[Rect2]:
	var now_s: float = sky.clock.time_of_day_s if sky != null else 0.0
	return WindGust.rows(now_s, _view, storm.gust_period_s, storm.gust_px_s, WindGust.first_front(_broke_at_x, elapsed_s(), storm.gust_px_s))


func _draw() -> void:
	if _tuning == null or not _view.has_area():
		return
	var drawn: float = fade()
	if drawn <= 0.0:
		return
	var storm: StormRampTuning = _storm() if not HurtCues.reduce_flashes else null
	var heavy: float = heavy_share()
	for plane: RainPlane in planes:
		if plane == null:
			continue
		if not plane.gust:
			plane.draw(self, _view, time_s, drawn * (heavy if plane.heavy else 1.0))
		elif storm != null:
			for row: Rect2 in gust_rows(storm):
				plane.draw(self, _view, time_s, drawn, row)


# Splash i runs slots of SPLASH_FRAMES + SPLASH_REST_FRAMES frames, shifted by i so they never all
# start together; it takes a new cell only when its slot changes. Those past the count are the gusts'.
func _draw_splashes() -> void:
	if _tuning == null or splash == null or not _view.has_area():
		return
	var drawn: float = fade()
	var storm: StormRampTuning = _storm() if not HurtCues.reduce_flashes else null
	var now_s: float = sky.clock.time_of_day_s if sky != null else 0.0
	var frames_per_slot: int = SPLASH_FRAMES + SPLASH_REST_FRAMES
	var view: Rect2i = view_cells(Rect2(_view.position - ground_origin, _view.size))
	var count: int = splash_count()
	@warning_ignore("integer_division")
	var most: int = count + (count / 2 if storm != null else 0)
	var tint := Color(1.0, 1.0, 1.0, drawn)
	for index: int in most:
		@warning_ignore("integer_division")
		var frame_clock: int = _splash_step + index * frames_per_slot / maxi(most, 1)
		var slot: int = floori(float(frame_clock) / frames_per_slot)
		var frame: int = frame_clock - slot * frames_per_slot
		if _splash_slot.get(index, -1) != slot:
			_splash_slot[index] = slot
			_splash_cell[index] = splash_cell(slot, index, view)
			_splash_lands[index] = lands_on(ground, _splash_cell[index])
		if frame >= SPLASH_FRAMES:
			continue
		var at: Vector2 = ground_origin + Vector2(_splash_cell[index] * CELL_PX + splash_offset(slot, index))
		if index >= count and WindGust.share(now_s, at.x, storm.gust_period_s, storm.gust_px_s) < GUST_SPLASH_FROM:
			continue
		var source := Rect2(Vector2(frame * SPLASH_SIZE.x, _splash_lands[index] * SPLASH_SIZE.y), SPLASH_SIZE)
		_splashes.draw_texture_rect_region(splash, Rect2(at.floor(), Vector2(SPLASH_SIZE)), source, tint)
