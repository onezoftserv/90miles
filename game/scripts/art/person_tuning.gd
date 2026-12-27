class_name PersonTuning
extends Resource
## la-gente-tambien (art-pass "Everybody's body lives"): the times and lengths of what the drawn bodies of
## the people who are no player do (companions, neighbours, soldiers, the crowd of a set piece), in
## game/resources/person_tuning.tres. Drawing only: the simulation reads nothing here. Seconds, pixels
## and tiles.

const STANDARD_PATH: String = "res://resources/person_tuning.tres"

@export_group("Standing")
## A body that stopped keeps the way it went this long, then turns to how it rests.
@export var settle_s: float = 0.5
## How much faster or slower than another a body breathes, so a crowd never rises together.
@export var breath_spread: float = 0.15

@export_group("Noticing")
## A player anybody can see this near is looked at after `notice_after_s`, and no more once they were
## farther than `forget_tiles` for `forget_after_s`. Looked for every `watch_every_s`.
@export var notice_tiles: float = 3.0
@export var forget_tiles: float = 4.0
@export var notice_after_s: float = 0.25
@export var forget_after_s: float = 1.0
@export var watch_every_s: float = 0.2
## A companion, who is always near somebody, looks at them this long after they moved or spoke.
@export var company_look_s: float = 2.5
## How much longer the other way must be before a look turns from the side to the front or back.
@export var turn_hold: float = 1.25

@export_group("Talking")
## The hands move this long for each letter of what is called out, between the least and the most.
@export var letter_s: float = 0.045
@export var talk_least_s: float = 0.8
@export var talk_most_s: float = 2.6
## The body rises into its words by this share (a stretch, as BounceTuning's kicks).
@export var talk_kick: float = -0.12

@export_group("Going")
## From this speed (tiles a second) the legs run and raise dust.
@export var run_tiles_s: float = 5.0

@export_group("Keeping apart")
## Companions whose places are nearer than this are drawn apart, each going to its slot at this pace.
@export var crowd_px: float = 12.0
## A companion that helps with a build steps up to it: no farther than this from its own place, and no nearer
## to the middle of the work than its hands reach.
@export var step_up_px: float = 20.0
@export var reach_px: float = 26.0
@export var spread_px_s: float = 32.0
## The slots, in the order of the party.
@export var slots: PackedVector2Array = PackedVector2Array([Vector2.ZERO, Vector2(-12.0, 4.0), Vector2(12.0, 5.0), Vector2(-3.0, 11.0)])

@export_group("Fear and death")
## Fear shakes a body a pixel to either side, so many times a second, for `fear_burst_s` of every
## `fear_every_s`.
@export var fear_every_s: float = 1.2
@export var fear_burst_s: float = 0.4
@export var fear_steps_s: float = 8.0
## A companion that fell goes grey this long after it hit the ground.
@export var pale_after_s: float = 0.5

static var _standard: PersonTuning = null


static func standard() -> PersonTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as PersonTuning
	return _standard
