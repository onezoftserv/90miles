class_name PatrolHorizon
extends Control
## guardacostas-stealth "Patrol cues" (design.md decision 11), drawn as art-guardacostas D8 makes it: the
## patrol boat's warning on the HUD's horizon band, the strip along the top where the squall line sits.
## While any patrol boat of the run is in HORIZON (the 20 s before its lap) a 17×10 boat in a small window
## (lo-que-viene) shows on the band, its bow to the view's middle: a lit hull at night, a grey hull by day (the phases are the boat's own
## `searchlight_phases`, read against THIS peer's day phase). It blinks: its colours for 0.3 s, then its
## outline alone for 0.2 s, and in the last 5 s of the warning twice as fast (0.15 s and 0.1 s), timed by
## the boat's synced clock (`route_t`) so every peer blinks together. It is placed along the band by the
## bearing of the boat's lap-start point from the viewing player (the camera follows them): straight up is
## the band's middle, east its right edge and west its left, and a point behind the viewer is clamped to
## the nearer edge; then it slides along the band to the nearer side clear of the top HUD windows on show
## (`avoid`). Drawn in the HUD layer so the night tint leaves its colours alone, and nothing is drawn
## while a screen is over the run. It has no text. It reads the boats' synced state and never writes
## anything, so it is the same on every peer.
##
## patrol-sounds "Stepped landing warning": while a boat's squad rows in (DOCKED, ROWING_IN) the same
## chip shows steadily at the bearing of the LANDING cell from the viewer, with a row of pips under
## it, one per step of PatrolCueTuning.step_fractions; the pips the dinghy's synced row (dinghy_t) has
## reached are lit. It is the picture of the sound PatrolCues plays: the side the squad lands on and
## how close it is, for a player with the sound off. Same band, no new panel, no text.
##
## la-vigilancia: a horizon warning's chip carries the same pips, all lit, one per vigilance level of
## the boat (its synced `vigilance`): none while the island is calm, so the longer the party stays the
## more red dots the coming boat shows. The same picture as the landing's row, nothing new to learn.
##
## letra-entera: the boats are the island's, so nothing shows to a player away from it (at sea, or
## waiting on the next shore).

const BAND_WIDTH: float = 640.0
const BAND_HEIGHT: float = 22.0
## The chip's size, its outline included.
const CHIP_SIZE: Vector2 = Vector2(17.0, 10.0)
## Rows from the band's top to the chip's top.
const MARK_TOP_PX: float = 3.0
## lo-que-viene: the window round the chip and its pips is this much larger, and it keeps this far from the
## view's edges and from the other windows.
const FRAME: StringName = &"HudPanelThin"
const FRAME_PX: float = 2.0
const CLEAR_PX: float = 1.0
## The blink: the chip's colours for BLINK_ON_S, then its outline alone for BLINK_OFF_S (2 Hz); in the
## last FAST_S seconds of the warning, FAST_ON_S and FAST_OFF_S (4 Hz).
const BLINK_ON_S: float = 0.3
const BLINK_OFF_S: float = 0.2
const FAST_S: float = 5.0
const FAST_ON_S: float = 0.15
const FAST_OFF_S: float = 0.1
const BEAT_EPSILON_S: float = 0.0001
## The kit's chips, named by the theme (`HudHorizon/icons/...`) so the art rules find them in use.
const ICON_TYPE: StringName = &"HudHorizon"
const DAY_ICON: StringName = &"boat_chip_day"
const NIGHT_ICON: StringName = &"boat_chip_night"
const OUTLINE_ICON: StringName = &"boat_chip_outline"
## The bearing, in degrees from straight up, that reaches the band's edge.
const EDGE_BEARING_DEG: float = 90.0
## A landing mark's pips: each PIP_SIZE, PIP_GAP_PX apart, PIP_DROP_PX under the chip, centred on it.
const PIP_SIZE: Vector2 = Vector2(4.0, 4.0)
const PIP_GAP_PX: float = 1.0
const PIP_DROP_PX: float = 1.0
## A pip the dinghy has reached, whole in the HUD kit's warning red, and the line round one it has not, which is hollow
## (sin-fiarse-del-color: red and grey are one colour to whoever sees no red).
const PIP_LIT_COLOR: Color = Color(0.85, 0.34, 0.39, 1.0)
const PIP_DIM_COLOR: Color = Color(0.42, 0.45, 0.52, 1.0)
## What `landing_step` answers for a mark that is a horizon warning, not a landing.
const NOT_A_LANDING: int = -2

