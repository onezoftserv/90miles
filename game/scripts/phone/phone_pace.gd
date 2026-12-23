class_name PhonePace
extends RefCounted
## a-su-paso: how many pictures a second a phone is asked for. All of them are 60. A phone that cannot
## draw them shows some for one turn of its screen and some for two, and the walk trembles: 30, each for
## two turns, look better and heat it less. It is measured in play and not guessed by the phone's model.

const FULL: int = 60
const EVEN: int = 30
## Fewer than this a second, for SLOW_WINDOWS stretches of WINDOW_S in a row, is a phone that cannot. A
## landing or a first night is one long picture and not a slow phone.
const SLOW_FPS: float = 50.0
const WINDOW_S: float = 2.0
const SLOW_WINDOWS: int = 4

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


func limit() -> int:
	return by_hand if by_hand > 0 else EVEN if saves or _slow else FULL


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
