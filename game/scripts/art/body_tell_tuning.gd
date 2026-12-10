class_name BodyTellTuning
extends Resource
## body-tells: the numbers of the four drawing-only tells (the need a standing body shows, the
## death moment, the heat haze steps and the leak marks), in game/resources/body_tell_tuning.tres.
## Drawing and mix only: nothing here is read by the simulation.

const STANDARD_PATH: String = "res://resources/body_tell_tuning.tres"

## --- Meter idles ---------------------------------------------------------------------------
## A need shows on a standing body once its meter is under this (0 to 100).
@export var thirst_below: float = 35.0
@export var hunger_below: float = 35.0
@export var energy_below: float = 25.0
@export var morale_below: float = 35.0
## Calor shows once it is over this share of the sunstroke level (0 to 1).
@export var heat_share_above: float = 0.6
## A need on show stays at least this long, so two close needs do not swap every frame.
@export var need_hold_s: float = 2.0
## Beats per second of the fanning hand, and of the slow moves (a swallow, a rub, a breath).
@export var fan_hz: float = 3.0
@export var slow_hz: float = 0.8

## --- Death moment --------------------------------------------------------------------------
## Seconds the figure takes to fall, and how long it then lies still.
@export var fall_s: float = 0.35
@export var hold_s: float = 1.5
## How far the Efectos and Ambiente buses drop during the hold, and the fades in and out.
@export var duck_db: float = -12.0
@export var duck_in_s: float = 0.15
@export var duck_out_s: float = 1.2
## Seconds the "go get them" cue lasts for a teammate who went down.
@export var cue_s: float = 6.0
## How many times larger an emphasised pointer is drawn.
@export var cue_scale: float = 2.0
## Bobs per second of the mark over a downed teammate in view.
@export var cue_hz: float = 2.0
## Co-op: seconds the view stays on the local player's own body after they die, before they watch
## a teammate.
@export var view_hold_s: float = 1.5

## --- Heat haze steps -----------------------------------------------------------------------
## The shares of the sunstroke level at which the haze steps up, rising, and each step's alpha and
## how deep its wash reaches in from the screen's edges.
@export var haze_steps: PackedFloat32Array = PackedFloat32Array([0.5, 0.75, 0.9])
@export var haze_alphas: PackedFloat32Array = PackedFloat32Array([0.14, 0.24, 0.36])
@export var haze_edges_px: PackedFloat32Array = PackedFloat32Array([36.0, 56.0, 80.0])
@export var haze_color: Color = Color(0.8745098, 0.44313725, 0.14901961)
## Alpha per second the haze moves by toward its step, so a step is never a flash.
@export var haze_rate: float = 0.25
## The shimmer: how far the wash's inner edge wobbles and how often. Still with reduce flashes on.
@export var shimmer_px: float = 3.0
@export var shimmer_hz: float = 0.6

## --- Leak drip -----------------------------------------------------------------------------
## The most drops drawn beside the raft chip.
@export var leak_marks_max: int = 6
## How far over the leak its drop is drawn, and the drops' colour.
@export var leak_drop_rise_px: float = 15.0
@export var leak_drop_color: Color = Color(0.45, 0.8, 1.0)

static var _standard: BodyTellTuning = null


static func standard() -> BodyTellTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as BodyTellTuning
	return _standard


## The haze step (0 none, up to haze_steps.size()) for Calor at `heat` with sunstroke at `sunstroke_at`.
func haze_step(heat: float, sunstroke_at: float) -> int:
	if sunstroke_at <= 0.0:
		return 0
	var share: float = heat / sunstroke_at
	var step: int = 0
	for i: int in haze_steps.size():
		if share >= haze_steps[i] - 0.000001:
			step = i + 1
	return step


func haze_alpha(step: int) -> float:
	return haze_alphas[step - 1] if step >= 1 and step <= haze_alphas.size() else 0.0


func haze_edge_px(step: int) -> float:
	return haze_edges_px[step - 1] if step >= 1 and step <= haze_edges_px.size() else 0.0