## The run's session (its boats and its viewing player), or null.
var session: CoopSession = null
## The peer whose view this is.
var local_peer: int = CoopSession.HOST_ID
## Nothing is drawn while a screen is shown over the run.
var screen_shown: bool = false
## This peer's day phase; tests replace it.
var phase_source: Callable = func() -> DataEnums.DayPhase: return WeatherManager.phase()
## The top HUD windows on show, in HUD pixels, which a chip slides clear of.
var avoid: Callable = func() -> Array[Rect2]: return []
# Each mark on show: its rect in HUD pixels, whether it is the day's hull and whether it shows its colours.
var _rects: Array[Rect2] = []
var _hulls: Array[bool] = []
var _lit: Array[bool] = []
# patrol-sounds: each mark's landing step (NOT_A_LANDING for a horizon mark) and the landing's step count.
var _steps: Array[int] = []
# la-vigilancia: each mark's vigilance pips (0 for a landing mark).
var _vigil: Array[int] = []
## The landing warning's steps; loaded on first use unless a test sets it.
var cue_tuning: PatrolCueTuning = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	position = Vector2.ZERO
	size = Vector2(BAND_WIDTH, BAND_HEIGHT)


func _process(_delta: float) -> void:
	tick()


## Follows the boats of `run_session` from now on, seen from `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	tick()


## Places the marks for this frame.
func tick() -> void:
	var had: bool = not _rects.is_empty()
	_rects.clear()
	_hulls.clear()
	_lit.clear()
	_steps.clear()
	_vigil.clear()
	if not screen_shown and is_instance_valid(session) and not session.off_island(local_peer):
		var phase: DataEnums.DayPhase = phase_source.call()
		var viewer: PlayerBody = session.body(local_peer)
		var eye: Vector2 = viewer.global_position if viewer != null else Vector2.ZERO
		for node: Node in session.entities.get_children():
			var boat := node as Creature
			if boat == null or boat.is_queued_for_deletion() or not boat.is_patrol():
				continue
			var hull: bool = not boat.data.patrol.searchlight_phases.has(phase)
			if LandingWarning.rowing_in(boat):
				# patrol-sounds: the squad is rowing in; the chip marks the landing and counts its steps.
				_rects.append(_place(LandingWarning.landing_px(boat.landing) - eye, pip_count()))
				_hulls.append(hull)
				_lit.append(true)
				_steps.append(LandingWarning.step_at(boat.dinghy_t, _cue_tuning().step_fractions))
				_vigil.append(0)
				continue
			if boat.state_id != PatrolRoute.State.HORIZON:
				continue
			var view: PatrolView = boat.view()
			if not view.valid:
				continue
			_rects.append(_place(view.start_px() - eye, maxi(boat.vigilance, 0)))
			_hulls.append(hull)
			_lit.append(chip_lit(boat.route_t, boat.data.patrol.horizon_warning_s))
			_steps.append(NOT_A_LANDING)
			_vigil.append(maxi(boat.vigilance, 0))
	# el-paso-parejo: with nothing on the band before or now there is nothing to draw again.
	if had or not _rects.is_empty():
		queue_redraw()


## How many marks show.
func mark_count() -> int:
	return _rects.size()


## Mark `index`'s rect in HUD pixels.
func mark_rect(index: int) -> Rect2:
	return _rects[index]


## True when mark `index` is the by-day grey hull, false for the night's lit hull.
func is_hull(index: int) -> bool:
	return _hulls[index]


