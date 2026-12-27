class_name ChipCue
extends Node
## la-pantalla-responde (ui-shell "The raft's bar takes a blow", design D6): what the raft's chip does
## when what it shows changes, in the body's own grammar (MeterBar): a blow of HurtCueTuning's
## `change_margin` or more leaves its lost part in alert red, held and then drained, and shakes the
## window; a slow leak only trails; a repair shows its gained part in green for a moment; a fitting just
## put on drops into its place, sun yellow for as long. The words and the bar's fill are the true value
## all the time. Another vessel, another maximum or a chip that was hidden is no change. With "Reducir
## destellos" nothing shakes. It hangs from the chip and rests when nothing changed.

## The lost part over a red fill reads in cream, or it would not be seen.
const LOST_ON_RED: Color = HudStyle.CREAM
const GAIN_COLOR: Color = HudStyle.GREEN
const FRESH_COLOR: Color = HudStyle.SUN
## A new pip falls this far, a pixel each HudPop.STEP_S.
const PIP_DROP_PX: float = 2.0

var trail: LossTrail = LossTrail.new()
var _bar: Control
var _pips: Control
var _value: float = 0.0
var _gain_from: float = 0.0
var _gain_left_s: float = 0.0
var _fresh: Array[StringName] = []
var _fresh_age_s: float = -1.0


func _init(bar: Control, pips: Control) -> void:
	_bar = bar
	_pips = pips
	set_process(false)


## The chip shows `now` where it showed `before` (null: it was hidden). Returns how much a blow took,
## or 0.
func see(before: RaftReadout, now: RaftReadout) -> float:
	_value = now.value
	if before == null or not HudPop.only_digits_moved(before.label, now.label):
		_forget()
		return 0.0
	_fresh = now.fittings.filter(func(id: StringName) -> bool: return not before.fittings.has(id))
	_fresh_age_s = -1.0 if _fresh.is_empty() else 0.0
	if not is_equal_approx(before.maximum, now.maximum):
		trail.clear()
		_gain_left_s = 0.0
		set_process(_fresh_age_s >= 0.0)
		return 0.0
	var margin: float = HurtCues.tuning().change_margin
	var lost: float = before.value - now.value
	if lost > 0.0:
		trail.lose(before.value, lost >= margin)
		_gain_left_s = 0.0
	elif -lost >= margin:
		_gain_from = before.value
		_gain_left_s = HurtCues.tuning().gain_hold_s
	set_process(true)
	return lost if lost >= margin else 0.0


## Draws the lost or the gained part of a bar `width` wide and `height` tall at `top`, over its fill.
func draw_part(readout: RaftReadout, top: float, width: float, height: float) -> void:
	var from: float = roundf(width * readout.ratio())
	if trail.is_running():
		var to: float = roundf(width * clampf(trail.top(readout.value) / readout.maximum, 0.0, 1.0))
		var lost_color: Color = LOST_ON_RED if readout.color() == HudStyle.ALERT else HurtCues.tuning().loss_color
		if to > from:
			_bar.draw_rect(Rect2(from, top, to - from, height), lost_color)
	elif _gain_left_s > 0.0:
		var gained: float = roundf(width * clampf(_gain_from / readout.maximum, 0.0, 1.0))
		if from > gained:
			_bar.draw_rect(Rect2(gained, top, from - gained, height), GAIN_COLOR)


## How far over its place the pip of `id` is drawn, and its colour now.
func pip_rise(id: StringName) -> float:
	return maxf(PIP_DROP_PX - floorf(_fresh_age_s / HudPop.STEP_S + 0.01), 0.0) if is_fresh(id) else 0.0


func is_fresh(id: StringName) -> bool:
	return _fresh_age_s >= 0.0 and _fresh.has(id)


func _forget() -> void:
	trail.clear()
	_gain_left_s = 0.0
	_fresh_age_s = -1.0
	set_process(false)


func _process(delta: float) -> void:
	step(delta)


## One frame of the cues.
func step(delta: float) -> void:
	var redraw: bool = trail.step(delta, _value)
	if _gain_left_s > 0.0:
		_gain_left_s -= delta
		redraw = redraw or _gain_left_s <= 0.0
	if redraw:
		_bar.queue_redraw()
	if _fresh_age_s >= 0.0:
		_fresh_age_s += delta
		if _fresh_age_s >= HurtCues.tuning().gain_hold_s:
			_fresh_age_s = -1.0
		_pips.queue_redraw()
	set_process(trail.is_running() or _gain_left_s > 0.0 or _fresh_age_s >= 0.0)
