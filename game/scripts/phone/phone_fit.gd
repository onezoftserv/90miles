class_name PhoneFit
extends RefCounted
## con-los-dedos: where the game's 640×360 picture and the touch buttons go on a phone's screen. The
## picture keeps a whole-number scale, as on a computer (DisplayFit), in the middle, where that fills the
## screen; the bars a wide phone leaves at its sides hold the buttons. All sizes are in the picture's pixels ("units"): on a
## 6.5 inch phone one is about 0.19 mm, so a finger wants about 40 of them.

const BASE: Vector2 = Vector2(640.0, 360.0)
## Kept free between a button and the screen's edge, beyond the camera hole and the round corners.
const EDGE: float = 6.0
## A bar with this much free holds a column of buttons of its own; they may lean on the picture's margin,
## where the game draws nothing. A 20:9 phone with its camera in the bar has 37.
const WIDE_BAR: float = 36.0
## llena-la-pantalla: many phones are 1200 to 1344 pixels tall, and there a whole number leaves up to a
## fifth of the screen black. With a tenth or more to win, the picture takes all of it.
const WORTH_FILLING: float = 1.1

## The phone's screen in its own pixels, and what its camera hole and corners take at each side.
var screen: Vector2 = BASE
var inset_left: float = 0.0
var inset_right: float = 0.0
## Screen pixels in one of the picture's.
var scale: float = 1.0


func _init(of_screen: Vector2, safe: Rect2 = Rect2()) -> void:
	screen = of_screen
	scale = best_scale(of_screen)
	if safe.has_area():
		inset_left = maxf(0.0, safe.position.x) / scale
		inset_right = maxf(0.0, of_screen.x - safe.end.x) / scale


static func best_scale(on_screen: Vector2) -> float:
	var whole: int = DisplayFit.best_scale(Vector2i(on_screen))
	var most: float = minf(on_screen.x / BASE.x, on_screen.y / BASE.y)
	return most if most >= whole * WORTH_FILLING else float(whole)


## Whether each of the picture's pixels is as many of the screen's as the next.
func is_whole() -> bool:
	return is_equal_approx(scale, roundf(scale))


## The whole screen in units.
func size() -> Vector2:
	return screen / scale


## The picture on the screen, in screen pixels: whole ones, so no row of it is drawn twice as tall.
func picture() -> Rect2:
	var drawn: Vector2 = BASE * scale
	return Rect2(((screen - drawn) / 2.0).floor(), drawn)


## The bar at each side of the picture, in units.
func bar() -> float:
	return picture().position.x / scale


## What an almost square screen leaves over the picture, in units: an open phone that folds, a tablet.
func over_picture() -> float:
	return picture().position.y / scale


func has_bars() -> bool:
	return bar() - maxf(inset_left, inset_right) >= WIDE_BAR


## A point of the screen in units.
func to_units(at: Vector2) -> Vector2:
	return at / scale


## A point of the screen in the picture's pixels.
func to_picture(at: Vector2) -> Vector2:
	return (at - picture().position) / scale


## Where the buttons may reach, in units.
func left() -> float:
	return inset_left + EDGE


func right() -> float:
	return size().x - inset_right - EDGE


func bottom() -> float:
	return size().y - EDGE
