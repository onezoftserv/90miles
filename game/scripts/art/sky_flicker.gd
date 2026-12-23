class_name SkyFlicker
extends RefCounted
## el-tiempo-se-ve-venir: far lightning: the sky lights the whole view twice, quickly and faintly, as the
## thunder of a storm rolls, and never more than twice in a second. No bolt and no danger: a bolt that
## falls near has its own flash (LightningView). Under "Reducir destellos" it never starts. Drawing only.

## The pulses: each step's share of the brightest, `STEP_S` long (0 is dark).
const PULSES: PackedFloat32Array = [1.0, 0.7, 0.0, 0.0, 0.55, 0.3]
const STEP_S: float = 0.034
## At least this long from one flicker to the next.
const REST_S: float = 1.0
## The light comes from the top of the view: each of these bands down it has this share.
const BANDS: PackedFloat32Array = [1.0, 0.75, 0.5]

var _age_s: float = INF


## A flicker starts now, unless the last one is too near or flashes are reduced. Returns whether it did.
func strike() -> bool:
	if HurtCues.reduce_flashes or _age_s < REST_S:
		return false
	_age_s = 0.0
	return true


func step(delta: float) -> void:
	_age_s += maxf(delta, 0.0)


## The light now, 0 to 1.
func light() -> float:
	var step_now: int = floori(_age_s / STEP_S) if is_finite(_age_s) else PULSES.size()
	return PULSES[step_now] if step_now < PULSES.size() and not HurtCues.reduce_flashes else 0.0


## Draws the light over `view` on `on` in `colour`, at `share` of itself.
func draw(on: CanvasItem, view: Rect2, colour: Color, share: float) -> void:
	var now: float = light() * share
	if now <= 0.0:
		return
	var tall: float = ceilf(view.size.y / BANDS.size())
	for band: int in BANDS.size():
		on.draw_rect(Rect2(view.position.x, view.position.y + band * tall, view.size.x, tall), Color(colour, colour.a * now * BANDS[band]))
