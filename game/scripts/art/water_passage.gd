class_name WaterPassage
extends RefCounted
## del-agua-a-la-balsa (art-pass "Into the water and out of it"): a body's way between the dry and the water, as
## it is drawn: the arc off a deck, the plunge and the head that comes up again, the climb over the edge and the
## walk to its place aboard, wading, ducking under. One a look, told each frame where the body is and what it is
## in (`step`); it answers how far from the body the figure is drawn (`lag`), how deep it stands (`sink`) and
## what stands in for its pose (`figure`). It holds no node, moves no body and sends nothing: every peer works
## the same out of what it already has, and one who first sees a body in the water is shown no fall.

## What a body is in.
enum In {DRY, WATER, UNDER, NOWHERE}
## Where it goes in from or comes out to: ground, a cliff, a hull it can fall off, a hull that has just sunk.
enum By {GROUND, CLIFF, HULL, WRECK}
enum Act {NONE, FALL, PLUNGE, RISE, HEAVE, BOARD, DUCK}
## What is drawn in place of the pose: the pose itself, a figure on its feet, one with its arms thrown up, one on
## its knees, a swimmer, nothing.
enum Figure {POSE, UPRIGHT, TOTTER, FLAIL, KNEEL, SWIM, NOTHING}

## A figure's sink from which it is a swimmer's and no longer a wader's.
const SWIMS_FROM: float = WaterTuning.SWIM_SINK - 1.0
## A figure that comes out of the water from deeper than this has to climb.
const CLIMBS_FROM: float = 7.0
## The shares of a heave at which its chest is up at the edge and its knees are on it.
const HEAVE_UP: float = 0.3
const HEAVE_OVER: float = 0.55
## How much quicker a body gets up once its player already walks on.
const HURRY: float = 2.0


## One frame of a body, as its look reads it.
class Moment:
	extends RefCounted
	## Where it is in the world, and what it is in.
	var at: Vector2 = Vector2.ZERO
	var is_in: In = In.DRY
	var by: By = By.GROUND
	## How deep it stands there (WadeDepth), for a body in the water.
	var depth: int = WaterTuning.SWIM_SINK
	## The place on the edge of the hull it climbs, nearest to it.
	var edge: Vector2 = Vector2.ZERO
	## Whether it holds on to a hull now to climb it, or is being pulled out.
	var hauling: bool = false
	## Whether nothing is known of how it came here: it is drawn as it is.
	var put: bool = false
	## The way it pushes off the edge it stands at (ZERO: it does not).
	var pushing: Vector2 = Vector2.ZERO


var tuning: WaterTuning = null
var act: Act = Act.NONE
var act_s: float = 0.0
var lag: Vector2 = Vector2.ZERO
var sink: float = 0.0
var figure: Figure = Figure.POSE
## Seconds since it came out of the water (INF: it has not).
var dry_s: float = INF
## What began or happened in the last step, for the marks on the water and the sounds.
var plunged: bool = false
var surfaced: bool = false
var ducked: bool = false
var climbed: bool = false
var waded_out: bool = false
## The bottom went from under a wader: it swims from here.
var swam_off: bool = false
## How hard the plunge was: true from a hull or a cliff.
var hard: bool = false

var _was: In = In.NOWHERE
var _by: By = By.GROUND
var _at: Vector2 = Vector2.ZERO
var _from: Vector2 = Vector2.ZERO
var _edge: Vector2 = Vector2.ZERO
var _from_sink: float = 0.0
var _haul_s: float = 0.0
var _push_s: float = 0.0
var _deepest: float = 0.0


func _init(with: WaterTuning = null) -> void:
	tuning = with if with != null else WaterTuning.standard()


## One frame, `delta` seconds after the last.
func step(delta: float, now: Moment) -> void:
	plunged = false
	surfaced = false
	ducked = false
	climbed = false
	waded_out = false
	swam_off = false
	dry_s += delta
	if now.put or now.is_in == In.NOWHERE or _was == In.NOWHERE or now.at.distance_to(_at) > tuning.far_px:
		_settle(now)
		return
	if now.is_in != _was:
		_turn(now, drawn())
	var walks_on: bool = boarding() and now.at.distance_to(_at) > 0.1
	_at = now.at
	_was = now.is_in
	_haul_s = _haul_s + delta if now.hauling and now.is_in == In.WATER else 0.0
	_push_s = _push_s + delta if now.pushing != Vector2.ZERO and now.is_in == In.DRY else 0.0
	act_s += delta * (HURRY if walks_on else 1.0)
	_run(delta, now)
	lag = lag.round()


