class_name PhoneEdges
extends RefCounted
## el-borde-es-tuyo: on most phones a finger that slides in from the left or right edge means "back". The stick
## is by one edge and the buttons by the other, so a thumb that walks could open the menu. While somebody plays
## on the glass this asks Android to leave both edges to the game; in a menu they are the phone's again.
##
## With the bars out of sight, as the game has them, Android gives an app the whole of both edges, and not only
## 200 dp of them (View.setSystemGestureExclusionRects, since Android 10; an older phone has no such gesture).

const KEEP: StringName = &"setSystemGestureExclusionRects"
const RECT: String = "android.graphics.Rect"
const LIST: String = "java.util.ArrayList"
## How far in from each edge, in the picture's pixels: Android's own gesture starts in less.
const WIDE: float = 40.0

## Hands the areas over, in the screen's pixels. Tests answer it.
var tell: Callable = _tell_the_phone
var _told: Array[Rect2i] = []


## The two edges of the glass `fit` measures, or none.
func keep(fit: PhoneFit, playing: bool) -> void:
	var areas: Array[Rect2i] = []
	if playing:
		var wide: int = roundi(WIDE * fit.scale)
		var tall: int = int(fit.screen.y)
		areas = [Rect2i(0, 0, wide, tall), Rect2i(int(fit.screen.x) - wide, 0, wide, tall)]
	if areas == _told:
		return
	_told = areas
	tell.call(areas)


# Asked for by name, as PhoneSurface does. The view is Android's, so its own thread does it.
static func _tell_the_phone(areas: Array[Rect2i]) -> void:
	var parts: Dictionary = PhoneSurface.this_phone()
	if parts.is_empty() or not (parts["view"] as Object).call(&"has_java_method", KEEP):
		return
	var rects: Object = JavaClassWrapper.wrap(RECT)
	var list: Object = JavaClassWrapper.wrap(LIST).call(&"ArrayList")
	for area: Rect2i in areas:
		list.call(&"add", rects.call(&"Rect", area.position.x, area.position.y, area.end.x, area.end.y))
	var view: Object = parts["view"]
	view.call(&"post", (parts["runtime"] as Object).call(&"createRunnableFromGodotCallable", func() -> void: view.call(KEEP, list)))
