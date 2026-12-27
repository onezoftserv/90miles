class_name WakingBill
extends RefCounted
## al-despertar (ui-shell "What a rest did is said on waking"): what one rest with closed eyes gave and took.
## The world runs up to twenty times as fast meanwhile and the fade covers the bars, so a player gets up with
## five of them somewhere else. This keeps what the body on show had when it lay down and, once it is up, says
## by how much each meter moved for `SHOWN_S`, in the points its bar shows. Read by MetersHud on the peer that
## draws it, from what that peer has synced: nothing is sent for it. It reads, never writes, and draws no random
## numbers. Don't Starve Together's sleeping takes hunger and gives the rest by the tick, over open eyes (wiki
## "Tent"); here nobody saw it, so it is told.

const METERS: Array[DataEnums.Meter] = [DataEnums.Meter.HEALTH, DataEnums.Meter.THIRST, DataEnums.Meter.HUNGER, DataEnums.Meter.ENERGY, DataEnums.Meter.MORALE]
## After getting up, before the bill is made: a client's last meters of the rest are still on their way.
const SETTLE_S: float = 0.3
const SHOWN_S: float = 9.0

var _before: Dictionary[int, float] = {}
var _changes: Dictionary[int, int] = {}
var _wait_s: float = 0.0
var _left_s: float = 0.0
var _dark: bool = false


## One frame of `body`, the one on show, with `delta` seconds of the viewer's own time. `alone_in_the_dark`:
## what MeterWhy found on it. `unread`: something lies over what it says, and its seconds wait.
func step(body: PlayerBody, meters: SurvivalMeters, delta: float, alone_in_the_dark: bool, unread: bool = false) -> void:
	if body == null or meters == null or meters.dead or meters.downed or meters.last_stand:
		reset()
		return
	if body.rest_state != 0 and body.rest_state != PlayerBody.REST_TABLE:
		if _before.is_empty():
			reset()
			for meter: DataEnums.Meter in METERS:
				_before[meter] = meters.value(meter)
		_dark = _dark or alone_in_the_dark
		_wait_s = SETTLE_S
		return
	if not unread:
		_left_s = maxf(_left_s - delta, 0.0)
	if _before.is_empty():
		return
	_wait_s -= delta
	if _wait_s > 0.0:
		return
	_changes.clear()
	for meter: int in _before:
		var change: int = roundi(meters.value(meter as DataEnums.Meter)) - roundi(_before[meter])
		if change != 0:
			_changes[meter] = change
	_before.clear()
	_left_s = SHOWN_S


## The points `meter` moved by in the rest just ended, or 0 with nothing to say of it now.
func change_of(meter: DataEnums.Meter) -> int:
	return _changes.get(meter, 0) if _left_s > 0.0 else 0


## "+43", "-22"; Ánimo lost with no light and nobody near says so: "-12 a oscuras".
func text_of(meter: DataEnums.Meter, words: HudText, locale: String) -> String:
	var change: int = change_of(meter)
	if change == 0:
		return ""
	if meter == DataEnums.Meter.MORALE and change < 0 and _dark:
		return words.line(&"woke_dark", locale) % change
	return "%+d" % change


## Forgets the rest and what it did (another body on show, or this one fell).
func reset() -> void:
	_before.clear()
	_changes.clear()
	_wait_s = 0.0
	_left_s = 0.0
	_dark = false
