class_name DisplayFit
extends RefCounted
## ui-shell "Display scaling": the game draws its 640×360 view at a whole-number scale (the
## project's integer stretch). These pick that scale and the window size for it, as Shattered
## Pixel Dungeon picks its zoom from the window (ideas only; no code taken).

const BASE_SIZE: Vector2i = Vector2i(640, 360)
## como-un-extrano: the least scale the letters read well at on a laptop.
const GOOD_SCALE: int = 2


## The largest whole-number scale at which `base` fits `area`, at least 1.
static func best_scale(area: Vector2i, base: Vector2i = BASE_SIZE) -> int:
	return maxi(1, mini(floori(float(area.x) / base.x), floori(float(area.y) / base.y)))


## The window's scale: `fixed` (1 to 4) when set, the best fit when 0, never larger than fits. A picture that
## would push a title bar of `bar` px off the screen gives up one step, down to GOOD_SCALE (como-un-extrano).
static func window_scale(fixed: int, usable: Vector2i, bar: int = 0) -> int:
	var best := best_scale(usable)
	if best > GOOD_SCALE and window_size(best).y + bar > usable.y:
		best -= 1
	return best if fixed <= 0 else mini(fixed, best)


## ultima-vuelta: whether the picture is still fitted to a size the window (`real`) no longer has.
static func is_misfit(fitted: Vector2i, real: Vector2i) -> bool:
	return real.x > 0 and real.y > 0 and fitted != real


static func window_size(scale: int, base: Vector2i = BASE_SIZE) -> Vector2i:
	return base * maxi(scale, 1)


## como-un-extrano: whether a game opened for the first time does better on the whole screen: the taskbar
## and a title bar of `bar` px leave no room for a window of GOOD_SCALE, and the screen by itself does. A
## 1366×768 laptop is one.
static func wants_whole_screen(screen: Vector2i, usable: Vector2i, bar: int) -> bool:
	return best_scale(screen) >= GOOD_SCALE and best_scale(usable - Vector2i(0, bar)) < GOOD_SCALE


## como-un-extrano: where the picture of a window of `size` goes in `usable` so that it is centred with its
## title bar and the bar can be seen. With no room for both the picture is whole and the bar is lost.
static func window_corner(usable: Rect2i, size: Vector2i, bar: int) -> Vector2i:
	var corner := usable.position + (usable.size - size) / 2
	if size.y + bar <= usable.size.y:
		corner.y = usable.position.y + bar + (usable.size.y - bar - size.y) / 2
	return corner