## True when mark `index` shows its colours now, false while it shows its outline alone.
func is_lit(index: int) -> bool:
	return _lit[index]


## patrol-sounds: true when mark `index` is a squad rowing in, false for a horizon warning.
func is_landing(index: int) -> bool:
	return _steps[index] != NOT_A_LANDING


## The landing step mark `index` has reached (0 is the first; LandingWarning.NO_STEP before it), or
## NOT_A_LANDING for a horizon warning.
func landing_step(index: int) -> int:
	return _steps[index]


## How many of mark `index`'s pips are lit: the steps the dinghy has reached; 0 for a horizon warning.
func lit_pips(index: int) -> int:
	return maxi(_steps[index] + 1, 0)


## How many pips a landing mark has: the landing warning's step count.
func pip_count() -> int:
	return _cue_tuning().step_count()


## la-vigilancia: how many vigilance pips mark `index` shows (all lit): the boat's level for a horizon
## warning, 0 for a landing.
func vigil_pips(index: int) -> int:
	return _vigil[index]


## How many pips mark `index` shows in all: a landing's steps, else its vigilance pips.
func row_count(index: int) -> int:
	return pip_count() if is_landing(index) else vigil_pips(index)


## How wide a row of `count` pips is.
static func row_px(count: int) -> float:
	return count * PIP_SIZE.x + maxf(count - 1, 0) * PIP_GAP_PX


## Pip `pip` of mark `index`, in HUD pixels: a row under the chip, centred on it and kept in the band.
func pip_rect(index: int, pip: int) -> Rect2:
	var row_w: float = row_px(row_count(index))
	var chip: Rect2 = _rects[index]
	var left: float = roundf(chip.get_center().x - row_w / 2.0)
	left = clampf(left, global_position.x + edge_px(), global_position.x + BAND_WIDTH - row_w - edge_px())
	return Rect2(Vector2(left + pip * (PIP_SIZE.x + PIP_GAP_PX), chip.end.y + PIP_DROP_PX), PIP_SIZE)


## The texture mark `index` is drawn with now.
func chip_texture(index: int) -> Texture2D:
	var icon: StringName = OUTLINE_ICON
	if _lit[index]:
		icon = DAY_ICON if _hulls[index] else NIGHT_ICON
	return get_theme_icon(icon, ICON_TYPE)


## Whether a chip shows its colours for a boat `route_t` seconds into its `warning_s` warning: 0.3 s on
## and 0.2 s off, then 0.15 s on and 0.1 s off in the last FAST_S seconds.
static func chip_lit(route_t: float, warning_s: float) -> bool:
	if HurtCues.reduce_flashes:
		return true
	# A clock summed from 0.1 s ticks drifts below a beat's edge: a tenth of a millisecond keeps it on time.
	var t: float = route_t + BEAT_EPSILON_S
	var fast_from: float = warning_s - FAST_S
	if t < fast_from:
		return fposmod(t, BLINK_ON_S + BLINK_OFF_S) < BLINK_ON_S
	return fposmod(t - fast_from, FAST_ON_S + FAST_OFF_S) < FAST_ON_S


## The chip's left edge after sliding from `left` along the band clear of `windows`, to the nearer side of
## each it is over (the far side when the near one leaves the band). Windows with no room for the chip
## between them count as one. `over`: how far what stands under the chip goes past each of its sides.
static func slide(left: float, windows: Array[Rect2], over: float = 0.0) -> float:
	var row: Rect2 = Rect2(0.0, MARK_TOP_PX, BAND_WIDTH, CHIP_SIZE.y).grow_individual(0.0, FRAME_PX, 0.0, FRAME_PX)
	var clear: float = edge_px() + over
	# The stretches of the band where the chip's left edge can't be, from the west.
	var shut: Array[Vector2] = []
	for other: Rect2 in windows:
		if row.intersects(other):
			shut.append(Vector2(other.position.x - clear - CHIP_SIZE.x, other.end.x + clear))
	shut.sort()
	var joined: Array[Vector2] = []
	for stretch: Vector2 in shut:
		if not joined.is_empty() and stretch.x < joined[-1].y:
			joined[-1].y = maxf(joined[-1].y, stretch.y)
		else:
			joined.append(stretch)
	for stretch: Vector2 in joined:
		if left <= stretch.x or left >= stretch.y:
			continue
		var fits_west: bool = stretch.x >= clear
		var fits_east: bool = stretch.y <= BAND_WIDTH - CHIP_SIZE.x - clear
		if fits_west and (not fits_east or left - stretch.x <= stretch.y - left):
			return stretch.x
		return stretch.y if fits_east else left
	return left


