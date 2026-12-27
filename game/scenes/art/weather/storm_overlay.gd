class_name StormOverlay
extends Node2D
## storm-overlay-ramp (art "The squall builds on screen"): a storm seen coming, blowing and going. A child
## of WeatherVfx under the day-night tint, so the sky's tint multiplies it. It follows the storm the sky
## holds, warns of or forecasts (StormRamp.tuning_of: the squall, the hurricane), by that storm's own
## numbers.
## - The veil (CloudVeil): from the forecast a thin one, through the warning deeper in whole steps, each
##   crossing the view as the edge of a cloud's shadow. As the storm breaks it gives way to the weather's
##   own tint, and as the storm leaves it lingers and steps back out on the overlay's own clock.
## - A light rain near the end of the warning, till the storm's own (RainOverlay) is on, and after it.
## - The wind: streaks (WindStreaks) in bunches where a gust is, a pale sheet of heavier rain in the gust
##   (WindGust, the same one the palms bend in), and on land what it tears off (WindLitter).
## - Far lightning (SkyFlicker) as the thunder rolls.
## el-tiempo-se-ve-venir: the hurricane is not a bigger squall. Its long warning is a green sky with no
## breath of wind; the storm itself comes on in its last seconds.
## Under a roof, a tarp or a canopy (the viewed player's cell is shaded: the hut, a palm, the raft's
## toldo) everything here and the storm's rain thin to `tuning.shelter_factor`, so the shelter is seen to
## work. With "Reducir destellos" on there is no streak, no gust and no flicker, and the thinning does not
## ease. Its process mode is ALWAYS, like the rain. Drawing only: it reads the sky and the viewed body and
## never writes either.

## A gust has reached the viewed player (the middle of the view): `strength` 0 to 1. For the sound of it.
signal gust_rose(strength: float)
## Far lightning lit the view. The thunder that lit it is already heard.
signal sky_flickered

const NODE_NAME: StringName = &"StormOverlay"
const THUNDER: StringName = &"thunder"
## A gust is on the viewer from this share of it up.
const GUST_HEARD_FROM: float = 0.5
## The gust's pale sheet is laid this many times, each this far behind the last.
const GUST_SHEETS: int = 3
const GUST_SHEET_LAG_PX: float = 26.0

## The light rain's plane, what the wind carries, and the cloud's edge (tools/art/storm.py).
@export var drizzle: RainPlane
@export var litter: Texture2D
@export var cloud_edge: Texture2D

## The numbers of the storm it shows, or showed last.
var tuning: StormRampTuning = StormRampTuning.standard()
## Defaults to the WeatherVfx's sky, else the game's one sky.
var sky: WorldSky = null
## A test's shelter: -1 reads the viewed body, 0 in the open, 1 under cover.
var shelter_override: int = -1
## The overlay's own clock.
var time_s: float = 0.0
var flicker: SkyFlicker = SkyFlicker.new()

var _stage: StormRamp.Stage = StormRamp.Stage.CLEAR
var _passing_left_s: float = 0.0
# 1 in the open, down to the tuning's factor under cover.
var _thin: float = 1.0
var _view: Rect2 = Rect2()
var _drawn: bool = false
var _veil: CloudVeil = CloudVeil.new()
var _litter: WindLitter = WindLitter.new()
var _in_gust: bool = false
# lo-que-el-ciclon-se-lleva: where the view ended as the storm broke in front of it (WindGust.first_front).
var _broke_at_x: float = -INF
# How far the storm's own tint has lifted since it left, 0 to 1.
var _lifted: float = 1.0


func _init() -> void:
	name = NODE_NAME
	add_to_group(&"art_view")
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 10
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED


func _ready() -> void:
	AudioManager.sfx_played.connect(_on_sfx_played)


func _process(delta: float) -> void:
	step(delta)


