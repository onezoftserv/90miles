class_name PhoneWait
extends RefCounted
## un-momentico: what a phone adds to the line over a load (LoadWait). Every run that is asked for is covered, for a
## phone takes seconds over each. Under the first line the shaders that a run needs later (the night, the fog, the heat)
## are drawn once, because a phone takes a while over the first time.

## Drawn once ahead of time. Not here: the ones that the title or a run's first picture draws anyway.
const SHADERS: Array[String] = [
	"res://scenes/ui/animo_veil.gdshader", "res://scenes/ui/sunstroke_blur.gdshader", "res://scenes/ui/heat_haze.gdshader",
	"res://scenes/ui/hurt_overlay.gdshader", "res://scenes/art/waterline.gdshader", "res://scenes/art/weather/fog.gdshader",
	"res://scripts/light/night_darkness.gdshader", "res://scenes/art/see_through.gdshader", "res://scenes/art/vessel_hull.gdshader",
	"res://scenes/art/boat_afloat.gdshader", "res://scenes/npc/night_sky.gdshader", "res://scenes/ui/phantom.gdshader",
	"res://scenes/art/creature_cut.gdshader", "res://scenes/art/tide_creep.gdshader",
	"res://scenes/art/wind/brush.gdshader", "res://scenes/art/wind/bends.gdshader",
	"res://scenes/shell/screen_fade.gdshader",
]

## A copy made to be tried says how long each wait was.
var reports: bool = false
var _wait: LoadWait
var _covered_ms: int = 0
var _made_ms: int = 0


## `shell`, in the tree already, covers every load from now on.
func follow(shell: GameShell) -> void:
	shell.covers_loads = true
	_wait = shell.load_wait
	_wait.covered.connect(_draw_once, CONNECT_ONE_SHOT)
	_wait.covered.connect(func() -> void: _covered_ms = Time.get_ticks_msec())
	_wait.made.connect(func() -> void: _made_ms = Time.get_ticks_msec())
	_wait.cleared.connect(_report)


# Under the shade, a pixel each, for as long as it covers.
func _draw_once() -> void:
	for path: String in SHADERS:
		var pixel := ColorRect.new()
		pixel.size = Vector2.ONE
		pixel.show_behind_parent = true
		var drawn := ShaderMaterial.new()
		drawn.shader = load(path)
		pixel.material = drawn
		_wait.shade.add_child(pixel)
		_wait.cleared.connect(pixel.queue_free, CONNECT_ONE_SHOT)


func _report() -> void:
	if reports:
		print("PHONE WAIT before %d ms, run %d ms" % [_made_ms - _covered_ms, Time.get_ticks_msec() - _made_ms])
