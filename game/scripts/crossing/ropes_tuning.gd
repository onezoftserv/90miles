class_name RopesTuning
extends Resource
## jalen-parejo (crossing "The raft's ropes"): game/resources/ropes_tuning.tres. Every number and line of
## the feature lives there.

const PATH: String = "res://resources/ropes_tuning.tres"

## Where the ropes are, in tiles from the shared deck's centre.
@export var spots: PackedVector2Array = PackedVector2Array([Vector2(-1.0, -0.55), Vector2(1.0, -0.55), Vector2(-1.0, 0.55), Vector2(1.0, 0.55)])
## How near a rope a rider stands to take it.
@export var at_px: float = 9.0
## Seconds of pulling that draw a slack rope tight: with one pair of hands, and with two or more.
@export var alone_s: float = 8.0
@export var together_s: float = 3.0
## What each tight rope takes off the next hit on the raft, as a share of it.
@export_range(0.0, 0.25) var hold_share: float = 0.1
@export var priority: int = 0
## How long the line about a hit the ropes took shows.
@export var line_s: float = 3.5
## In as many ways, the same ones in Spanish and in English: another from one hit to the next (LineWays).
@export var held_es: PackedStringArray = PackedStringArray()
@export var held_en: PackedStringArray = PackedStringArray()

static var _standard: RopesTuning = null


## The game's tuning, loaded once.
static func standard() -> RopesTuning:
	if _standard == null:
		_standard = load(PATH) as RopesTuning
		if _standard == null:
			_standard = RopesTuning.new()
	return _standard