## se-te-ve-en-el-cuerpo: a body that lay in the water is on its own feet again: where it swims, its head comes up as
## after a plunge.
func come_up() -> void:
	if _was == In.WATER and sink >= SWIMS_FROM and act == Act.NONE:
		surfaced = true
		_begin(Act.RISE)
		_rise()


## Where the figure was last drawn: known here, because its body may have been put somewhere else since.
func drawn() -> Vector2:
	return _at + lag


## Whether the figure is cut at the water line.
func wet() -> bool:
	return sink > 0.0


## Whether it is in the air, over whatever is under it.
func aloft() -> bool:
	return act == Act.FALL


## Whether it climbs over an edge, or walks from it to its place.
func boarding() -> bool:
	return act == Act.HEAVE or act == Act.BOARD


## How far the figure is drawn from its body by going somewhere (not by leaning or reaching): what it faces by.
func way() -> Vector2:
	return Vector2.ZERO if act == Act.NONE else lag


## Whether it holds on to a hull and pulls itself up now.
func hauling() -> bool:
	return act == Act.NONE and _haul_s > 0.0


## Whether it stands in the shallows with its legs in the water.
func wading() -> bool:
	return act == Act.NONE and _was == In.WATER and sink < SWIMS_FROM and _haul_s <= 0.0


# No way to show: the body was put here, or is first seen here.
func _settle(now: Moment) -> void:
	_at = now.at
	_was = now.is_in
	lag = Vector2.ZERO
	sink = float(now.depth) if now.is_in == In.WATER else 0.0
	_deepest = sink
	_haul_s = 0.0
	_push_s = 0.0
	dry_s = INF
	_begin(Act.NONE)
	figure = _standing_figure()


func _begin(next: Act) -> void:
	act = next
	act_s = 0.0


# What it is in has changed: what is shown of the way.
func _turn(now: Moment, from: Vector2) -> void:
	if (act == Act.FALL or act == Act.PLUNGE) and now.is_in != In.DRY:
		# On its way down already: what it does there shows once it is there.
		return
	_from = from
	_from_sink = sink
	_edge = now.edge
	_by = now.by
	match now.is_in:
		In.WATER:
			_deepest = 0.0
			if _was == In.UNDER:
				surfaced = true
				_begin(Act.RISE)
			elif now.by != By.GROUND or now.depth >= WaterTuning.SWIM_SINK:
				hard = now.by != By.GROUND
				_begin(Act.FALL)
			else:
				lag = Vector2.ZERO
				_begin(Act.NONE)
		In.UNDER:
			if _was == In.DRY and now.by != By.GROUND:
				# Under from the first instant: it still goes over the edge.
				hard = true
				_begin(Act.FALL)
				return
			ducked = true
			lag = Vector2.ZERO
			_begin(Act.DUCK)
		In.DRY:
			dry_s = 0.0
			if now.by == By.HULL or sink >= CLIMBS_FROM:
				climbed = true
				_begin(Act.HEAVE)
			else:
				waded_out = _deepest > 3.0
				if not waded_out:
					dry_s = INF
				lag = Vector2.ZERO
				_begin(Act.NONE)


func _run(delta: float, now: Moment) -> void:
	match act:
		Act.FALL:
			_fall(now)
		Act.PLUNGE:
			_plunge(now)
		Act.RISE:
			_rise()
		Act.HEAVE:
			_heave(now)
		Act.BOARD:
			_board(now)
		Act.DUCK:
			lag = Vector2.ZERO
			sink = lerpf(_from_sink, float(WaterTuning.UNDER), minf(act_s / maxf(tuning.duck_s, 0.01), 1.0))
			figure = Figure.SWIM if act_s < tuning.duck_s else Figure.POSE
			if act_s >= tuning.duck_s and now.is_in != In.UNDER:
				_begin(Act.NONE)
		_:
			_stand(delta, now)


# Through the air: along to where the body is, up a little and down into the water.
func _fall(now: Moment) -> void:
	var long_s: float = tuning.fall_s
	var hop: float = tuning.hop_px
	var high: float = 0.0
	match _by:
		By.GROUND:
			long_s = tuning.step_off_s
			hop = tuning.step_off_px
		By.CLIFF:
			long_s = tuning.cliff_s
			hop = tuning.step_off_px
			high = tuning.cliff_px
		By.WRECK:
			# The planks went from under it: there is nothing to go up from.
			long_s = tuning.step_off_s * 0.5
			hop = 0.0
	var share: float = minf(act_s / maxf(long_s, 0.01), 1.0)
	lag = (_from - now.at) * (1.0 - share)
	# A thrown body rises to the first third of its way and then drops faster and faster.
	sink = -roundf(hop * (1.0 - pow(share / 0.36 - 1.0, 2.0)) if share < 0.36 else hop * (1.0 - pow((share - 0.36) / 0.64, 2.0)))
	sink -= roundf(high * (1.0 - share * share))
	figure = Figure.FLAIL
	if share >= 1.0:
		lag = Vector2.ZERO
		sink = 0.0
		plunged = true
		_begin(Act.PLUNGE)


