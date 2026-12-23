class_name WindBend
extends Node
## la-tierra-viva: bends one tall picture that stands by itself (its parent, a sprite) in the wind over the ground
## (LandWind), as the trees round it bend: it leans downwind, swings about that lean, slower the taller it is, and
## stirs as a puff goes by. In dead air it is still. With "Reducir destellos" on it only leans. How far it gives is
## its look's (DecorLook.bends_px). Drawing only: it reads the sky and never writes it.

const SHADER: Shader = preload("res://scenes/art/wind/bends.gdshader")
const NODE: StringName = &"WindBend"
## Seconds a swing takes, for a picture that is 48 px high, and one more for each of these px.
const SWING_S: float = 2.4
const SLOWER_PX: float = 34.0
## Of the give: how far it swings in a wind of 1, and at least while any blows.
const SWINGS: float = 0.45
const STIRS: float = 0.3
## The least wind that is felt, and the hardest one that still bends it further, in the trade wind's measure.
const FELT: float = 0.04
const HARDEST: float = 2.4

## Defaults to the game's one sky.
var sky: WorldSky = null
## How far the trade wind bends its top, in pixels.
var give_px: float = 0.0
## What was written last (tests read them): the lean and the swing at the top, in pixels.
var lean_px: float = 0.0
var swing_px: float = 0.0

var _look: ShaderMaterial = ShaderMaterial.new()
var _high_px: float = 48.0
var _step: int = -1


## Has `sprite` give `bends_px` at its top; `trees` is where the second and the third tree of its picture begin.
static func on(sprite: Sprite2D, bends_px: float, trees: Vector2 = Vector2.ZERO) -> WindBend:
	var bend := WindBend.new()
	bend.name = NODE
	bend.give_px = bends_px
	bend._high_px = sprite.texture.get_size().y
	bend._look.shader = SHADER
	bend._look.set_shader_parameter(&"trees", trees)
	sprite.material = bend._look
	sprite.add_child(bend)
	return bend


func _ready() -> void:
	if sky == null:
		sky = WeatherManager.sky
	step()


func _process(_delta: float) -> void:
	step()


## Writes the wind here when its step has changed.
func step() -> void:
	if sky == null or sky.weather == null:
		return
	var now: int = floori(sky.clock.time_of_day_s * LandWind.FPS)
	if now == _step:
		return
	_step = now
	var time_s: float = float(now) / LandWind.FPS
	var still: bool = HurtCues.reduce_flashes
	var x_px: float = (get_parent() as Node2D).global_position.x
	var wind: float = clampf(LandWind.at(sky.weather, x_px, time_s, ArtTuning.standard(), still), -HARDEST, HARDEST)
	lean_px = give_px * wind if absf(wind) >= FELT else 0.0
	swing_px = give_px * maxf(SWINGS * absf(wind), STIRS) if absf(wind) >= FELT and not still else 0.0
	var period_s: float = SWING_S + maxf(_high_px - 48.0, 0.0) / SLOWER_PX
	_look.set_shader_parameter(&"lean", lean_px)
	_look.set_shader_parameter(&"swing", swing_px)
	_look.set_shader_parameter(&"turn", fposmod(time_s / period_s, 1.0) * TAU + x_px * 0.05)
