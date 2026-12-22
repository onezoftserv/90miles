class_name SmokeColumn
extends Node2D
## la-candela-viva (art-pass "Smoke tells the truth"): a column of smoke rising from this node's origin, used by
## every smoke on the island and at sea: puffs are born at its foot one after another, climb in whole pixels,
## grow, lean with the wind the palms lean in, and break up at the top. A puff keeps what it was born with
## (height, life, foot, tone, thinness), so a column grows from the ground up and thins from the ground up. `feeding` off lets the last puffs
## climb out; `finish()` does that and frees the node. One draw of a few small pictures, redrawn ten times a
## second and only while it is on the screen. No dice: a puff's way is a function of its number. Drawing only.

enum Tone {
	PALE,
	DARK,
	RED,
	WHITE,
}

const PUFFS: Array[StringName] = [&"puff_pale", &"puff_dark", &"puff_red", &"puff_white"]
## How often it is drawn again.
const STEP_S: float = 0.1
## Up to these shares of its life a puff is each of its pictures: four growing, then broken, then specks.
const GROWS_AT: PackedFloat32Array = [0.12, 0.3, 0.54, 0.78, 0.9]
## The climb: the puffs start close together and part as they rise.
const CLIMB_POWER: float = 1.3
## The bend that travels up the column, in pixels each side at the top.
const SWAY_PX: float = 2.0
const SWAY_TURNS: float = 0.4
## A full wind carries the top this share of the height to its side, and lets it climb this much less.
const LEAN_SHARE: float = 0.75
const LEAN_DROP: float = 0.25
## Drawn with no puff in the air: nothing is drawn again until there is one.
const NOTHING: int = -2
## Off the screen by more than this it is not drawn.
const MARGIN_PX: float = 24.0

## One puff, with what it was born with.
class Puff:
	extends RefCounted
	var born_s: float = 0.0
	var number: int = 0
	var tone: Tone = Tone.PALE
	var thin: int = 0
	var height_px: float = 0.0
	var life_s: float = 1.0
	var foot: Vector2 = Vector2.ZERO

## What new puffs are: their tone, how high they climb, how many hang in the air at once, the seconds one
## lasts, and how many of the growing pictures they are held back by (1 or 2: a thin column).
var tone: Tone = Tone.PALE
var height_px: float = 20.0
var count: int = 3
var life_s: float = 2.4
var thin: int = 0
## Where they are born, from this node.
var foot: Vector2 = Vector2.ZERO
## New puffs are born.
var feeding: bool = true
## The wind's lean now: 1 full to the east, -1 full to the west. Read from the palms' unless `own_wind`.
var lean: float = 0.0
var own_wind: bool = false

# The puffs in the air, oldest first.
var _air: Array[Puff] = []
var _clock_s: float = 0.0
var _due_s: float = 0.0
var _born: int = 0
var _shown_step: int = -1
var _ending: bool = false


func _init() -> void:
	add_to_group(&"art_view")


func _process(delta: float) -> void:
	step(delta)


## `delta` seconds on.
func step(delta: float) -> void:
	_clock_s += delta
	while feeding and _due_s <= _clock_s:
		_bear(_due_s)
		_due_s += life_s / float(maxi(count, 1))
	if not feeding:
		_due_s = _clock_s
	for i: int in range(_air.size() - 1, -1, -1):
		if _clock_s - _air[i].born_s >= _air[i].life_s:
			_air.remove_at(i)
	if _air.is_empty() and not feeding:
		if _ending:
			queue_free()
		elif _shown_step != NOTHING:
			_shown_step = NOTHING
			queue_redraw()
		return
	var now: int = floori(_clock_s / STEP_S)
	if now == _shown_step:
		return
	_shown_step = now
	if not own_wind:
		lean = wind_at(global_position)
	queue_redraw()


## The next puff is born now, whatever was left to wait for it: a puff that says something happened.
func puff_now() -> void:
	_due_s = _clock_s


## No more puffs; the last ones climb out, then the node is gone.
func finish() -> void:
	feeding = false
	_ending = true


## A column of its own with the puffs of this one, which climb out by themselves: for smoke whose fire is freed.
## Null when no puff hangs in the air. The caller gives it a parent.
func last_puffs() -> SmokeColumn:
	if _air.is_empty():
		return null
	var last := SmokeColumn.new()
	last._air.assign(_air)
	last._clock_s = _clock_s
	last.lean = lean
	last.own_wind = own_wind
	last.height_px = height_px
	last.finish()
	return last


## How many puffs hang in the air.
func puffs() -> int:
	return _air.size()


## How high the highest puff hangs now, in pixels over the foot.
func reach_px() -> float:
	var best: float = 0.0
	for puff: Puff in _air:
		best = maxf(best, -puff_at((_clock_s - puff.born_s) / puff.life_s, puff.height_px, puff.number, lean).y)
	return best


## The wind's lean at `at`: the palms' own (PalmWind), 1 for a crown leaning its whole lean to the east.
static func wind_at(at: Vector2) -> float:
	var art: ArtTuning = ArtTuning.standard()
	if art.palm_lean_rad <= 0.0:
		return 0.0
	return clampf(PalmWind.skew_now(PalmWind.cell_of(at), art) / art.palm_lean_rad, -1.5, 1.5)


## Where puff number `number`, `share` of its life gone, hangs over the foot: whole pixels, up the screen.
static func puff_at(share: float, height: float, number: int, wind: float) -> Vector2:
	var t: float = clampf(share, 0.0, 1.0)
	var climb: float = height * (1.0 - LEAN_DROP * minf(absf(wind), 1.0)) * pow(t, CLIMB_POWER)
	var bend: float = SWAY_PX * t * sin(TAU * (SWAY_TURNS * t + float(number) * 0.29))
	return Vector2(bend + wind * height * LEAN_SHARE * t * t, -climb).round()


## The picture of a puff `share` of its life gone, held back by `thinness` of the growing ones.
static func puff_frame(share: float, thinness: int) -> int:
	var frame: int = 0
	while frame < GROWS_AT.size() and share >= GROWS_AT[frame]:
		frame += 1
	return mini(frame, 3 - clampi(thinness, 0, 3)) if frame < 4 else frame


func _draw() -> void:
	if not _on_screen():
		return
	for puff: Puff in _air:
		var share: float = (_clock_s - puff.born_s) / puff.life_s
		CandelaArt.draw(self, PUFFS[puff.tone], puff_frame(share, puff.thin), puff.foot + puff_at(share, puff.height_px, puff.number, lean))


func _bear(at_s: float) -> void:
	var puff := Puff.new()
	puff.born_s = at_s
	puff.number = _born
	puff.tone = tone
	puff.thin = thin
	puff.height_px = height_px
	puff.life_s = maxf(life_s, STEP_S)
	puff.foot = foot
	_air.append(puff)
	_born += 1


func _on_screen() -> bool:
	if not is_inside_tree():
		return false
	var at: Vector2 = get_global_transform_with_canvas().origin
	var view: Vector2 = get_viewport_rect().size
	return at.x > -MARGIN_PX - height_px and at.x < view.x + MARGIN_PX + height_px and at.y > -MARGIN_PX and at.y < view.y + MARGIN_PX + height_px