## One frame: follows the sky's stage, counts the passing down and eases the shelter's thinning.
func step(delta: float) -> void:
	var by: float = maxf(delta, 0.0)
	time_s += by
	flicker.step(by)
	_view = visible_rect()
	_follow(by)
	_step_veil(by)
	var goal: float = thin_goal()
	if tuning == null or tuning.shelter_ease_s <= 0.0 or HurtCues.reduce_flashes:
		_thin = goal
	else:
		_thin = move_toward(_thin, goal, by / tuning.shelter_ease_s)
	_thin_rain()
	_feel_gust()
	var draws: bool = strength() > 0.0 or not _veil.is_clear() or flicker.light() > 0.0
	if draws or _drawn:
		_drawn = draws
		queue_redraw()


## travel-fade "No blend behind a fade": the view is covered, so nothing is seen on its way: the veil is
## where it goes and no storm is still passing.
func settle() -> void:
	step(0.0)
	_passing_left_s = 0.0
	if _stage == StormRamp.Stage.PASSING:
		_stage = StormRamp.Stage.CLEAR
	_veil.aim(_veil_goal(), _view, true)
	if _stage == StormRamp.Stage.BLOW:
		_veil.hand_over(1.0)
	# What a fade covers was blowing before it lifts.
	_broke_at_x = -INF


## The stage shown now.
func stage() -> StormRamp.Stage:
	return _stage


## The overlay's strength now, 0 to 1, before the shelter thins it.
func strength() -> float:
	if tuning == null:
		return 0.0
	var share: float = 0.0
	if _stage == StormRamp.Stage.WARNING:
		share = StormRamp.warning_share(_cycle(), tuning.arrive_s)
	elif _stage == StormRamp.Stage.ARRIVAL:
		share = StormRamp.arrival_share(_cycle(), tuning.arrive_s)
	elif _stage == StormRamp.Stage.PASSING and tuning.passing_s > 0.0:
		share = 1.0 - _passing_left_s / tuning.passing_s
	return StormRamp.strength(_stage, share, tuning)


## How much of itself everything is drawn at now: 1 in the open, less under cover.
func thinning() -> float:
	return _thin


## Where the thinning is headed: the tuning's factor under cover, else 1.
func thin_goal() -> float:
	return clampf(tuning.shelter_factor, 0.0, 1.0) if tuning != null and sheltered() else 1.0


## Whether the viewed player stands under cover: the cell of the body the current camera follows
## is under a roof on its terrain, or inside a house (a pit's shade keeps no rain off).
func sheltered() -> bool:
	if shelter_override >= 0:
		return shelter_override > 0
	var body: PlayerBody = _viewed()
	return body != null and body.terrain != null and body.terrain.is_indoors(body.cell())


## The veil's alpha now, behind the edge that brings it: thinner and thinner once the storm falls, and
## back as the storm's own tint lifts.
func veil_alpha() -> float:
	return clampf(_veil.veil.a * _veil_share() * _thin, 0.0, 1.0)


## The light rain's alpha now: before and after the storm's own rain, from `rain_from` strength up.
func rain_alpha() -> float:
	if tuning == null or _stage == StormRamp.Stage.FORECAST or _stage == StormRamp.Stage.CLEAR:
		return 0.0
	if _stage == StormRamp.Stage.BLOW:
		# It stays under the storm's rain till all of that is on.
		var rain: RainOverlay = _own_rain()
		return tuning.rain_alpha * _thin if rain != null and rain.fade() < 1.0 else 0.0
	var now: float = strength()
	return clampf(tuning.rain_alpha * now * _thin, 0.0, 1.0) if now >= tuning.rain_from else 0.0


## How many wind streaks there may be now: none with "Reducir destellos" on.
func streak_count() -> int:
	if tuning == null or HurtCues.reduce_flashes or strength() < tuning.streaks_from:
		return 0
	return roundi(maxi(tuning.streaks_max, 0) * strength() * _thin)


## How many things the wind may carry over the view now.
func litter_count() -> int:
	if tuning == null or HurtCues.reduce_flashes or strength() < tuning.streaks_from or _stage == StormRamp.Stage.FORECAST:
		return 0
	return roundi(maxi(tuning.litter_max, 0) * strength())


