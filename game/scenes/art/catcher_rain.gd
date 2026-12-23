class_name CatcherRain
extends Node2D
## la-candela-viva: the drops that fall in a rain catcher's tarp while it rains: rings in the water it holds,
## and a bounce off the dry cloth, the storm's own splashes (RainOverlay). Its StructureLook puts it over the
## catcher's picture and steps it. None with "Reducir destellos" on. Drawing only.

const SPLASH: Texture2D = preload("res://assets/art/fx/rain_splash.png")
const FPS: float = 8.0
## Splashes at once, and the empty steps between one and the next of the same drop.
const DROPS: int = 3
const REST: int = 2
## Where the tarp is in the catcher's 32x32 picture, and where its water is with one cup and with more.
const CLOTH: Rect2i = Rect2i(5, 4, 22, 8)
const POOL: Rect2i = Rect2i(12, 8, 8, 4)
const FULL_POOL: Rect2i = Rect2i(9, 7, 14, 5)

var cups: int = 0
var _time_s: float = 0.0
var _step: int = -1


## `falls`: whether it rains in it now; `at`: the picture's top left corner, in the look's pixels.
func follow(falls: bool, holds: int, at: Vector2, delta: float) -> void:
	visible = falls and not HurtCues.reduce_flashes
	if not visible:
		return
	position = at
	cups = holds
	_time_s += delta if is_finite(delta) else 0.0
	var now: int = floori(_time_s * FPS)
	if now != _step:
		_step = now
		queue_redraw()


## Drop `index`'s splash at step `step`: where its middle is in the catcher's picture and its frame, or a frame
## of -1 between two.
func splash_at(index: int, step: int) -> Vector3i:
	var turn: int = RainOverlay.SPLASH_FRAMES + REST
	@warning_ignore("integer_division")
	var along: int = step + index * turn / DROPS
	@warning_ignore("integer_division")
	var mixed: int = TerrainArt.mix32(along / turn * 0x9e3779b1 + index * 0x85ebca77)
	var ground: Rect2i = CLOTH if cups <= 0 else POOL if cups == 1 else FULL_POOL
	var frame: int = along % turn
	return Vector3i(ground.position.x + mixed % ground.size.x, ground.position.y + (mixed >> 8) % ground.size.y,
		frame if frame < RainOverlay.SPLASH_FRAMES else -1)


func _draw() -> void:
	var row: RainOverlay.Lands = RainOverlay.Lands.ROOF if cups <= 0 else RainOverlay.Lands.WATER
	var size: Vector2 = Vector2(RainOverlay.SPLASH_SIZE)
	for index: int in DROPS:
		var splash: Vector3i = splash_at(index, _step)
		if splash.z >= 0:
			draw_texture_rect_region(SPLASH, Rect2(Vector2(splash.x, splash.y) - (size / 2.0).floor(), size), Rect2(Vector2(splash.z, row) * size, size))
