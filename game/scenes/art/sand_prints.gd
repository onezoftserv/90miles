class_name SandPrints
extends Node2D
## las-manos-en-la-obra D10 (art-pass "Feet mark the sand"): the prints a player leaves on the dry sand,
## left foot and right, one every few pixels walked. They fade in steps over some seconds, sooner by the
## water's edge, where the sand is washed. One node a player, with a ring of them; it is redrawn only when
## a print is made or fades, and stands still on the ground while the body walks on. Drawing only.

const STRIDE_PX: float = 7.0
const MOST: int = 48
## Seconds a print lasts, and by the water.
const LIFE_S: float = 9.0
const WASHED_S: float = 2.5
## A jump this long between two frames is no step (a landing on another island, a rescue).
const LEAP_PX: float = 32.0
## Under the feet, over the ground and its decals: with the trail marks.
const GROUND_Z: int = -1
## Each foot this far to its side of the line walked, and the feet's line under the body's origin.
const FOOT_PX: float = 2.0
const FEET_PX: float = 3.0
## Paler and smaller than the prints of a trail to follow (TrailMark).
const COLOUR: Color = Color("b57251")
## A print's strength by the share of its life gone.
const ALPHAS: PackedFloat32Array = [0.8, 0.8, 0.6, 0.4, 0.2]


class Print extends RefCounted:
	var at: Vector2 = Vector2.ZERO
	var size: Vector2 = Vector2.ONE
	var age_s: float = 0.0
	var life_s: float = LIFE_S
	var stage: int = 0


var prints: Array[Print] = []
var _last := Vector2.INF
var _walked_px: float = 0.0
var _side: float = 1.0
var _ground: TerrainQuery = null


func _init() -> void:
	name = &"SandPrints"
	# On the ground, not on the body: it neither follows it nor is drawn with it.
	top_level = true
	z_as_relative = false
	z_index = GROUND_Z


## One frame of `body`, which walks (`on_feet`) or not.
func step(delta: float, body: PlayerBody, on_feet: bool) -> void:
	if body.terrain != _ground:
		_ground = body.terrain
		clear()
	_age(delta)
	# camina-parejo: where its figure is drawn, which on the host is not where a friend's body stands.
	# se-ve-al-preso: nor a captive's, who walks a step off whoever leads them.
	var off: Vector2 = body.drawn_off + CaptiveLook.apart_of(body)
	var here: Vector2 = body.global_position + off
	var gone: Vector2 = here - _last if _last.is_finite() else Vector2.ZERO
	_last = here
	if not on_feet or gone.length() > LEAP_PX:
		_walked_px = 0.0
		return
	_walked_px += gone.length()
	if _walked_px < STRIDE_PX or gone == Vector2.ZERO:
		return
	_walked_px = 0.0
	var cell := Vector2i(((body.position + off) / IslandLayout.TILE).floor())
	if _ground == null or not GroundDust.keeps_prints(_ground.terrain_at(cell)):
		return
	_press(here, gone.normalized(), WASHED_S if _by_water(cell) else LIFE_S)


func clear() -> void:
	prints.clear()
	_last = Vector2.INF
	_walked_px = 0.0
	queue_redraw()


func _press(here: Vector2, way: Vector2, life_s: float) -> void:
	var made := Print.new()
	made.life_s = life_s
	# Longer the way it goes.
	made.size = Vector2(3.0, 2.0) if absf(way.x) > absf(way.y) else Vector2(2.0, 3.0)
	made.at = (here + Vector2(0.0, FEET_PX) + Vector2(-way.y, way.x) * FOOT_PX * _side - made.size / 2.0).round()
	_side = -_side
	if prints.size() >= MOST:
		prints.pop_front()
	prints.append(made)
	queue_redraw()


func _age(delta: float) -> void:
	var gone: bool = false
	for made: Print in prints:
		made.age_s += delta
		var stage: int = floori(made.age_s / made.life_s * ALPHAS.size())
		if stage != made.stage:
			made.stage = stage
			gone = gone or stage >= ALPHAS.size()
			queue_redraw()
	if gone:
		prints = prints.filter(func(made: Print) -> bool: return made.stage < ALPHAS.size())


func _by_water(cell: Vector2i) -> bool:
	for way: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if TerrainQuery.is_water(_ground.terrain_at(cell + way)):
			return true
	return false


func _draw() -> void:
	for made: Print in prints:
		var colour: Color = COLOUR
		colour.a = ALPHAS[mini(made.stage, ALPHAS.size() - 1)]
		draw_rect(Rect2(made.at, made.size), colour)
