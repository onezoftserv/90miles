class_name StormOverlay
extends Node2D
## storm-overlay-ramp (art "The squall builds on screen"): the squall seen coming and going. A child
## of WeatherVfx under the day-night tint, so the sky's tint multiplies it. From the forecast it
## lays a thin grey veil and a few wind streaks over the view; through the warning both grow in
## whole steps and a light rain starts; while the squall falls the weather's own tint and
## RainOverlay take over and the streaks blow at full; after it the veil and the light rain step
## back out on the overlay's own clock. Under a roof, a tarp or a canopy (the viewed player's cell
## is shaded: the hut, a palm, the raft's toldo) everything here and the squall's rain thin to
## `tuning.shelter_factor`, so the shelter is seen to work. With "Reducir destellos" on no streak
## is drawn and the thinning does not ease. Its process mode is ALWAYS, like the rain. Drawing only:
## it reads the sky and the viewed body and never writes either.

const NODE_NAME: StringName = &"StormOverlay"
const RAIN_PATH: String = "res://assets/art/fx/rain.png"
const TILE_PX: int = 64

var tuning: StormRampTuning = StormRampTuning.standard()
## Defaults to the WeatherVfx's sky, else the game's one sky.
var sky: WorldSky = null
## A test's shelter: -1 reads the viewed body, 0 in the open, 1 under cover.
var shelter_override: int = -1
## The overlay's own clock.
var time_s: float = 0.0

var _stage: StormRamp.Stage = StormRamp.Stage.CLEAR
var _passing_left_s: float = 0.0
# 1 in the open, down to the tuning's factor under cover.
var _thin: float = 1.0
var _rain: Texture2D = null
var _view: Rect2 = Rect2()
var _drawn_key: String = ""


func _init() -> void:
	name = NODE_NAME
	add_to_group(&"art_view")
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 10
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	step(delta)


## One frame: follows the sky's stage, counts the passing down and eases the shelter's thinning.
func step(delta: float) -> void:
	var by: float = maxf(delta, 0.0)
	time_s += by
	var cycle: WeatherCycle = _cycle()
	var now: StormRamp.Stage = StormRamp.stage_of(cycle, tuning.weather_id) if tuning != null else StormRamp.Stage.CLEAR
	if now == StormRamp.Stage.CLEAR:
		if _stage == StormRamp.Stage.BLOW:
			# The blow just ended in front of this overlay: it steps back out.
			_passing_left_s = tuning.passing_s
		elif _stage == StormRamp.Stage.PASSING:
			_passing_left_s = maxf(_passing_left_s - by, 0.0)
		now = StormRamp.Stage.PASSING if _passing_left_s > 0.0 else StormRamp.Stage.CLEAR
	else:
		_passing_left_s = 0.0
	_stage = now
	var goal: float = thin_goal()
	if tuning == null or tuning.shelter_ease_s <= 0.0 or HurtCues.reduce_flashes:
		_thin = goal
	else:
		_thin = move_toward(_thin, goal, by / tuning.shelter_ease_s)
	_thin_rain()
	_view = visible_rect()
	if strength() > 0.0 or _drawn_key != "":
		_drawn_key = "%d|%.2f" % [_stage, strength()] if strength() > 0.0 else ""
		queue_redraw()


## The stage shown now.
func stage() -> StormRamp.Stage:
	return _stage


## The overlay's strength now, 0 to 1, before the shelter thins it.
func strength() -> float:
	var share: float = 0.0
	if _stage == StormRamp.Stage.WARNING:
		share = StormRamp.warning_share(_cycle())
	elif _stage == StormRamp.Stage.PASSING and tuning != null and tuning.passing_s > 0.0:
		share = 1.0 - _passing_left_s / tuning.passing_s
	return StormRamp.strength(_stage, share, tuning)


## How much of itself everything is drawn at now: 1 in the open, less under cover.
func thinning() -> float:
	return _thin


## Where the thinning is headed: the tuning's factor under cover, else 1.
func thin_goal() -> float:
	return clampf(tuning.shelter_factor, 0.0, 1.0) if tuning != null and sheltered() else 1.0


