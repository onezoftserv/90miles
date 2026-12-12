class_name BounceTuning
extends Resource
## el-rebote: the numbers of the squash and stretch a drawn body makes (players now, creatures
## next), in game/resources/bounce_tuning.tres. Drawing only: nothing here is read by the
## simulation. A kick is a squash share: positive squashes (shorter and wider), negative stretches
## (taller and thinner); the spring brings it back to 0.

const STANDARD_PATH: String = "res://resources/bounce_tuning.tres"

## The spring: how hard it pulls back (per second squared) and how much it damps (per second).
## 320 and 18 settle a kick in about a quarter of a second with one small overshoot.
@export var stiffness: float = 320.0
@export var damping: float = 18.0
## How much of a squash goes to the width (1 keeps the area: 0.15 shorter is about 0.15 wider).
@export var width_share: float = 0.8
## No squash or stretch goes past this share either way.
@export var max_share: float = 0.3

## --- Kicks ---------------------------------------------------------------------------------
## The body took a hit (DST's hit recoil: it flinches down).
@export var hit_kick: float = 0.22
## It took something from the ground (a dip as the hands reach it).
@export var take_kick: float = 0.14
## It set off (a stretch into the step, the anticipation's release).
@export var start_kick: float = -0.1
## It stopped (it settles).
@export var stop_kick: float = 0.08
## It used something from its hands (eat, drink, bandage: a small nod).
@export var use_kick: float = 0.1

## A tick of its work landed (a dig, a chop, a knot: a beat with the work).
@export var work_kick: float = 0.12
## It swung at something (a lunge into the swing).
@export var swing_kick: float = -0.15
## A creature's windup crouches it this much at its end (anticipation), and the strike's release
## stretches it (the lunge).
@export var windup_squash: float = 0.15
@export var release_kick: float = -0.25

## --- Idle breath ---------------------------------------------------------------------------
## After standing still this long, the figure breathes: one pixel taller and back, each half
## of the breath held breath_half_s (stepped, so the pixel art never blurs).
@export var breath_after_s: float = 1.0
@export var breath_half_s: float = 0.9
## The breath's height in pixels.
@export var breath_px: float = 1.0


static func standard() -> BounceTuning:
	return load(STANDARD_PATH) as BounceTuning