## The rect the camera shows, in this node's own coordinates.
func visible_rect() -> Rect2:
	if not is_inside_tree():
		return Rect2()
	return get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()


# The stage the sky is in for its storm, and the passing, which only an overlay that saw the blow knows.
func _follow(by: float) -> void:
	var cycle: WeatherCycle = _cycle()
	var storm: StormRampTuning = StormRamp.tuning_of(cycle)
	var now: StormRamp.Stage = StormRamp.stage_of(cycle, storm.weather_id, storm.arrive_s) if storm != null else StormRamp.Stage.CLEAR
	if now != StormRamp.Stage.CLEAR:
		tuning = storm
		_passing_left_s = 0.0
	elif tuning != null:
		if _stage == StormRamp.Stage.BLOW:
			# The blow just ended in front of this overlay: it steps back out.
			_passing_left_s = tuning.passing_s
			_lifted = 0.0
		elif _stage == StormRamp.Stage.PASSING:
			_passing_left_s = maxf(_passing_left_s - by, 0.0)
		now = StormRamp.Stage.PASSING if _passing_left_s > 0.0 else StormRamp.Stage.CLEAR
	if now == StormRamp.Stage.BLOW and _stage != StormRamp.Stage.BLOW:
		_broke_at_x = WindGust.edge_of(_view)
	_stage = now
	_lifted = maxf(_lifted, _tint_share())


func _step_veil(by: float) -> void:
	if tuning == null:
		return
	_veil.step(by, tuning.front_px_s, _view)
	if _stage == StormRamp.Stage.BLOW:
		_veil.hand_over(_tint_share())
		return
	# The veil a storm leaves is there at once and grows as its tint lifts, so no edge brings it.
	var lifting: bool = _stage == StormRamp.Stage.PASSING and _veil.veil.a <= 0.0
	_veil.aim(_veil_goal(), _view, lifting)


# What the veil is for the strength now.
func _veil_goal() -> Color:
	if tuning == null:
		return Color(0.0, 0.0, 0.0, 0.0)
	var come: bool = _stage == StormRamp.Stage.ARRIVAL or _stage == StormRamp.Stage.PASSING
	var colour: Color = tuning.arrive_veil_color if come else tuning.veil_color
	return Color(colour, clampf((tuning.arrive_veil_alpha if come else tuning.veil_alpha) * strength(), 0.0, 1.0))


# How much of the veil shows: all of it, but for the one the storm leaves behind, which comes as its tint goes.
func _veil_share() -> float:
	return _lifted if _stage == StormRamp.Stage.PASSING else 1.0


# How much of the weather's own tint is on the screen (1 with no tint over this overlay).
func _tint_share() -> float:
	var vfx := get_parent() as WeatherVfx
	var over := vfx.get_parent() as DayNightTint if vfx != null else null
	return over.weather_ease.share() if over != null else 1.0


# The storm's own rain, and one that is leaving, thin with the shelter too.
func _thin_rain() -> void:
	var vfx := get_parent() as WeatherVfx
	if vfx == null:
		return
	for rain: Variant in [vfx.shown, vfx.leaving]:
		if not is_instance_valid(rain) or not rain is CanvasItem or rain == self:
			continue
		if not is_equal_approx((rain as CanvasItem).modulate.a, _thin):
			(rain as CanvasItem).modulate.a = _thin


func _own_rain() -> RainOverlay:
	var vfx := get_parent() as WeatherVfx
	return vfx.shown as RainOverlay if vfx != null and is_instance_valid(vfx.shown) else null


# Tells a gust's arrival over the viewer, once a gust.
func _feel_gust() -> void:
	if _stage != StormRamp.Stage.BLOW or HurtCues.reduce_flashes:
		_in_gust = false
		return
	var now: float = WindGust.share(_day_s(), _view.get_center().x, tuning.gust_period_s, tuning.gust_px_s)
	if now >= GUST_HEARD_FROM and not _in_gust:
		gust_rose.emit(now)
	_in_gust = now >= GUST_HEARD_FROM