# Down through the line, out of sight, and up.
func _plunge(now: Moment) -> void:
	lag = Vector2.ZERO
	sink = roundf(act_s * tuning.plunge_px_s)
	figure = Figure.FLAIL
	if sink < float(WaterTuning.UNDER):
		return
	sink = float(WaterTuning.UNDER)
	figure = Figure.NOTHING
	if act_s >= float(WaterTuning.UNDER) / maxf(tuning.plunge_px_s, 1.0) + tuning.under_s:
		if now.is_in == In.UNDER:
			# It stays down.
			_begin(Act.DUCK)
			act_s = tuning.duck_s
			return
		surfaced = true
		_begin(Act.RISE)
		_rise()


func _rise() -> void:
	lag = Vector2.ZERO
	figure = Figure.SWIM
	var index: int = floori(act_s / maxf(tuning.bob_step_s, 0.01))
	if index >= tuning.bob.size():
		sink = float(WaterTuning.SWIM_SINK)
		_begin(Act.NONE)
		return
	sink = float(WaterTuning.SWIM_SINK + tuning.bob[index])


# Up on its arms at the edge, over it, and a moment on its knees there.
func _heave(now: Moment) -> void:
	var share: float = minf(act_s / maxf(tuning.heave_s, 0.01), 1.0)
	var up: float = clampf(share / HEAVE_UP, 0.0, 1.0)
	var over: float = clampf((share - HEAVE_UP) / (HEAVE_OVER - HEAVE_UP), 0.0, 1.0)
	var edge: Vector2 = _edge if _by == By.HULL else now.at
	lag = _from.lerp(edge, over) - now.at
	sink = roundf(lerpf(minf(_from_sink, float(WaterTuning.SWIM_SINK)), 3.0, up)) if over <= 0.0 else roundf(lerpf(3.0, 0.0, over))
	figure = Figure.SWIM if over <= 0.0 else Figure.KNEEL
	if share >= 1.0:
		_from = edge
		_begin(Act.BOARD)


# From the edge to where the body already is, on its feet.
func _board(now: Moment) -> void:
	sink = 0.0
	figure = Figure.POSE
	var way: float = _from.distance_to(now.at)
	var long_s: float = minf(way / maxf(tuning.walk_px_s, 1.0), tuning.walk_most_s)
	if act_s >= long_s:
		lag = Vector2.ZERO
		_begin(Act.NONE)
		return
	lag = (_from - now.at) * (1.0 - act_s / long_s)


# On its feet or swimming: as deep as the water is, no faster than the bottom falls away.
func _stand(delta: float, now: Moment) -> void:
	lag = Vector2.ZERO
	if _push_s > tuning.totter_from_s and not tuning.totter.is_empty():
		# On the edge with its weight already over it.
		lag = now.pushing * tuning.totter[floori((_push_s - tuning.totter_from_s) / maxf(tuning.totter_step_s, 0.01)) % tuning.totter.size()]
		sink = 0.0
		figure = Figure.TOTTER
		return
	if _haul_s > 0.0:
		# Up against the side, as far as an arm reaches.
		lag = (now.edge - now.at).limit_length(tuning.reach_px) * minf(_haul_s / 0.2, 1.0)
	var deep: float = float(now.depth) if now.is_in == In.WATER else 0.0
	if _haul_s > 0.0 and not tuning.haul.is_empty():
		deep -= float(tuning.haul[floori(_haul_s / maxf(tuning.haul_step_s, 0.01)) % tuning.haul.size()])
	var waded: bool = sink < SWIMS_FROM
	sink = move_toward(sink, deep, delta * tuning.wade_px_s)
	swam_off = waded and sink >= SWIMS_FROM and _haul_s <= 0.0
	_deepest = maxf(_deepest, sink)
	figure = _standing_figure()


func _standing_figure() -> Figure:
	if _was != In.WATER:
		return Figure.POSE
	# One that hangs on a hull bobs out of the water as it pulls, but has nothing under its feet.
	return Figure.UPRIGHT if sink < SWIMS_FROM and _haul_s <= 0.0 else Figure.POSE


## How far down the figure is drawn, in whole pixels.
func sink_px() -> int:
	return roundi(sink)