## How far a chip keeps from the view's edge or a window: its own window's rim and a pixel.
static func edge_px() -> float:
	return FRAME_PX + CLEAR_PX


## The window round mark `index`: the chip and its row of pips.
func frame_rect(index: int) -> Rect2:
	var rect: Rect2 = _rects[index]
	for pip: int in row_count(index):
		rect = rect.merge(pip_rect(index, pip))
	return rect.grow(FRAME_PX)


## Whether mark `index`'s bow points west: the boat is on the view's east side and comes in.
func faces_west(index: int) -> bool:
	return _rects[index].get_center().x - global_position.x > BAND_WIDTH / 2.0


## The band's x for a point `gap` pixels from the viewer: its bearing from straight up, clamped.
static func bearing_x(gap: Vector2) -> float:
	if gap == Vector2.ZERO:
		return BAND_WIDTH / 2.0
	var bearing: float = rad_to_deg(atan2(gap.x, -gap.y))
	var across: float = clampf(bearing / EDGE_BEARING_DEG, -1.0, 1.0)
	return BAND_WIDTH / 2.0 + across * BAND_WIDTH / 2.0


# The chip centred on the bearing's x at whole pixels, kept inside the band, then slid clear of the top
# windows (asked only when there is a chip to place).
func _place(gap: Vector2, pips: int) -> Rect2:
	var windows: Array[Rect2] = []
	windows.assign(avoid.call())
	var over: float = maxf(ceilf((row_px(pips) - CHIP_SIZE.x) / 2.0), 0.0)
	var left: float = clampf(roundf(bearing_x(gap) - CHIP_SIZE.x / 2.0), edge_px(), BAND_WIDTH - CHIP_SIZE.x - edge_px())
	left = slide(left, windows, over)
	return Rect2(Vector2(left, MARK_TOP_PX) + global_position, CHIP_SIZE)


func _cue_tuning() -> PatrolCueTuning:
	if cue_tuning == null:
		cue_tuning = load(PatrolCueTuning.STANDARD_PATH) as PatrolCueTuning
	return cue_tuning


func _draw() -> void:
	for i: int in _rects.size():
		var rect := Rect2(_rects[i].position - global_position, _rects[i].size)
		var frame: Rect2 = frame_rect(i)
		draw_style_box(get_theme_stylebox(&"panel", FRAME), Rect2(frame.position - global_position, frame.size))
		var chip: Texture2D = chip_texture(i)
		if chip != null:
			# A negative width draws the picture mirrored on the same rect.
			draw_texture_rect(chip, Rect2(rect.position, Vector2(-rect.size.x if faces_west(i) else rect.size.x, rect.size.y)), false)
		var landing: bool = is_landing(i)
		for pip: int in row_count(i):
			var dot := pip_rect(i, pip)
			dot.position -= global_position
			var inks: Array[Color] = pip_inks(not landing or pip < lit_pips(i))
			draw_rect(dot, inks[0])
			draw_rect(dot.grow(-1.0), inks[1])


## A pip's line and its middle: whole when `lit`, hollow when not.
static func pip_inks(lit: bool) -> Array[Color]:
	var inks: Array[Color] = [PIP_DIM_COLOR, HudStyle.OUTLINE]
	if lit:
		inks = [PIP_LIT_COLOR, PIP_LIT_COLOR]
	return inks
