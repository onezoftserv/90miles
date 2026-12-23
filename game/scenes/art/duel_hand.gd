class_name DuelHand
extends Node2D
## la-gente-tambien: the stone, the sheet of paper or the scissors a player shows at rock, paper, scissors, over
## the hand it holds out: it comes up a few pixels, and the one that is beaten goes under. A child of the look.

const NAMES: Array[StringName] = [&"rock", &"paper", &"scissors"]
const RISE_PX: float = 6.0
const RISE_S: float = 0.18
## When the one that is beaten gives, and how it shakes first.
const GIVES_AT_S: float = 0.7
const SHAKE_S: float = 0.3
const SHAKE_STEPS_S: float = 12.0
const REACH_PX: float = 13.0
## The one that wins is held this much higher and the beaten one this much lower: paper over stone. In a draw
## the two are side by side instead, this far from the middle.
const LEVEL_PX: float = 5.0
const HALF_PX: float = 5.0
const UP_PX: float = -9.0
const OVER_Z: int = 1

var hand: int = 0
## 1 when it beats the other one's, 0 for a draw, -1.
var beats: int = 0
var toward: Vector2 = Vector2.RIGHT
var _age_s: float = 0.0


func _init() -> void:
	z_index = OVER_Z
	add_to_group(&"art_view")


func _process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	_age_s += delta
	visible = not given()
	queue_redraw()


## Whether the other one's beat it out of sight.
func given() -> bool:
	return beats < 0 and _age_s >= GIVES_AT_S + SHAKE_S


## Where the thing is drawn, from the body.
func spot() -> Vector2:
	var way: Vector2 = Vector2(signf(toward.x), 0.0) if absf(toward.x) >= absf(toward.y) else Vector2(0.0, signf(toward.y) * 0.5)
	var up: float = RISE_PX * clampf(_age_s / RISE_S, 0.0, 1.0)
	var shake: float = 0.0
	if beats < 0 and _age_s >= GIVES_AT_S:
		shake = 1.0 if floori(_age_s * SHAKE_STEPS_S) % 2 == 0 else -1.0
	var middle: float = maxf(absf(toward.x), absf(toward.y)) / 2.0 - (HALF_PX if beats == 0 else 0.0)
	var reach: float = clampf(middle, HALF_PX, REACH_PX)
	return (way * reach + Vector2(shake, UP_PX - up - LEVEL_PX * float(beats))).round()


func _draw() -> void:
	HandsArt.draw(self, NAMES[clampi(hand, 0, NAMES.size() - 1)], 0, spot())
