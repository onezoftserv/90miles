class_name PhoneSurface
extends RefCounted
## la-pantalla-en-negro: brings the picture back when a phone comes back to the game and shows nothing.
##
## Android throws away what the game draws on when it goes out of sight, and gives it another when it comes
## back. The engine (4.7.2, GLSurfaceView.java) draws in a thread of its own that hears of both once a
## picture. When both come while one long picture is being drawn, it marks the new surface as bad for the fault
## of the old one, and only a surface that goes away takes the mark off: the picture stays black, with the
## game's sound on, until the player leaves again. So this makes it go away and come back.
##
## The game stands still then, since it runs in that same thread, but what is asked of the thread from outside
## it still does: "you are in front again" is one of those. The looking is done from Android's own thread.
## Each function says which of the two runs it.

const RUNTIME: String = "AndroidRuntime"
## No phone that plays the game needs this long for a picture, but for a load; mending one of those shows a
## moment of black.
const LOOK_MS: int = 2000
## How many times it looks after each return.
const LOOKS: int = 4
## From when the thread was told to look again until the new surface.
const SETTLE_MS: int = 150
## android.view.View's.
const VISIBLE: int = 0
const INVISIBLE: int = 4

## {"runtime", "render", "view"}: the engine's way to make an Android errand of a Callable, its picture and the
## Android view that is. Empty off a phone. Tests answer it.
var phone: Callable = _this_phone
## How many pictures have been drawn, and what time it is.
var drawn: Callable = Engine.get_frames_drawn
var now_ms: Callable = Time.get_ticks_msec
## How many times it brought the picture back.
var mended: int = 0

var _runtime: Object = null
var _render: Object = null
var _view: Object = null
var _away: bool = false
# A look is on its way.
var _asked: bool = false
var _looks: int = 0
var _drawn_then: int = 0
var _then_ms: int = 0


## The game is out of sight. The picture's thread.
func left() -> void:
	_away = true


## The game is in front again, whether or not anything is drawn. The picture's thread.
func came_back() -> void:
	_away = false
	var parts: Dictionary = phone.call()
	if parts.is_empty():
		return
	_runtime = parts["runtime"]
	_render = parts["render"]
	_view = parts["view"]
	_looks = LOOKS
	_count()
	if not _asked:
		_ask(LOOK_MS)


func _count() -> void:
	_drawn_then = drawn.call()
	_then_ms = now_ms.call()


func _ask(after_ms: int) -> void:
	_asked = true
	_view.call(&"postDelayed", _errand(_look), after_ms)


func _errand(what: Callable) -> Object:
	return _runtime.call(&"createRunnableFromGodotCallable", what)


# Android's thread.
func _look() -> void:
	_asked = false
	if _away or _looks <= 0:
		return
	var early_ms: int = LOOK_MS - (int(now_ms.call()) - _then_ms)
	if early_ms > 0:
		# The player left and came back since it was asked.
		_ask(early_ms)
		return
	_looks -= 1
	if int(drawn.call()) == _drawn_then:
		_mend()
	_count()
	if _looks > 0:
		_ask(LOOK_MS)


# Android's thread. Gone and back at once would be the fault itself: the thread has to see that it is gone.
func _mend() -> void:
	mended += 1
	print("PHONE SURFACE nothing drawn in %d ms: made again (%d)" % [LOOK_MS, mended])
	_view.call(&"setVisibility", INVISIBLE)
	_render.call(&"queueOnRenderThread", _errand(_seen))


# The picture's thread, which looks at its surface right after this.
func _seen() -> void:
	_view.call(&"postDelayed", _errand(_show), SETTLE_MS)


# Android's thread.
func _show() -> void:
	_view.call(&"setVisibility", VISIBLE)


# Asked for by name, as PhoneNet does: nothing here exists on another system.
static func _this_phone() -> Dictionary:
	if not Engine.has_singleton(RUNTIME):
		return {}
	var runtime: Object = Engine.get_singleton(RUNTIME)
	var activity: Object = runtime.call(&"getActivity")
	var engine: Object = activity.call(&"getGodot") if activity != null else null
	var render: Object = engine.call(&"getRenderView") if engine != null else null
	var view: Object = render.call(&"getView") if render != null else null
	return {} if view == null else {"runtime": runtime, "render": render, "view": view}
