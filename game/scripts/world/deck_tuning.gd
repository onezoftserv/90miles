class_name DeckTuning
extends Resource
## el-casco-por-dentro (player-movement "Rotten deck plates"): game/resources/deck_tuning.tres, what a
## rotten plate of a wreck's deck holds and what a fall through it costs.

const PATH: String = "res://resources/deck_tuning.tres"

## The ground that gives.
@export var rotten_terrain: DataEnums.Terrain = DataEnums.Terrain.ROTTEN_DECK
## What a plate that gave leaves: the flooded hold, which anyone can wade or swim out of.
@export var hole_terrain: DataEnums.Terrain = DataEnums.Terrain.SHALLOWS
## Seconds upright on rotten plates, in a row, before the one underfoot gives. At a walk (4 tiles a
## second) two plates take 0.5 s and three 0.75 s; at a run three take 0.5 s.
@export var hold_s: float = 0.6
## Health a fall takes, once a fall (a cliff's); the cut then bleeds as any wound does.
@export var fall_health: float = 10.0
## Whether the fall leaves the player bleeding.
@export var fall_bleeds: bool = true
## The sounds: a plate taking somebody's weight, and one giving (sound_bank.tres).
@export var creak_sound: StringName = &"deck_creak"
@export var break_sound: StringName = &"deck_break"

static var _standard: DeckTuning = null


## The game's tuning, loaded once.
static func standard() -> DeckTuning:
	if _standard == null:
		_standard = load(PATH) as DeckTuning
		if _standard == null:
			_standard = DeckTuning.new()
	return _standard


## The rules' checks: empty when the tuning can be used.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if hold_s <= 0.0:
		found.append("cubierta: hold_s must be positive")
	if fall_health < 0.0:
		found.append("cubierta: fall_health must not be negative")
	if TerrainQuery.blocks(hole_terrain) or hole_terrain == DataEnums.Terrain.DEEP:
		found.append("cubierta: a hole must leave a way across")
	if hole_terrain == rotten_terrain:
		found.append("cubierta: a hole must not be a rotten plate")
	return found
