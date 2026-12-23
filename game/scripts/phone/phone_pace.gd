class_name PhonePace
extends RefCounted
## a-su-paso: how many pictures a second a phone is asked for. All of them are 60. A phone that cannot
## draw them shows some for one turn of its screen and some for two, and the walk trembles: 30, each for
## two turns, look better and heat it less. It is measured in play and not guessed by the phone's model.
## telefono-humilde: at 30 the world too takes its steps 30 times a second, each twice as long, which is most of
## what a weak phone has to work out. And a phone nobody touches is shown 30, whatever it can.

const FULL: int = 60
const EVEN: int = 30
## Fewer than this a second, for SLOW_WINDOWS stretches of WINDOW_S in a row, is a phone that cannot. A
## landing or a first night is one long picture and not a slow phone.
const SLOW_FPS: float = 50.0
const WINDOW_S: float = 2.0
const SLOW_WINDOWS: int = 4
## With no finger, key or gamepad for this long nobody is steering, and an even 30 is not told from 60.
const UNTOUCHED_S: float = 6.0

## "Gastar menos batería".
var saves: bool = false
## Chosen by hand in a copy made to be tried, or 0.
var by_hand: int = 0
# This phone cannot draw 60. It never goes back up in the same launch: a pace that changes is worse than either.
var _slow: bool = false
var _windows: int = 0
var _pictures: int = 0
# When the stretch began, or -1 out of play.
var _began_us: int = -1
var _untouched_s: float = 0.0


func limit() -> int:
	return by_hand if by_hand > 0 else EVEN if saves or _slow or _untouched_s >= UNTOUCHED_S else FULL


## How many steps a second the world takes. In `company` 60: every copy tells the others' time by the number of
## their steps (HostClock, camina-parejo).
func steps(company: bool) -> int:
	return FULL if company else limit()


## `delta` more; `held` while a finger, a key or a gamepad steers.
func pass_time(delta: float, held: bool) -> void:
	_untouched_s = 0.0 if held else minf(_untouched_s + delta, UNTOUCHED_S)


## One picture drawn at `now_us`; `playing` is false under a menu or a load.
func drawn(now_us: int, playing: bool) -> void:
	# At 30 there is nothing to find out.
	if not playing or limit() != FULL:
		_began_us = -1
		_windows = 0
		return
	if _began_us < 0:
		_began_us = now_us
		_pictures = 0
		return
	_pictures += 1
	var passed_s: float = (now_us - _began_us) / 1000000.0
	if passed_s < WINDOW_S:
		return
	_windows = _windows + 1 if _pictures / passed_s < SLOW_FPS else 0
	_began_us = now_us
	_pictures = 0
	_slow = _windows >= SLOW_WINDOWS