# The thunder of a storm on this screen lights it; a bolt that falls here (LightningView) has its own flash.
func _on_sfx_played(id: StringName) -> void:
	if id != THUNDER or tuning == null or _bolts_fall_here():
		return
	if [StormRamp.Stage.WARNING, StormRamp.Stage.ARRIVAL, StormRamp.Stage.BLOW].has(_stage) and flicker.strike():
		sky_flickered.emit()
		queue_redraw()


func _bolts_fall_here() -> bool:
	var body: PlayerBody = _viewed()
	var session: CoopSession = CoopSession.of(body) if body != null else null
	if session == null:
		return false
	var ashore: LightningKeeper = LightningKeeper.of(session)
	if ashore != null and ashore.is_active():
		return true
	var at_sea: SeaLightning = SeaLightning.ridden(session, session.peer_of(body))
	return at_sea != null and (at_sea.is_active() or not at_sea.view.bolts.is_empty())


# The player the current camera follows, or null.
func _viewed() -> PlayerBody:
	if not is_inside_tree():
		return null
	var camera: Camera2D = get_viewport().get_camera_2d()
	var found: Variant = camera.get_parent() if camera != null and is_instance_valid(camera) else null
	return found as PlayerBody if is_instance_valid(found) and found is PlayerBody else null


func _sky() -> WorldSky:
	if sky != null:
		return sky
	var vfx := get_parent() as WeatherVfx
	return vfx._sky() if vfx != null else WeatherManager.sky


func _cycle() -> WeatherCycle:
	var from: WorldSky = _sky()
	return from.weather if from != null else null


# Seconds the weather that is on has blown.
func _blown_s() -> float:
	var cycle: WeatherCycle = _cycle()
	return maxf(cycle.current.duration_s - cycle.current_left_s, 0.0) if cycle != null and cycle.current != null else 0.0


func _day_s() -> float:
	var from: WorldSky = _sky()
	return from.clock.time_of_day_s if from != null else 0.0


func _draw() -> void:
	if tuning == null or not _view.has_area():
		return
	_veil.draw(self, _view, cloud_edge, _veil_share() * _thin)
	if drizzle != null:
		drizzle.draw(self, _view, time_s, rain_alpha())
	var gusting: bool = _stage == StormRamp.Stage.BLOW and not HurtCues.reduce_flashes
	if gusting:
		_draw_gust_sheets()
	if litter_count() > 0:
		var body: PlayerBody = _viewed()
		if body != null:
			_litter.draw(self, _view, litter, litter_count(), time_s, _day_s(), tuning, body.terrain, to_local(body.global_position) - body.position, _thin)
	WindStreaks.draw(self, _view, streak_count(), time_s, _day_s(), tuning)
	flicker.draw(self, _view, tuning.flicker_color, _thin * (1.0 if _stage == StormRamp.Stage.BLOW else 0.5))


## The gusts drawn in the view now, in rows: those that came into it since the storm broke.
func gust_rows() -> Array[Rect2]:
	return WindGust.rows(_day_s(), _view, tuning.gust_period_s, tuning.gust_px_s, WindGust.first_front(_broke_at_x, _blown_s(), tuning.gust_px_s))


# The pale sheet of each gust in the view, laid three times, each a little narrower at both ends than the
# one before, so it thickens from its edges in. Where the view cuts a row it has no edge.
func _draw_gust_sheets() -> void:
	var colour := Color(tuning.gust_sheet, tuning.gust_sheet.a * _thin / GUST_SHEETS)
	for row: Rect2 in gust_rows():
		var front: float = GUST_SHEET_LAG_PX if row.position.x > _view.position.x else 0.0
		var back: float = GUST_SHEET_LAG_PX if row.end.x < _view.end.x else 0.0
		for sheet: int in GUST_SHEETS:
			var part: Rect2 = row.grow_individual(-front * sheet, 0.0, -back * sheet, 0.0)
			if part.size.x > 0.0:
				draw_rect(part, colour)
