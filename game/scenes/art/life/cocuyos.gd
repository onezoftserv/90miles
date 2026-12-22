class_name Cocuyos
extends LifePart
## la-tierra-viva: the cocuyos of a Cuban night, the click beetles that carry a light: a green point that
## drifts near what grows, shows, and goes dark again, each in its own time. Drawn over the night's shade
## (its own layer, as the lightning's sky). None in the rain, none near a lit fire, and one a player comes
## up to goes dark. With "Reducir destellos" they do not blink: each is a steady dim point that drifts.

const LAYER: int = 2
## Seconds the light takes from dark to full and back, by its dim step.
const DIM_S: float = 0.2
const HEIGHT: Vector2 = Vector2(5.0, 15.0)
const ROAM_PX: float = 14.0


class Cocuyo:
	var home: Vector2 = Vector2.ZERO
	var at: Vector2 = Vector2.ZERO
	var aim: Vector2 = Vector2.ZERO
	var clock_s: float = 0.0
	var dark_s: float = 1.0
	var lit_s: float = 1.0
	## 0 dark, 1 dim, 2 full.
	var glow: int = 0


var cocuyos: Array[Cocuyo] = []

var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
var _shown: Array[Cocuyo] = []

@onready var _layer: CanvasLayer = $Sky
@onready var _lights: Node2D = $Sky/Lights


func _ready() -> void:
	_layer.layer = LAYER
	_layer.follow_viewport_enabled = true
	_lights.draw.connect(_draw_lights)
	visibility_changed.connect(_hide_too)
	draw.connect(_lights.queue_redraw)
	_hide_too()


func lay(ground: LifeGround) -> void:
	cocuyos.clear()
	_shown.clear()
	if ground == null:
		return
	_dice.seed = ground.key + 3
	for cell: Vector2i in ground.scatter(ground.thicket, tuning.cocuyo_block_tiles, tuning.cocuyo_share, 0xC0C0):
		var one := Cocuyo.new()
		one.home = LifeGround.centre(cell) - Vector2(0.0, _dice.randf_range(HEIGHT.x, HEIGHT.y))
		one.at = one.home
		one.aim = one.home
		one.dark_s = _dice.randf_range(tuning.cocuyo_dark_s.x, tuning.cocuyo_dark_s.y)
		one.lit_s = _dice.randf_range(tuning.cocuyo_lit_s.x, tuning.cocuyo_lit_s.y)
		one.clock_s = _dice.randf() * (one.dark_s + one.lit_s)
		cocuyos.append(one)


func wanted(seen: LifeSeen) -> bool:
	return seen.phase == DataEnums.DayPhase.NIGHT and not seen.rough


func advance(delta: float, seen: LifeSeen) -> bool:
	var changed: bool = false
	var shown: Array[Cocuyo] = []
	for one: Cocuyo in cocuyos:
		if not seen.near_view(one.at):
			continue
		if LifeSeen.nearest(seen.fires, one.at, tuning.cocuyo_fire_px) != Vector2.INF:
			changed = changed or one.glow != 0
			one.glow = 0
			continue
		shown.append(one)
		changed = _step(one, delta, seen) or changed
	changed = changed or shown.size() != _shown.size()
	_shown = shown
	return changed


func _step(one: Cocuyo, delta: float, seen: LifeSeen) -> bool:
	var was: Vector2 = one.at.round()
	var glowed: int = one.glow
	one.at = one.at.move_toward(one.aim, tuning.cocuyo_px_s * delta)
	if one.at == one.aim:
		one.aim = one.home + Vector2(_dice.randf_range(-ROAM_PX, ROAM_PX), _dice.randf_range(-ROAM_PX, ROAM_PX) * 0.6)
	one.clock_s += delta
	if one.clock_s >= one.dark_s + one.lit_s:
		one.clock_s = 0.0
		one.dark_s = _dice.randf_range(tuning.cocuyo_dark_s.x, tuning.cocuyo_dark_s.y)
		one.lit_s = _dice.randf_range(tuning.cocuyo_lit_s.x, tuning.cocuyo_lit_s.y)
	if LifeSeen.nearest(seen.players, one.at, tuning.cocuyo_shy_px) != Vector2.INF:
		# It shuts its light and waits its dark time out again.
		one.glow = maxi(one.glow - 1, 0)
		one.clock_s = 0.0
	elif seen.still:
		one.glow = 1
	else:
		var into_s: float = one.clock_s - one.dark_s
		one.glow = 0 if into_s < 0.0 else (1 if into_s < DIM_S or into_s > one.lit_s - DIM_S else 2)
	return one.glow != glowed or (one.glow > 0 and one.at.round() != was)


func _hide_too() -> void:
	_layer.visible = is_visible_in_tree()


# In the island's coordinates, on the sky's layer: a green point, and round it when full a cross of light
# and a fainter one.
func _draw_lights() -> void:
	_lights.global_transform = global_transform
	for one: Cocuyo in _shown:
		if one.glow == 0:
			continue
		var at: Vector2 = one.at.round()
		if one.glow == 2:
			_cross(at, 2.0, Color(tuning.cocuyo_dim, faded(0.25)))
			_cross(at, 1.0, Color(tuning.cocuyo_light, faded(0.5)))
		_lights.draw_rect(Rect2(at, Vector2.ONE), Color(tuning.cocuyo_light if one.glow == 2 else tuning.cocuyo_dim, faded(1.0)))


func _cross(at: Vector2, arm: float, colour: Color) -> void:
	_lights.draw_rect(Rect2(at - Vector2(arm, 0.0), Vector2(arm * 2.0 + 1.0, 1.0)), colour)
	_lights.draw_rect(Rect2(at - Vector2(0.0, arm), Vector2(1.0, arm * 2.0 + 1.0)), colour)