## Whether the viewed player stands under cover: the cell of the body the current camera follows
## is roofed on its terrain (a pit's shade keeps no rain off).
func sheltered() -> bool:
	if shelter_override >= 0:
		return shelter_override > 0
	if not is_inside_tree():
		return false
	var camera: Camera2D = get_viewport().get_camera_2d()
	var found: Variant = camera.get_parent() if camera != null and is_instance_valid(camera) else null
	if not is_instance_valid(found) or not found is PlayerBody:
		return false
	var body := found as PlayerBody
	return body.terrain != null and body.terrain.is_roofed(body.cell())


## The veil's alpha now (0 while the squall itself falls, or with nothing building).
func veil_alpha() -> float:
	if tuning == null or _stage == StormRamp.Stage.BLOW:
		return 0.0
	return clampf(tuning.veil_alpha * strength() * _thin, 0.0, 1.0)


## The light rain's alpha now: only before and after the blow, from `rain_from` strength up.
func rain_alpha() -> float:
	if tuning == null or _stage == StormRamp.Stage.BLOW or _stage == StormRamp.Stage.FORECAST:
		return 0.0
	var now: float = strength()
	return clampf(tuning.rain_alpha * now * _thin, 0.0, 1.0) if now >= tuning.rain_from else 0.0


## How many wind streaks are drawn now: none with "Reducir destellos" on.
func streak_count() -> int:
	if tuning == null or HurtCues.reduce_flashes:
		return 0
	return roundi(maxi(tuning.streaks_max, 0) * strength() * _thin)


## The rect the camera shows, in this node's own coordinates.
func visible_rect() -> Rect2:
	if not is_inside_tree():
		return Rect2()
	return get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()


# The squall's own rain (WeatherVfx's shown overlay) thins with the shelter too.
func _thin_rain() -> void:
	var vfx := get_parent() as WeatherVfx
	if vfx == null or not is_instance_valid(vfx.shown) or not vfx.shown is CanvasItem:
		return
	var shown := vfx.shown as CanvasItem
	if shown != self and not is_equal_approx(shown.modulate.a, _thin):
		shown.modulate.a = _thin


func _cycle() -> WeatherCycle:
	var from: WorldSky = sky
	if from == null:
		var vfx := get_parent() as WeatherVfx
		from = vfx._sky() if vfx != null else WeatherManager.sky
	return from.weather if from != null else null


func _draw() -> void:
	if tuning == null or _view.size.x <= 0.0 or _view.size.y <= 0.0:
		return
	var veil: float = veil_alpha()
	if veil > 0.0:
		draw_rect(_view, Color(tuning.veil_color, veil))
	_draw_rain(rain_alpha())
	_draw_streaks(streak_count())


# RainOverlay's light tile, anchored to the screen and scrolled down and to the left.
func _draw_rain(alpha: float) -> void:
	if alpha <= 0.0:
		return
	if _rain == null:
		_rain = load(RAIN_PATH) as Texture2D
	if _rain == null:
		return
	var fall: int = posmod(floori(time_s * tuning.rain_fall_px_s), TILE_PX)
	var origin := Vector2(floorf(_view.position.x) - fall, floorf(_view.position.y) + fall - TILE_PX)
	var tint := Color(1.0, 1.0, 1.0, alpha)
	for row: int in ceili(_view.size.y / TILE_PX) + 2:
		for column: int in ceili(_view.size.x / TILE_PX) + 1:
			var at := origin + Vector2(column * TILE_PX, row * TILE_PX)
			draw_texture_rect_region(_rain, Rect2(at, Vector2(TILE_PX, TILE_PX)), Rect2(0, 0, TILE_PX, TILE_PX), tint)


# Short pale dashes crossing the view to the left; each keeps a hashed row for its slot of time.
func _draw_streaks(count: int) -> void:
	if count <= 0 or tuning.streak_s <= 0.0:
		return
	for index: int in count:
		var clock: float = time_s / tuning.streak_s + float(index) / float(count)
		var slot: int = floori(clock)
		var along: float = clock - float(slot)
		var mixed: int = TerrainArt.mix32(slot * 0x9e3779b1 + index * 0x85ebca77 + 0x51ed270b)
		var start_x: float = float(mixed % maxi(int(_view.size.x), 1))
		var y: float = float((mixed >> 10) % maxi(int(_view.size.y), 1))
		var x: float = start_x - along * tuning.streak_px_s * tuning.streak_s
		var at := Vector2(floorf(_view.position.x + fposmod(x, _view.size.x)), floorf(_view.position.y + y))
		draw_rect(Rect2(at, Vector2(tuning.streak_px, 1.0)), tuning.streak_color)
